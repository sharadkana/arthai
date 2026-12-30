enum TransactionType {
  income('Income'),
  expense('Expense'),
  transfer('Account Transfer'),
  creditCardPayment('Credit Card Payment'),
  sipContribution('SIP / Investment'),
  loanRepayment('Loan Repayment'),
  refund('Refund'),
  fee('Fee / Charge'),
  interest('Interest');

  const TransactionType(this.label);
  final String label;
}

enum PaymentMode {
  bank('Bank Transfer'),
  upi('UPI'),
  cash('Cash'),
  creditCard('Credit Card'),
  wallet('Wallet'),
  investment('Investment');

  const PaymentMode(this.label);
  final String label;
}

enum SyncStatus { synced, pending, localOnly }

class SplitLine {
  const SplitLine({
    required this.categoryId,
    required this.amountPaise,
    this.notes = '',
  });

  final String categoryId;
  final int amountPaise;
  final String notes;

  Map<String, dynamic> toMap() => {
        'categoryId': categoryId,
        'amountPaise': amountPaise,
        'notes': notes,
      };

  factory SplitLine.fromMap(Map<String, dynamic> map) => SplitLine(
        categoryId: map['categoryId'] as String,
        amountPaise: (map['amountPaise'] as num).toInt(),
        notes: (map['notes'] as String?) ?? '',
      );
}

class TransactionEntity {
  const TransactionEntity({
    required this.id,
    required this.accountId,
    this.toAccountId,
    required this.type,
    required this.paymentMode,
    required this.amountPaise,
    this.principalPaise = 0,
    this.interestPaise = 0,
    required this.occurredAt,
    required this.categoryId,
    required this.merchant,
    this.notes = '',
    this.isBusiness = false,
    this.linkedTransactionId,
    this.receiptPath,
    required this.fingerprint,
    this.source = 'manual',
    this.splits = const [],
    this.syncStatus = SyncStatus.localOnly,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String accountId;
  final String? toAccountId;
  final TransactionType type;
  final PaymentMode paymentMode;
  final int amountPaise;
  final int principalPaise;
  final int interestPaise;
  final DateTime occurredAt;
  final String categoryId;
  final String merchant;
  final String notes;
  final bool isBusiness;
  final String? linkedTransactionId;
  final String? receiptPath;
  final String fingerprint;
  final String source;
  final List<SplitLine> splits;
  final SyncStatus syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Accounting classification helpers:
  /// - Transfers, CC bill payments, and SIP contributions are NOT consumption expenses.
  bool get isConsumptionExpense =>
      type == TransactionType.expense ||
      type == TransactionType.fee ||
      (type == TransactionType.interest) ||
      (type == TransactionType.loanRepayment && interestPaise > 0);

  TransactionEntity copyWith({
    String? id,
    String? accountId,
    String? toAccountId,
    TransactionType? type,
    PaymentMode? paymentMode,
    int? amountPaise,
    int? principalPaise,
    int? interestPaise,
    DateTime? occurredAt,
    String? categoryId,
    String? merchant,
    String? notes,
    bool? isBusiness,
    String? linkedTransactionId,
    String? receiptPath,
    String? fingerprint,
    String? source,
    List<SplitLine>? splits,
    SyncStatus? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      type: type ?? this.type,
      paymentMode: paymentMode ?? this.paymentMode,
      amountPaise: amountPaise ?? this.amountPaise,
      principalPaise: principalPaise ?? this.principalPaise,
      interestPaise: interestPaise ?? this.interestPaise,
      occurredAt: occurredAt ?? this.occurredAt,
      categoryId: categoryId ?? this.categoryId,
      merchant: merchant ?? this.merchant,
      notes: notes ?? this.notes,
      isBusiness: isBusiness ?? this.isBusiness,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      receiptPath: receiptPath ?? this.receiptPath,
      fingerprint: fingerprint ?? this.fingerprint,
      source: source ?? this.source,
      splits: splits ?? this.splits,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'accountId': accountId,
        'toAccountId': toAccountId,
        'type': type.name,
        'paymentMode': paymentMode.name,
        'amountPaise': amountPaise,
        'principalPaise': principalPaise,
        'interestPaise': interestPaise,
        'occurredAt': occurredAt.toIso8601String(),
        'categoryId': categoryId,
        'merchant': merchant,
        'notes': notes,
        'isBusiness': isBusiness,
        'linkedTransactionId': linkedTransactionId,
        'receiptPath': receiptPath,
        'fingerprint': fingerprint,
        'source': source,
        'splits': splits.map((s) => s.toMap()).toList(),
        'syncStatus': syncStatus.name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory TransactionEntity.fromMap(Map<String, dynamic> map) {
    return TransactionEntity(
      id: map['id'] as String,
      accountId: map['accountId'] as String,
      toAccountId: map['toAccountId'] as String?,
      type: TransactionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => TransactionType.expense,
      ),
      paymentMode: PaymentMode.values.firstWhere(
        (e) => e.name == map['paymentMode'],
        orElse: () => PaymentMode.bank,
      ),
      amountPaise: (map['amountPaise'] as num).toInt(),
      principalPaise: (map['principalPaise'] as num?)?.toInt() ?? 0,
      interestPaise: (map['interestPaise'] as num?)?.toInt() ?? 0,
      occurredAt: DateTime.parse(map['occurredAt'] as String),
      categoryId: map['categoryId'] as String,
      merchant: (map['merchant'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
      isBusiness: (map['isBusiness'] as bool?) ?? false,
      linkedTransactionId: map['linkedTransactionId'] as String?,
      receiptPath: map['receiptPath'] as String?,
      fingerprint: (map['fingerprint'] as String?) ?? '',
      source: (map['source'] as String?) ?? 'manual',
      splits: ((map['splits'] as List?) ?? [])
          .map((e) => SplitLine.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == map['syncStatus'],
        orElse: () => SyncStatus.localOnly,
      ),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }
}
