import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';
import 'package:metalcalc/core/constants/app_constants.dart';
import 'package:metalcalc/core/theme/app_theme.dart';
import 'package:metalcalc/core/widgets/app_logo_mark.dart';
import 'package:metalcalc/features/onboarding/splash_screen.dart';
import 'package:metalcalc/features/settings/providers/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'Splash screen renders branding and routes first-time user to onboarding',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PreferenceKeys.onboardingCompleted: false,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MetalCalcApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(AppLogoMark), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Calculate Smart. Work Better.'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('20 Precision Metal Profiles'), findsOneWidget);
  });

  testWidgets(
      'Splash screen routes returning user to home and supports tap-to-skip',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PreferenceKeys.onboardingCompleted: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MetalCalcApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.tap(find.byType(SplashScreen));
    await tester.pumpAndSettle();

    expect(find.text('Precision Metal & Price Estimation'), findsOneWidget);
  });

  testWidgets('Splash screen has no overflow on small portrait and landscape',
      (tester) async {
    final errors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add(details);
    };
    addTearDown(() {
      FlutterError.onError = previousOnError;
    });

    Future<void> checkViewport(Size size, ThemeData theme) async {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const SplashScreen(nextRoute: '/home'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(AppLogoMark), findsOneWidget);
      expect(find.text(AppConstants.appName), findsOneWidget);
    }

    await checkViewport(const Size(320, 568), AppTheme.lightTheme);
    await checkViewport(const Size(667, 375), AppTheme.darkTheme);
    await tester.binding.setSurfaceSize(null);

    expect(errors, isEmpty);
  });
}
