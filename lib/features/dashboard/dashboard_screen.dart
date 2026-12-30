import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme/arthai_theme.dart';
import '../../core/money/inr_formatter.dart';
import '../../data/repositories/arthai_store.dart';
import '../../domain/engines/ai_cfo_engine.dart';
import '../../domain/engines/financial_engine.dart';
import '../../domain/entities/transaction.dart';
import '../../shared/widgets/metric_card.dart';

enum DashboardRange { monthly, quarterly, yearly, custom }

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  DashboardRange _range = DashboardRange.monthly;
  DateTimeRange? _customRange;

  (DateTime, DateTime) _resolvePeriod(DateTime now) {
    switch (_range) {
      case DashboardRange.monthly:
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month + 1, 0, 23, 59, 59)
        );
      case DashboardRange.quarterly:
        final qStartMonth = ((now.month - 1) ~/ 3) * 3 + 1;
        return (
          DateTime(now.year, qStartMonth, 1),
          DateTime(now.year, qStartMonth + 3, 0, 23, 59, 59)
        );
      case DashboardRange.yearly:
        return (
          DateTime(now.year, 1, 1),
          DateTime(now.year, 12, 31, 23, 59, 59)
        );
      case DashboardRange.custom:
        if (_customRange != null) {
          return (
            _customRange!.start,
            DateTime(_customRange!.end.year, _customRange!.end.month,
                _customRange!.end.day, 23, 59, 59)
          );
        }
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month + 1, 0, 23, 59, 59)
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arthAIProvider);
    final now = DateTime.now();
    final (start, end) = _resolvePeriod(now);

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

    final periodMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final budgetStatuses = FinancialEngine.computeBudgetStatuses(
      budgets: state.budgets,
      transactions: state.transactions,
      periodMonth: periodMonth,
    );
    final totalBudgetLimit =
        budgetStatuses.fold<int>(0, (s, b) => s + b.budget.effectiveLimitPaise);
    final totalBudgetSpent =
        budgetStatuses.fold<int>(0, (s, b) => s + b.spentPaise);
    final budgetUtil = totalBudgetLimit > 0
        ? (totalBudgetSpent / totalBudgetLimit) * 100.0
        : 0.0;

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

    final recentTxs = state.transactions.take(6).toList();
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1200 ? 4 : (width >= 700 ? 3 : 2);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header & Period Filter
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${state.userName}',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800),
                ),
                Text(
                  '${DateFormat('dd MMM').format(start)} – ${DateFormat('dd MMM yyyy').format(end)} • Local-first ₹0',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? ArthAIColors.textSecondaryDark
                        : ArthAIColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
            SegmentedButton<DashboardRange>(
              segments: const [
                ButtonSegment(value: DashboardRange.monthly, label: Text('Month')),
                ButtonSegment(value: DashboardRange.quarterly, label: Text('Quarter')),
                ButtonSegment(value: DashboardRange.yearly, label: Text('Year')),
                ButtonSegment(value: DashboardRange.custom, label: Text('Custom')),
              ],
              selected: {_range},
              onSelectionChanged: (sel) async {
                final picked = sel.first;
                if (picked == DashboardRange.custom) {
                  final dr = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    initialDateRange: _customRange ??
                        DateTimeRange(
                          start: DateTime(now.year, now.month, 1),
                          end: now,
                        ),
                  );
                  if (dr != null) {
                    setState(() {
                      _customRange = dr;
                      _range = DashboardRange.custom;
                    });
                  }
                } else {
                  setState(() => _range = picked);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 18),

        // KPI Grid
        GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: width >= 700 ? 1.85 : 1.45,
          children: [
            MetricCard(
              title: 'Period Income',
              value: InrFormatter.formatCompact(summary.totalIncomePaise),
              subtitle: InrFormatter.format(summary.totalIncomePaise, showDecimals: false),
              icon: Icons.south_west_rounded,
              accentColor: ArthAIColors.success,
              onTap: () => context.go('/transactions'),
            ),
            MetricCard(
              title: 'Consumption Expense',
              value: InrFormatter.formatCompact(summary.netExpensePaise),
              subtitle: 'Excludes transfers & SIPs',
              icon: Icons.north_east_rounded,
              accentColor: ArthAIColors.warning,
              onTap: () => context.go('/transactions'),
            ),
            MetricCard(
              title: 'Monthly Savings',
              value: InrFormatter.formatCompact(summary.netCashFlowPaise),
              subtitle: summary.savingsRatePercent != null
                  ? 'Savings rate: ${summary.savingsRatePercent!.toStringAsFixed(1)}%'
                  : 'Savings rate: N/A',
              icon: Icons.savings_rounded,
              accentColor: ArthAIColors.tealAccent,
            ),
            MetricCard(
              title: 'Net Worth',
              value: InrFormatter.formatCompact(netWorth.netWorthPaise),
              subtitle: 'Assets ${InrFormatter.formatCompact(netWorth.totalAssetsPaise)}',
              icon: Icons.account_balance_rounded,
              accentColor: ArthAIColors.info,
              onTap: () => context.go('/assets'),
            ),
            MetricCard(
              title: 'Bank & Cash',
              value: InrFormatter.formatCompact(
                  netWorth.bankBalancePaise + netWorth.cashBalancePaise),
              subtitle: 'Cash: ${InrFormatter.formatCompact(netWorth.cashBalancePaise)}',
              icon: Icons.wallet_rounded,
              onTap: () => context.go('/accounts'),
            ),
            MetricCard(
              title: 'Credit Card Due',
              value: InrFormatter.formatCompact(
                  netWorth.creditCardOutstandingPaise),
              subtitle: 'Liabilities: ${InrFormatter.formatCompact(netWorth.totalLiabilitiesPaise)}',
              icon: Icons.credit_card_rounded,
              accentColor: ArthAIColors.danger,
              onTap: () => context.go('/cards'),
            ),
            MetricCard(
              title: 'Investments',
              value: InrFormatter.formatCompact(netWorth.totalInvestmentsPaise),
              subtitle: 'SIPs: ${InrFormatter.formatCompact(summary.sipContributionsPaise)}',
              icon: Icons.show_chart_rounded,
              accentColor: ArthAIColors.tealAccent,
              onTap: () => context.go('/investments'),
            ),
            MetricCard(
              title: 'Budget Utilization',
              value: '${budgetUtil.toStringAsFixed(0)}%',
              subtitle: '${budgetStatuses.length} active budgets',
              icon: Icons.pie_chart_rounded,
              accentColor: budgetUtil > 100
                  ? ArthAIColors.danger
                  : ArthAIColors.tealAccent,
              onTap: () => context.go('/budgets'),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Charts Row: Income vs Expense & Category Breakdown
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 820;
            final cashFlowCard = _CashFlowChartCard(summary: summary);
            final categoryCard = _CategoryPieCard(summary: summary);
            if (twoCol) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cashFlowCard),
                  const SizedBox(width: 14),
                  Expanded(child: categoryCard),
                ],
              );
            }
            return Column(
              children: [
                cashFlowCard,
                const SizedBox(height: 14),
                categoryCard,
              ],
            );
          },
        ),
        const SizedBox(height: 20),

        // AI CFO Insight Banner
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.psychology_rounded,
                        color: ArthAIColors.tealAccent),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'AI CFO Intelligence Summary',
                        style: TextStyle(
                            fontSize: 15.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/ai-cfo'),
                      child: const Text('Open AI CFO'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(cfo.narrativeSummary),
                if (cfo.recommendations.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: ArthAIColors.tealAccent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded,
                            color: ArthAIColors.tealAccent, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            cfo.recommendations.first.description,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Upcoming Recurring & Recent Transactions
        SectionHeader(
          title: 'Upcoming Recurring Commitments (${state.recurringRules.length})',
          trailing: TextButton(
            onPressed: () => context.go('/recurring'),
            child: const Text('Manage'),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: state.recurringRules.take(3).map((r) {
              return ListTile(
                leading: const Icon(Icons.autorenew_rounded),
                title: Text(r.label),
                subtitle: Text(
                    '${r.frequency.label} • Next: ${DateFormat('dd MMM yyyy').format(r.nextDueAt)}'),
                trailing: Text(
                  InrFormatter.format(r.amountPaise, showDecimals: false),
                  style: ArthAITheme.numericStyle(
                      const TextStyle(fontWeight: FontWeight.w700)),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),

        SectionHeader(
          title: 'Recent Transactions',
          trailing: TextButton(
            onPressed: () => context.go('/transactions'),
            child: const Text('View All'),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: recentTxs.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No transactions recorded yet.')),
                )
              : Column(
                  children: recentTxs.map((tx) {
                    final isPositive = tx.type == TransactionType.income ||
                        tx.type == TransactionType.refund;
                    return ListTile(
                      onTap: () => context.go('/transactions/${tx.id}'),
                      leading: CircleAvatar(
                        backgroundColor:
                            ArthAIColors.tealAccent.withValues(alpha: 0.12),
                        child: Icon(
                          isPositive
                              ? Icons.south_west_rounded
                              : Icons.north_east_rounded,
                          size: 18,
                          color: isPositive
                              ? ArthAIColors.success
                              : ArthAIColors.deepNavy,
                        ),
                      ),
                      title: Text(tx.merchant,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                          '${tx.type.label} • ${DateFormat('dd MMM').format(tx.occurredAt)} • ${tx.categoryId}'),
                      trailing: Text(
                        InrFormatter.format(tx.amountPaise, showDecimals: false),
                        style: ArthAITheme.numericStyle(TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isPositive ? ArthAIColors.success : null,
                        )),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}

class _CashFlowChartCard extends StatelessWidget {
  const _CashFlowChartCard({required this.summary});
  final PeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final inc = summary.totalIncomePaise / 100.0;
    final exp = summary.netExpensePaise / 100.0;
    final sip = summary.sipContributionsPaise / 100.0;
    final maxY = [inc, exp, sip, 1000.0].reduce((a, b) => a > b ? a : b) * 1.2;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Income vs Expense vs SIP',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            SizedBox(
              height: 210,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          switch (val.toInt()) {
                            case 0:
                              return const Text('Income', style: TextStyle(fontSize: 11));
                            case 1:
                              return const Text('Expense', style: TextStyle(fontSize: 11));
                            case 2:
                              return const Text('SIP', style: TextStyle(fontSize: 11));
                            default:
                              return const SizedBox.shrink();
                          }
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [
                      BarChartRodData(
                          toY: inc,
                          width: 28,
                          color: ArthAIColors.success,
                          borderRadius: BorderRadius.circular(6)),
                    ]),
                    BarChartGroupData(x: 1, barRods: [
                      BarChartRodData(
                          toY: exp,
                          width: 28,
                          color: ArthAIColors.warning,
                          borderRadius: BorderRadius.circular(6)),
                    ]),
                    BarChartGroupData(x: 2, barRods: [
                      BarChartRodData(
                          toY: sip,
                          width: 28,
                          color: ArthAIColors.tealAccent,
                          borderRadius: BorderRadius.circular(6)),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPieCard extends StatelessWidget {
  const _CategoryPieCard({required this.summary});
  final PeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final entries = summary.categoryBreakdownPaise.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    const palette = [
      ArthAIColors.tealAccent,
      ArthAIColors.deepNavy,
      ArthAIColors.info,
      ArthAIColors.warning,
      ArthAIColors.success,
      Color(0xFF8B5CF6),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Category Expense Breakdown',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              const SizedBox(
                height: 210,
                child: Center(child: Text('No expenses in selected period.')),
              )
            else
              SizedBox(
                height: 210,
                child: Row(
                  children: [
                    Expanded(
                      child: PieChart(
                        PieChartData(
                          centerSpaceRadius: 36,
                          sectionsSpace: 2,
                          sections: [
                            for (int i = 0; i < entries.length && i < 6; i++)
                              PieChartSectionData(
                                value: entries[i].value.toDouble(),
                                color: palette[i % palette.length],
                                radius: 46,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (int i = 0; i < entries.length && i < 6; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: palette[i % palette.length],
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      entries[i].key,
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    InrFormatter.formatCompact(entries[i].value),
                                    style: ArthAITheme.numericStyle(
                                      const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
