# Sovereign Ledger (`expense_tracker_app`)

A Flutter personal finance and expense-tracking application built with **Riverpod**, **Hive**, and **fl_chart**. Designed to work out-of-the-box in **Demo Mode** (seeded local data, simulated liveness check, demo OCR & CSV batch import) while keeping clean repository/service boundaries so another developer can swap in a live backend with minimal effort.

---

## Features

- **Onboarding & Identity Verification:** Animated splash screen (`SplashScreen`), simulated liveness flow (`LivenessScreen` with an optional **Skip (Demo)** shortcut), and verification confirmation.
- **Overview Dashboard:** Net balance card with live savings rate badge, quick `DEPOSIT` / `WITHDRAW` shortcuts, dynamic category budget allocations, 4-week spending trend line chart, recent ledger preview, and expandable quick-action FAB.
- **Budgets:** Monthly burn progress card, spending velocity bar chart, interactive category filter chips, and bottom-sheet budget creation (`AddBudgetSheet`).
- **Financial Insights:** Daily / Weekly / Monthly velocity switcher, budget utilization summary, category group donut chart (`AllocationDonutCard`), and actionable smart suggestions.
- **Transactions & Ledger:**
  - Manual entry with Expense/Income toggle, date picker, category selector, notes, and recurring intervals (`Daily`, `Weekly`, `Monthly`).
  - Demo receipt capture preview (`CapturedDataScreen`) and bulk sample batch import.
  - Searchable & filterable full ledger (`LedgerScreen`) with swipe-to-delete and CSV export.
- **Settings & Persistence:** Persistent currency selector (`USD`, `EUR`, `GBP`, `CAD`, `NGN`), biometrics toggle, password update screen, CSV export (`ExportService`), and one-tap **Reset Demo Data**.

---

## Tech Stack

- **Framework:** Flutter (`sdk: ^3.11.1`)
- **State Management:** `flutter_riverpod`
- **Local Storage:** `hive` + `hive_flutter`
- **Charts:** `fl_chart`
- **Formatting & Export:** `intl`, `csv`, `path_provider`, `share_plus`, `google_fonts`, `uuid`

---

## Project Structure

```text
lib/
├── main.dart                     # App bootstrap & Hive initialization
├── app/
│   ├── app.dart                  # Root MaterialApp widget (MyApp)
│   ├── router.dart               # Named route definitions & argument handling
│   └── theme.dart                # ThemeData & exported AppColors
├── core/
│   ├── config/app_config.dart    # Demo vs. live toggles (useDemoData, etc.)
│   ├── constants/                # Colors, spacing sizes, static strings
│   ├── extensions/               # Double & String helpers
│   └── utils/                    # CurrencyFormatter, DateFormatter, ExportHelper
├── models/                       # Hive models & generated TypeAdapters (.g.dart)
├── services/                     # Repository interfaces, Hive impls, AuthService, ExportService
├── providers/                    # Riverpod StateNotifiers & derived metric providers
├── shared/
│   ├── layouts/main_layout.dart  # 4-tab IndexedStack navigation shell
│   └── widgets/                  # Reusable AppBar, BottomNav, Dialogs, EmptyState
└── features/
    ├── splash/
    ├── auth/
    ├── dashboard/
    ├── budget/
    ├── analytics/
    ├── transactions/
    └── settings/
```

---

## Getting Started

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Run code generation (if you modify Hive models):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```
4. **Run analyzer and tests:**
   ```bash
   flutter analyze
   flutter test
   ```

---

## How to Take This App Live

All demo behavior is isolated behind `AppConfig` and Riverpod-injected service interfaces:

1. **Toggle Demo Mode (`lib/core/config/app_config.dart`):**
   - Set `AppConfig.useDemoData = false` to disable automatic sample seeding.
   - Set `AppConfig.useSimulatedLiveness = false` to disable simulated liveness and the demo skip button.
2. **Swap Data Persistence (`lib/services/` & `lib/providers/`):**
   - Implement `TransactionRepository` (`lib/services/transaction_service.dart`) and `BudgetRepository` (`lib/services/budget_service.dart`) against your REST API, Firebase, or Supabase backend.
   - Override `transactionRepositoryProvider` and `budgetRepositoryProvider` (or replace the defaults in `lib/providers/transaction_provider.dart` and `lib/providers/budget_provider.dart`).
3. **Swap Authentication / Liveness (`lib/services/auth_service.dart`):**
   - Implement `AuthService` with your real biometric / KYC / password backend (for example by uncommenting `facial_liveness_verification` in `pubspec.yaml` for mobile targets) and provide it via `authServiceProvider`.
4. **Connect Real OCR / File Picking (`lib/features/transactions/`):**
   - Wire `add_transaction_screen.dart` (`Capture` & `Upload Data` tabs) and `captured_data_screen.dart` to a camera/OCR plugin or `file_picker` + `ExportHelper`.
