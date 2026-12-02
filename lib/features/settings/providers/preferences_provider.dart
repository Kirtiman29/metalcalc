import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/datasources/preferences_datasource.dart';
import '../../calculator/providers/calculator_provider.dart';
import '../../materials/providers/materials_provider.dart';
import '../theme_controller.dart';

/// Injected [SharedPreferences] instance (overridden in `main.dart`).
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

/// Keys used in [PreferencesDatasource].
abstract final class PreferenceKeys {
  static const String onboardingCompleted = 'onboarding_completed';
  static const String defaultDimensionUnit = 'default_dimension_unit';
  static const String defaultLengthUnit = 'default_length_unit';
  static const String defaultWeightUnit = 'default_weight_unit';
  static const String defaultDensityUnit = 'default_density_unit';
  static const String decimalPrecision = 'decimal_precision';
  static const String showDualUnits = 'show_dual_units';
  static const String defaultMaterialId = 'default_material_id';
  static const String defaultCurrencyCode = 'default_currency_code';
  static const String defaultTaxPercent = 'default_tax_percent';
  static const String defaultQuantity = 'default_quantity';
  static const String themeMode = 'theme_mode';
  static const String recentSearches = 'recent_searches';

  // Company Profile & Report Configuration
  static const String companyName = 'company_name';
  static const String companyGstin = 'company_gstin';
  static const String companyPhone = 'company_phone';
  static const String companyEmail = 'company_email';
  static const String companyAddress = 'company_address';

  static const String reportIncludeCompanyDetails =
      'report_include_company_details';
  static const String reportIncludeFormula = 'report_include_formula';
  static const String reportIncludeDimensions = 'report_include_dimensions';
  static const String reportIncludeMaterialDetails =
      'report_include_material_details';
  static const String reportIncludeGst = 'report_include_gst';
  static const String reportIncludeNotes = 'report_include_notes';
  static const String reportLayout = 'report_layout';
}

enum ReportPdfLayout {
  detailed('Detailed Engineering', 'Full dimensions, density & derivation'),
  compact('Compact Schedule', 'Dense tabular schedule for shop floor'),
  quotation('Commercial Quote', 'Emphasizes rates, GST & grand total');

  const ReportPdfLayout(this.label, this.description);
  final String label;
  final String description;
}

enum UnitSystemPreset {
  metric('Metric (SI)', 'mm • m • kg • kg/m³'),
  imperial('Imperial (US)', 'in • ft • lb • lb/in³'),
  hybrid('Hybrid Industrial', 'mm • ft • kg • kg/m³');

  const UnitSystemPreset(this.label, this.summary);
  final String label;
  final String summary;
}

class AppPreferencesState {
  const AppPreferencesState({
    this.onboardingCompleted = false,
    this.defaultDimensionUnit = LengthUnit.mm,
    this.defaultLengthUnit = LengthUnit.m,
    this.defaultWeightUnit = WeightUnit.kg,
    this.defaultDensityUnit = DensityUnit.kgPerM3,
    this.decimalPrecision = 2,
    this.showDualUnits = false,
    this.defaultMaterialId = 'mild-steel-a36',
    this.defaultCurrencyCode = 'INR',
    this.defaultTaxPercent = 18.0,
    this.defaultQuantity = 1,
    this.recentSearches = const [
      'Round Pipe',
      'SS 304',
      'ISMB 200',
      'Aluminium 6061',
    ],
    this.companyName = '',
    this.companyGstin = '',
    this.companyPhone = '',
    this.companyEmail = '',
    this.companyAddress = '',
    this.reportIncludeCompanyDetails = true,
    this.reportIncludeFormula = true,
    this.reportIncludeDimensions = true,
    this.reportIncludeMaterialDetails = true,
    this.reportIncludeGst = true,
    this.reportIncludeNotes = true,
    this.reportLayout = ReportPdfLayout.detailed,
  });

  final bool onboardingCompleted;
  final LengthUnit defaultDimensionUnit;
  final LengthUnit defaultLengthUnit;
  final WeightUnit defaultWeightUnit;
  final DensityUnit defaultDensityUnit;
  final int decimalPrecision;
  final bool showDualUnits;
  final String defaultMaterialId;
  final String defaultCurrencyCode;
  final double defaultTaxPercent;
  final int defaultQuantity;
  final List<String> recentSearches;
  final String companyName;
  final String companyGstin;
  final String companyPhone;
  final String companyEmail;
  final String companyAddress;
  final bool reportIncludeCompanyDetails;
  final bool reportIncludeFormula;
  final bool reportIncludeDimensions;
  final bool reportIncludeMaterialDetails;
  final bool reportIncludeGst;
  final bool reportIncludeNotes;
  final ReportPdfLayout reportLayout;

