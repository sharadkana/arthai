import 'dart:math' as math;

import '../entities/account.dart';
import '../entities/planning.dart';
import '../entities/transaction.dart';
import '../entities/wealth.dart';

class PeriodSummary {
  const PeriodSummary({
    required this.periodStart,
    required this.periodEnd,
    required this.totalIncomePaise,
    required this.totalExpensePaise,
    required this.totalRefundsPaise,
    required this.netExpensePaise,
    required this.netCashFlowPaise,
    required this.sipContributionsPaise,
    required this.transfersPaise,
    required this.creditCardPaymentsPaise,
    required this.businessExpensePaise,
    required this.personalExpensePaise,
    required this.savingsRatePercent,
    required this.categoryBreakdownPaise,
    required this.accountBreakdownPaise,
    required this.transactionCount,
  });

  final DateTime periodStart;
  final DateTime periodEnd;
  final int totalIncomePaise;
  final int totalExpensePaise;
  final int totalRefundsPaise;
  final int netExpensePaise;
  final int netCashFlowPaise;
  final int sipContributionsPaise;
  final int transfersPaise;
  final int creditCardPaymentsPaise;
  final int businessExpensePaise;
  final int personalExpensePaise;
  final double? savingsRatePercent;
  final Map<String, int> categoryBreakdownPaise;
  final Map<String, int> accountBreakdownPaise;
  final int transactionCount;
}

class NetWorthSnapshot {
  const NetWorthSnapshot({
    required this.bankBalancePaise,
    required this.cashBalancePaise,
    required this.creditCardOutstandingPaise,
    required this.loanLiabilitiesPaise,
    required this.totalInvestmentsPaise,
    required this.physicalAssetsPaise,
    required this.totalAssetsPaise,
    required this.totalLiabilitiesPaise,
    required this.netWorthPaise,
  });

  final int bankBalancePaise;
  final int cashBalancePaise;
  final int creditCardOutstandingPaise;
  final int loanLiabilitiesPaise;
  final int totalInvestmentsPaise;
  final int physicalAssetsPaise;
  final int totalAssetsPaise;
  final int totalLiabilitiesPaise;
  final int netWorthPaise;
}

class BudgetStatus {
  const BudgetStatus({
    required this.budget,
    required this.spentPaise,
    required this.remainingPaise,
    required this.overspentPaise,
    required this.utilizationPercent,
  });

  final BudgetEntity budget;
  final int spentPaise;
  final int remainingPaise;
  final int overspentPaise;
  final double utilizationPercent;
}

/// Pure deterministic financial calculation engine.
/// Every monetary total uses integer paise and strictly enforces ArthAI accounting rules:
/// 1. Transfers between owned accounts are NOT expenses.
/// 2. Credit card purchases ARE expenses.
/// 3. Credit card bill payments are liability settlements, NOT duplicate expenses.
/// 4. SIP contributions are investment transfers, NOT consumption expenses.
/// 5. Loan principal repayment reduces liability; only interest is an expense.
/// 6. Refunds reduce consumption expenses.
class FinancialEngine {
  const FinancialEngine._();

  static PeriodSummary summarizePeriod({
    required List<TransactionEntity> transactions,
    required DateTime start,
    required DateTime end,
  }) {
    int income = 0;
    int grossExpense = 0;
    int refunds = 0;
    int sip = 0;
    int transfers = 0;
    int ccPayments = 0;
    int businessExp = 0;
    int personalExp = 0;
    int count = 0;

    final Map<String, int> categoryMap = {};
    final Map<String, int> accountMap = {};

    for (final tx in transactions) {
      if (tx.occurredAt.isBefore(start) || tx.occurredAt.isAfter(end)) {
        continue;
      }
      count++;

      switch (tx.type) {
        case TransactionType.income:
          income += tx.amountPaise;
          accountMap[tx.accountId] =
              (accountMap[tx.accountId] ?? 0) + tx.amountPaise;
          break;

        case TransactionType.expense:
        case TransactionType.fee:
        case TransactionType.interest:
          grossExpense += tx.amountPaise;
          if (tx.isBusiness) {
            businessExp += tx.amountPaise;
          } else {
            personalExp += tx.amountPaise;
          }
          _accumulateCategorySplits(tx, categoryMap, sign: 1);
          accountMap[tx.accountId] =
              (accountMap[tx.accountId] ?? 0) - tx.amountPaise;
          break;

        case TransactionType.loanRepayment:
          // Only interest is a consumption expense; principal reduces liability.
          final interestPart =
              tx.interestPaise > 0 ? tx.interestPaise : 0;
          if (interestPart > 0) {
            grossExpense += interestPart;
            if (tx.isBusiness) {
              businessExp += interestPart;
            } else {
              personalExp += interestPart;
            }
            categoryMap[tx.categoryId] =
                (categoryMap[tx.categoryId] ?? 0) + interestPart;
          }
          accountMap[tx.accountId] =
              (accountMap[tx.accountId] ?? 0) - tx.amountPaise;
          break;

        case TransactionType.refund:
          refunds += tx.amountPaise;
          if (tx.isBusiness) {
            businessExp -= tx.amountPaise;
          } else {
            personalExp -= tx.amountPaise;
          }
          _accumulateCategorySplits(tx, categoryMap, sign: -1);
          accountMap[tx.accountId] =
              (accountMap[tx.accountId] ?? 0) + tx.amountPaise;
          break;

        case TransactionType.transfer:
          transfers += tx.amountPaise;
          break;

        case TransactionType.creditCardPayment:
          ccPayments += tx.amountPaise;
          break;

        case TransactionType.sipContribution:
          sip += tx.amountPaise;
          break;
      }
    }

    final int netExpense = math.max(0, grossExpense - refunds);
    final int netCashFlow = income - netExpense;
    final double? savingsRate =
        income > 0 ? ((income - netExpense) / income) * 100.0 : null;

    return PeriodSummary(
      periodStart: start,
      periodEnd: end,
      totalIncomePaise: income,
      totalExpensePaise: grossExpense,
      totalRefundsPaise: refunds,
      netExpensePaise: netExpense,
      netCashFlowPaise: netCashFlow,
      sipContributionsPaise: sip,
      transfersPaise: transfers,
      creditCardPaymentsPaise: ccPayments,
      businessExpensePaise: math.max(0, businessExp),
      personalExpensePaise: math.max(0, personalExp),
      savingsRatePercent: savingsRate,
      categoryBreakdownPaise: categoryMap,
      accountBreakdownPaise: accountMap,
      transactionCount: count,
    );
  }

