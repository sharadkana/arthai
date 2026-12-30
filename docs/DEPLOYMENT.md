# ArthAI — Deployment & User Manual (Strictly ₹0 Spark Plan)

## 1. Prerequisites
- Flutter SDK (`3.50.0+`), Dart (`3.14.0+`)
- Android SDK (for APK builds)
- Node.js LTS & Firebase CLI (`npm install -g firebase-tools`)
- Optional: Local Ollama (`http://127.0.0.1:11434`) with a 3B–7B model (e.g. `qwen2.5:3b` or `llama3.2:3b`) for GTX 1650 4GB.

## 2. Build Android APK
```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`

## 3. Build & Deploy Web (Firebase Hosting Spark)
1. Configure Firebase project (keep on **Spark** plan — no billing account, no Blaze upgrade):
   ```bash
   firebase login
   flutterfire configure
   ```
2. Build web release and deploy:
   ```bash
   flutter build web --release
   firebase deploy --only hosting,firestore:rules
   ```

## 4. User Manual Quick Guide
1. **Onboarding**: Confirm INR/IST defaults and local-first privacy consent.
2. **Add Transactions**: Use `+ Add` (mobile FAB or web top bar). Transfers, Credit Card bill payments, and SIPs are automatically excluded from consumption expenses to prevent double-counting.
3. **Import Statements**: Go to **Import Centre**, select a bank CSV/Excel/PDF, review duplicate & category flags, and click **Approve & Post**.
4. **Reconciliation**: Use **Data Reconciliation** to match your ledger balance against your bank closing balance.
5. **AI CFO & Official Sources**: View deterministic 8-agent insights in **AI CFO**, approve/reject savings plans in **Recommendations**, and verify regulatory freshness in **Invest Intelligence**.
6. **Export & Delete**: Copy CSV/JSON backups in **Data Export** or delete all local/cloud data in **Privacy & Security**.
