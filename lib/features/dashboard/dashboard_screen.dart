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
import '../../shared/widgets/depth_3d.dart';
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
    final savingsRate = summary.savingsRatePercent;
    final isHealthySavings = savingsRate != null && savingsRate >= 20;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Top Greeting + Period Switcher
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
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4),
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

        // 3D Hero Wealth & Cash-Flow Card (Trust Navy -> Prosperity Teal)
        Depth3DCard(
          gradient: ArthAIColors.heroWealthGradient,
          borderRadius: 22,
          padding: const EdgeInsets.all(22),
          elevation: 1.5,
          borderColor: Colors.white.withValues(alpha: 0.16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'TOTAL NET WORTH',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  HealthPill3D(
                    label: savingsRate == null
                        ? 'Add income to track'
                        : (isHealthySavings
                            ? 'Saving ${savingsRate.toStringAsFixed(0)}% • Healthy'
                            : 'Saving ${savingsRate.toStringAsFixed(0)}% • Watch'),
                    color: isHealthySavings
                        ? ArthAIColors.tealBright
                        : ArthAIColors.warning,
                    icon: isHealthySavings
                        ? Icons.verified_rounded
                        : Icons.trending_flat_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                InrFormatter.format(netWorth.netWorthPaise, showDecimals: false),
                style: ArthAITheme.numericStyle(const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                )),
              ),
              const SizedBox(height: 4),
              Text(
                'Assets ${InrFormatter.formatCompact(netWorth.totalAssetsPaise)}  •  Liabilities ${InrFormatter.formatCompact(netWorth.totalLiabilitiesPaise)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 18,
                runSpacing: 12,
                children: [
                  _HeroStat(
                    label: 'Money In',
                    value: InrFormatter.formatCompact(summary.totalIncomePaise),
                    color: const Color(0xFF34D399),
                    icon: Icons.south_west_rounded,
                  ),
                  _HeroStat(
                    label: 'Money Out',
                    value: InrFormatter.formatCompact(summary.netExpensePaise),
                    color: const Color(0xFFFBBF24),
                    icon: Icons.north_east_rounded,
                  ),
                  _HeroStat(
                    label: 'You Saved',
                    value: InrFormatter.formatCompact(summary.netCashFlowPaise),
                    color: ArthAIColors.tealBright,
                    icon: Icons.savings_rounded,
                  ),
                  _HeroStat(
                    label: 'SIP Invested',
                    value:
                        InrFormatter.formatCompact(summary.sipContributionsPaise),
                    color: const Color(0xFFA5B4FC),
                    icon: Icons.show_chart_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _QuickAction3D(
                    icon: Icons.add_rounded,
                    label: 'Add Entry',
                    onTap: () => context.push('/transactions/add'),
                  ),
                  _QuickAction3D(
                    icon: Icons.psychology_rounded,
                    label: 'Ask AI CFO',
                    onTap: () => context.go('/ai-cfo'),
                  ),
                  _QuickAction3D(
                    icon: Icons.upload_file_rounded,
                    label: 'Import CSV',
                    onTap: () => context.go('/import'),
                  ),
                  _QuickAction3D(
                    icon: Icons.pie_chart_rounded,
                    label: 'Budgets',
                    onTap: () => context.go('/budgets'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 3D KPI Grid
        GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: width >= 700 ? 1.85 : 1.42,
          children: [
            MetricCard(
              title: 'Bank & Cash',
              value: InrFormatter.formatCompact(
                  netWorth.bankBalancePaise + netWorth.cashBalancePaise),
              subtitle:
                  'Cash: ${InrFormatter.formatCompact(netWorth.cashBalancePaise)}',
              icon: Icons.wallet_rounded,
              accentColor: ArthAIColors.info,
              onTap: () => context.go('/accounts'),
            ),
            MetricCard(
              title: 'Credit Card Due',
              value: InrFormatter.formatCompact(
                  netWorth.creditCardOutstandingPaise),
              subtitle:
                  'Total debt: ${InrFormatter.formatCompact(netWorth.totalLiabilitiesPaise)}',
              icon: Icons.credit_card_rounded,
              accentColor: netWorth.creditCardOutstandingPaise > 0
                  ? ArthAIColors.danger
                  : ArthAIColors.success,
              onTap: () => context.go('/cards'),
            ),
            MetricCard(
              title: 'Investments',
              value: InrFormatter.formatCompact(netWorth.totalInvestmentsPaise),
              subtitle: '${state.investments.length} active holdings',
              icon: Icons.show_chart_rounded,
              accentColor: ArthAIColors.emeraldGrowth,
              onTap: () => context.go('/investments'),
            ),
            MetricCard(
              title: 'Budget Used',
              value: '${budgetUtil.toStringAsFixed(0)}%',
              subtitle: '${budgetStatuses.length} monthly budgets',
              icon: Icons.pie_chart_rounded,
              accentColor: budgetUtil > 100
                  ? ArthAIColors.danger
                  : (budgetUtil > 80
                      ? ArthAIColors.warning
                      : ArthAIColors.tealAccent),
              onTap: () => context.go('/budgets'),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 3D Charts Row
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

        // 3D AI CFO Intelligence Card (Indigo-Violet Foresight)
        Depth3DCard(
          gradient: ArthAIColors.aiInsightGradient,
          borderRadius: 20,
          padding: const EdgeInsets.all(20),
          borderColor: Colors.white.withValues(alpha: 0.16),
          onTap: () => context.go('/ai-cfo'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.psychology_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'AI CFO Insight',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded,
                      color: Colors.white70, size: 18),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                cfo.narrativeSummary,
                style: const TextStyle(color: Colors.white, height: 1.45),
              ),
              if (cfo.recommendations.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_rounded,
                          color: Color(0xFFFDE68A), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          cfo.recommendations.first.description,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Upcoming Recurring Commitments
        SectionHeader(
          title: 'Upcoming Bills & SIPs (${state.recurringRules.length})',
          trailing: TextButton(
            onPressed: () => context.go('/recurring'),
            child: const Text('Manage'),
          ),
        ),
        const SizedBox(height: 8),
        Depth3DCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: state.recurringRules.take(3).map((r) {
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: ArthAIColors.tealSoft,
                  child: Icon(Icons.autorenew_rounded,
                      color: ArthAIColors.tealAccent, size: 18),
                ),
                title: Text(r.label,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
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
          title: 'Recent Activity',
          trailing: TextButton(
            onPressed: () => context.go('/transactions'),
            child: const Text('View All'),
          ),
        ),
        const SizedBox(height: 8),
        Depth3DCard(
          padding: EdgeInsets.zero,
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
                        backgroundColor: (isPositive
                                ? ArthAIColors.success
                                : ArthAIColors.tealAccent)
                            .withValues(alpha: 0.12),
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

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 10.5)),
              Text(
                value,
                style: ArthAITheme.numericStyle(const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                )),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAction3D extends StatelessWidget {
  const _QuickAction3D({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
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

    return Depth3DCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cash Flow Comparison',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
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
                            return const Text('Money In',
                                style: TextStyle(fontSize: 11));
                          case 1:
                            return const Text('Money Out',
                                style: TextStyle(fontSize: 11));
                          case 2:
                            return const Text('SIP',
                                style: TextStyle(fontSize: 11));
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
                        width: 30,
                        color: ArthAIColors.emeraldGrowth,
                        borderRadius: BorderRadius.circular(8)),
                  ]),
                  BarChartGroupData(x: 1, barRods: [
                    BarChartRodData(
                        toY: exp,
                        width: 30,
                        color: ArthAIColors.warning,
                        borderRadius: BorderRadius.circular(8)),
                  ]),
                  BarChartGroupData(x: 2, barRods: [
                    BarChartRodData(
                        toY: sip,
                        width: 30,
                        color: ArthAIColors.aiIndigo,
                        borderRadius: BorderRadius.circular(8)),
                  ]),
                ],
              ),
            ),
          ),
        ],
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
      ArthAIColors.aiIndigo,
      ArthAIColors.info,
      ArthAIColors.warning,
      ArthAIColors.emeraldGrowth,
      ArthAIColors.danger,
    ];

    return Depth3DCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Where Your Money Went',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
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
                        sectionsSpace: 3,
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
    );
  }
}