  bool get isMetricDefault => defaultDimensionUnit == LengthUnit.mm;

  UnitSystemPreset get activePreset {
    if (defaultDimensionUnit == LengthUnit.mm &&
        defaultLengthUnit == LengthUnit.m &&
        defaultWeightUnit == WeightUnit.kg) {
      return UnitSystemPreset.metric;
    }
    if (defaultDimensionUnit == LengthUnit.inch &&
        defaultLengthUnit == LengthUnit.ft &&
        defaultWeightUnit == WeightUnit.lb) {
      return UnitSystemPreset.imperial;
    }
    return UnitSystemPreset.hybrid;
  }

  String get currencySymbol => switch (defaultCurrencyCode) {
        'USD' => r'$',
        'EUR' => '€',
        'GBP' => '£',
        _ => '₹',
      };

  AppPreferencesState copyWith({
    bool? onboardingCompleted,
    LengthUnit? defaultDimensionUnit,
    LengthUnit? defaultLengthUnit,
    WeightUnit? defaultWeightUnit,
    DensityUnit? defaultDensityUnit,
    int? decimalPrecision,
    bool? showDualUnits,
    String? defaultMaterialId,
    String? defaultCurrencyCode,
    double? defaultTaxPercent,
    int? defaultQuantity,
    List<String>? recentSearches,
    String? companyName,
    String? companyGstin,
    String? companyPhone,
    String? companyEmail,
    String? companyAddress,
    bool? reportIncludeCompanyDetails,
    bool? reportIncludeFormula,
    bool? reportIncludeDimensions,
    bool? reportIncludeMaterialDetails,
    bool? reportIncludeGst,
    bool? reportIncludeNotes,
    ReportPdfLayout? reportLayout,
  }) {
    return AppPreferencesState(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      defaultDimensionUnit: defaultDimensionUnit ?? this.defaultDimensionUnit,
      defaultLengthUnit: defaultLengthUnit ?? this.defaultLengthUnit,
      defaultWeightUnit: defaultWeightUnit ?? this.defaultWeightUnit,
      defaultDensityUnit: defaultDensityUnit ?? this.defaultDensityUnit,
      decimalPrecision: decimalPrecision ?? this.decimalPrecision,
      showDualUnits: showDualUnits ?? this.showDualUnits,
      defaultMaterialId: defaultMaterialId ?? this.defaultMaterialId,
      defaultCurrencyCode: defaultCurrencyCode ?? this.defaultCurrencyCode,
      defaultTaxPercent: defaultTaxPercent ?? this.defaultTaxPercent,
      defaultQuantity: defaultQuantity ?? this.defaultQuantity,
      recentSearches: recentSearches ?? this.recentSearches,
      companyName: companyName ?? this.companyName,
      companyGstin: companyGstin ?? this.companyGstin,
      companyPhone: companyPhone ?? this.companyPhone,
      companyEmail: companyEmail ?? this.companyEmail,
      companyAddress: companyAddress ?? this.companyAddress,
      reportIncludeCompanyDetails:
          reportIncludeCompanyDetails ?? this.reportIncludeCompanyDetails,
      reportIncludeFormula: reportIncludeFormula ?? this.reportIncludeFormula,
      reportIncludeDimensions:
          reportIncludeDimensions ?? this.reportIncludeDimensions,
      reportIncludeMaterialDetails:
          reportIncludeMaterialDetails ?? this.reportIncludeMaterialDetails,
      reportIncludeGst: reportIncludeGst ?? this.reportIncludeGst,
      reportIncludeNotes: reportIncludeNotes ?? this.reportIncludeNotes,
      reportLayout: reportLayout ?? this.reportLayout,
    );
  }
}

class AppPreferencesNotifier extends Notifier<AppPreferencesState> {
  PreferencesDatasource? get _ds {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs != null ? PreferencesDatasource(prefs) : null;
  }

