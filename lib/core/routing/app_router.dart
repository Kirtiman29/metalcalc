import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/batch_calculator/batch_calculator_screen.dart';
import '../../features/batch_calculator/screens/batch_detail_screen.dart';
import '../../features/calculator/calculator_screen.dart';
import '../../features/calculator/screens/calculation_breakdown_screen.dart';
import '../../features/calculator/screens/calculation_result_screen.dart';
import '../../features/calculator/screens/quantity_calculator_screen.dart';
import '../../features/calculator/screens/unit_converter_screen.dart';
import '../../features/help/help_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/materials/materials_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/reports/screens/company_profile_screen.dart';
import '../../features/reports/screens/report_config_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/settings/providers/preferences_provider.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shapes/shapes_screen.dart';
import '../../features/standard_sections/standard_sections_screen.dart';
import '../../shared/widgets/app_shell_scaffold.dart';

/// Named route paths aligned with the Stitch UI screens.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String calculate = '/calculate';
  static const String history = '/history';
  static const String reports = '/reports';
  static const String settings = '/settings';

  static const String search = '/search';
  static const String categories = '/categories';
  static const String shapes = '/shapes';

  static const String calculatorLength = '/calculator/length';
  static const String calculatorPrice = '/calculator/price';
  static const String calculatorQuantity = '/calculator/quantity';
  static const String unitConverter = '/unit-converter';
  static const String calculatorResult = '/calculator/result';
  static const String calculatorBreakdown = '/calculator/breakdown';

  static const String materials = '/materials';
  static const String materialSelector = '/materials/selector';
  static const String materialAdd = '/materials/add';
  static const String materialDetail = '/materials/:id';

  static const String standardSections = '/standard-sections';
  static const String batchCalculator = '/batch-calculator';
  static const String batchDetail = '/batch-calculator/:id';
  static String batchDetailPath(String id) => '/batch-calculator/$id';

  static const String historyFilters = '/history/filters';
  static const String historyDetail = '/history/:id';
  static const String reportPreview = '/reports/preview';
  static const String companyProfile = '/reports/company-profile';
  static const String reportConfig = '/reports/config';

  static const String settingsUnits = '/settings/units';
  static const String settingsAppearance = '/settings/appearance';
  static const String settingsData = '/settings/data';
  static const String help = '/help';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final goRouterProvider = Provider<GoRouter>((ref) {
  final prefs = ref.read(sharedPreferencesProvider);
  final showOnboarding =
      prefs != null && (prefs.getBool(PreferenceKeys.onboardingCompleted) != true);
  final postSplashRoute = showOnboarding ? AppRoutes.onboarding : AppRoutes.home;

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => SplashScreen(nextRoute: postSplashRoute),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calculate,
                builder: (context, state) => CalculatorScreen(
                  initialShapeName: state.uri.queryParameters['shape'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                builder: (context, state) => const ReportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.search,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.categories,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ShapesScreen(showCategoriesOnly: true),
      ),
      GoRoute(
        path: AppRoutes.shapes,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ShapesScreen(),
      ),
      GoRoute(
        path: AppRoutes.calculatorLength,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const CalculatorScreen(mode: CalculatorMode.length),
      ),
      GoRoute(
        path: AppRoutes.calculatorPrice,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const CalculatorScreen(mode: CalculatorMode.price),
      ),
      GoRoute(
        path: AppRoutes.calculatorQuantity,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const QuantityCalculatorScreen(),
      ),
      GoRoute(
        path: AppRoutes.unitConverter,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const UnitConverterScreen(),
      ),
      GoRoute(
        path: AppRoutes.calculatorResult,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CalculationResultScreen(),
      ),
      GoRoute(
        path: AppRoutes.calculatorBreakdown,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CalculationBreakdownScreen(),
      ),
      GoRoute(
        path: AppRoutes.materials,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MaterialsScreen(),
      ),
      GoRoute(
        path: AppRoutes.materialSelector,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const MaterialsScreen(mode: MaterialsViewMode.selector),
      ),
      GoRoute(
        path: AppRoutes.materialAdd,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => MaterialsScreen(
          mode: MaterialsViewMode.addEdit,
          materialId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        path: AppRoutes.materialDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => MaterialsScreen(
          mode: MaterialsViewMode.detail,
          materialId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: AppRoutes.standardSections,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const StandardSectionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.batchCalculator,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BatchCalculatorScreen(),
      ),
      GoRoute(
        path: AppRoutes.batchDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => BatchDetailScreen(
          batchId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.historyFilters,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const HistoryScreen(mode: HistoryViewMode.filters),
      ),
      GoRoute(
        path: AppRoutes.historyDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => HistoryScreen(
          mode: HistoryViewMode.detail,
          calculationId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: AppRoutes.reportPreview,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ReportsScreen(isPreview: true),
      ),
      GoRoute(
        path: AppRoutes.companyProfile,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CompanyProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.reportConfig,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ReportConfigScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsUnits,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const SettingsScreen(mode: SettingsViewMode.unitsPrecision),
      ),
      GoRoute(
        path: AppRoutes.settingsAppearance,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const SettingsScreen(mode: SettingsViewMode.appearanceDefaults),
      ),
      GoRoute(
        path: AppRoutes.settingsData,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const SettingsScreen(mode: SettingsViewMode.dataManagement),
      ),
      GoRoute(
        path: AppRoutes.help,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HelpScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Route Not Found')),
      body: Center(
        child: Text(state.error?.toString() ?? 'Unknown route: ${state.uri}'),
      ),
    ),
  );
});
