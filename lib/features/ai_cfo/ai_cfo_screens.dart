import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme/arthai_theme.dart';
import '../../core/money/inr_formatter.dart';
import '../../data/repositories/arthai_store.dart';
import '../../domain/engines/ai_cfo_engine.dart';
import '../../domain/engines/financial_engine.dart';
import '../../domain/engines/official_source_registry.dart';
import '../../domain/entities/intelligence.dart';

class AiCfoScreen extends ConsumerStatefulWidget {
  const AiCfoScreen({super.key});

  @override
  ConsumerState<AiCfoScreen> createState() => _AiCfoScreenState();
}

class _AiCfoScreenState extends ConsumerState<AiCfoScreen> {
  String? _llmNarrative;
  bool _loadingLlm = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arthAIProvider);
    final report = AiCfoEngine.analyze(
      transactions: state.transactions,
      accounts: state.accounts,
      budgets: state.budgets,
      recurringRules: state.recurringRules,
      investments: state.investments,
      assets: state.assets,
      liabilities: state.liabilities,
      now: DateTime.now(),
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI CFO Command Center',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text(
                  'Engine: ${report.aiProviderUsed} • Mode: ${state.aiConfig.mode.toUpperCase()}',
                  style: const TextStyle(fontSize: 12.5),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => context.go('/ai-cfo/recommendations'),
                  icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                  label: Text(
                      'Recommendations (${report.recommendations.length})'),
                ),
                if (state.aiConfig.mode != 'none' &&
                    state.aiConfig.hasUserConsent)
                  FilledButton.icon(
                    onPressed: _loadingLlm
                        ? null
                        : () async {
                            setState(() => _loadingLlm = true);
                            final res =
                                await AiCfoEngine.generateValidatedNarrative(
                              config: state.aiConfig,
                              verifiedFactsJson: {
                                'summary': report.narrativeSummary,
                                'emergencyFundMonths':
                                    report.emergencyFundMonths,
                                'recommendationCount':
                                    report.recommendations.length,
                              },
                            );
                            if (!mounted) return;
                            setState(() {
                              _loadingLlm = false;
                              _llmNarrative = res ??
                                  'Optional AI provider unavailable or output rejected by schema validator; showing deterministic analysis.';
                            });
                          },
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: Text(_loadingLlm ? 'Running...' : 'Narrate with AI'),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Executive Financial Narrative',
                    style:
                        TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(_llmNarrative ?? report.narrativeSummary),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('8 Logical CFO Agents',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ...report.agentFindings.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: ArthAIColors.tealSoft,
                  child: Icon(Icons.smart_toy_outlined,
                      color: ArthAIColors.tealAccent, size: 18),
                ),
                title: Text(entry.key,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(entry.value),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class SavingsRecommendationsScreen extends ConsumerWidget {
  const SavingsRecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);
    final report = AiCfoEngine.analyze(
      transactions: state.transactions,
      accounts: state.accounts,
      budgets: state.budgets,
      recurringRules: state.recurringRules,
      investments: state.investments,
      assets: state.assets,
      liabilities: state.liabilities,
      now: DateTime.now(),
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Savings Recommendations (Approval Required)',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          'Every recommendation is backed by verified ledger transactions, explicit formulas, and trade-offs. ArthAI never executes actions automatically.',
        ),
        const SizedBox(height: 16),
        if (report.recommendations.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                  'No abnormal spending spikes or avoidable fees detected right now.'),
            ),
          ),
        ...report.recommendations.map((rec) {
          final status =
              state.recommendationStatuses[rec.id] ?? RecommendationStatus.pending;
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
                        Expanded(
                          child: Text(rec.title,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                        ),
                        Chip(
                          label: Text(status.name.toUpperCase(),
                              style: const TextStyle(fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(rec.description),
                    const SizedBox(height: 10),
                    Text('Calculation: ${rec.calculation}',
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600)),
                    Text(
                        'Monthly Savings: ${InrFormatter.format(rec.monthlySavingsPaise)} • Annual Savings: ${InrFormatter.format(rec.annualSavingsPaise)}',
                        style: const TextStyle(
                            fontSize: 12.5, color: ArthAIColors.tealAccent)),
                    Text('Confidence: ${rec.confidence} • Evidence TXs: ${rec.evidenceIds.length}',
                        style: const TextStyle(fontSize: 12)),
                    Text('Trade-offs: ${rec.tradeOffs}',
                        style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () => ref
                              .read(arthAIProvider.notifier)
                              .setRecommendationStatus(
                                  rec.id, RecommendationStatus.rejected),
                          child: const Text('Reject'),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: () => ref
                              .read(arthAIProvider.notifier)
                              .setRecommendationStatus(
                                  rec.id, RecommendationStatus.approved),
                          child: const Text('Approve Plan'),
                        ),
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

class InvestmentIntelligenceScreen extends StatelessWidget {
  const InvestmentIntelligenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sources = OfficialSourceRegistry.baselineSources;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Verified Investment Intelligence & Official Sources',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Card(
          color: ArthAIColors.warningSoft,
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Educational Analysis Only: ArthAI is not a SEBI-registered investment adviser. '
              'Market-linked returns are never guaranteed. Unverified or stale items are explicitly marked UNVERIFIED / STALE.',
              style: TextStyle(
                  color: ArthAIColors.textPrimaryLight,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Product Comparison Matrix (Educational)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Card(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Instrument')),
                DataColumn(label: Text('Return Structure')),
                DataColumn(label: Text('Risk')),
                DataColumn(label: Text('Liquidity / Lock-in')),
                DataColumn(label: Text('Official Source')),
              ],
              rows: const [
                DataRow(cells: [
                  DataCell(Text('Bank FD / RD')),
                  DataCell(Text('Fixed contracted rate')),
                  DataCell(Text('Low (DICGC ₹5L)')),
                  DataCell(Text('Premature penalty')),
                  DataCell(Text('RBI / Bank Schedule')),
                ]),
                DataRow(cells: [
                  DataCell(Text('PPF')),
                  DataCell(Text('Govt-notified quarterly')),
                  DataCell(Text('Sovereign')),
                  DataCell(Text('15-year lock-in')),
                  DataCell(Text('India Post / MoF')),
                ]),
                DataRow(cells: [
                  DataCell(Text('EPF / VPF')),
                  DataCell(Text('Annual notified rate')),
                  DataCell(Text('Sovereign')),
                  DataCell(Text('Retirement / specific rules')),
                  DataCell(Text('EPFO')),
                ]),
                DataRow(cells: [
                  DataCell(Text('NPS Tier-I')),
                  DataCell(Text('Market-linked (Not guaranteed)')),
                  DataCell(Text('Moderate–High')),
                  DataCell(Text('Age 60 / annuity rules')),
                  DataCell(Text('PFRDA')),
                ]),
                DataRow(cells: [
                  DataCell(Text('Equity Mutual Fund / SIP')),
                  DataCell(Text('Market-linked (Not guaranteed)')),
                  DataCell(Text('High')),
                  DataCell(Text('T+1/T+2 (ELSS 3yr lock-in)')),
                  DataCell(Text('AMFI / SEBI')),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Official Source Registry & Freshness',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...sources.map((s) {
          Color badgeColor = ArthAIColors.success;
          if (s.freshnessStatus == FreshnessStatus.unverified) {
            badgeColor = ArthAIColors.danger;
          } else if (s.freshnessStatus == FreshnessStatus.stale) {
            badgeColor = ArthAIColors.warning;
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                title: Row(
                  children: [
                    Expanded(
                      child: Text('${s.sourceName} — ${s.title}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        s.freshnessStatus.label.toUpperCase(),
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: badgeColor),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  '${s.summary}\nURL: ${s.sourceUrl} • Checked: ${DateFormat('dd MMM yyyy').format(s.lastVerificationDate)}',
                ),
                isThreeLine: true,
              ),
            ),
          );
        }),
      ],
    );
  }
}

class WealthProjectionScreen extends StatefulWidget {
  const WealthProjectionScreen({super.key});

  @override
  State<WealthProjectionScreen> createState() => _WealthProjectionScreenState();
}

class _WealthProjectionScreenState extends State<WealthProjectionScreen> {
  final _sipCtrl = TextEditingController(text: '20000');
  final _lumpCtrl = TextEditingController(text: '500000');
  final _rateCtrl = TextEditingController(text: '10.0');
  final _infCtrl = TextEditingController(text: '6.0');
  final _yearsCtrl = TextEditingController(text: '10');

  @override
  Widget build(BuildContext context) {
    final sipPaise = InrFormatter.parseToPaise(_sipCtrl.text) ?? 0;
    final lumpPaise = InrFormatter.parseToPaise(_lumpCtrl.text) ?? 0;
    final rate = double.tryParse(_rateCtrl.text) ?? 10.0;
    final inf = double.tryParse(_infCtrl.text) ?? 6.0;
    final years = int.tryParse(_yearsCtrl.text) ?? 10;

    final sipFv = FinancialEngine.calculateSipFutureValuePaise(
      monthlySipPaise: sipPaise,
      annualRatePercent: rate,
      years: years,
    );
    final lumpFv = FinancialEngine.calculateLumpSumFutureValuePaise(
      principalPaise: lumpPaise,
      annualRatePercent: rate,
      years: years,
    );
    final combinedNominal = sipFv + lumpFv;
    final realValue = FinancialEngine.adjustForInflationPaise(
      nominalFuturePaise: combinedNominal,
      annualInflationPercent: inf,
      years: years,
    );
    final totalInvested = (sipPaise * years * 12) + lumpPaise;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Wealth Projection Lab (Illustrative)',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          'Assumed rates below are user-entered scenarios for illustration only — never guaranteed returns.',
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 180,
                  child: TextField(
                    controller: _sipCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Monthly SIP (₹)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: TextField(
                    controller: _lumpCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Lump Sum (₹)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: TextField(
                    controller: _rateCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Assumed Return (% p.a.)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: TextField(
                    controller: _infCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Assumed Inflation (%)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                SizedBox(
                  width: 140,
                  child: TextField(
                    controller: _yearsCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Horizon (Years)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _projRow('Total Capital Invested',
                    InrFormatter.format(totalInvested, showDecimals: false)),
                _projRow('SIP Future Value (Nominal)',
                    InrFormatter.format(sipFv, showDecimals: false)),
                _projRow('Lump-Sum Future Value (Nominal)',
                    InrFormatter.format(lumpFv, showDecimals: false)),
                const Divider(height: 20),
                _projRow('Combined Nominal Value',
                    InrFormatter.format(combinedNominal, showDecimals: false)),
                _projRow(
                  'Inflation-Adjusted Value (Today\'s ₹)',
                  InrFormatter.format(realValue, showDecimals: false),
                  highlight: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _projRow(String k, String v, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k,
              style: TextStyle(
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w500)),
          Text(
            v,
            style: ArthAITheme.numericStyle(TextStyle(
              fontSize: highlight ? 17 : 15,
              fontWeight: FontWeight.w800,
              color: highlight ? ArthAIColors.tealAccent : null,
            )),
          ),
        ],
      ),
    );
  }
}
