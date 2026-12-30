import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../core/money/inr_formatter.dart';
import '../entities/account.dart';
import '../entities/intelligence.dart';
import '../entities/planning.dart';
import '../entities/transaction.dart';
import '../entities/wealth.dart';
import 'financial_engine.dart';

class AiProviderConfig {
  const AiProviderConfig({
    required this.mode, // 'none' | 'ollama' | 'byok'
    this.ollamaBaseUrl = 'http://127.0.0.1:11434',
    this.ollamaModel = 'qwen2.5:3b',
    this.byokEndpoint = '',
    this.byokApiKey = '',
    this.byokModel = '',
    this.hasUserConsent = false,
  });

  final String mode;
  final String ollamaBaseUrl;
  final String ollamaModel;
  final String byokEndpoint;
  final String byokApiKey;
  final String byokModel;
  final bool hasUserConsent;
}

class AiCfoReport {
  const AiCfoReport({
    required this.generatedAt,
    required this.narrativeSummary,
    required this.recommendations,
    required this.agentFindings,
    required this.emergencyFundMonths,
    required this.aiProviderUsed,
  });

  final DateTime generatedAt;
  final String narrativeSummary;
  final List<RecommendationEntity> recommendations;
  final Map<String, String> agentFindings;
  final double? emergencyFundMonths;
  final String aiProviderUsed;
}

class AiCfoEngine {
  const AiCfoEngine._();

