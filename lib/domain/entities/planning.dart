class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.kind,
    this.isSystem = true,
  });

  final String id;
  final String name;
  final String kind; // 'income' | 'expense' | 'investment' | 'transfer'
  final bool isSystem;
}

class BudgetEntity {
  const BudgetEntity({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.periodMonth,
    required this.limitPaise,
    this.rollover = false,
    this.rolloverPaise = 0,
  });

  final String id;
  final String categoryId;
  final String categoryName;
  final String periodMonth; // YYYY-MM
  final int limitPaise;
  final bool rollover;
  final int rolloverPaise;

  int get effectiveLimitPaise => limitPaise + (rollover ? rolloverPaise : 0);

  BudgetEntity copyWith({
    String? id,
    String? categoryId,
    String? categoryName,
    String? periodMonth,
    int? limitPaise,
    bool? rollover,
    int? rolloverPaise,
  }) {
    return BudgetEntity(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      periodMonth: periodMonth ?? this.periodMonth,
      limitPaise: limitPaise ?? this.limitPaise,
      rollover: rollover ?? this.rollover,
      rolloverPaise: rolloverPaise ?? this.rolloverPaise,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'periodMonth': periodMonth,
        'limitPaise': limitPaise,
        'rollover': rollover,
        'rolloverPaise': rolloverPaise,
      };

  factory BudgetEntity.fromMap(Map<String, dynamic> map) => BudgetEntity(
        id: map['id'] as String,
        categoryId: map['categoryId'] as String,
        categoryName: (map['categoryName'] as String?) ?? map['categoryId'] as String,
        periodMonth: map['periodMonth'] as String,
        limitPaise: (map['limitPaise'] as num).toInt(),
        rollover: (map['rollover'] as bool?) ?? false,
        rolloverPaise: (map['rolloverPaise'] as num?)?.toInt() ?? 0,
      );
}

enum RecurringFrequency {
  weekly('Weekly'),
  monthly('Monthly'),
  quarterly('Quarterly'),
  yearly('Yearly');

  const RecurringFrequency(this.label);
  final String label;
}

class RecurringRuleEntity {
  const RecurringRuleEntity({
    required this.id,
    required this.label,
    required this.categoryId,
    required this.accountId,
    required this.amountPaise,
    required this.frequency,
    required this.nextDueAt,
    this.isIncome = false,
    this.isConfirmed = true,
    this.isAutoDetected = false,
    this.isActive = true,
  });

  final String id;
  final String label;
  final String categoryId;
  final String accountId;
  final int amountPaise;
  final RecurringFrequency frequency;
  final DateTime nextDueAt;
  final bool isIncome;
  final bool isConfirmed;
  final bool isAutoDetected;
  final bool isActive;

  int get monthlyEquivalentPaise {
    switch (frequency) {
      case RecurringFrequency.weekly:
        return (amountPaise * 52) ~/ 12;
      case RecurringFrequency.monthly:
        return amountPaise;
      case RecurringFrequency.quarterly:
        return amountPaise ~/ 3;
      case RecurringFrequency.yearly:
        return amountPaise ~/ 12;
    }
  }

  int get yearlyEquivalentPaise {
    switch (frequency) {
      case RecurringFrequency.weekly:
        return amountPaise * 52;
      case RecurringFrequency.monthly:
        return amountPaise * 12;
      case RecurringFrequency.quarterly:
        return amountPaise * 4;
      case RecurringFrequency.yearly:
        return amountPaise;
    }
  }

  RecurringRuleEntity copyWith({
    String? id,
    String? label,
    String? categoryId,
    String? accountId,
    int? amountPaise,
    RecurringFrequency? frequency,
    DateTime? nextDueAt,
    bool? isIncome,
    bool? isConfirmed,
    bool? isAutoDetected,
    bool? isActive,
  }) {
    return RecurringRuleEntity(
      id: id ?? this.id,
      label: label ?? this.label,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      amountPaise: amountPaise ?? this.amountPaise,
      frequency: frequency ?? this.frequency,
      nextDueAt: nextDueAt ?? this.nextDueAt,
      isIncome: isIncome ?? this.isIncome,
      isConfirmed: isConfirmed ?? this.isConfirmed,
      isAutoDetected: isAutoDetected ?? this.isAutoDetected,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'categoryId': categoryId,
        'accountId': accountId,
        'amountPaise': amountPaise,
        'frequency': frequency.name,
        'nextDueAt': nextDueAt.toIso8601String(),
        'isIncome': isIncome,
        'isConfirmed': isConfirmed,
        'isAutoDetected': isAutoDetected,
        'isActive': isActive,
      };

  factory RecurringRuleEntity.fromMap(Map<String, dynamic> map) =>
      RecurringRuleEntity(
        id: map['id'] as String,
        label: map['label'] as String,
        categoryId: map['categoryId'] as String,
        accountId: map['accountId'] as String,
        amountPaise: (map['amountPaise'] as num).toInt(),
        frequency: RecurringFrequency.values.firstWhere(
          (e) => e.name == map['frequency'],
          orElse: () => RecurringFrequency.monthly,
        ),
        nextDueAt: DateTime.parse(map['nextDueAt'] as String),
        isIncome: (map['isIncome'] as bool?) ?? false,
        isConfirmed: (map['isConfirmed'] as bool?) ?? true,
        isAutoDetected: (map['isAutoDetected'] as bool?) ?? false,
        isActive: (map['isActive'] as bool?) ?? true,
      );
}