  void _syncFormatterGlobals(AppPreferencesState next) {
    AppFormatters.defaultDecimals = next.decimalPrecision;
    AppFormatters.defaultCurrencySymbol = next.currencySymbol;
  }

  @override
  AppPreferencesState build() {
    final ds = _ds;
    if (ds == null) {
      const defaults = AppPreferencesState();
      _syncFormatterGlobals(defaults);
      return defaults;
    }

    final completed = ds.getBool(PreferenceKeys.onboardingCompleted) ?? false;
    final dimName = ds.getString(PreferenceKeys.defaultDimensionUnit);
    final lenName = ds.getString(PreferenceKeys.defaultLengthUnit);
    final wtName = ds.getString(PreferenceKeys.defaultWeightUnit);
    final densityName = ds.getString(PreferenceKeys.defaultDensityUnit);
    final precision = (ds.getInt(PreferenceKeys.decimalPrecision) ?? 2).clamp(0, 3);
    final dualUnits = ds.getBool(PreferenceKeys.showDualUnits) ?? false;
    final matId =
        ds.getString(PreferenceKeys.defaultMaterialId) ?? 'mild-steel-a36';
    final currency = ds.getString(PreferenceKeys.defaultCurrencyCode) ?? 'INR';
    final tax = ds.getDouble(PreferenceKeys.defaultTaxPercent) ?? 18.0;
    final qty = (ds.getInt(PreferenceKeys.defaultQuantity) ?? 1).clamp(1, 9999);
    final rawSearches = ds.getString(PreferenceKeys.recentSearches);
    final companyName = ds.getString(PreferenceKeys.companyName) ?? '';
    final companyGstin = ds.getString(PreferenceKeys.companyGstin) ?? '';
    final companyPhone = ds.getString(PreferenceKeys.companyPhone) ?? '';
    final companyEmail = ds.getString(PreferenceKeys.companyEmail) ?? '';
    final companyAddress = ds.getString(PreferenceKeys.companyAddress) ?? '';
    final includeCompany =
        ds.getBool(PreferenceKeys.reportIncludeCompanyDetails) ?? true;
    final includeFormula =
        ds.getBool(PreferenceKeys.reportIncludeFormula) ?? true;
    final includeDimensions =
        ds.getBool(PreferenceKeys.reportIncludeDimensions) ?? true;
    final includeMaterial =
        ds.getBool(PreferenceKeys.reportIncludeMaterialDetails) ?? true;
    final includeGst = ds.getBool(PreferenceKeys.reportIncludeGst) ?? true;
    final includeNotes = ds.getBool(PreferenceKeys.reportIncludeNotes) ?? true;
    final layoutName = ds.getString(PreferenceKeys.reportLayout);

    final loaded = AppPreferencesState(
      onboardingCompleted: completed,
      defaultDimensionUnit: LengthUnit.values.firstWhere(
        (u) => u.name == dimName,
        orElse: () => LengthUnit.mm,
      ),
      defaultLengthUnit: LengthUnit.values.firstWhere(
        (u) => u.name == lenName,
        orElse: () => LengthUnit.m,
      ),
      defaultWeightUnit: WeightUnit.values.firstWhere(
        (u) => u.name == wtName,
        orElse: () => WeightUnit.kg,
      ),
      defaultDensityUnit: DensityUnit.values.firstWhere(
        (u) => u.name == densityName,
        orElse: () => DensityUnit.kgPerM3,
      ),
      decimalPrecision: precision,
      showDualUnits: dualUnits,
      defaultMaterialId: matId,
      defaultCurrencyCode: currency,
      defaultTaxPercent: tax,
      defaultQuantity: qty,
      recentSearches: rawSearches == null || rawSearches.trim().isEmpty
          ? const ['Round Pipe', 'SS 304', 'ISMB 200', 'Aluminium 6061']
          : rawSearches
              .split('|')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
      companyName: companyName,
      companyGstin: companyGstin,
      companyPhone: companyPhone,
      companyEmail: companyEmail,
      companyAddress: companyAddress,
      reportIncludeCompanyDetails: includeCompany,
      reportIncludeFormula: includeFormula,
      reportIncludeDimensions: includeDimensions,
      reportIncludeMaterialDetails: includeMaterial,
      reportIncludeGst: includeGst,
      reportIncludeNotes: includeNotes,
      reportLayout: ReportPdfLayout.values.firstWhere(
        (l) => l.name == layoutName,
        orElse: () => ReportPdfLayout.detailed,
      ),
    );
    _syncFormatterGlobals(loaded);
    return loaded;
  }