  /// Deterministic 8-agent CFO analysis. Never fabricates numbers or savings.
  static AiCfoReport analyze({
    required List<TransactionEntity> transactions,
    required List<AccountEntity> accounts,
    required List<BudgetEntity> budgets,
    required List<RecurringRuleEntity> recurringRules,
    required List<InvestmentEntity> investments,
    required List<AssetEntity> assets,
    required List<LiabilityEntity> liabilities,
    required DateTime now,
  }) {
    final currentMonthStart = DateTime(now.year, now.month, 1);
    final currentMonthEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    final currentSummary = FinancialEngine.summarizePeriod(
      transactions: transactions,
      start: currentMonthStart,
      end: currentMonthEnd,
    );

    // 3-month trailing average
    final prev3Start = DateTime(now.year, now.month - 3, 1);
    final prev3End = DateTime(now.year, now.month, 0, 23, 59, 59);
    final prev3Summary = FinancialEngine.summarizePeriod(
      transactions: transactions,
      start: prev3Start,
      end: prev3End,
    );

    final netWorth = FinancialEngine.computeNetWorth(
      accounts: accounts,
      transactions: transactions,
      investments: investments,
      assets: assets,
      liabilities: liabilities,
    );

    final List<RecommendationEntity> recs = [];
    final Map<String, String> findings = {};

    // 1. Expense Auditor Agent: detect duplicates, fees, and spikes
    int feeTotalPaise = 0;
    final List<String> feeIds = [];
    final Map<String, List<TransactionEntity>> byFingerprint = {};
    for (final tx in transactions) {
      if (tx.occurredAt.isAfter(currentMonthStart.subtract(const Duration(days: 1)))) {
        byFingerprint.putIfAbsent(tx.fingerprint, () => []).add(tx);
        if (tx.type == TransactionType.fee || tx.type == TransactionType.interest) {
          feeTotalPaise += tx.amountPaise;
          feeIds.add(tx.id);
        }
      }
    }
    final duplicateGroups = byFingerprint.values.where((g) => g.length > 1).toList();
    findings['Expense Auditor Agent'] =
        'Checked ${currentSummary.transactionCount} transactions this month. '
        'Found ${duplicateGroups.length} potential duplicate group(s) and '
        '${InrFormatter.format(feeTotalPaise)} in fees/interest charges.';

    if (feeTotalPaise > 0) {
      recs.add(
        RecommendationEntity(
          id: 'rec_fees_${now.year}_${now.month}',
          agentName: 'Expense Auditor Agent',
          title: 'Eliminate avoidable bank/card fees & interest',
          description:
              'You paid ${InrFormatter.format(feeTotalPaise)} in fees or interest charges this month.',
          currentSpendingPaise: feeTotalPaise,
          suggestedReductionPaise: feeTotalPaise,
          monthlySavingsPaise: feeTotalPaise,
          annualSavingsPaise: feeTotalPaise * 12,
          calculation:
              'Avoidable fees (${InrFormatter.format(feeTotalPaise)}) × 12 months = ${InrFormatter.format(feeTotalPaise * 12)}/year',
          evidenceIds: feeIds,
          confidence: 'High',
          tradeOffs: 'Requires setting up auto-pay or maintaining minimum account balance.',
          createdAt: now,
        ),
      );
    }

    // 2. Spending Pattern Analyst & 4. Savings Coach Agent
    final Map<String, int> prev3AvgByCategory = {};
    prev3Summary.categoryBreakdownPaise.forEach((cat, total) {
      prev3AvgByCategory[cat] = total ~/ 3;
    });

    int topSpikeDelta = 0;
    String? topSpikeCat;
    currentSummary.categoryBreakdownPaise.forEach((cat, currSpent) {
      final avg3 = prev3AvgByCategory[cat] ?? 0;
      if (avg3 > 0 && currSpent > avg3) {
        final delta = currSpent - avg3;
        if (delta > topSpikeDelta) {
          topSpikeDelta = delta;
          topSpikeCat = cat;
        }
      }
    });

    if (topSpikeCat != null && topSpikeDelta >= 50000) {
      final currVal = currentSummary.categoryBreakdownPaise[topSpikeCat!] ?? 0;
      final avgVal = prev3AvgByCategory[topSpikeCat!] ?? 0;
      final suggestedCut = math.max(10000, topSpikeDelta ~/ 2);
      final evidence = transactions
          .where((t) =>
              t.categoryId == topSpikeCat &&
              !t.occurredAt.isBefore(currentMonthStart))
          .map((t) => t.id)
          .toList();

      recs.add(
        RecommendationEntity(
          id: 'rec_spike_${topSpikeCat}_${now.year}_${now.month}',
          agentName: 'Savings Coach Agent',
          title: 'Trim $topSpikeCat spending back toward 3-month average',
          description:
              'You spent ${InrFormatter.format(topSpikeDelta)} more on $topSpikeCat this month '
              '(${InrFormatter.format(currVal)}) compared to your 3-month average (${InrFormatter.format(avgVal)}). '
              'Reducing this category by ${InrFormatter.format(suggestedCut)} monthly can save ${InrFormatter.format(suggestedCut * 12)} annually.',
          currentSpendingPaise: currVal,
          suggestedReductionPaise: suggestedCut,
          monthlySavingsPaise: suggestedCut,
          annualSavingsPaise: suggestedCut * 12,
          calculation:
              '${InrFormatter.format(currVal)} - ${InrFormatter.format(avgVal)} = +${InrFormatter.format(topSpikeDelta)} variance; 50% target reduction = ${InrFormatter.format(suggestedCut)}/mo × 12 = ${InrFormatter.format(suggestedCut * 12)}/yr',
          evidenceIds: evidence,
          confidence: 'Medium',
          tradeOffs: 'Requires deferring discretionary purchases in $topSpikeCat.',
          createdAt: now,
        ),
      );
      findings['Spending Pattern Analyst'] =
          'Highest category increase: $topSpikeCat (+${InrFormatter.format(topSpikeDelta)} vs 3-month avg).';
    } else {
      findings['Spending Pattern Analyst'] =
          'Spending across categories is within normal historical variance.';
    }

    // 3. Budget Optimization Agent
    final periodKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final budgetStatuses = FinancialEngine.computeBudgetStatuses(
      budgets: budgets,
      transactions: transactions,
      periodMonth: periodKey,
    );
    final overspent = budgetStatuses.where((b) => b.overspentPaise > 0).toList();
    findings['Budget Optimization Agent'] = overspent.isEmpty
        ? 'All ${budgetStatuses.length} active category budgets are within limits.'
        : '${overspent.length} budget(s) exceeded limit this month (${overspent.map((e) => e.budget.categoryName).join(', ')}).';

    // 5. Debt Optimization Agent
    final ccCards = accounts.where((a) => a.isCreditCard && a.isActive).toList();
    int highUtilCards = 0;
    for (final card in ccCards) {
      final out = FinancialEngine.computeAccountBalancePaise(
        account: card,
        transactions: transactions,
      );
      if (card.creditLimitPaise > 0 && (out / card.creditLimitPaise) > 0.30) {
        highUtilCards++;
      }
    }
    findings['Debt Optimization Agent'] =
        'Total liabilities: ${InrFormatter.format(netWorth.totalLiabilitiesPaise)}. '
        '${highUtilCards > 0 ? "$highUtilCards credit card(s) above 30% utilization." : "Credit utilization is healthy (<30%)."}';

    // 6. Investment Research Agent & 7. Wealth Projection Agent
    final liquidAssets = netWorth.bankBalancePaise +
        netWorth.cashBalancePaise +
        assets
            .where((a) => a.isLiquidEmergency)
            .fold<int>(0, (s, a) => s + a.valuationPaise);
    final avgMonthlyExp = prev3Summary.netExpensePaise > 0
        ? prev3Summary.netExpensePaise ~/ 3
        : currentSummary.netExpensePaise;
    final efMonths = FinancialEngine.computeEmergencyFundMonths(
      liquidEmergencyAssetsPaise: liquidAssets,
      averageMonthlyEssentialExpensePaise: avgMonthlyExp,
    );

    findings['Investment Research Agent'] =
        'Total investments: ${InrFormatter.format(netWorth.totalInvestmentsPaise)} across ${investments.length} holding(s). '
        'SIP contributions this month: ${InrFormatter.format(currentSummary.sipContributionsPaise)}.';
    findings['Wealth Projection Agent'] = efMonths == null
        ? 'Add monthly expense history to compute emergency fund coverage.'
        : 'Emergency fund coverage: ${efMonths.toStringAsFixed(1)} months of average expenses (target: 6.0 months).';

    // 8. Financial Report Narrator
    final sr = currentSummary.savingsRatePercent;
    final narrative =
        'This month you earned ${InrFormatter.format(currentSummary.totalIncomePaise)} and spent '
        '${InrFormatter.format(currentSummary.netExpensePaise)} (net cash flow: '
        '${InrFormatter.format(currentSummary.netCashFlowPaise, showSign: true)}'
        '${sr != null ? ', savings rate: ${sr.toStringAsFixed(1)}%' : ''}). '
        'Your current net worth is ${InrFormatter.format(netWorth.netWorthPaise)}.';
    findings['Financial Report Narrator'] = narrative;

    return AiCfoReport(
      generatedAt: now,
      narrativeSummary: narrative,
      recommendations: recs,
      agentFindings: findings,
      emergencyFundMonths: efMonths,
      aiProviderUsed: 'Deterministic Engine (Local)',
    );
  }

