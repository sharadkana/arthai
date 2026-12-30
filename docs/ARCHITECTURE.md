# ArthAI — Technical & AI Agent Architecture

## 1. Overview
ArthAI is a ₹0-budget, local-first Personal CFO & Wealth Intelligence platform built from a single Flutter/Dart codebase for Android and Web, backed by Firebase Spark (Authentication, Cloud Firestore, Firebase Hosting).

## 2. Clean Architecture Layers
- **`lib/core/`**: Integer paise currency formatting/parsing (`InrFormatter`), SHA-256 deterministic transaction fingerprinting (`FingerprintUtil`).
- **`lib/domain/entities/`**: Immutable domain models (`AccountEntity`, `TransactionEntity`, `BudgetEntity`, `RecurringRuleEntity`, `AssetEntity`, `LiabilityEntity`, `InvestmentEntity`, `GoalEntity`, `OfficialSourceRecord`, `RecommendationEntity`).
- **`lib/domain/engines/`**:
  - `FinancialEngine`: Strict accounting rules (transfers, credit card settlements, and SIPs excluded from consumption expenses; loan principal vs interest split; refunds reduce expense; integer paise ledger sums).
  - `AiCfoEngine`: 8 logical agents (Expense Auditor, Spending Pattern Analyst, Budget Optimization, Savings Coach, Debt Optimization, Investment Research, Wealth Projection, Financial Report Narrator) + optional consented Ollama/BYOK JSON-validated narrator.
  - `StatementImportEngine`: Local CSV, Excel (`.xlsx`), and text-PDF parser with SHA-256 deduplication and user-approval gate.
  - `ReportExportEngine`: Reconciled CSV and PDF report generator.
  - `OfficialSourceRegistry`: Dated metadata for SEBI, RBI, AMFI, EPFO, PFRDA, IRDAI, India Post, Ministry of Finance, and Income Tax Department.
- **`lib/data/`**: `ArthAINotifier` (`SharedPreferences` offline-first ledger persistence + `FirebaseSyncService` UID-scoped Firestore sync).
- **`lib/features/`**: Feature-first UI modules covering all 30 required screens with responsive Material 3 layouts (`ArthAIShell` mobile bottom nav + web collapsible sidebar).

## 3. Firestore Schema (`/users/{uid}/...`)
All cloud documents are strictly isolated under `/users/{uid}` and protected by `firestore.rules`:
- `accounts/{accountId}`
- `transactions/{transactionId}`
- `categories/{categoryId}`
- `budgets/{budgetId}`
- `recurring_rules/{ruleId}`
- `liabilities/{liabilityId}`
- `assets/{assetId}`
- `investments/{investmentId}`
- `goals/{goalId}`
- `imports/{importId}`
- `reports/{reportId}`
- `recommendations/{recommendationId}`
- `settings/{settingId}`
- `audit_logs/{eventId}`
- `sync_metadata/{documentId}`
