import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/arthai_theme.dart';
import '../../core/money/inr_formatter.dart';
import '../../core/privacy/fingerprint.dart';
import '../../data/repositories/arthai_store.dart';
import '../../domain/entities/transaction.dart';
import '../../shared/widgets/depth_3d.dart';

class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends ConsumerState<TransactionHistoryScreen> {
  String _query = '';
  String? _categoryFilter;
  String? _accountFilter;
  bool? _businessFilter;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arthAIProvider);
    final filtered = state.transactions.where((tx) {
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!tx.merchant.toLowerCase().contains(q) &&
            !tx.notes.toLowerCase().contains(q) &&
            !tx.categoryId.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_categoryFilter != null && tx.categoryId != _categoryFilter) {
        return false;
      }
      if (_accountFilter != null && tx.accountId != _accountFilter) {
        return false;
      }
      if (_businessFilter != null && tx.isBusiness != _businessFilter) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenPageHeader(
                title: 'Transaction History',
                subtitle: '${filtered.length} ledger entries',
                icon: Icons.receipt_long_rounded,
                accentColor: ArthAIColors.goldBright,
                trailing: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: ArthAIColors.emeraldGrowth,
                    foregroundColor: ArthAIColors.deepNavy,
                  ),
                  onPressed: () => context.push('/transactions/add'),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Entry'),
                ),
              ),
              Depth3DCard(
                padding: const EdgeInsets.all(12),
                borderRadius: 16,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 240,
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search merchant, notes...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                    DropdownButton<String?>(
                      value: _categoryFilter,
                      hint: const Text('Category'),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text('All Categories')),
                        ...defaultCategories.map(
                          (c) => DropdownMenuItem(
                              value: c.id, child: Text(c.name)),
                        ),
                      ],
                      onChanged: (v) => setState(() => _categoryFilter = v),
                    ),
                    DropdownButton<String?>(
                      value: _accountFilter,
                      hint: const Text('Account'),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text('All Accounts')),
                        ...state.accounts.map(
                          (a) => DropdownMenuItem(
                              value: a.id, child: Text(a.name)),
                        ),
                      ],
                      onChanged: (v) => setState(() => _accountFilter = v),
                    ),
                    FilterChip(
                      label: const Text('Business Only'),
                      selected: _businessFilter == true,
                      onSelected: (sel) =>
                          setState(() => _businessFilter = sel ? true : null),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No matching transactions.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) {
                    final tx = filtered[i];
                    final isPositive = tx.type == TransactionType.income ||
                        tx.type == TransactionType.refund;
                    final accent = isPositive
                        ? ArthAIColors.emeraldGrowth
                        : (tx.type == TransactionType.sipContribution
                            ? ArthAIColors.violet
                            : ArthAIColors.coral);

                    return Depth3DCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 16,
                      onTap: () => context.go('/transactions/${tx.id}'),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: accent.withValues(alpha: 0.16),
                          child: Icon(
                            isPositive
                                ? Icons.south_west_rounded
                                : Icons.north_east_rounded,
                            size: 18,
                            color: accent,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                tx.merchant,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (tx.isBusiness)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: ArthAIColors.electricBlue
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'BIZ',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: ArthAIColors.electricCyan),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          '${tx.type.label} • ${tx.paymentMode.label} • ${tx.categoryId} • ${DateFormat('dd MMM yyyy').format(tx.occurredAt)}',
                        ),
                        trailing: Text(
                          InrFormatter.format(tx.amountPaise),
                          style: ArthAITheme.numericStyle(TextStyle(
                            fontWeight: FontWeight.w800,
                            color: isPositive
                                ? ArthAIColors.emeraldGrowth
                                : null,
                          )),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.existing});
  final TransactionEntity? existing;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _amountCtrl = TextEditingController();
  final _merchantCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _principalCtrl = TextEditingController();
  final _interestCtrl = TextEditingController();

  TransactionType _type = TransactionType.expense;
  PaymentMode _mode = PaymentMode.upi;
  String? _accountId;
  String? _toAccountId;
  String _categoryId = 'groceries';
  DateTime _occurredAt = DateTime.now();
  bool _isBusiness = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    if (ex != null) {
      _amountCtrl.text = (ex.amountPaise / 100.0).toStringAsFixed(2);
      _merchantCtrl.text = ex.merchant;
      _notesCtrl.text = ex.notes;
      _type = ex.type;
      _mode = ex.paymentMode;
      _accountId = ex.accountId;
      _toAccountId = ex.toAccountId;
      _categoryId = ex.categoryId;
      _occurredAt = ex.occurredAt;
      _isBusiness = ex.isBusiness;
      if (ex.principalPaise > 0) {
        _principalCtrl.text = (ex.principalPaise / 100.0).toStringAsFixed(2);
      }
      if (ex.interestPaise > 0) {
        _interestCtrl.text = (ex.interestPaise / 100.0).toStringAsFixed(2);
      }
    }
  }

  void _save() {
    final paise = InrFormatter.parseToPaise(_amountCtrl.text);
    final accounts = ref.read(arthAIProvider).accounts;
    final accId =
        _accountId ?? (accounts.isNotEmpty ? accounts.first.id : null);
    if (paise == null || paise <= 0 || accId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount and account.')),
      );
      return;
    }

    final principal = InrFormatter.parseToPaise(_principalCtrl.text) ?? 0;
    final interest = InrFormatter.parseToPaise(_interestCtrl.text) ?? 0;
    final merchant = _merchantCtrl.text.trim().isEmpty
        ? _type.label
        : _merchantCtrl.text.trim();
    final now = DateTime.now();

    final tx = TransactionEntity(
      id: widget.existing?.id ?? 'tx_${const Uuid().v4().substring(0, 8)}',
      accountId: accId,
      toAccountId: _toAccountId,
      type: _type,
      paymentMode: _mode,
      amountPaise: paise,
      principalPaise: principal,
      interestPaise: interest,
      occurredAt: _occurredAt,
      categoryId: _categoryId,
      merchant: merchant,
      notes: _notesCtrl.text.trim(),
      isBusiness: _isBusiness,
      fingerprint: FingerprintUtil.computeTransactionFingerprint(
        accountId: accId,
        occurredAt: _occurredAt,
        amountPaise: paise,
        typeName: _type.name,
        merchant: merchant,
      ),
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );

    if (widget.existing != null) {
      ref.read(arthAIProvider.notifier).updateTransaction(tx);
    } else {
      ref.read(arthAIProvider.notifier).addTransaction(tx);
    }
    if (mounted) context.go('/transactions');
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(arthAIProvider).accounts;
    final selectedAccount =
        _accountId ?? (accounts.isNotEmpty ? accounts.first.id : null);
    final needsTarget = _type == TransactionType.transfer ||
        _type == TransactionType.creditCardPayment;

    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.existing != null ? 'Edit Entry' : 'Add Entry'),
      ),
      body: ArthAIBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Depth3DCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<TransactionType>(
                        initialValue: _type,
                        decoration: const InputDecoration(
                            labelText: 'Transaction Type'),
                        items: TransactionType.values
                            .map((t) => DropdownMenuItem(
                                value: t, child: Text(t.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _type = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Amount (INR ₹)',
                          prefixText: '₹ ',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _merchantCtrl,
                        decoration: const InputDecoration(
                            labelText: 'Merchant / Description'),
                      ),
                      const SizedBox(height: 12),
                      if (accounts.isNotEmpty)
                        DropdownButtonFormField<String>(
                          initialValue: selectedAccount,
                          decoration: const InputDecoration(
                              labelText: 'Source Account'),
                          items: accounts
                              .map((a) => DropdownMenuItem(
                                  value: a.id, child: Text(a.name)))
                              .toList(),
                          onChanged: (v) => setState(() => _accountId = v),
                        ),
                      if (needsTarget && accounts.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _toAccountId,
                          decoration: const InputDecoration(
                              labelText: 'Destination Account / Credit Card'),
                          items: accounts
                              .map((a) => DropdownMenuItem(
                                  value: a.id, child: Text(a.name)))
                              .toList(),
                          onChanged: (v) => setState(() => _toAccountId = v),
                        ),
                      ],
                      if (_type == TransactionType.loanRepayment) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _principalCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                    labelText: 'Principal Part (₹)'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _interestCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                    labelText: 'Interest Part (₹)'),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _categoryId,
                        decoration:
                            const InputDecoration(labelText: 'Category'),
                        items: defaultCategories
                            .map((c) => DropdownMenuItem(
                                value: c.id, child: Text(c.name)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _categoryId = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<PaymentMode>(
                        initialValue: _mode,
                        decoration:
                            const InputDecoration(labelText: 'Payment Mode'),
                        items: PaymentMode.values
                            .map((m) => DropdownMenuItem(
                                value: m, child: Text(m.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _mode = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Date'),
                        subtitle: Text(
                            DateFormat('dd MMM yyyy').format(_occurredAt)),
                        trailing: const Icon(Icons.calendar_today_rounded,
                            color: ArthAIColors.goldBright),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _occurredAt,
                            firstDate: DateTime(2015),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setState(() => _occurredAt = picked);
                          }
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Business Transaction'),
                        subtitle: const Text(
                            'Separate business vs personal reporting'),
                        value: _isBusiness,
                        onChanged: (v) => setState(() => _isBusiness = v),
                      ),
                      TextField(
                        controller: _notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Notes'),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: ArthAIColors.emeraldGrowth,
                          foregroundColor: ArthAIColors.deepNavy,
                        ),
                        onPressed: _save,
                        icon: const Icon(Icons.check_circle_rounded),
                        label: const Text('Save to Ledger'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TransactionDetailsScreen extends ConsumerWidget {
  const TransactionDetailsScreen({super.key, required this.transactionId});
  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);
    final tx =
        state.transactions.where((t) => t.id == transactionId).firstOrNull;

    if (tx == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transaction Details')),
        body: const ArthAIBackdrop(
          child: Center(child: Text('Transaction not found.')),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
        actions: [
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline_rounded,
                color: ArthAIColors.coral),
            onPressed: () {
              ref.read(arthAIProvider.notifier).deleteTransaction(tx.id);
              context.go('/transactions');
            },
          ),
        ],
      ),
      body: ArthAIBackdrop(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Depth3DCard(
              padding: const EdgeInsets.all(22),
              borderRadius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tx.merchant,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    InrFormatter.format(tx.amountPaise),
                    style: ArthAITheme.numericStyle(const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: ArthAIColors.goldBright)),
                  ),
                  const Divider(height: 24),
                  _detailRow('Type', tx.type.label),
                  _detailRow('Category', tx.categoryId),
                  _detailRow('Payment Mode', tx.paymentMode.label),
                  _detailRow('Account ID', tx.accountId),
                  _detailRow('Date',
                      DateFormat('dd MMM yyyy').format(tx.occurredAt)),
                  _detailRow('Business', tx.isBusiness ? 'Yes' : 'No'),
                  _detailRow('Source', tx.source),
                  _detailRow(
                      'SHA-256 Fingerprint', tx.fingerprint.substring(0, 16)),
                  if (tx.notes.isNotEmpty) _detailRow('Notes', tx.notes),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
