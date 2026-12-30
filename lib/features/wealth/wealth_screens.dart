import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/arthai_theme.dart';
import '../../core/money/inr_formatter.dart';
import '../../data/repositories/arthai_store.dart';
import '../../domain/entities/wealth.dart';
import '../../shared/widgets/depth_3d.dart';

class AssetsScreen extends ConsumerWidget {
  const AssetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);
    final total =
        state.assets.fold<int>(0, (s, a) => s + a.valuationPaise);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ScreenPageHeader(
          title: 'Assets',
          subtitle: 'Total: ${InrFormatter.format(total, showDecimals: false)}',
          icon: Icons.account_balance_wallet_rounded,
          accentColor: ArthAIColors.goldBright,
          trailing: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: ArthAIColors.emeraldGrowth,
              foregroundColor: ArthAIColors.deepNavy,
            ),
            onPressed: () => _showAddAssetDialog(context, ref),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add Asset'),
          ),
        ),
        if (state.assets.isEmpty)
          const Depth3DCard(
            padding: EdgeInsets.all(24),
            child: Text('No physical or other assets recorded yet.'),
          ),
        ...state.assets.map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Depth3DCard(
                padding: EdgeInsets.zero,
                borderRadius: 16,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: ArthAIColors.goldSoft,
                    child: Icon(Icons.diamond_rounded,
                        color: ArthAIColors.deepNavy, size: 18),
                  ),
                  title: Text(a.label,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      '${a.kind} • Valued: ${DateFormat('dd MMM yyyy').format(a.valuationDate)} • ${a.source}'),
                  trailing: Text(
                    InrFormatter.format(a.valuationPaise, showDecimals: false),
                    style: ArthAITheme.numericStyle(const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: ArthAIColors.emeraldGrowth)),
                  ),
                ),
              ),
            )),
      ],
    );
  }

  void _showAddAssetDialog(BuildContext context, WidgetRef ref) {
    final labelCtrl = TextEditingController();
    final kindCtrl = TextEditingController(text: 'Gold / Property');
    final valCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Asset'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(labelText: 'Asset Label')),
            const SizedBox(height: 10),
            TextField(
                controller: kindCtrl,
                decoration: const InputDecoration(labelText: 'Asset Type')),
            const SizedBox(height: 10),
            TextField(
                controller: valCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Current Valuation (₹)')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final paise = InrFormatter.parseToPaise(valCtrl.text) ?? 0;
              if (labelCtrl.text.trim().isEmpty || paise <= 0) return;
              ref.read(arthAIProvider.notifier).addAsset(
                    AssetEntity(
                      id: 'asset_${const Uuid().v4().substring(0, 8)}',
                      kind: kindCtrl.text.trim(),
                      label: labelCtrl.text.trim(),
                      valuationPaise: paise,
                      valuationDate: DateTime.now(),
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class LiabilitiesScreen extends ConsumerWidget {
  const LiabilitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);
    final total =
        state.liabilities.fold<int>(0, (s, l) => s + l.principalPaise);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ScreenPageHeader(
          title: 'Loans & Liabilities',
          subtitle: 'Total: ${InrFormatter.format(total, showDecimals: false)}',
          icon: Icons.trending_down_rounded,
          accentColor: ArthAIColors.coral,
          trailing: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: ArthAIColors.coral,
              foregroundColor: Colors.white,
            ),
            onPressed: () => _showAddLiabilityDialog(context, ref),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add Loan'),
          ),
        ),
        if (state.liabilities.isEmpty)
          const Depth3DCard(
            padding: EdgeInsets.all(24),
            child: Text('No loans recorded. Zero-debt status!'),
          ),
        ...state.liabilities.map((l) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Depth3DCard(
                padding: EdgeInsets.zero,
                borderRadius: 16,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: ArthAIColors.coral.withValues(alpha: 0.16),
                    child: const Icon(Icons.account_balance_rounded,
                        color: ArthAIColors.coral, size: 18),
                  ),
                  title: Text(l.lenderLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      '${l.kind} • ${(l.rateBps / 100.0).toStringAsFixed(2)}% p.a. • EMI: ${InrFormatter.format(l.emiPaise, showDecimals: false)} • Due: ${l.dueDay}th'),
                  trailing: Text(
                    InrFormatter.format(l.principalPaise, showDecimals: false),
                    style: ArthAITheme.numericStyle(const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: ArthAIColors.coral)),
                  ),
                ),
              ),
            )),
      ],
    );
  }

  void _showAddLiabilityDialog(BuildContext context, WidgetRef ref) {
    final lenderCtrl = TextEditingController();
    final kindCtrl = TextEditingController(text: 'Home Loan');
    final prinCtrl = TextEditingController();
    final emiCtrl = TextEditingController();
    final rateCtrl = TextEditingController(text: '8.75');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Loan / Liability'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: lenderCtrl,
                  decoration: const InputDecoration(labelText: 'Lender Name')),
              const SizedBox(height: 10),
              TextField(
                  controller: kindCtrl,
                  decoration: const InputDecoration(labelText: 'Loan Type')),
              const SizedBox(height: 10),
              TextField(
                  controller: prinCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Outstanding Principal (₹)')),
              const SizedBox(height: 10),
              TextField(
                  controller: emiCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Monthly EMI (₹)')),
              const SizedBox(height: 10),
              TextField(
                  controller: rateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Interest Rate (% p.a.)')),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final prin = InrFormatter.parseToPaise(prinCtrl.text) ?? 0;
              final emi = InrFormatter.parseToPaise(emiCtrl.text) ?? 0;
              final rate = ((double.tryParse(rateCtrl.text) ?? 0) * 100).round();
              if (lenderCtrl.text.trim().isEmpty || prin <= 0) return;
              ref.read(arthAIProvider.notifier).addLiability(
                    LiabilityEntity(
                      id: 'loan_${const Uuid().v4().substring(0, 8)}',
                      kind: kindCtrl.text.trim(),
                      lenderLabel: lenderCtrl.text.trim(),
                      principalPaise: prin,
                      rateBps: rate,
                      emiPaise: emi,
                      dueDay: 5,
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class InvestmentsScreen extends ConsumerWidget {
  const InvestmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);
    final totalCost =
        state.investments.fold<int>(0, (s, i) => s + i.costBasisPaise);
    final totalVal =
        state.investments.fold<int>(0, (s, i) => s + i.currentValuationPaise);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ScreenPageHeader(
          title: 'Investments Portfolio',
          subtitle:
              'Cost: ${InrFormatter.format(totalCost, showDecimals: false)} • Value: ${InrFormatter.format(totalVal, showDecimals: false)}',
          icon: Icons.show_chart_rounded,
          accentColor: ArthAIColors.violet,
          trailing: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => context.go('/investments/intelligence'),
                child: const Text('Official Intelligence'),
              ),
              OutlinedButton(
                onPressed: () => context.go('/investments/projection'),
                child: const Text('Wealth Projection'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ArthAIColors.emeraldGrowth,
                  foregroundColor: ArthAIColors.deepNavy,
                ),
                onPressed: () => _showAddInvestmentDialog(context, ref),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Holding'),
              ),
            ],
          ),
        ),
        ...state.investments.map((inv) {
          final gain = inv.unrealizedGainPaise;
          final pct = inv.returnPercentage;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Depth3DCard(
              padding: EdgeInsets.zero,
              borderRadius: 16,
              onTap: () => context.go('/investments/${inv.id}'),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: ArthAIColors.violet.withValues(alpha: 0.16),
                  child: const Icon(Icons.trending_up_rounded,
                      color: ArthAIColors.violet, size: 18),
                ),
                title: Text(inv.schemeName,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  '${inv.instrumentType.label} • ${inv.valuationSource} (${DateFormat('dd MMM yyyy').format(inv.valuationDate)})'
                  '${inv.isVerifiedSource ? '' : ' • UNVERIFIED LIVE NAV'}',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      InrFormatter.format(inv.currentValuationPaise,
                          showDecimals: false),
                      style: ArthAITheme.numericStyle(
                          const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    Text(
                      '${InrFormatter.format(gain, showDecimals: false, showSign: true)}${pct != null ? ' (${pct.toStringAsFixed(1)}%)' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: gain >= 0
                            ? ArthAIColors.emeraldGrowth
                            : ArthAIColors.coral,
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

  void _showAddInvestmentDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    final valCtrl = TextEditingController();
    final unitsCtrl = TextEditingController(text: '1');
    InstrumentType type = InstrumentType.mutualFund;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Investment Holding'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<InstrumentType>(
                  initialValue: type,
                  items: InstrumentType.values
                      .map((t) =>
                          DropdownMenuItem(value: t, child: Text(t.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => type = v);
                  },
                  decoration: const InputDecoration(labelText: 'Instrument'),
                ),
                const SizedBox(height: 10),
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Scheme / Asset Name')),
                const SizedBox(height: 10),
                TextField(
                    controller: unitsCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Units (optional)')),
                const SizedBox(height: 10),
                TextField(
                    controller: costCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Cost Basis (₹)')),
                const SizedBox(height: 10),
                TextField(
                    controller: valCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Current Valuation (₹)')),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final cost = InrFormatter.parseToPaise(costCtrl.text) ?? 0;
                final val = InrFormatter.parseToPaise(valCtrl.text) ?? cost;
                if (nameCtrl.text.trim().isEmpty || cost <= 0) return;
                final now = DateTime.now();
                ref.read(arthAIProvider.notifier).addInvestment(
                      InvestmentEntity(
                        id: 'inv_${const Uuid().v4().substring(0, 8)}',
                        instrumentType: type,
                        schemeName: nameCtrl.text.trim(),
                        unitsDecimal: unitsCtrl.text.trim(),
                        costBasisPaise: cost,
                        currentValuationPaise: val,
                        purchaseDate: now,
                        valuationDate: now,
                        valuationSource: 'Manual user valuation',
                        isVerifiedSource: false,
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

class InvestmentDetailsScreen extends ConsumerWidget {
  const InvestmentDetailsScreen({super.key, required this.investmentId});
  final String investmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inv = ref
        .watch(arthAIProvider)
        .investments
        .where((i) => i.id == investmentId)
        .firstOrNull;

    if (inv == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Investment Details')),
        body: const ArthAIBackdrop(
          child: Center(child: Text('Holding not found.')),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(inv.schemeName)),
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
                  Text(inv.instrumentType.label,
                      style: const TextStyle(
                          color: ArthAIColors.goldBright,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(inv.schemeName,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const Divider(height: 24),
                  _row('Cost Basis', InrFormatter.format(inv.costBasisPaise)),
                  _row('Current Valuation',
                      InrFormatter.format(inv.currentValuationPaise)),
                  _row(
                      'Unrealized Gain/Loss',
                      InrFormatter.format(inv.unrealizedGainPaise,
                          showSign: true)),
                  _row('Units', inv.unitsDecimal),
                  _row('Purchase Date',
                      DateFormat('dd MMM yyyy').format(inv.purchaseDate)),
                  _row('Valuation Date',
                      DateFormat('dd MMM yyyy').format(inv.valuationDate)),
                  _row('Source', inv.valuationSource),
                  _row(
                      'Data Freshness',
                      inv.isVerifiedSource
                          ? 'Verified'
                          : 'UNVERIFIED (User entered)'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
