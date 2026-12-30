import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/privacy/fingerprint.dart';
import '../../domain/engines/ai_cfo_engine.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/intelligence.dart';
import '../../domain/entities/planning.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/wealth.dart';
import '../firebase/firebase_sync_service.dart';

const List<CategoryEntity> defaultCategories = [
  CategoryEntity(id: 'salary', name: 'Salary', kind: 'income'),
  CategoryEntity(id: 'business_income', name: 'Business Income', kind: 'income'),
  CategoryEntity(id: 'other_income', name: 'Other Income', kind: 'income'),
  CategoryEntity(id: 'groceries', name: 'Groceries', kind: 'expense'),
  CategoryEntity(id: 'rent', name: 'Rent & Housing', kind: 'expense'),
  CategoryEntity(id: 'electricity', name: 'Electricity & Utilities', kind: 'expense'),
  CategoryEntity(id: 'internet', name: 'Internet & Telecom', kind: 'expense'),
  CategoryEntity(id: 'shopping', name: 'Shopping', kind: 'expense'),
  CategoryEntity(id: 'entertainment', name: 'Entertainment', kind: 'expense'),
  CategoryEntity(id: 'education', name: 'Education & School Fees', kind: 'expense'),
  CategoryEntity(id: 'travel', name: 'Travel & Commute', kind: 'expense'),
  CategoryEntity(id: 'medical', name: 'Medical & Health', kind: 'expense'),
  CategoryEntity(id: 'household', name: 'Household', kind: 'expense'),
  CategoryEntity(id: 'insurance', name: 'Insurance / LIC', kind: 'expense'),
  CategoryEntity(id: 'miscellaneous', name: 'Miscellaneous', kind: 'expense'),
  CategoryEntity(id: 'investments', name: 'Investments / SIP', kind: 'investment'),
  CategoryEntity(id: 'transfer', name: 'Account Transfer', kind: 'transfer'),
];

class ArthAIState {
  const ArthAIState({
    this.isLoaded = false,
    this.onboardingComplete = false,
    this.isSignedIn = false,
    this.userEmail = '',
    this.userName = 'ArthAI User',
    this.themeMode = ThemeMode.system,
    this.accounts = const [],
    this.transactions = const [],
    this.budgets = const [],
    this.recurringRules = const [],
    this.assets = const [],
    this.liabilities = const [],
    this.investments = const [],
    this.goals = const [],
    this.recommendationStatuses = const {},
    this.notifications = const [],
    this.aiConfig = const AiProviderConfig(mode: 'none'),
    this.privacyConsentGiven = false,
    this.pendingSyncCount = 0,
  });

  final bool isLoaded;
  final bool onboardingComplete;
  final bool isSignedIn;
  final String userEmail;
  final String userName;
  final ThemeMode themeMode;
  final List<AccountEntity> accounts;
  final List<TransactionEntity> transactions;
  final List<BudgetEntity> budgets;
  final List<RecurringRuleEntity> recurringRules;
  final List<AssetEntity> assets;
  final List<LiabilityEntity> liabilities;
  final List<InvestmentEntity> investments;
  final List<GoalEntity> goals;
  final Map<String, RecommendationStatus> recommendationStatuses;
  final List<String> notifications;
  final AiProviderConfig aiConfig;
  final bool privacyConsentGiven;
  final int pendingSyncCount;