  static void _accumulateCategorySplits(
    TransactionEntity tx,
    Map<String, int> categoryMap, {
    required int sign,
  }) {
    if (tx.splits.isNotEmpty) {
      for (final split in tx.splits) {
        categoryMap[split.categoryId] =
            (categoryMap[split.categoryId] ?? 0) + (sign * split.amountPaise);
      }
    } else {
      categoryMap[tx.categoryId] =
          (categoryMap[tx.categoryId] ?? 0) + (sign * tx.amountPaise);
    }
  }

  /// Computes deterministic live balance for an account from its opening balance + ledger.
  /// For Credit Cards: returns positive outstanding liability in paise.
  static int computeAccountBalancePaise({
    required AccountEntity account,
    required List<TransactionEntity> transactions,
  }) {
    int balance = account.openingBalancePaise;

    for (final tx in transactions) {
      if (account.isCreditCard) {
        // Credit card: purchases/fees/interest increase outstanding; payments & refunds reduce it.
        if (tx.accountId == account.id) {
          switch (tx.type) {
            case TransactionType.expense:
            case TransactionType.fee:
            case TransactionType.interest:
              balance += tx.amountPaise;
              break;
            case TransactionType.refund:
              balance -= tx.amountPaise;
              break;
            case TransactionType.creditCardPayment:
              balance -= tx.amountPaise;
              break;
            default:
              break;
          }
        }
        if (tx.toAccountId == account.id &&
            (tx.type == TransactionType.creditCardPayment ||
                tx.type == TransactionType.transfer)) {
          balance -= tx.amountPaise;
        }
      } else {
        // Asset / Bank / Cash / Investment / Loan account
        if (tx.accountId == account.id) {
          switch (tx.type) {
            case TransactionType.income:
            case TransactionType.refund:
              balance += tx.amountPaise;
              break;
            case TransactionType.expense:
            case TransactionType.fee:
            case TransactionType.interest:
            case TransactionType.transfer:
            case TransactionType.creditCardPayment:
            case TransactionType.sipContribution:
            case TransactionType.loanRepayment:
              balance -= tx.amountPaise;
              break;
          }
        }
        if (tx.toAccountId == account.id &&
            (tx.type == TransactionType.transfer ||
                tx.type == TransactionType.sipContribution)) {
          balance += tx.amountPaise;
        }
      }
    }

    return balance;
  }

