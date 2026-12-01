/// Central configuration for switching between Demo Mode and a Live Backend.
///
/// To take this app live:
/// 1. Set [useDemoData] to `false`.
/// 2. Replace the Hive/mock implementations in `lib/services/` with your
///    API, Firebase, or Supabase implementations.
/// 3. Swap `DemoLivenessAuthService` in `lib/services/auth_service.dart`
///    for a real biometric / KYC verification SDK.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Sovereign Ledger';
  static const String appVersion = '2.4.0';

  /// Seeds sample transactions and budgets when local storage is empty.
  static const bool useDemoData = true;

  /// When `true`, uses the simulated liveness flow instead of a live camera SDK.
  static const bool useSimulatedLiveness = true;

  /// Default currency code used before a user chooses one in Settings.
  static const String defaultCurrencyCode = 'USD';
}
