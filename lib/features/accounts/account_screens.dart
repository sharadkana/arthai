import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/arthai_theme.dart';
import '../../core/money/inr_formatter.dart';
import '../../data/repositories/arthai_store.dart';
import '../../domain/engines/financial_engine.dart';
import '../../domain/entities/account.dart';

class AccountManagementScreen extends ConsumerWidget {
  const AccountManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Financial Accounts',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
              FilledButton.icon(
                onPressed: () => _showAddAccountDialog(context, ref),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Account'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...state.accounts.map((acc) {
            final bal = FinancialEngine.computeAccountBalancePaise(
              account: acc,
              transactions: state.transactions,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        ArthAIColors.tealAccent.withValues(alpha: 0.12),
                    child: Icon(
                      acc.isCreditCard
                          ? Icons.credit_card_rounded
                          : Icons.account_balance_rounded,
                      color: ArthAIColors.tealAccent,
                    ),
                  ),
                  title: Text(acc.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${acc.type.label} • ${acc.institutionLabel}'
                    '${acc.lastReconciledAt != null ? ' • Reconciled ${DateFormat('dd MMM').format(acc.lastReconciledAt!)}' : ' • Unreconciled'}',
                  ),
                  trailing: Text(
                    acc.isCreditCard
                        ? 'Due: ${InrFormatter.format(bal, showDecimals: false)}'
                        : InrFormatter.format(bal, showDecimals: false),
                    style: ArthAITheme.numericStyle(TextStyle(
                      fontWeight: FontWeight.w700,
                      color: acc.isCreditCard && bal > 0
                          ? ArthAIColors.danger
                          : null,
                    )),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showAddAccountDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final instCtrl = TextEditingController();
    final balCtrl = TextEditingController(text: '0');
    final limitCtrl = TextEditingController(text: '0');
    AccountType type = AccountType.savings;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('New Account'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Account Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: instCtrl,
                  decoration: const InputDecoration(labelText: 'Bank / Institution'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<AccountType>(
                  initialValue: type,
                  items: AccountType.values
                      .map((t) =>
                          DropdownMenuItem(value: t, child: Text(t.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => type = v);
                  },
                  decoration: const InputDecoration(labelText: 'Account Type'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: balCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Opening Balance (₹)'),
                ),
                if (type == AccountType.creditCard) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: limitCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Credit Limit (₹)'),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                ref.read(arthAIProvider.notifier).addAccount(
                      AccountEntity(
                        id: 'acc_${const Uuid().v4().substring(0, 8)}',
                        name: nameCtrl.text.trim(),
                        type: type,
                        institutionLabel: instCtrl.text.trim(),
                        openingBalancePaise:
                            InrFormatter.parseToPaise(balCtrl.text) ?? 0,
                        creditLimitPaise:
                            InrFormatter.parseToPaise(limitCtrl.text) ?? 0,
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}

class CreditCardsScreen extends ConsumerWidget {
  const CreditCardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);
    final cards = state.accounts.where((a) => a.isCreditCard).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Credit Cards & Utilization',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          'Security notice: ArthAI never stores CVV, PIN, OTP, or full card numbers.',
          style: TextStyle(fontSize: 12.5, color: ArthAIColors.tealAccent),
        ),
        const SizedBox(height: 16),
        if (cards.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No credit cards added yet. Add one in Accounts.'),
            ),
          ),
        ...cards.map((card) {
          final outstanding = FinancialEngine.computeAccountBalancePaise(
            account: card,
            transactions: state.transactions,
          ).clamp(0, 1 << 60);
          final available =
              (card.creditLimitPaise - outstanding).clamp(0, 1 << 60);
          final util = card.creditLimitPaise > 0
              ? (outstanding / card.creditLimitPaise) * 100.0
              : 0.0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.credit_card_rounded,
                            color: ArthAIColors.tealAccent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${card.name} ${card.lastFourDigits != null ? "(•••• ${card.lastFourDigits})" : ""}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          '${util.toStringAsFixed(1)}% utilized',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: util > 30
                                ? ArthAIColors.danger
                                : ArthAIColors.success,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: (util / 100).clamp(0.0, 1.0),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 24,
                      runSpacing: 8,
                      children: [
                        Text('Outstanding: ${InrFormatter.format(outstanding)}'),
                        Text('Available: ${InrFormatter.format(available)}'),
                        Text('Limit: ${InrFormatter.format(card.creditLimitPaise)}'),
                        if (card.dueDay != null)
                          Text('Payment Due: ${card.dueDay}th of month'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class ReconciliationScreen extends ConsumerStatefulWidget {
  const ReconciliationScreen({super.key});

  @override
  ConsumerState<ReconciliationScreen> createState() =>
      _ReconciliationScreenState();
}

class _ReconciliationScreenState extends ConsumerState<ReconciliationScreen> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arthAIProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Data Reconciliation',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          'Compare ArthAI ledger balance against your bank/card closing balance to detect missing or duplicate entries.',
        ),
        const SizedBox(height: 16),
        ...state.accounts.map((acc) {
          final ledgerBal = FinancialEngine.computeAccountBalancePaise(
            account: acc,
            transactions: state.transactions,
          );
          final ctrl = _controllers.putIfAbsent(
            acc.id,
            () => TextEditingController(
                text: (ledgerBal / 100.0).toStringAsFixed(2)),
          );
          final actual = InrFormatter.parseToPaise(ctrl.text) ?? ledgerBal;
          final variance = actual - ledgerBal;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(acc.name,
                        style: const TextStyle(
                            fontSize: 15.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text('Ledger Balance: ${InrFormatter.format(ledgerBal)}'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: ctrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                                labelText: 'Statement Closing Balance (₹)'),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: () {
                            ref
                                .read(arthAIProvider.notifier)
                                .reconcileAccount(acc.id, actual);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      '${acc.name} reconciled (variance: ${InrFormatter.format(variance)}).')),
                            );
                          },
                          child: const Text('Mark Reconciled'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      variance == 0
                          ? 'Variance: ₹0.00 (Matched)'
                          : 'Variance: ${InrFormatter.format(variance, showSign: true)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: variance == 0
                            ? ArthAIColors.success
                            : ArthAIColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