  static NetWorthSnapshot computeNetWorth({
    required List<AccountEntity> accounts,
    required List<TransactionEntity> transactions,
    required List<InvestmentEntity> investments,
    required List<AssetEntity> assets,
    required List<LiabilityEntity> liabilities,
  }) {
    int bankBal = 0;
    int cashBal = 0;
    int ccOutstanding = 0;
    int loanBal = 0;

    for (final acc in accounts) {
      if (!acc.isActive) continue;
      final bal = computeAccountBalancePaise(
        account: acc,
        transactions: transactions,
      );
      switch (acc.type) {
        case AccountType.savings:
        case AccountType.current:
        case AccountType.other:
          bankBal += bal;
          break;
        case AccountType.cash:
          cashBal += bal;
          break;
        case AccountType.creditCard:
          ccOutstanding += math.max(0, bal);
          break;
        case AccountType.loan:
          loanBal += math.max(0, bal);
          break;
        case AccountType.investment:
          // Tracked via InvestmentEntity holdings to avoid double counting
          break;
      }
    }

    for (final l in liabilities) {
      loanBal += l.principalPaise;
    }

    int investTotal = 0;
    for (final inv in investments) {
      investTotal += inv.currentValuationPaise;
    }

    int assetTotal = 0;
    for (final a in assets) {
      assetTotal += a.valuationPaise;
    }

    final totalAssets = bankBal + cashBal + investTotal + assetTotal;
    final totalLiabilities = ccOutstanding + loanBal;
    final netWorth = totalAssets - totalLiabilities;

    return NetWorthSnapshot(
      bankBalancePaise: bankBal,
      cashBalancePaise: cashBal,
      creditCardOutstandingPaise: ccOutstanding,
      loanLiabilitiesPaise: loanBal,
      totalInvestmentsPaise: investTotal,
      physicalAssetsPaise: assetTotal,
      totalAssetsPaise: totalAssets,
      totalLiabilitiesPaise: totalLiabilities,
      netWorthPaise: netWorth,
    );
  }

  static List<BudgetStatus> computeBudgetStatuses({
    required List<BudgetEntity> budgets,
    required List<TransactionEntity> transactions,
    required String periodMonth, // YYYY-MM
  }) {
    final parts = periodMonth.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59, 999);

    final summary = summarizePeriod(
      transactions: transactions,
      start: start,
      end: end,
    );

    return budgets.where((b) => b.periodMonth == periodMonth).map((b) {
      final spent = math.max(0, summary.categoryBreakdownPaise[b.categoryId] ?? 0);
      final limit = b.effectiveLimitPaise;
      final remaining = math.max(0, limit - spent);
      final overspent = math.max(0, spent - limit);
      final util = limit > 0 ? (spent / limit) * 100.0 : 0.0;
      return BudgetStatus(
        budget: b,
        spentPaise: spent,
        remainingPaise: remaining,
        overspentPaise: overspent,
        utilizationPercent: util,
      );
    }).toList();
  }

  /// Illustrative SIP Future Value (monthly compounding, beginning-of-period).
  /// Formula: FV = P * [((1 + r)^n - 1) / r] * (1 + r)
  static int calculateSipFutureValuePaise({
    required int monthlySipPaise,
    required double annualRatePercent,
    required int years,
  }) {
    if (monthlySipPaise <= 0 || years <= 0) return 0;
    final n = years * 12;
    if (annualRatePercent == 0) return monthlySipPaise * n;
    final r = (annualRatePercent / 100.0) / 12.0;
    final factor = (math.pow(1 + r, n) - 1) / r;
    final fv = monthlySipPaise * factor * (1 + r);
    return fv.round();
  }

  /// Illustrative Lump-Sum Future Value (annual compounding).
  static int calculateLumpSumFutureValuePaise({
    required int principalPaise,
    required double annualRatePercent,
    required int years,
  }) {
    if (principalPaise <= 0 || years <= 0) return principalPaise;
    final r = annualRatePercent / 100.0;
    final fv = principalPaise * math.pow(1 + r, years);
    return fv.round();
  }

  /// Inflation-adjusted future value: nominal / (1 + inflation)^years.
  static int adjustForInflationPaise({
    required int nominalFuturePaise,
    required double annualInflationPercent,
    required int years,
  }) {
    if (nominalFuturePaise <= 0 || years <= 0) return nominalFuturePaise;
    final inf = annualInflationPercent / 100.0;
    return (nominalFuturePaise / math.pow(1 + inf, years)).round();
  }

  /// Emergency fund coverage in months.
  static double? computeEmergencyFundMonths({
    required int liquidEmergencyAssetsPaise,
    required int averageMonthlyEssentialExpensePaise,
  }) {
    if (averageMonthlyEssentialExpensePaise <= 0) return null;
    return liquidEmergencyAssetsPaise / averageMonthlyEssentialExpensePaise;
  }

  /// Debt payoff months estimate for a given principal, annual rate, and monthly payment.
  static int? estimateDebtPayoffMonths({
    required int principalPaise,
    required double annualRatePercent,
    required int monthlyPaymentPaise,
  }) {
    if (principalPaise <= 0) return 0;
    if (monthlyPaymentPaise <= 0) return null;
    final monthlyRate = (annualRatePercent / 100.0) / 12.0;
    if (monthlyRate == 0) {
      return (principalPaise / monthlyPaymentPaise).ceil();
    }
    final monthlyInterest = principalPaise * monthlyRate;
    if (monthlyPaymentPaise <= monthlyInterest) {
      return null; // Payment does not cover monthly interest
    }
    final months = -math.log(1 - (principalPaise * monthlyRate) / monthlyPaymentPaise) /
        math.log(1 + monthlyRate);
    return months.ceil();
  }
}
