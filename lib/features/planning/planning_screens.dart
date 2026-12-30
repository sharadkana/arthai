import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/arthai_theme.dart';
import '../../core/money/inr_formatter.dart';
import '../../data/repositories/arthai_store.dart';
import '../../domain/engines/financial_engine.dart';
import '../../domain/entities/planning.dart';
import '../../domain/entities/wealth.dart';
import '../../shared/widgets/depth_3d.dart';

class BudgetPlannerScreen extends ConsumerWidget {
  const BudgetPlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);
    final now = DateTime.now();
    final periodMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final statuses = FinancialEngine.computeBudgetStatuses(
      budgets: state.budgets,
      transactions: state.transactions,
      periodMonth: periodMonth,
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ScreenPageHeader(
          title: 'Budget Planner',
          subtitle: 'Monthly limits for $periodMonth',
          icon: Icons.pie_chart_rounded,
          accentColor: ArthAIColors.goldBright,
          trailing: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: ArthAIColors.emeraldGrowth,
              foregroundColor: ArthAIColors.deepNavy,
            ),
            onPressed: () => _showAddBudgetDialog(context, ref, periodMonth),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Set Budget'),
          ),
        ),
        if (statuses.isEmpty)
          const Depth3DCard(
            padding: EdgeInsets.all(24),
            child: Text('No budgets set for this month.'),
          ),
        ...statuses.map((st) {
          final isOver = st.overspentPaise > 0;
          final barColor = isOver
              ? ArthAIColors.coral
              : (st.utilizationPercent > 80
                  ? ArthAIColors.warning
                  : ArthAIColors.emeraldGrowth);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Depth3DCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(st.budget.categoryName,
                            style: const TextStyle(
                                fontSize: 15.5, fontWeight: FontWeight.w700)),
                      ),
                      Text(
                        '${st.utilizationPercent.toStringAsFixed(0)}% used',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: barColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: (st.utilizationPercent / 100.0).clamp(0.0, 1.0),
                      minHeight: 8,
                      color: barColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 20,
                    runSpacing: 4,
                    children: [
                      Text(
                          'Limit: ${InrFormatter.format(st.budget.effectiveLimitPaise, showDecimals: false)}'),
                      Text(
                          'Spent: ${InrFormatter.format(st.spentPaise, showDecimals: false)}'),
                      Text(
                        isOver
                            ? 'Overspent: ${InrFormatter.format(st.overspentPaise, showDecimals: false)}'
                            : 'Remaining: ${InrFormatter.format(st.remainingPaise, showDecimals: false)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isOver
                              ? ArthAIColors.coral
                              : ArthAIColors.emeraldGrowth,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showAddBudgetDialog(
      BuildContext context, WidgetRef ref, String periodMonth) {
    String catId = 'groceries';
    final limitCtrl = TextEditingController(text: '10000');

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Set Category Budget'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: catId,
                items: defaultCategories
                    .where((c) => c.kind == 'expense')
                    .map((c) =>
                        DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => catId = v);
                },
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: limitCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Monthly Limit (₹)'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final paise = InrFormatter.parseToPaise(limitCtrl.text) ?? 0;
                if (paise <= 0) return;
                final catName =
                    defaultCategories.firstWhere((c) => c.id == catId).name;
                ref.read(arthAIProvider.notifier).upsertBudget(
                      BudgetEntity(
                        id: 'b_${catId}_$periodMonth',
                        categoryId: catId,
                        categoryName: catName,
                        periodMonth: periodMonth,
                        limitPaise: paise,
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class RecurringExpensesScreen extends ConsumerWidget {
  const RecurringExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);
    final totalMonthly = state.recurringRules
        .where((r) => r.isActive && !r.isIncome)
        .fold<int>(0, (s, r) => s + r.monthlyEquivalentPaise);
    final totalYearly = state.recurringRules
        .where((r) => r.isActive && !r.isIncome)
        .fold<int>(0, (s, r) => s + r.yearlyEquivalentPaise);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ScreenPageHeader(
          title: 'Recurring Commitments',
          subtitle: 'Subscriptions, rent, bills, EMIs & SIPs',
          icon: Icons.autorenew_rounded,
          accentColor: ArthAIColors.electricCyan,
          trailing: Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  final found = ref
                      .read(arthAIProvider.notifier)
                      .detectRecurringPatterns();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(found > 0
                          ? 'Detected $found recurring pattern(s) from ledger.'
                          : 'No new recurring patterns detected.'),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: const Text('Auto-Detect'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ArthAIColors.emeraldGrowth,
                  foregroundColor: ArthAIColors.deepNavy,
                ),
                onPressed: () => _showAddRuleDialog(context, ref),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Rule'),
              ),
            ],
          ),
        ),
        Depth3DCard(
          gradient: ArthAIColors.heroWealthGradient,
          borderRadius: 18,
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 28,
            runSpacing: 8,
            children: [
              Text(
                'Monthly: ${InrFormatter.format(totalMonthly, showDecimals: false)}',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700),
              ),
              Text(
                'Quarterly: ${InrFormatter.format(totalMonthly * 3, showDecimals: false)}',
                style: const TextStyle(
                    color: Colors.white70, fontWeight: FontWeight.w600),
              ),
              Text(
                'Annual: ${InrFormatter.format(totalYearly, showDecimals: false)}',
                style: const TextStyle(
                    color: ArthAIColors.goldBright,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...state.recurringRules.map((rule) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Depth3DCard(
              padding: EdgeInsets.zero,
              borderRadius: 16,
              onTap: () {
                if (!rule.isConfirmed) {
                  ref
                      .read(arthAIProvider.notifier)
                      .upsertRecurringRule(rule.copyWith(isConfirmed: true));
                }
              },
              child: ListTile(
                leading: Icon(
                  rule.isConfirmed
                      ? Icons.check_circle_rounded
                      : Icons.help_outline_rounded,
                  color: rule.isConfirmed
                      ? ArthAIColors.emeraldGrowth
                      : ArthAIColors.warning,
                ),
                title: Text(rule.label,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                    '${rule.frequency.label} • Next: ${DateFormat('dd MMM yyyy').format(rule.nextDueAt)} • ${rule.isConfirmed ? 'Confirmed' : 'Tap to confirm'}'),
                trailing: Text(
                  InrFormatter.format(rule.amountPaise, showDecimals: false),
                  style: ArthAITheme.numericStyle(
                      const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showAddRuleDialog(BuildContext context, WidgetRef ref) {
    final labelCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    RecurringFrequency freq = RecurringFrequency.monthly;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Recurring Rule'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(
                    labelText: 'Label (e.g. Rent, LIC)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount (₹)'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<RecurringFrequency>(
                initialValue: freq,
                items: RecurringFrequency.values
                    .map((f) =>
                        DropdownMenuItem(value: f, child: Text(f.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => freq = v);
                },
                decoration: const InputDecoration(labelText: 'Frequency'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final paise = InrFormatter.parseToPaise(amtCtrl.text) ?? 0;
                if (labelCtrl.text.trim().isEmpty || paise <= 0) return;
                final accId = ref.read(arthAIProvider).accounts.first.id;
                ref.read(arthAIProvider.notifier).upsertRecurringRule(
                      RecurringRuleEntity(
                        id: 'rr_${const Uuid().v4().substring(0, 8)}',
                        label: labelCtrl.text.trim(),
                        categoryId: 'household',
                        accountId: accId,
                        amountPaise: paise,
                        frequency: freq,
                        nextDueAt:
                            DateTime.now().add(const Duration(days: 30)),
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class FinancialGoalsScreen extends ConsumerWidget {
  const FinancialGoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ScreenPageHeader(
          title: 'Financial Goals',
          subtitle: 'Track emergency fund, education & milestones',
          icon: Icons.flag_rounded,
          accentColor: ArthAIColors.emeraldGrowth,
          trailing: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: ArthAIColors.emeraldGrowth,
              foregroundColor: ArthAIColors.deepNavy,
            ),
            onPressed: () => _showAddGoalDialog(context, ref),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('New Goal'),
          ),
        ),
        ...state.goals.map((g) {
          final pct = (g.progress * 100).toStringAsFixed(0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Depth3DCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(g.name,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                      Text('$pct%',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: ArthAIColors.emeraldGrowth)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: g.progress,
                      minHeight: 8,
                      color: ArthAIColors.emeraldGrowth,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${InrFormatter.format(g.currentPaise, showDecimals: false)} of ${InrFormatter.format(g.targetPaise, showDecimals: false)} • Target: ${DateFormat('MMM yyyy').format(g.targetDate)}',
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showAddGoalDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final currentCtrl = TextEditingController(text: '0');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Financial Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Goal Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: targetCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Target Amount (₹)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: currentCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Current Saved (₹)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final target = InrFormatter.parseToPaise(targetCtrl.text) ?? 0;
              final curr = InrFormatter.parseToPaise(currentCtrl.text) ?? 0;
              if (nameCtrl.text.trim().isEmpty || target <= 0) return;
              ref.read(arthAIProvider.notifier).addGoal(
                    GoalEntity(
                      id: 'goal_${const Uuid().v4().substring(0, 8)}',
                      name: nameCtrl.text.trim(),
                      targetPaise: target,
                      currentPaise: curr,
                      targetDate: DateTime(DateTime.now().year + 2, 12, 31),
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