  ArthAIState copyWith({
    bool? isLoaded,
    bool? onboardingComplete,
    bool? isSignedIn,
    String? userEmail,
    String? userName,
    ThemeMode? themeMode,
    List<AccountEntity>? accounts,
    List<TransactionEntity>? transactions,
    List<BudgetEntity>? budgets,
    List<RecurringRuleEntity>? recurringRules,
    List<AssetEntity>? assets,
    List<LiabilityEntity>? liabilities,
    List<InvestmentEntity>? investments,
    List<GoalEntity>? goals,
    Map<String, RecommendationStatus>? recommendationStatuses,
    List<String>? notifications,
    AiProviderConfig? aiConfig,
    bool? privacyConsentGiven,
    int? pendingSyncCount,
  }) {
    return ArthAIState(
      isLoaded: isLoaded ?? this.isLoaded,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      isSignedIn: isSignedIn ?? this.isSignedIn,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
      themeMode: themeMode ?? this.themeMode,
      accounts: accounts ?? this.accounts,
      transactions: transactions ?? this.transactions,
      budgets: budgets ?? this.budgets,
      recurringRules: recurringRules ?? this.recurringRules,
      assets: assets ?? this.assets,
      liabilities: liabilities ?? this.liabilities,
      investments: investments ?? this.investments,
      goals: goals ?? this.goals,
      recommendationStatuses:
          recommendationStatuses ?? this.recommendationStatuses,
      notifications: notifications ?? this.notifications,
      aiConfig: aiConfig ?? this.aiConfig,
      privacyConsentGiven: privacyConsentGiven ?? this.privacyConsentGiven,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
    );
  }
}

final arthAIProvider =
    NotifierProvider<ArthAINotifier, ArthAIState>(ArthAINotifier.new);

class ArthAINotifier extends Notifier<ArthAIState> {
  static const _storageKey = 'arthai_ledger_v1';
  static const _uuid = Uuid();

  @override
  ArthAIState build() {
    Future.microtask(_loadFromLocal);
    return const ArthAIState();
  }

