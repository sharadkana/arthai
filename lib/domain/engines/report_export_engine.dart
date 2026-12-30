import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/money/inr_formatter.dart';
import '../entities/account.dart';
import '../entities/transaction.dart';
import 'financial_engine.dart';

class ReportExportEngine {
  const ReportExportEngine._();

  static String exportTransactionsCsv(List<TransactionEntity> transactions) {
    final rows = <List<dynamic>>[
      [
        'ID',
        'Date',
        'Type',
        'PaymentMode',
        'AccountId',
        'ToAccountId',
        'CategoryId',
        'Merchant',
        'AmountINR',
        'AmountPaise',
        'IsBusiness',
        'Notes',
        'Source',
        'Fingerprint',
      ],
      ...transactions.map((t) => [
            t.id,
            DateFormat('yyyy-MM-dd').format(t.occurredAt),
            t.type.name,
            t.paymentMode.name,
            t.accountId,
            t.toAccountId ?? '',
            t.categoryId,
            t.merchant,
            (t.amountPaise / 100.0).toStringAsFixed(2),
            t.amountPaise,
            t.isBusiness,
            t.notes,
            t.source,
            t.fingerprint,
          ]),
    ];
    return Csv().encode(rows);
  }

  static Future<Uint8List> buildFinancialReportPdf({
    required String title,
    required PeriodSummary summary,
    required NetWorthSnapshot netWorth,
    required List<AccountEntity> accounts,
    required List<String> aiObservations,
  }) async {
    final doc = pw.Document();
    final dateFmt = DateFormat('dd MMM yyyy');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('ArthAI Financial Report',
                    style: pw.TextStyle(
                        fontSize: 20, fontWeight: pw.FontWeight.bold)),
                pw.Text(title, style: const pw.TextStyle(fontSize: 13)),
              ],
            ),
          ),
          pw.Text(
            'Period: ${dateFmt.format(summary.periodStart)} to ${dateFmt.format(summary.periodEnd)} | '
            'Generated: ${dateFmt.format(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 14),
          pw.Text('Ledger Summary (Reconciled)',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Metric', 'Amount'],
            data: [
              ['Total Income', InrFormatter.format(summary.totalIncomePaise)],
              ['Consumption Expenses (Net of Refunds)', InrFormatter.format(summary.netExpensePaise)],
              ['Net Cash Flow', InrFormatter.format(summary.netCashFlowPaise, showSign: true)],
              ['Savings Rate', summary.savingsRatePercent != null ? '${summary.savingsRatePercent!.toStringAsFixed(1)}%' : 'N/A'],
              ['SIP / Investment Transfers (Excluded from Expense)', InrFormatter.format(summary.sipContributionsPaise)],
              ['Credit Card Bill Settlements (Excluded from Expense)', InrFormatter.format(summary.creditCardPaymentsPaise)],
              ['Business Expenses', InrFormatter.format(summary.businessExpensePaise)],
              ['Personal Expenses', InrFormatter.format(summary.personalExpensePaise)],
              ['Net Worth', InrFormatter.format(netWorth.netWorthPaise)],
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text('Category Breakdown',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Category', 'Net Spent'],
            data: summary.categoryBreakdownPaise.entries
                .map((e) => [e.key, InrFormatter.format(e.value)])
                .toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Text('AI CFO Observations',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          ...aiObservations.map((o) => pw.Bullet(text: o)),
          pw.SizedBox(height: 14),
          pw.Text(
            'Disclaimer: All report totals reconcile with the ArthAI transaction ledger. '
            'Educational analysis only; not SEBI-registered investment advice.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    return doc.save();
  }
}