  /// Optional local Ollama or BYOK call with strict JSON validation & anti-hallucination check.
  /// Never runs without explicit user consent. Falls back gracefully if offline/unreachable.
  static Future<String?> generateValidatedNarrative({
    required AiProviderConfig config,
    required Map<String, dynamic> verifiedFactsJson,
  }) async {
    if (!config.hasUserConsent || config.mode == 'none') {
      return null;
    }

    final systemPrompt =
        'You are ArthAI CFO Narrator. Summarize ONLY the provided verified JSON facts in 3 concise sentences. '
        'Do NOT invent any numbers, rates, or transactions. Return valid JSON: {"narrative": "..."}.';
    final userPrompt = 'Verified Facts JSON:\n${jsonEncode(verifiedFactsJson)}';

    try {
      if (config.mode == 'ollama') {
        final uri = Uri.parse('${config.ollamaBaseUrl}/api/generate');
        final resp = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'model': config.ollamaModel,
                'prompt': '$systemPrompt\n\n$userPrompt',
                'format': 'json',
                'stream': false,
              }),
            )
            .timeout(const Duration(seconds: 12));

        if (resp.statusCode == 200) {
          final outer = jsonDecode(resp.body) as Map<String, dynamic>;
          final rawText = (outer['response'] as String?) ?? '';
          return _validateJsonNarrative(rawText);
        }
      } else if (config.mode == 'byok' &&
          config.byokEndpoint.isNotEmpty &&
          config.byokApiKey.isNotEmpty) {
        final uri = Uri.parse(config.byokEndpoint);
        final resp = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer ${config.byokApiKey}',
              },
              body: jsonEncode({
                'model': config.byokModel.isEmpty ? 'gpt-4o-mini' : config.byokModel,
                'messages': [
                  {'role': 'system', 'content': systemPrompt},
                  {'role': 'user', 'content': userPrompt},
                ],
                'response_format': {'type': 'json_object'},
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (resp.statusCode == 200) {
          final outer = jsonDecode(resp.body) as Map<String, dynamic>;
          final choices = outer['choices'] as List?;
          if (choices != null && choices.isNotEmpty) {
            final msg = choices.first['message'] as Map<String, dynamic>?;
            final content = (msg?['content'] as String?) ?? '';
            return _validateJsonNarrative(content);
          }
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Validates structured JSON output and rejects malformed or empty AI responses.
  static String? _validateJsonNarrative(String raw) {
    try {
      final decoded = jsonDecode(raw.trim());
      if (decoded is! Map<String, dynamic>) return null;
      final narrative = decoded['narrative'];
      if (narrative is! String || narrative.trim().isEmpty) return null;
      // Reject responses claiming guaranteed returns or executing transactions
      final lower = narrative.toLowerCase();
      if (lower.contains('guaranteed return') ||
          lower.contains('executed payment') ||
          lower.contains('transferred money')) {
        return null;
      }
      return narrative.trim();
    } catch (_) {
      return null;
    }
  }
}
