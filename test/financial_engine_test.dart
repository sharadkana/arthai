import 'dart:convert';
import 'dart:typed_data';

import 'package:arthai/core/money/inr_formatter.dart';
import 'package:arthai/core/privacy/fingerprint.dart';
import 'package:arthai/domain/engines/ai_cfo_engine.dart';
import 'package:arthai/domain/engines/financial_engine.dart';
import 'package:arthai/domain/engines/statement_import_engine.dart';
import 'package:arthai/domain/entities/account.dart';
import 'package:arthai/domain/entities/transaction.dart';
import 'package:arthai/domain/entities/wealth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InrFormatter', () {
    test('formats Indian grouping and parses paise deterministically', () {
      expect(InrFormatter.format(12345678), '₹1,23,456.78');
      expect(InrFormatter.format(-50000, showDecimals: false), '-₹500');
      expect(InrFormatter.parseToPaise('₹1,25,000.50'), 12500050);
      expect(InrFormatter.parseToPaise('invalid'), isNull);
    });
  });

  group('FinancialEngine Accounting Rules', () {
    final now = DateTime(2026, 12, 15);
    const bank = AccountEntity(
      id: 'bank_1',
      name: 'HDFC Savings',
      type: AccountType.savings,
      institutionLabel: 'HDFC',
      openingBalancePaise: 10000000, // ₹1,00,000
    );
    const cash = AccountEntity(
      id: 'cash_1',
      name: 'Cash Wallet',
      type: AccountType.cash,
      institutionLabel: 'Cash',
      openingBalancePaise: 500000, // ₹5,000
    );
    const cc = AccountEntity(
      id: 'cc_1',
      name: 'Millennia',
      type: AccountType.creditCard,
      institutionLabel: 'HDFC',
      openingBalancePaise: 0,
      creditLimitPaise: 10000000,
    );

    TransactionEntity tx({
      required String id,
      required String accId,
      String? toAccId,
      required TransactionType type,
      required int paise,
      int principal = 0,
      int interest = 0,
      DateTime? date,
      String cat = 'groceries',
      String merchant = 'Merchant',
    }) {
      final d = date ?? now;
      return TransactionEntity(
        id: id,
        accountId: accId,
        toAccountId: toAccId,
        type: type,
        paymentMode: PaymentMode.bank,
        amountPaise: paise,
        principalPaise: principal,
        interestPaise: interest,
        occurredAt: d,
        categoryId: cat,
        merchant: merchant,
        fingerprint: FingerprintUtil.computeTransactionFingerprint(
          accountId: accId,
          occurredAt: d,
          amountPaise: paise,
          typeName: type.name,
          merchant: merchant,
        ),
        createdAt: d,
        updatedAt: d,
      );
    }

    test('never double-counts transfers, CC bill payments, or SIPs', () {
      final txs = [
        tx(id: '1', accId: 'bank_1', type: TransactionType.income, paise: 5000000, cat: 'salary'),
        tx(id: '2', accId: 'bank_1', toAccId: 'cash_1', type: TransactionType.transfer, paise: 200000, cat: 'transfer'),
        tx(id: '3', accId: 'cc_1', type: TransactionType.expense, paise: 600000, cat: 'shopping'),
        tx(id: '4', accId: 'bank_1', toAccId: 'cc_1', type: TransactionType.creditCardPayment, paise: 400000, cat: 'transfer'),
        tx(id: '5', accId: 'bank_1', type: TransactionType.sipContribution, paise: 1000000, cat: 'investments'),
        tx(id: '6', accId: 'cc_1', type: TransactionType.refund, paise: 100000, cat: 'shopping'),
        tx(id: '7', accId: 'bank_1', type: TransactionType.loanRepayment, paise: 500000, principal: 400000, interest: 100000, cat: 'household'),
      ];

      final summary = FinancialEngine.summarizePeriod(
        transactions: txs,
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 31, 23, 59, 59),
      );

      // Income = ₹50,000 (5000000 paise)
      expect(summary.totalIncomePaise, 5000000);
      // Gross Expense = CC purchase (600000) + Loan interest (100000) = 700000
      // Refunds = 100000 -> Net Expense = 600000 (₹6,000)
      expect(summary.netExpensePaise, 600000);
      // Transfers, CC payments, and SIPs tracked separately
      expect(summary.transfersPaise, 200000);
      expect(summary.creditCardPaymentsPaise, 400000);
      expect(summary.sipContributionsPaise, 1000000);

      // Account balances:
      // bank_1 = 10000000 + 5000000 - 200000 - 400000 - 1000000 - 500000 = 12900000
      expect(
        FinancialEngine.computeAccountBalancePaise(account: bank, transactions: txs),
        12900000,
      );
      // cash_1 = 500000 + 200000 = 700000
      expect(
        FinancialEngine.computeAccountBalancePaise(account: cash, transactions: txs),
        700000,
      );
      // cc_1 outstanding = 600000 - 400000 - 100000 = 100000 (₹1,000)
      expect(
        FinancialEngine.computeAccountBalancePaise(account: cc, transactions: txs),
        100000,
      );
    });

    test('computes net worth and investment projections accurately', () {
      final nw = FinancialEngine.computeNetWorth(
        accounts: [bank, cash, cc],
        transactions: const [],
        investments: [
          InvestmentEntity(
            id: 'inv1',
            instrumentType: InstrumentType.ppf,
            schemeName: 'PPF',
            unitsDecimal: '1',
            costBasisPaise: 10000000,
            currentValuationPaise: 12000000,
            purchaseDate: now,
            valuationDate: now,
            valuationSource: 'India Post',
          ),
        ],
        assets: const [],
        liabilities: [
          const LiabilityEntity(
            id: 'l1',
            kind: 'Car Loan',
            lenderLabel: 'SBI',
            principalPaise: 5000000,
            rateBps: 900,
            emiPaise: 1500000,
            dueDay: 5,
          ),
        ],
      );

      // Assets: 10000000 + 500000 + 12000000 = 22500000
      // Liabilities: 5000000 -> Net Worth = 17500000
      expect(nw.totalAssetsPaise, 22500000);
      expect(nw.totalLiabilitiesPaise, 5000000);
      expect(nw.netWorthPaise, 17500000);

      final sipFv = FinancialEngine.calculateSipFutureValuePaise(
        monthlySipPaise: 1000000, // ₹10,000/mo
        annualRatePercent: 12.0,
        years: 10,
      );
      expect(sipFv, greaterThan(1000000 * 120));

      final realFv = FinancialEngine.adjustForInflationPaise(
        nominalFuturePaise: 20000000,
        annualInflationPercent: 6.0,
        years: 10,
      );
      expect(realFv, lessThan(20000000));
    });
  });

  group('StatementImportEngine & Deduplication', () {
    test('detects duplicate CSV rows via SHA-256 fingerprint', () {
      const csvStr =
          'Date,Description,Debit,Credit\n'
          '2026-12-10,BigBasket Groceries,1500.00,\n'
          '2026-12-11,Monthly Salary,,85000.00\n';
      final bytes = Uint8List.fromList(utf8.encode(csvStr));

      final firstPass = StatementImportEngine.parseCsv(
        bytes: bytes,
        accountId: 'bank_1',
        existingFingerprints: {},
      );
      expect(firstPass.rows.length, 2);
      expect(firstPass.rows[0].type, TransactionType.expense);
      expect(firstPass.rows[0].amountPaise, 150000);
      expect(firstPass.rows[1].type, TransactionType.income);
      expect(firstPass.rows[1].amountPaise, 8500000);

      // Re-import with existing fingerprints
      final secondPass = StatementImportEngine.parseCsv(
        bytes: bytes,
        accountId: 'bank_1',
        existingFingerprints: {firstPass.rows[0].fingerprint},
      );
      expect(secondPass.rows[0].isDuplicate, isTrue);
      expect(secondPass.rows[0].approved, isFalse);
      expect(secondPass.rows[1].isDuplicate, isFalse);
    });
  });

  group('AiCfoEngine Deterministic & Validation', () {
    test('rejects unconsented AI calls', () async {
      final res = await AiCfoEngine.generateValidatedNarrative(
        config: const AiProviderConfig(mode: 'ollama', hasUserConsent: false),
        verifiedFactsJson: {'income': 100000},
      );
      expect(res, isNull);
    });
  });
}
