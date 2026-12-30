enum InstrumentType {
  mutualFund('Mutual Fund'),
  sip('SIP'),
  ppf('PPF'),
  epf('EPF'),
  fd('Fixed Deposit'),
  rd('Recurring Deposit'),
  stock('Equity / Stock'),
  gold('Gold'),
  bond('Bond / G-Sec'),
  insurance('Insurance Endowment'),
  other('Other');

  const InstrumentType(this.label);
  final String label;
}

class AssetEntity {
  const AssetEntity({
    required this.id,
    required this.kind,
    required this.label,
    required this.valuationPaise,
    required this.valuationDate,
    this.source = 'User valuation',
    this.isLiquidEmergency = false,
  });

  final String id;
  final String kind;
  final String label;
  final int valuationPaise;
  final DateTime valuationDate;
  final String source;
  final bool isLiquidEmergency;

  Map<String, dynamic> toMap() => {
        'id': id,
        'kind': kind,
        'label': label,
        'valuationPaise': valuationPaise,
        'valuationDate': valuationDate.toIso8601String(),
        'source': source,
        'isLiquidEmergency': isLiquidEmergency,
      };

  factory AssetEntity.fromMap(Map<String, dynamic> map) => AssetEntity(
        id: map['id'] as String,
        kind: map['kind'] as String,
        label: map['label'] as String,
        valuationPaise: (map['valuationPaise'] as num).toInt(),
        valuationDate: DateTime.parse(map['valuationDate'] as String),
        source: (map['source'] as String?) ?? 'User valuation',
        isLiquidEmergency: (map['isLiquidEmergency'] as bool?) ?? false,
      );
}

class LiabilityEntity {
  const LiabilityEntity({
    required this.id,
    required this.kind,
    required this.lenderLabel,
    required this.principalPaise,
    required this.rateBps,
    required this.emiPaise,
    required this.dueDay,
    this.isEstimatedSplit = false,
  });

  final String id;
  final String kind;
  final String lenderLabel;
  final int principalPaise;
  final int rateBps; // e.g. 875 = 8.75% p.a.
  final int emiPaise;
  final int dueDay;
  final bool isEstimatedSplit;

  Map<String, dynamic> toMap() => {
        'id': id,
        'kind': kind,
        'lenderLabel': lenderLabel,
        'principalPaise': principalPaise,
        'rateBps': rateBps,
        'emiPaise': emiPaise,
        'dueDay': dueDay,
        'isEstimatedSplit': isEstimatedSplit,
      };

  factory LiabilityEntity.fromMap(Map<String, dynamic> map) => LiabilityEntity(
        id: map['id'] as String,
        kind: map['kind'] as String,
        lenderLabel: map['lenderLabel'] as String,
        principalPaise: (map['principalPaise'] as num).toInt(),
        rateBps: (map['rateBps'] as num).toInt(),
        emiPaise: (map['emiPaise'] as num).toInt(),
        dueDay: (map['dueDay'] as num).toInt(),
        isEstimatedSplit: (map['isEstimatedSplit'] as bool?) ?? false,
      );
}

class InvestmentEntity {
  const InvestmentEntity({
    required this.id,
    required this.instrumentType,
    required this.schemeName,
    required this.unitsDecimal,
    required this.costBasisPaise,
    required this.currentValuationPaise,
    required this.purchaseDate,
    required this.valuationDate,
    required this.valuationSource,
    this.isVerifiedSource = false,
  });

  final String id;
  final InstrumentType instrumentType;
  final String schemeName;
  final String unitsDecimal;
  final int costBasisPaise;
  final int currentValuationPaise;
  final DateTime purchaseDate;
  final DateTime valuationDate;
  final String valuationSource;
  final bool isVerifiedSource;

  int get unrealizedGainPaise => currentValuationPaise - costBasisPaise;

  double? get returnPercentage {
    if (costBasisPaise <= 0) return null;
    return (unrealizedGainPaise / costBasisPaise) * 100.0;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'instrumentType': instrumentType.name,
        'schemeName': schemeName,
        'unitsDecimal': unitsDecimal,
        'costBasisPaise': costBasisPaise,
        'currentValuationPaise': currentValuationPaise,
        'purchaseDate': purchaseDate.toIso8601String(),
        'valuationDate': valuationDate.toIso8601String(),
        'valuationSource': valuationSource,
        'isVerifiedSource': isVerifiedSource,
      };

  factory InvestmentEntity.fromMap(Map<String, dynamic> map) =>
      InvestmentEntity(
        id: map['id'] as String,
        instrumentType: InstrumentType.values.firstWhere(
          (e) => e.name == map['instrumentType'],
          orElse: () => InstrumentType.other,
        ),
        schemeName: map['schemeName'] as String,
        unitsDecimal: (map['unitsDecimal'] as String?) ?? '0',
        costBasisPaise: (map['costBasisPaise'] as num).toInt(),
        currentValuationPaise: (map['currentValuationPaise'] as num).toInt(),
        purchaseDate: DateTime.parse(map['purchaseDate'] as String),
        valuationDate: DateTime.parse(map['valuationDate'] as String),
        valuationSource: (map['valuationSource'] as String?) ?? 'Manual entry',
        isVerifiedSource: (map['isVerifiedSource'] as bool?) ?? false,
      );
}

class GoalEntity {
  const GoalEntity({
    required this.id,
    required this.name,
    required this.targetPaise,
    required this.currentPaise,
    required this.targetDate,
    this.category = 'General',
  });

  final String id;
  final String name;
  final int targetPaise;
  final int currentPaise;
  final DateTime targetDate;
  final String category;

  double get progress =>
      targetPaise <= 0 ? 0.0 : (currentPaise / targetPaise).clamp(0.0, 1.0);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'targetPaise': targetPaise,
        'currentPaise': currentPaise,
        'targetDate': targetDate.toIso8601String(),
        'category': category,
      };

  factory GoalEntity.fromMap(Map<String, dynamic> map) => GoalEntity(
        id: map['id'] as String,
        name: map['name'] as String,
        targetPaise: (map['targetPaise'] as num).toInt(),
        currentPaise: (map['currentPaise'] as num).toInt(),
        targetDate: DateTime.parse(map['targetDate'] as String),
        category: (map['category'] as String?) ?? 'General',
      );
}
