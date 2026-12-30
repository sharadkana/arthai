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
  bool _hideBalances = false;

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

  String _mask(String formatted) => _hideBalances ? '₹ ••••••' : formatted;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arthAIProvider);
    final now = DateTime.now();
    final (start, end) = _resolvePeriod(now);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 900;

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

    final savingsRate = summary.savingsRatePercent;
    final String healthLabel;
    final Color healthColor;
    final IconData healthIcon;
    if (savingsRate == null) {
      healthLabel = 'No Income';
      healthColor = ArthAIColors.info;
      healthIcon = Icons.info_outline_rounded;
    } else if (savingsRate >= 25) {
      healthLabel = 'Excellent';
      healthColor = ArthAIColors.emeraldGrowth;
      healthIcon = Icons.verified_user_rounded;
    } else if (savingsRate >= 10) {
      healthLabel = 'Healthy';
      healthColor = ArthAIColors.tealBright;
      healthIcon = Icons.check_circle_rounded;
    } else {
      healthLabel = 'Needs Focus';
      healthColor = ArthAIColors.warning;
      healthIcon = Icons.warning_amber_rounded;
    }

    // Credit Card aggregate utilization
    final ccAccounts = state.accounts.where((a) => a.isCreditCard && a.isActive);
    final totalCcLimit =
        ccAccounts.fold<int>(0, (s, c) => s + c.creditLimitPaise);
    final ccUtil = totalCcLimit > 0
        ? (netWorth.creditCardOutstandingPaise / totalCcLimit).clamp(0.0, 1.0)
        : 0.0;

    final recentTxs = state.transactions.take(5).toList();

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 24,
        isMobile ? 12 : 20,
        isMobile ? 16 : 24,
        28,
      ),
      children: [
        // Mobile Brand Header
        if (isMobile) ...[
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: ArthAIColors.goldPillGradient,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [
                    BoxShadow(
                      color: ArthAIColors.gold.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.trending_up_rounded,
                    color: ArthAIColors.deepNavy, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : ArthAIColors.deepNavy,
                        ),
                        children: const [
                          TextSpan(text: 'Arth'),
                          TextSpan(
                            text: 'AI',
                            style: TextStyle(color: ArthAIColors.goldBright),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Your Personal CFO',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? ArthAIColors.textSecondaryDark
                            : ArthAIColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: () => context.go('/notifications'),
                    style: IconButton.styleFrom(
                      backgroundColor: isDark
                          ? ArthAIColors.charcoal
                          : Colors.white,
                    ),
                    icon: const Icon(Icons.notifications_rounded, size: 21),
                  ),
                  if (state.notifications.isNotEmpty)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: ArthAIColors.danger,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${state.notifications.length}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => context.go('/settings'),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: ArthAIColors.goldBright, width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: ArthAIColors.slateSurface,
                    child: Text(
                      state.userName.isNotEmpty
                          ? state.userName[0].toUpperCase()
                          : 'A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],

        // Greeting + Financial Health Pill
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${state.userName}!',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    "Let's grow your wealth together",
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark
                          ? ArthAIColors.textSecondaryDark
                          : ArthAIColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            HealthPill3D(
              subtitle: 'Financial Health',
              label: healthLabel,
              color: healthColor,
              icon: healthIcon,
              onTap: () => context.go('/ai-cfo'),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Single-line Gold Period Selector (Never wraps!)
        _PeriodSelectorBar(
          selected: _range,
          onSelect: (picked) async {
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
        const SizedBox(height: 14),

        // Primary Hero Card: Total Net Worth + 3D Illustration + 4 Metric Sub-Cards
        Depth3DCard(
          gradient: ArthAIColors.heroWealthGradient,
          borderRadius: 24,
          padding: const EdgeInsets.all(18),
          elevation: 1.6,
          borderColor: ArthAIColors.electricCyan.withValues(alpha: 0.35),
          glowColor: ArthAIColors.electricBlue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Total Net Worth',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => setState(
                                  () => _hideBalances = !_hideBalances),
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  _hideBalances
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded,
                                  color: Colors.white70,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _mask(InrFormatter.format(netWorth.netWorthPaise,
                                showDecimals: false)),
                            style: ArthAITheme.numericStyle(const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.8,
                            )),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Assets ${_mask(InrFormatter.formatCompact(netWorth.totalAssetsPaise))}  •  Debt ${_mask(InrFormatter.formatCompact(netWorth.totalLiabilitiesPaise))}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  WealthIllustration3D(size: width < 400 ? 86 : 110),
                ],
              ),
              const SizedBox(height: 16),

              // 4 Vibrant Metric Sub-Cards (Money In, Money Out, You Saved, SIP Invested)
              LayoutBuilder(
                builder: (context, constraints) {
                  final use4Cols = constraints.maxWidth >= 460;
                  final cards = [
                    _SubMetricTile(
                      label: 'Money In',
                      value: _mask(InrFormatter.formatCompact(
                          summary.totalIncomePaise)),
                      sub: 'Income',
                      icon: Icons.account_balance_wallet_rounded,
                      gradient: ArthAIColors.emeraldActionGradient,
                      onTap: () => context.go('/transactions'),
                    ),
                    _SubMetricTile(
                      label: 'Money Out',
                      value: _mask(InrFormatter.formatCompact(
                          summary.netExpensePaise)),
                      sub: 'Expenses',
                      icon: Icons.shopping_bag_rounded,
                      gradient: ArthAIColors.coralExpenseGradient,
                      onTap: () => context.go('/transactions'),
                    ),
                    _SubMetricTile(
                      label: 'You Saved',
                      value: _mask(InrFormatter.formatCompact(
                          summary.netCashFlowPaise)),
                      sub: savingsRate != null
                          ? '${savingsRate.toStringAsFixed(1)}% rate'
                          : 'Net flow',
                      icon: Icons.savings_rounded,
                      gradient: ArthAIColors.electricAiGradient,
                      onTap: () => context.go('/reports/monthly'),
                    ),
                    _SubMetricTile(
                      label: 'SIP Invested',
                      value: _mask(InrFormatter.formatCompact(
                          summary.sipContributionsPaise)),
                      sub: 'Wealth',
                      icon: Icons.show_chart_rounded,
                      gradient: ArthAIColors.violetSipGradient,
                      onTap: () => context.go('/investments'),
                    ),
                  ];

                  if (use4Cols) {
                    return Row(
                      children: [
                        for (int i = 0; i < cards.length; i++) ...[
                          Expanded(child: cards[i]),
                          if (i < cards.length - 1) const SizedBox(width: 8),
                        ],
                      ],
                    );
                  }
                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.55,
                    children: cards,
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2 Simplified Primary Action Buttons: Add Entry + Ask AI CFO
        Row(
          children: [
            Expanded(
              child: _PrimaryActionPill(
                title: 'Add Entry',
                subtitle: 'Expense or Income',
                icon: Icons.add_circle_rounded,
                gradient: ArthAIColors.emeraldActionGradient,
                glowColor: ArthAIColors.emeraldGrowth,
                onTap: () => context.push('/transactions/add'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PrimaryActionPill(
                title: 'Ask AI CFO',
                subtitle: 'Get Smart Advice',
                icon: Icons.smart_toy_rounded,
                gradient: ArthAIColors.electricAiGradient,
                glowColor: ArthAIColors.electricBlue,
                onTap: () => context.go('/ai-cfo'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Bank & Cash + Credit Card 3D Summary Cards
        Row(
          children: [
            Expanded(
              child: Depth3DCard(
                onTap: () => context.go('/accounts'),
                padding: const EdgeInsets.all(14),
                borderRadius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: ArthAIColors.electricBlue
                                .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(Icons.account_balance_rounded,
                              size: 16, color: ArthAIColors.electricCyan),
                        ),
                        const SizedBox(width: 7),
                        const Expanded(
                          child: Text(
                            'Bank & Cash',
                            style: TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, size: 17),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _mask(InrFormatter.formatCompact(
                            netWorth.bankBalancePaise +
                                netWorth.cashBalancePaise)),
                        style: ArthAITheme.numericStyle(const TextStyle(
                            fontSize: 21, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cash: ${_mask(InrFormatter.formatCompact(netWorth.cashBalancePaise))}',
                      style: const TextStyle(
                          fontSize: 11.5, color: ArthAIColors.emeraldGrowth),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        value: 0.72,
                        minHeight: 5,
                        color: ArthAIColors.emeraldGrowth,
                        backgroundColor: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Depth3DCard(
                onTap: () => context.go('/cards'),
                padding: const EdgeInsets.all(14),
                borderRadius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: ArthAIColors.coral.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(Icons.credit_card_rounded,
                              size: 16, color: ArthAIColors.coral),
                        ),
                        const SizedBox(width: 7),
                        const Expanded(
                          child: Text(
                            'Credit Card',
                            style: TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, size: 17),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _mask(InrFormatter.formatCompact(
                            netWorth.creditCardOutstandingPaise)),
                        style: ArthAITheme.numericStyle(const TextStyle(
                            fontSize: 21, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(ccUtil * 100).toStringAsFixed(0)}% limit used',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: ccUtil > 0.30
                            ? ArthAIColors.coral
                            : ArthAIColors.tealBright,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ccUtil,
                        minHeight: 5,
                        color: ccUtil > 0.30
                            ? ArthAIColors.coral
                            : ArthAIColors.violet,
                        backgroundColor: const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Charts Row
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

        // AI CFO Insight Card
        Depth3DCard(
          gradient: ArthAIColors.aiInsightGradient,
          borderRadius: 20,
          padding: const EdgeInsets.all(18),
          borderColor: ArthAIColors.electricCyan.withValues(alpha: 0.30),
          onTap: () => context.go('/ai-cfo'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.psychology_rounded,
                        color: ArthAIColors.goldBright, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'AI CFO Brief',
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
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Recent Activity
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
                                ? ArthAIColors.emeraldGrowth
                                : ArthAIColors.coral)
                            .withValues(alpha: 0.15),
                        child: Icon(
                          isPositive
                              ? Icons.south_west_rounded
                              : Icons.north_east_rounded,
                          size: 18,
                          color: isPositive
                              ? ArthAIColors.emeraldGrowth
                              : ArthAIColors.coral,
                        ),
                      ),
                      title: Text(tx.merchant,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          '${tx.type.label} • ${DateFormat('dd MMM').format(tx.occurredAt)} • ${tx.categoryId}'),
                      trailing: Text(
                        _mask(InrFormatter.format(tx.amountPaise,
                            showDecimals: false)),
                        style: ArthAITheme.numericStyle(TextStyle(
                          fontWeight: FontWeight.w700,
                          color:
                              isPositive ? ArthAIColors.emeraldGrowth : null,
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

class _PeriodSelectorBar extends StatelessWidget {
  const _PeriodSelectorBar({
    required this.selected,
    required this.onSelect,
  });

  final DashboardRange selected;
  final ValueChanged<DashboardRange> onSelect;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = [
      (DashboardRange.monthly, 'Month', Icons.calendar_today_rounded),
      (DashboardRange.quarterly, 'Quarter', Icons.bar_chart_rounded),
      (DashboardRange.yearly, 'Year', Icons.trending_up_rounded),
      (DashboardRange.custom, 'Custom', Icons.tune_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? ArthAIColors.charcoal.withValues(alpha: 0.9)
            : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark
              ? ArthAIColors.cardBorderDark
              : ArthAIColors.cardBorderLight,
        ),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item.$1 == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                decoration: BoxDecoration(
                  gradient: isSelected ? ArthAIColors.goldPillGradient : null,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: ArthAIColors.gold.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.$3,
                        size: 14,
                        color: isSelected
                            ? ArthAIColors.deepNavy
                            : (isDark
                                ? Colors.white70
                                : ArthAIColors.textSecondaryLight),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.$2,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected
                              ? ArthAIColors.deepNavy
                              : (isDark
                                  ? Colors.white70
                                  : ArthAIColors.textSecondaryLight),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SubMetricTile extends StatelessWidget {
  const _SubMetricTile({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  final String label;
  final String value;
  final String sub;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: ArthAITheme.numericStyle(const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                )),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                sub,
                maxLines: 1,
                style: const TextStyle(color: Colors.white70, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryActionPill extends StatelessWidget {
  const _PrimaryActionPill({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.glowColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final Color glowColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Depth3DCard(
      onTap: onTap,
      gradient: gradient,
      glowColor: glowColor,
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      borderColor: Colors.white.withValues(alpha: 0.25),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: Colors.white70, size: 18),
        ],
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
            height: 200,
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
                        color: ArthAIColors.coral,
                        borderRadius: BorderRadius.circular(8)),
                  ]),
                  BarChartGroupData(x: 2, barRods: [
                    BarChartRodData(
                        toY: sip,
                        width: 30,
                        color: ArthAIColors.electricBlue,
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
      ArthAIColors.emeraldGrowth,
      ArthAIColors.electricBlue,
      ArthAIColors.goldBright,
      ArthAIColors.coral,
      ArthAIColors.violet,
      ArthAIColors.electricCyan,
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
              height: 200,
              child: Center(child: Text('No expenses in selected period.')),
            )
          else
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  Expanded(
                    child: PieChart(
                      PieChartData(
                        centerSpaceRadius: 34,
                        sectionsSpace: 3,
                        sections: [
                          for (int i = 0; i < entries.length && i < 6; i++)
                            PieChartSectionData(
                              value: entries[i].value.toDouble(),
                              color: palette[i % palette.length],
                              radius: 44,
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
                                        fontWeight: FontWeight.w700),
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
