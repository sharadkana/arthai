import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../app/theme/arthai_theme.dart';
import '../../core/money/inr_formatter.dart';
import '../../data/repositories/arthai_store.dart';
import '../../domain/engines/ai_cfo_engine.dart';
import '../../domain/engines/financial_engine.dart';
import '../../domain/engines/report_export_engine.dart';
import '../../shared/widgets/depth_3d.dart';

enum ReportPeriodMode {
  daily,
  weekly,
  monthly,
  quarterly,
  halfYearly,
  annual,
  fyIndia,
  custom,
}

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, required this.initialMode});
  final ReportPeriodMode initialMode;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  late ReportPeriodMode _mode;
  DateTimeRange? _custom;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  (DateTime, DateTime, String) _range(DateTime now) {
    switch (_mode) {
      case ReportPeriodMode.daily:
        return (
          DateTime(now.year, now.month, now.day),
          DateTime(now.year, now.month, now.day, 23, 59, 59),
          'Daily Report'
        );
      case ReportPeriodMode.weekly:
        final start = now.subtract(Duration(days: now.weekday - 1));
        return (
          DateTime(start.year, start.month, start.day),
          DateTime(now.year, now.month, now.day, 23, 59, 59),
          'Weekly Report'
        );
      case ReportPeriodMode.monthly:
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month + 1, 0, 23, 59, 59),
          'Monthly Report'
        );
      case ReportPeriodMode.quarterly:
        final q = ((now.month - 1) ~/ 3) * 3 + 1;
        return (
          DateTime(now.year, q, 1),
          DateTime(now.year, q + 3, 0, 23, 59, 59),
          'Quarterly Report'
        );
      case ReportPeriodMode.halfYearly:
        final h = now.month <= 6 ? 1 : 7;
        return (
          DateTime(now.year, h, 1),
          DateTime(now.year, h + 6, 0, 23, 59, 59),
          'Half-Yearly Report'
        );
      case ReportPeriodMode.annual:
        return (
          DateTime(now.year, 1, 1),
          DateTime(now.year, 12, 31, 23, 59, 59),
          'Annual Report (${now.year})'
        );
      case ReportPeriodMode.fyIndia:
        final fyStartYear = now.month >= 4 ? now.year : now.year - 1;
        return (
          DateTime(fyStartYear, 4, 1),
          DateTime(fyStartYear + 1, 3, 31, 23, 59, 59),
          'FY $fyStartYear-${(fyStartYear + 1) % 100} Report'
        );
      case ReportPeriodMode.custom:
        if (_custom != null) {
          return (
            _custom!.start,
            DateTime(_custom!.end.year, _custom!.end.month, _custom!.end.day,
                23, 59, 59),
            'Custom Range Report'
          );
        }
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month + 1, 0, 23, 59, 59),
          'Custom Report'
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arthAIProvider);
    final now = DateTime.now();
    final (start, end, title) = _range(now);

    final summary = FinancialEngine.summarizePeriod(
      transactions: state.transactions,
      start: start,
      end: end,
    );
    final netWorth = FinancialEngine.computeNetWorth(
      accounts: state.accounts,
      transactions: state.transactions,
      investments: state.investments,
      assets: state.assets,
      liabilities: state.liabilities,
    );
    final cfo = AiCfoEngine.analyze(
      transactions: state.transactions,
      accounts: state.accounts,
      budgets: state.budgets,
      recurringRules: state.recurringRules,
      investments: state.investments,
      assets: state.assets,
      liabilities: state.liabilities,
      now: now,
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ScreenPageHeader(
          title: title,
          subtitle:
              '${DateFormat('dd MMM yyyy').format(start)} – ${DateFormat('dd MMM yyyy').format(end)} • ${summary.transactionCount} ledger entries',
          icon: Icons.assessment_rounded,
          accentColor: ArthAIColors.goldBright,
          trailing: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              DropdownButton<ReportPeriodMode>(
                value: _mode,
                items: const [
                  DropdownMenuItem(
                      value: ReportPeriodMode.daily, child: Text('Daily')),
                  DropdownMenuItem(
                      value: ReportPeriodMode.weekly, child: Text('Weekly')),
                  DropdownMenuItem(
                      value: ReportPeriodMode.monthly, child: Text('Monthly')),
                  DropdownMenuItem(
                      value: ReportPeriodMode.quarterly,
                      child: Text('Quarterly')),
                  DropdownMenuItem(
                      value: ReportPeriodMode.halfYearly,
                      child: Text('Half-Yearly')),
                  DropdownMenuItem(
                      value: ReportPeriodMode.annual, child: Text('Annual')),
                  DropdownMenuItem(
                      value: ReportPeriodMode.fyIndia,
                      child: Text('FY (Apr–Mar)')),
                  DropdownMenuItem(
                      value: ReportPeriodMode.custom, child: Text('Custom')),
                ],
                onChanged: (v) async {
                  if (v == null) return;
                  if (v == ReportPeriodMode.custom) {
                    final dr = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (dr != null) {
                      setState(() {
                        _custom = dr;
                        _mode = v;
                      });
                    }
                  } else {
                    setState(() => _mode = v);
                  }
                },
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ArthAIColors.emeraldGrowth,
                  foregroundColor: ArthAIColors.deepNavy,
                ),
                onPressed: () async {
                  final pdfBytes =
                      await ReportExportEngine.buildFinancialReportPdf(
                    title: title,
                    summary: summary,
                    netWorth: netWorth,
                    accounts: state.accounts,
                    aiObservations: cfo.agentFindings.values.toList(),
                  );
                  await Printing.layoutPdf(onLayout: (_) async => pdfBytes);
                },
                icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                label: const Text('Export PDF'),
              ),
            ],
          ),
        ),
        Depth3DCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Reconciled Financial Statement',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const Divider(height: 20),
              _line('1. Total Income',
                  InrFormatter.format(summary.totalIncomePaise)),
              _line('2. Consumption Expenses (Net of Refunds)',
                  InrFormatter.format(summary.netExpensePaise)),
              _line('3. Net Cash Flow / Savings',
                  InrFormatter.format(summary.netCashFlowPaise, showSign: true)),
              _line('4. SIP / Investment Transfers (Excluded)',
                  InrFormatter.format(summary.sipContributionsPaise)),
              _line('5. Credit Card Settlements (Excluded)',
                  InrFormatter.format(summary.creditCardPaymentsPaise)),
              _line('6. Business Spending',
                  InrFormatter.format(summary.businessExpensePaise)),
              _line('7. Personal Spending',
                  InrFormatter.format(summary.personalExpensePaise)),
              _line('8. Net Worth',
                  InrFormatter.format(netWorth.netWorthPaise)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Depth3DCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Category Breakdown',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const Divider(height: 20),
              if (summary.categoryBreakdownPaise.isEmpty)
                const Text('No category expenses in this period.')
              else
                ...summary.categoryBreakdownPaise.entries
                    .map((e) => _line(e.key, InrFormatter.format(e.value))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _line(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(k)),
          Text(v,
              style: ArthAITheme.numericStyle(
                  const TextStyle(fontWeight: FontWeight.w800))),
        ],
      ),
    );
  }
}
