import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/accounts/account_screens.dart';
import '../features/ai_cfo/ai_cfo_screens.dart';
import '../features/auth/auth_screens.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/imports/import_centre_screen.dart';
import '../features/planning/planning_screens.dart';
import '../features/reports/report_screens.dart';
import '../features/settings/settings_screens.dart';
import '../features/transactions/transaction_screens.dart';
import '../features/wealth/wealth_screens.dart';
import '../shared/widgets/app_shell.dart';

final GoRouter arthaiRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) {
        return ArthAIShell(
          currentRoute: state.uri.path,
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/transactions',
          builder: (context, state) => const TransactionHistoryScreen(),
        ),
        GoRoute(
          path: '/transactions/add',
          builder: (context, state) => const AddTransactionScreen(),
        ),
        GoRoute(
          path: '/transactions/:id',
          builder: (context, state) => TransactionDetailsScreen(
            transactionId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/accounts',
          builder: (context, state) => const AccountManagementScreen(),
        ),
        GoRoute(
          path: '/cards',
          builder: (context, state) => const CreditCardsScreen(),
        ),
        GoRoute(
          path: '/recurring',
          builder: (context, state) => const RecurringExpensesScreen(),
        ),
        GoRoute(
          path: '/budgets',
          builder: (context, state) => const BudgetPlannerScreen(),
        ),
        GoRoute(
          path: '/assets',
          builder: (context, state) => const AssetsScreen(),
        ),
        GoRoute(
          path: '/liabilities',
          builder: (context, state) => const LiabilitiesScreen(),
        ),
        GoRoute(
          path: '/investments',
          builder: (context, state) => const InvestmentsScreen(),
        ),
        GoRoute(
          path: '/investments/intelligence',
          builder: (context, state) => const InvestmentIntelligenceScreen(),
        ),
        GoRoute(
          path: '/investments/projection',
          builder: (context, state) => const WealthProjectionScreen(),
        ),
        GoRoute(
          path: '/investments/:id',
          builder: (context, state) => InvestmentDetailsScreen(
            investmentId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/goals',
          builder: (context, state) => const FinancialGoalsScreen(),
        ),
        GoRoute(
          path: '/ai-cfo',
          builder: (context, state) => const AiCfoScreen(),
        ),
        GoRoute(
          path: '/ai-cfo/recommendations',
          builder: (context, state) => const SavingsRecommendationsScreen(),
        ),
        GoRoute(
          path: '/reports/monthly',
          builder: (context, state) =>
              const ReportsScreen(initialMode: ReportPeriodMode.monthly),
        ),
        GoRoute(
          path: '/reports/quarterly',
          builder: (context, state) =>
              const ReportsScreen(initialMode: ReportPeriodMode.quarterly),
        ),
        GoRoute(
          path: '/reports/annual',
          builder: (context, state) =>
              const ReportsScreen(initialMode: ReportPeriodMode.annual),
        ),
        GoRoute(
          path: '/import',
          builder: (context, state) => const ImportCentreScreen(),
        ),
        GoRoute(
          path: '/reconciliation',
          builder: (context, state) => const ReconciliationScreen(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationsScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/settings/privacy',
          builder: (context, state) => const PrivacySecurityScreen(),
        ),
        GoRoute(
          path: '/settings/export',
          builder: (context, state) => const DataExportScreen(),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Route not found: ${state.uri.path}'),
    ),
  ),
);