  Future<void> completeOnboarding({
    required bool useMetric,
    required ThemeMode themeMode,
    required String defaultMaterialId,
  }) async {
    await applyPreset(
      useMetric ? UnitSystemPreset.metric : UnitSystemPreset.imperial,
    );
    await setDefaultMaterialId(defaultMaterialId);
    ref.read(themeModeProvider.notifier).setThemeMode(themeMode);

    state = state.copyWith(onboardingCompleted: true);
    await _ds?.setBool(PreferenceKeys.onboardingCompleted, true);
  }

  Future<void> applyPreset(UnitSystemPreset preset) async {
    final (dimUnit, lenUnit, wtUnit, densityUnit) = switch (preset) {
      UnitSystemPreset.metric => (
          LengthUnit.mm,
          LengthUnit.m,
          WeightUnit.kg,
          DensityUnit.kgPerM3,
        ),
      UnitSystemPreset.imperial => (
          LengthUnit.inch,
          LengthUnit.ft,
          WeightUnit.lb,
          DensityUnit.lbPerIn3,
        ),
      UnitSystemPreset.hybrid => (
          LengthUnit.mm,
          LengthUnit.ft,
          WeightUnit.kg,
          DensityUnit.kgPerM3,
        ),
    };

    state = state.copyWith(
      defaultDimensionUnit: dimUnit,
      defaultLengthUnit: lenUnit,
      defaultWeightUnit: wtUnit,
      defaultDensityUnit: densityUnit,
    );

    ref.read(calculatorProvider.notifier)
      ..setDimensionUnit(dimUnit)
      ..setLengthUnit(lenUnit);

    final ds = _ds;
    if (ds != null) {
      await ds.setString(PreferenceKeys.defaultDimensionUnit, dimUnit.name);
      await ds.setString(PreferenceKeys.defaultLengthUnit, lenUnit.name);
      await ds.setString(PreferenceKeys.defaultWeightUnit, wtUnit.name);
      await ds.setString(PreferenceKeys.defaultDensityUnit, densityUnit.name);
    }
  }

  Future<void> setDimensionUnit(LengthUnit unit) async {
    state = state.copyWith(defaultDimensionUnit: unit);
    ref.read(calculatorProvider.notifier).setDimensionUnit(unit);
    await _ds?.setString(PreferenceKeys.defaultDimensionUnit, unit.name);
  }

  Future<void> setLengthUnit(LengthUnit unit) async {
    state = state.copyWith(defaultLengthUnit: unit);
    ref.read(calculatorProvider.notifier).setLengthUnit(unit);
    await _ds?.setString(PreferenceKeys.defaultLengthUnit, unit.name);
  }

  Future<void> setWeightUnit(WeightUnit unit) async {
    state = state.copyWith(defaultWeightUnit: unit);
    await _ds?.setString(PreferenceKeys.defaultWeightUnit, unit.name);
  }

  Future<void> setDensityUnit(DensityUnit unit) async {
    state = state.copyWith(defaultDensityUnit: unit);
    await _ds?.setString(PreferenceKeys.defaultDensityUnit, unit.name);
  }

  Future<void> setDecimalPrecision(int decimals) async {
    final safe = decimals.clamp(0, 3);
    state = state.copyWith(decimalPrecision: safe);
    _syncFormatterGlobals(state);
    await _ds?.setInt(PreferenceKeys.decimalPrecision, safe);
  }

  Future<void> setShowDualUnits(bool show) async {
    state = state.copyWith(showDualUnits: show);
    await _ds?.setBool(PreferenceKeys.showDualUnits, show);
  }

  Future<void> setCurrencyCode(String code) async {
    state = state.copyWith(defaultCurrencyCode: code);
    _syncFormatterGlobals(state);
    await _ds?.setString(PreferenceKeys.defaultCurrencyCode, code);
  }

  Future<void> setDefaultTaxPercent(double taxPercent) async {
    state = state.copyWith(defaultTaxPercent: taxPercent);
    ref.read(calculatorProvider.notifier).setTaxPercent(taxPercent);
    await _ds?.setDouble(PreferenceKeys.defaultTaxPercent, taxPercent);
  }

