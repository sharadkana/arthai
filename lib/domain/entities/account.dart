enum AccountType {
  savings('Savings Account'),
  current('Current Account'),
  cash('Cash Wallet'),
  creditCard('Credit Card'),
  investment('Investment Account'),
  loan('Loan Account'),
  other('Other Account');

  const AccountType(this.label);
  final String label;
}

class AccountEntity {
  const AccountEntity({
    required this.id,
    required this.name,
    required this.type,
    required this.institutionLabel,
    required this.openingBalancePaise,
    this.creditLimitPaise = 0,
    this.billingDay,
    this.dueDay,
    this.minimumDuePaise = 0,
    this.annualFeePaise = 0,
    this.interestRateBps = 0,
    this.lastFourDigits,
    this.lastReconciledAt,
    this.lastReconciledBalancePaise,
    this.isActive = true,
  });

  final String id;
  final String name;
  final AccountType type;
  final String institutionLabel;
  final int openingBalancePaise;
  final int creditLimitPaise;
  final int? billingDay;
  final int? dueDay;
  final int minimumDuePaise;
  final int annualFeePaise;
  final int interestRateBps;
  final String? lastFourDigits;
  final DateTime? lastReconciledAt;
  final int? lastReconciledBalancePaise;
  final bool isActive;

  bool get isCreditCard => type == AccountType.creditCard;
  bool get isLoan => type == AccountType.loan;

  AccountEntity copyWith({
    String? id,
    String? name,
    AccountType? type,
    String? institutionLabel,
    int? openingBalancePaise,
    int? creditLimitPaise,
    int? billingDay,
    int? dueDay,
    int? minimumDuePaise,
    int? annualFeePaise,
    int? interestRateBps,
    String? lastFourDigits,
    DateTime? lastReconciledAt,
    int? lastReconciledBalancePaise,
    bool? isActive,
  }) {
    return AccountEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      institutionLabel: institutionLabel ?? this.institutionLabel,
      openingBalancePaise: openingBalancePaise ?? this.openingBalancePaise,
      creditLimitPaise: creditLimitPaise ?? this.creditLimitPaise,
      billingDay: billingDay ?? this.billingDay,
      dueDay: dueDay ?? this.dueDay,
      minimumDuePaise: minimumDuePaise ?? this.minimumDuePaise,
      annualFeePaise: annualFeePaise ?? this.annualFeePaise,
      interestRateBps: interestRateBps ?? this.interestRateBps,
      lastFourDigits: lastFourDigits ?? this.lastFourDigits,
      lastReconciledAt: lastReconciledAt ?? this.lastReconciledAt,
      lastReconciledBalancePaise:
          lastReconciledBalancePaise ?? this.lastReconciledBalancePaise,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type.name,
        'institutionLabel': institutionLabel,
        'openingBalancePaise': openingBalancePaise,
        'creditLimitPaise': creditLimitPaise,
        'billingDay': billingDay,
        'dueDay': dueDay,
        'minimumDuePaise': minimumDuePaise,
        'annualFeePaise': annualFeePaise,
        'interestRateBps': interestRateBps,
        'lastFourDigits': lastFourDigits,
        'lastReconciledAt': lastReconciledAt?.toIso8601String(),
        'lastReconciledBalancePaise': lastReconciledBalancePaise,
        'isActive': isActive,
      };

  factory AccountEntity.fromMap(Map<String, dynamic> map) {
    return AccountEntity(
      id: map['id'] as String,
      name: map['name'] as String,
      type: AccountType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AccountType.other,
      ),
      institutionLabel: (map['institutionLabel'] as String?) ?? '',
      openingBalancePaise: (map['openingBalancePaise'] as num?)?.toInt() ?? 0,
      creditLimitPaise: (map['creditLimitPaise'] as num?)?.toInt() ?? 0,
      billingDay: (map['billingDay'] as num?)?.toInt(),
      dueDay: (map['dueDay'] as num?)?.toInt(),
      minimumDuePaise: (map['minimumDuePaise'] as num?)?.toInt() ?? 0,
      annualFeePaise: (map['annualFeePaise'] as num?)?.toInt() ?? 0,
      interestRateBps: (map['interestRateBps'] as num?)?.toInt() ?? 0,
      lastFourDigits: map['lastFourDigits'] as String?,
      lastReconciledAt: map['lastReconciledAt'] != null
          ? DateTime.tryParse(map['lastReconciledAt'] as String)
          : null,
      lastReconciledBalancePaise:
          (map['lastReconciledBalancePaise'] as num?)?.toInt(),
      isActive: (map['isActive'] as bool?) ?? true,
    );
  }
}
