/// Application-wide constants for MetalCalc metrology core.
abstract final class AppConstants {
  static const String appName = 'MetalCalc';
  static const String appLogoAsset = 'assets/images/app_logo.png';
  static const String coreVersion = 'v2.4.1';
  static const String offlineTag = 'OFFLINE READY';
  static const String metrologySubtitle = 'Industrial Metrology';

  // SharedPreferences keys
  static const String prefThemeMode = 'theme_mode';
  static const String prefUnitSystem = 'unit_system';
  static const String prefDecimalPrecision = 'decimal_precision';
  static const String prefCurrencyCode = 'currency_code';
  static const String prefDefaultTaxPercent = 'default_tax_percent';
  static const String prefOnboardingComplete = 'onboarding_complete';

  // Default values
  static const String defaultCurrency = 'USD';
  static const int defaultPrecision = 2;
  static const double defaultTaxPercent = 18.0;
}
