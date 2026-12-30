enum FreshnessStatus {
  verified('Verified'),
  stale('Stale'),
  unverified('Unverified');

  const FreshnessStatus(this.label);
  final String label;
}

class OfficialSourceRecord {
  const OfficialSourceRecord({
    required this.id,
    required this.sourceName,
    required this.sourceUrl,
    required this.title,
    required this.dataType,
    required this.retrievedAt,
    required this.effectiveFrom,
    this.effectiveTo,
    required this.lastVerificationDate,
    required this.freshnessStatus,
    required this.summary,
    this.notes = '',
  });

  final String id;
  final String sourceName; // SEBI, RBI, AMFI, EPFO, PFRDA, IRDAI, India Post, MoF, Income Tax
  final String sourceUrl;
  final String title;
  final String dataType;
  final DateTime retrievedAt;
  final DateTime effectiveFrom;
  final DateTime? effectiveTo;
  final DateTime lastVerificationDate;
  final FreshnessStatus freshnessStatus;
  final String summary;
  final String notes;
}

enum RecommendationStatus { pending, approved, rejected }

class RecommendationEntity {
  const RecommendationEntity({
    required this.id,
    required this.agentName,
    required this.title,
    required this.description,
    required this.currentSpendingPaise,
    required this.suggestedReductionPaise,
    required this.monthlySavingsPaise,
    required this.annualSavingsPaise,
    required this.calculation,
    required this.evidenceIds,
    required this.confidence,
    required this.tradeOffs,
    this.status = RecommendationStatus.pending,
    required this.createdAt,
  });

  final String id;
  final String agentName;
  final String title;
  final String description;
  final int currentSpendingPaise;
  final int suggestedReductionPaise;
  final int monthlySavingsPaise;
  final int annualSavingsPaise;
  final String calculation;
  final List<String> evidenceIds;
  final String confidence; // High, Medium, Low
  final String tradeOffs;
  final RecommendationStatus status;
  final DateTime createdAt;

  RecommendationEntity copyWith({RecommendationStatus? status}) =>
      RecommendationEntity(
        id: id,
        agentName: agentName,
        title: title,
        description: description,
        currentSpendingPaise: currentSpendingPaise,
        suggestedReductionPaise: suggestedReductionPaise,
        monthlySavingsPaise: monthlySavingsPaise,
        annualSavingsPaise: annualSavingsPaise,
        calculation: calculation,
        evidenceIds: evidenceIds,
        confidence: confidence,
        tradeOffs: tradeOffs,
        status: status ?? this.status,
        createdAt: createdAt,
      );
}