  Future<void> setDefaultMaterialId(String materialId) async {
    state = state.copyWith(defaultMaterialId: materialId);
    ref.read(selectedMaterialIdProvider.notifier).select(materialId);
    await _ds?.setString(PreferenceKeys.defaultMaterialId, materialId);
  }

  Future<void> setDefaultQuantity(int quantity) async {
    final safe = quantity.clamp(1, 9999);
    state = state.copyWith(defaultQuantity: safe);
    ref.read(calculatorProvider.notifier).setQuantity(safe);
    await _ds?.setInt(PreferenceKeys.defaultQuantity, safe);
  }

  Future<void> resetUnitsToMetric() async {
    await applyPreset(UnitSystemPreset.metric);
    await setDecimalPrecision(2);
    await setShowDualUnits(false);
  }

  Future<void> addRecentSearch(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;
    final updated = [
      clean,
      ...state.recentSearches.where(
        (item) => item.toLowerCase() != clean.toLowerCase(),
      ),
    ].take(8).toList();
    state = state.copyWith(recentSearches: updated);
    await _ds?.setString(PreferenceKeys.recentSearches, updated.join('|'));
  }

  Future<void> removeRecentSearch(String query) async {
    final updated = state.recentSearches
        .where((item) => item.toLowerCase() != query.toLowerCase())
        .toList();
    state = state.copyWith(recentSearches: updated);
    await _ds?.setString(PreferenceKeys.recentSearches, updated.join('|'));
  }

  Future<void> clearRecentSearches() async {
    state = state.copyWith(recentSearches: const []);
    await _ds?.setString(PreferenceKeys.recentSearches, '');
  }

  Future<void> saveCompanyProfile({
    required String companyName,
    required String companyGstin,
    required String companyPhone,
    required String companyEmail,
    required String companyAddress,
  }) async {
    final name = companyName.trim();
    final gstin = companyGstin.trim().toUpperCase();
    final phone = companyPhone.trim();
    final email = companyEmail.trim();
    final address = companyAddress.trim();

    state = state.copyWith(
      companyName: name,
      companyGstin: gstin,
      companyPhone: phone,
      companyEmail: email,
      companyAddress: address,
    );

    final ds = _ds;
    if (ds != null) {
      await ds.setString(PreferenceKeys.companyName, name);
      await ds.setString(PreferenceKeys.companyGstin, gstin);
      await ds.setString(PreferenceKeys.companyPhone, phone);
      await ds.setString(PreferenceKeys.companyEmail, email);
      await ds.setString(PreferenceKeys.companyAddress, address);
    }
  }

  Future<void> updateReportConfig({
    bool? includeCompanyDetails,
    bool? includeFormula,
    bool? includeDimensions,
    bool? includeMaterialDetails,
    bool? includeGst,
    bool? includeNotes,
    ReportPdfLayout? layout,
  }) async {
    state = state.copyWith(
      reportIncludeCompanyDetails: includeCompanyDetails,
      reportIncludeFormula: includeFormula,
      reportIncludeDimensions: includeDimensions,
      reportIncludeMaterialDetails: includeMaterialDetails,
      reportIncludeGst: includeGst,
      reportIncludeNotes: includeNotes,
      reportLayout: layout,
    );

    final ds = _ds;
    if (ds != null) {
      if (includeCompanyDetails != null) {
        await ds.setBool(
          PreferenceKeys.reportIncludeCompanyDetails,
          includeCompanyDetails,
        );
      }
      if (includeFormula != null) {
        await ds.setBool(PreferenceKeys.reportIncludeFormula, includeFormula);
      }
      if (includeDimensions != null) {
        await ds.setBool(
          PreferenceKeys.reportIncludeDimensions,
          includeDimensions,
        );
      }
      if (includeMaterialDetails != null) {
        await ds.setBool(
          PreferenceKeys.reportIncludeMaterialDetails,
          includeMaterialDetails,
        );
      }
      if (includeGst != null) {
        await ds.setBool(PreferenceKeys.reportIncludeGst, includeGst);
      }
      if (includeNotes != null) {
        await ds.setBool(PreferenceKeys.reportIncludeNotes, includeNotes);
      }
      if (layout != null) {
        await ds.setString(PreferenceKeys.reportLayout, layout.name);
      }
    }
  }
}

final appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferencesState>(
  AppPreferencesNotifier.new,
);
