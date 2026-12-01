import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/config/app_config.dart';
import '../core/constants/app_strings.dart';
import '../services/hive_service.dart';

class AppSettings {
  final String currencyCode;
  final bool biometricsEnabled;
  final String language;
  final String userName;
  final String membershipTier;

  const AppSettings({
    this.currencyCode = AppConfig.defaultCurrencyCode,
    this.biometricsEnabled = true,
    this.language = 'English (US)',
    this.userName = AppStrings.defaultUserName,
    this.membershipTier = AppStrings.defaultPlanLabel,
  });

  AppSettings copyWith({
    String? currencyCode,
    bool? biometricsEnabled,
    String? language,
    String? userName,
    String? membershipTier,
  }) {
    return AppSettings(
      currencyCode: currencyCode ?? this.currencyCode,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      language: language ?? this.language,
      userName: userName ?? this.userName,
      membershipTier: membershipTier ?? this.membershipTier,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  static const _currencyKey = 'currency_code';
  static const _biometricsKey = 'biometrics_enabled';
  static const _languageKey = 'language';
  static const _userNameKey = 'user_name';
  static const _tierKey = 'membership_tier';

  SettingsNotifier() : super(const AppSettings()) {
    _load();
  }

  Box? get _box => Hive.isBoxOpen(HiveService.settingsBox)
      ? Hive.box(HiveService.settingsBox)
      : null;

  void _load() {
    final box = _box;
    if (box == null) return;

    state = AppSettings(
      currencyCode: box.get(_currencyKey, defaultValue: AppConfig.defaultCurrencyCode) as String,
      biometricsEnabled: box.get(_biometricsKey, defaultValue: true) as bool,
      language: box.get(_languageKey, defaultValue: 'English (US)') as String,
      userName: box.get(_userNameKey, defaultValue: AppStrings.defaultUserName) as String,
      membershipTier: box.get(_tierKey, defaultValue: AppStrings.defaultPlanLabel) as String,
    );
  }

  Future<void> setCurrency(String currencyCode) async {
    await _box?.put(_currencyKey, currencyCode);
    state = state.copyWith(currencyCode: currencyCode);
  }

  Future<void> setBiometrics(bool enabled) async {
    await _box?.put(_biometricsKey, enabled);
    state = state.copyWith(biometricsEnabled: enabled);
  }

  Future<void> setLanguage(String language) async {
    await _box?.put(_languageKey, language);
    state = state.copyWith(language: language);
  }

  Future<void> setUserName(String userName) async {
    await _box?.put(_userNameKey, userName);
    state = state.copyWith(userName: userName);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

final currencyCodeProvider = Provider<String>((ref) {
  return ref.watch(settingsProvider).currencyCode;
});