  Future<void> _loadFromLocal() async {
    await FirebaseSyncService.instance.tryInitialize();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw == null) {
      final seeded = _createStarterWorkspace();
      state = seeded.copyWith(isLoaded: true);
      await _persistLocal();
      return;
    }

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      state = ArthAIState(
        isLoaded: true,
        onboardingComplete: (map['onboardingComplete'] as bool?) ?? false,
        isSignedIn: (map['isSignedIn'] as bool?) ?? false,
        userEmail: (map['userEmail'] as String?) ?? '',
        userName: (map['userName'] as String?) ?? 'ArthAI User',
        themeMode: ThemeMode.values.firstWhere(
          (m) => m.name == map['themeMode'],
          orElse: () => ThemeMode.system,
        ),
        accounts: ((map['accounts'] as List?) ?? [])
            .map((e) => AccountEntity.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        transactions: ((map['transactions'] as List?) ?? [])
            .map((e) =>
                TransactionEntity.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        budgets: ((map['budgets'] as List?) ?? [])
            .map((e) => BudgetEntity.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        recurringRules: ((map['recurringRules'] as List?) ?? [])
            .map((e) =>
                RecurringRuleEntity.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        assets: ((map['assets'] as List?) ?? [])
            .map((e) => AssetEntity.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        liabilities: ((map['liabilities'] as List?) ?? [])
            .map((e) =>
                LiabilityEntity.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        investments: ((map['investments'] as List?) ?? [])
            .map((e) =>
                InvestmentEntity.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        goals: ((map['goals'] as List?) ?? [])
            .map((e) => GoalEntity.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        notifications: ((map['notifications'] as List?) ?? [])
            .map((e) => e.toString())
            .toList(),
        privacyConsentGiven: (map['privacyConsentGiven'] as bool?) ?? false,
        pendingSyncCount: (map['pendingSyncCount'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      state = const ArthAIState(isLoaded: true);
    }
  }

  Future<void> _persistLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final map = {
      'onboardingComplete': state.onboardingComplete,
      'isSignedIn': state.isSignedIn,
      'userEmail': state.userEmail,
      'userName': state.userName,
      'themeMode': state.themeMode.name,
      'accounts': state.accounts.map((e) => e.toMap()).toList(),
      'transactions': state.transactions.map((e) => e.toMap()).toList(),
      'budgets': state.budgets.map((e) => e.toMap()).toList(),
      'recurringRules': state.recurringRules.map((e) => e.toMap()).toList(),
      'assets': state.assets.map((e) => e.toMap()).toList(),
      'liabilities': state.liabilities.map((e) => e.toMap()).toList(),
      'investments': state.investments.map((e) => e.toMap()).toList(),
      'goals': state.goals.map((e) => e.toMap()).toList(),
      'notifications': state.notifications,
      'privacyConsentGiven': state.privacyConsentGiven,
      'pendingSyncCount': state.pendingSyncCount,
    };
    await prefs.setString(_storageKey, jsonEncode(map));
  }

  void completeOnboarding({required bool privacyConsent}) {
    state = state.copyWith(
      onboardingComplete: true,
      privacyConsentGiven: privacyConsent,
    );
    _persistLocal();
  }

  void signInLocalSession({required String name, required String email}) {
    state = state.copyWith(
      isSignedIn: true,
      onboardingComplete: true,
      userName: name,
      userEmail: email,
    );
    _persistLocal();
  }

  Future<void> signOut() async {
    await FirebaseSyncService.instance.signOut();
    state = state.copyWith(isSignedIn: false);
    await _persistLocal();
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _persistLocal();
  }

  void updateAiConfig(AiProviderConfig config) {
    state = state.copyWith(aiConfig: config);
  }

  void addAccount(AccountEntity account) {
    state = state.copyWith(
      accounts: [...state.accounts, account],
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persistLocal();
    FirebaseSyncService.instance.pushDocument(
      collection: 'accounts',
      docId: account.id,
      data: account.toMap(),
    );
  }

  void reconcileAccount(String accountId, int actualBalancePaise) {
    final updated = state.accounts.map((a) {
      if (a.id != accountId) return a;
      return a.copyWith(
        lastReconciledAt: DateTime.now(),
        lastReconciledBalancePaise: actualBalancePaise,
      );
    }).toList();
    state = state.copyWith(accounts: updated);
    _persistLocal();
  }

  void addTransaction(TransactionEntity tx) {
    final updated = [tx, ...state.transactions]
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    state = state.copyWith(
      transactions: updated,
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persistLocal();
    FirebaseSyncService.instance.pushDocument(
      collection: 'transactions',
      docId: tx.id,
      data: tx.toMap(),
    );
  }

  void updateTransaction(TransactionEntity tx) {
    final updated = state.transactions
        .map((t) => t.id == tx.id ? tx : t)
        .toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    state = state.copyWith(
      transactions: updated,
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persistLocal();
    FirebaseSyncService.instance.pushDocument(
      collection: 'transactions',
      docId: tx.id,
      data: tx.toMap(),
    );
  }

  void deleteTransaction(String id) {
    state = state.copyWith(
      transactions: state.transactions.where((t) => t.id != id).toList(),
    );
    _persistLocal();
    FirebaseSyncService.instance.deleteDocument(
      collection: 'transactions',
      docId: id,
    );
  }

  void postImportedTransactions(List<TransactionEntity> imported) {
    if (imported.isEmpty) return;
    final existingFps = state.transactions.map((t) => t.fingerprint).toSet();
    final unique =
        imported.where((t) => !existingFps.contains(t.fingerprint)).toList();
    final merged = [...unique, ...state.transactions]
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    state = state.copyWith(
      transactions: merged,
      notifications: [
        'Imported ${unique.length} verified transactions (${imported.length - unique.length} duplicates skipped).',
        ...state.notifications,
      ],
    );
    _persistLocal();
  }

  void upsertBudget(BudgetEntity budget) {
    final exists = state.budgets.any((b) => b.id == budget.id);
    final updated = exists
        ? state.budgets.map((b) => b.id == budget.id ? budget : b).toList()
        : [...state.budgets, budget];
    state = state.copyWith(budgets: updated);
    _persistLocal();
  }

  void upsertRecurringRule(RecurringRuleEntity rule) {
    final exists = state.recurringRules.any((r) => r.id == rule.id);
    final updated = exists
        ? state.recurringRules.map((r) => r.id == rule.id ? rule : r).toList()
        : [...state.recurringRules, rule];
    state = state.copyWith(recurringRules: updated);
    _persistLocal();
  }

  /// Auto-detects recurring patterns (same merchant & similar amount in 2+ months).
  int detectRecurringPatterns() {
    final Map<String, List<TransactionEntity>> byMerchant = {};
    for (final tx in state.transactions) {
      if (tx.type == TransactionType.expense ||
          tx.type == TransactionType.sipContribution) {
        final key = tx.merchant.trim().toLowerCase();
        if (key.isEmpty) continue;
        byMerchant.putIfAbsent(key, () => []).add(tx);
      }
    }

    int added = 0;
    final existingLabels =
        state.recurringRules.map((r) => r.label.toLowerCase()).toSet();

    for (final entry in byMerchant.entries) {
      if (entry.value.length >= 2 && !existingLabels.contains(entry.key)) {
        final latest = entry.value.first;
        upsertRecurringRule(
          RecurringRuleEntity(
            id: 'rec_${_uuid.v4().substring(0, 8)}',
            label: latest.merchant,
            categoryId: latest.categoryId,
            accountId: latest.accountId,
            amountPaise: latest.amountPaise,
            frequency: RecurringFrequency.monthly,
            nextDueAt: DateTime(
              latest.occurredAt.year,
              latest.occurredAt.month + 1,
              latest.occurredAt.day,
            ),
            isConfirmed: false,
            isAutoDetected: true,
          ),
        );
        added++;
      }
    }
    return added;
  }

  void addAsset(AssetEntity asset) {
    state = state.copyWith(assets: [...state.assets, asset]);
    _persistLocal();
  }

  void addLiability(LiabilityEntity liability) {
    state = state.copyWith(liabilities: [...state.liabilities, liability]);
    _persistLocal();
  }

  void addInvestment(InvestmentEntity inv) {
    state = state.copyWith(investments: [...state.investments, inv]);
    _persistLocal();
  }

  void addGoal(GoalEntity goal) {
    state = state.copyWith(goals: [...state.goals, goal]);
    _persistLocal();
  }

  void setRecommendationStatus(String recId, RecommendationStatus status) {
    final updated = Map<String, RecommendationStatus>.from(
      state.recommendationStatuses,
    );
    updated[recId] = status;
    state = state.copyWith(recommendationStatuses: updated);
  }

  String exportFullJsonBackup() {
    return const JsonEncoder.withIndent('  ').convert({
      'exportedAt': DateTime.now().toIso8601String(),
      'schemaVersion': 1,
      'accounts': state.accounts.map((e) => e.toMap()).toList(),
      'transactions': state.transactions.map((e) => e.toMap()).toList(),
      'budgets': state.budgets.map((e) => e.toMap()).toList(),
      'recurringRules': state.recurringRules.map((e) => e.toMap()).toList(),
      'assets': state.assets.map((e) => e.toMap()).toList(),
      'liabilities': state.liabilities.map((e) => e.toMap()).toList(),
      'investments': state.investments.map((e) => e.toMap()).toList(),
      'goals': state.goals.map((e) => e.toMap()).toList(),
    });
  }

  Future<void> clearAllUserData() async {
    await FirebaseSyncService.instance.deleteAllCloudUserData();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    state = const ArthAIState(
      isLoaded: true,
      onboardingComplete: true,
      isSignedIn: true,
    );
  }

  ArthAIState _createStarterWorkspace() {
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final accounts = [
      const AccountEntity(
        id: 'acc_hdfc_sal',
        name: 'HDFC Salary Account',
        type: AccountType.savings,
        institutionLabel: 'HDFC Bank',
        openingBalancePaise: 24500000, // ₹2,45,000
      ),
      const AccountEntity(
        id: 'acc_icici_biz',
        name: 'ICICI Business Current',
        type: AccountType.current,
        institutionLabel: 'ICICI Bank',
        openingBalancePaise: 11800000, // ₹1,18,000
      ),
      const AccountEntity(
        id: 'acc_cash',
        name: 'Cash Wallet',
        type: AccountType.cash,
        institutionLabel: 'Physical Cash',
        openingBalancePaise: 850000, // ₹8,500
      ),
      const AccountEntity(
        id: 'acc_cc_millennia',
        name: 'HDFC Millennia Card',
        type: AccountType.creditCard,
        institutionLabel: 'HDFC Bank',
        openingBalancePaise: 0,
        creditLimitPaise: 20000000, // ₹2,00,000
        billingDay: 18,
        dueDay: 5,
        lastFourDigits: '4821',
      ),
    ];

    TransactionEntity makeTx({
      required String id,
      required String accountId,
      String? toAccountId,
      required TransactionType type,
      required PaymentMode mode,
      required int paise,
      required DateTime date,
      required String cat,
      required String merchant,
      bool biz = false,
      int principal = 0,
      int interest = 0,
    }) {
      return TransactionEntity(
        id: id,
        accountId: accountId,
        toAccountId: toAccountId,
        type: type,
        paymentMode: mode,
        amountPaise: paise,
        principalPaise: principal,
        interestPaise: interest,
        occurredAt: date,
        categoryId: cat,
        merchant: merchant,
        isBusiness: biz,
        fingerprint: FingerprintUtil.computeTransactionFingerprint(
          accountId: accountId,
          occurredAt: date,
          amountPaise: paise,
          typeName: type.name,
          merchant: merchant,
        ),
        createdAt: date,
        updatedAt: date,
      );
    }

    final txs = [
      makeTx(
        id: 'tx_1',
        accountId: 'acc_hdfc_sal',
        type: TransactionType.income,
        mode: PaymentMode.bank,
        paise: 12500000, // ₹1,25,000
        date: DateTime(now.year, now.month, 1),
        cat: 'salary',
        merchant: 'Monthly Salary Credit',
      ),
      makeTx(
        id: 'tx_2',
        accountId: 'acc_icici_biz',
        type: TransactionType.income,
        mode: PaymentMode.bank,
        paise: 3200000, // ₹32,000
        date: DateTime(now.year, now.month, 4),
        cat: 'business_income',
        merchant: 'Consulting Retainer Invoice',
        biz: true,
      ),
      makeTx(
        id: 'tx_3',
        accountId: 'acc_hdfc_sal',
        type: TransactionType.expense,
        mode: PaymentMode.upi,
        paise: 2400000, // ₹24,000
        date: DateTime(now.year, now.month, 5),
        cat: 'rent',
        merchant: 'Apartment Rent',
      ),
      makeTx(
        id: 'tx_4',
        accountId: 'acc_cc_millennia',
        type: TransactionType.expense,
        mode: PaymentMode.creditCard,
        paise: 645000, // ₹6,450
        date: DateTime(now.year, now.month, 7),
        cat: 'groceries',
        merchant: 'BigBasket Groceries',
      ),
      makeTx(
        id: 'tx_5',
        accountId: 'acc_cc_millennia',
        type: TransactionType.expense,
        mode: PaymentMode.creditCard,
        paise: 1120000, // ₹11,200
        date: DateTime(now.year, now.month, 9),
        cat: 'shopping',
        merchant: 'Amazon India',
      ),
      makeTx(
        id: 'tx_6',
        accountId: 'acc_hdfc_sal',
        toAccountId: 'acc_cc_millennia',
        type: TransactionType.creditCardPayment,
        mode: PaymentMode.bank,
        paise: 500000, // ₹5,000 bill settlement (NOT counted as expense)
        date: DateTime(now.year, now.month, 10),
        cat: 'transfer',
        merchant: 'HDFC Millennia Bill Settlement',
      ),
      makeTx(
        id: 'tx_7',
        accountId: 'acc_hdfc_sal',
        type: TransactionType.sipContribution,
        mode: PaymentMode.bank,
        paise: 2000000, // ₹20,000 SIP (investment transfer, NOT expense)
        date: DateTime(now.year, now.month, 11),
        cat: 'investments',
        merchant: 'Nifty 50 Index SIP',
      ),
      makeTx(
        id: 'tx_8',
        accountId: 'acc_hdfc_sal',
        type: TransactionType.expense,
        mode: PaymentMode.upi,
        paise: 285000, // ₹2,850
        date: DateTime(now.year, now.month, 12),
        cat: 'electricity',
        merchant: 'BESCOM Electricity',
      ),
      // Prior month history for 3-month comparison
      makeTx(
        id: 'tx_9',
        accountId: 'acc_cc_millennia',
        type: TransactionType.expense,
        mode: PaymentMode.creditCard,
        paise: 420000,
        date: DateTime(now.year, now.month - 1, 14),
        cat: 'shopping',
        merchant: 'Amazon India',
      ),
      makeTx(
        id: 'tx_10',
        accountId: 'acc_hdfc_sal',
        type: TransactionType.expense,
        mode: PaymentMode.upi,
        paise: 270000,
        date: DateTime(now.year, now.month - 1, 12),
        cat: 'electricity',
        merchant: 'BESCOM Electricity',
      ),
    ];

    final budgets = [
      BudgetEntity(
        id: 'b_groceries',
        categoryId: 'groceries',
        categoryName: 'Groceries',
        periodMonth: currentMonth,
        limitPaise: 1200000,
      ),
      BudgetEntity(
        id: 'b_shopping',
        categoryId: 'shopping',
        categoryName: 'Shopping',
        periodMonth: currentMonth,
        limitPaise: 800000,
      ),
      BudgetEntity(
        id: 'b_electricity',
        categoryId: 'electricity',
        categoryName: 'Electricity & Utilities',
        periodMonth: currentMonth,
        limitPaise: 400000,
      ),
    ];

    final recurring = [
      RecurringRuleEntity(
        id: 'rr_1',
        label: 'Apartment Rent',
        categoryId: 'rent',
        accountId: 'acc_hdfc_sal',
        amountPaise: 2400000,
        frequency: RecurringFrequency.monthly,
        nextDueAt: DateTime(now.year, now.month + 1, 5),
      ),
      RecurringRuleEntity(
        id: 'rr_2',
        label: 'Nifty 50 Index SIP',
        categoryId: 'investments',
        accountId: 'acc_hdfc_sal',
        amountPaise: 2000000,
        frequency: RecurringFrequency.monthly,
        nextDueAt: DateTime(now.year, now.month + 1, 11),
      ),
    ];

    final investments = [
      InvestmentEntity(
        id: 'inv_1',
        instrumentType: InstrumentType.mutualFund,
        schemeName: 'Nifty 50 Index Fund Direct Growth',
        unitsDecimal: '2450.450',
        costBasisPaise: 48000000,
        currentValuationPaise: 54200000,
        purchaseDate: DateTime(2024, 4, 10),
        valuationDate: now,
        valuationSource: 'User-entered NAV (Check AMFI for latest)',
        isVerifiedSource: false,
      ),
      InvestmentEntity(
        id: 'inv_2',
        instrumentType: InstrumentType.ppf,
        schemeName: 'Public Provident Fund (PPF)',
        unitsDecimal: '1',
        costBasisPaise: 30000000,
        currentValuationPaise: 34250000,
        purchaseDate: DateTime(2022, 4, 1),
        valuationDate: now,
        valuationSource: 'India Post / MoF Passbook',
        isVerifiedSource: true,
      ),
    ];

    final goals = [
      GoalEntity(
        id: 'goal_ef',
        name: '6-Month Emergency Fund',
        targetPaise: 60000000,
        currentPaise: 37150000,
        targetDate: DateTime(now.year + 1, 6, 30),
        category: 'Safety Net',
      ),
    ];

    return ArthAIState(
      accounts: accounts,
      transactions: txs,
      budgets: budgets,
      recurringRules: recurring,
      investments: investments,
      goals: goals,
      notifications: const [
        'Welcome to ArthAI! Starter sample ledger loaded locally. Zero-budget ₹0 mode active.',
      ],
    );
  }
}
