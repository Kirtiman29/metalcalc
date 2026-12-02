import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_logo_mark.dart';
import '../../core/widgets/metrology_badge.dart';
import '../settings/providers/preferences_provider.dart';

/// 3-step onboarding and initial metrology preferences flow.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  bool _useMetric = true;
  ThemeMode _themeMode = ThemeMode.light;
  String _defaultMaterialId = 'mild-steel-a36';

  static const _starterAlloys = [
    (id: 'mild-steel-a36', label: 'Mild Steel (7,850)'),
    (id: 'ss-304', label: 'SS 304 (7,930)'),
    (id: 'ss-316', label: 'SS 316 (8,000)'),
    (id: 'alum-6061-t6', label: 'Al 6061-T6 (2,700)'),
    (id: 'brass-c36000', label: 'Brass (8,500)'),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await ref.read(appPreferencesProvider.notifier).completeOnboarding(
          useMetric: _useMetric,
          themeMode: _themeMode,
          defaultMaterialId: _defaultMaterialId,
        );
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  void _nextOrFinish() {
    if (_pageIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MetalCalc Setup'),
        actions: [
          TextButton(
            key: const Key('btn-skip-onboarding'),
            onPressed: _finishOnboarding,
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                children: [
                  _IntroSlide(
                    icon: Icons.architecture,
                    useAppLogo: true,
                    badge: 'STEP 1 • OFFLINE METROLOGY',
                    title: '20 Precision Metal Profiles',
                    description:
                        'Calculate exact theoretical weights for bars, pipes, tubes, sheets, plates, angles, beams, rebar, rings, and custom sections without internet.',
                    highlights: const [
                      'SI-calibrated mm / m / kg / kg/m³ engine',
                      'Interactive formula & area step-by-step breakdown',
                      'Zero-network reliability on shop floors & sites',
                    ],
                  ),
                  _IntroSlide(
                    icon: Icons.table_chart_outlined,
                    badge: 'STEP 2 • STANDARDS & REPORTS',
                    title: 'IS 808 Tables, GST & A4 PDFs',
                    description:
                        'Access 20+ industrial alloys, custom density vaults, published ISMB/ISHB/ISMC/ISA tables, INR pricing with CGST/SGST/IGST, and exportable A4 PDF schedules.',
                    highlights: const [
                      '20 built-in alloys + unlimited custom materials',
                      'Length, Quantity & Price/GST calculators',
                      'Vector A4 PDF quotation & weight sheets',
                    ],
                  ),
                  _PreferencesSlide(
                    useMetric: _useMetric,
                    themeMode: _themeMode,
                    defaultMaterialId: _defaultMaterialId,
                    alloys: _starterAlloys,
                    onMetricChanged: (v) => setState(() => _useMetric = v),
                    onThemeChanged: (m) => setState(() => _themeMode = m),
                    onMaterialChanged: (id) =>
                        setState(() => _defaultMaterialId = id),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final active = i == _pageIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? scheme.primary
                              : metrology.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    key: const Key('btn-onboarding-primary'),
                    onPressed: _nextOrFinish,
                    icon: Icon(
                      _pageIndex == 2
                          ? Icons.check_circle_outline
                          : Icons.arrow_forward,
                    ),
                    label: Text(
                      _pageIndex == 2 ? 'Go to Dashboard' : 'Continue',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroSlide extends StatelessWidget {
  const _IntroSlide({
    required this.icon,
    required this.badge,
    required this.title,
    required this.description,
    required this.highlights,
    this.useAppLogo = false,
  });

  final IconData icon;
  final bool useAppLogo;
  final String badge;
  final String title;
  final String description;
  final List<String> highlights;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (useAppLogo)
            const AppLogoMark(size: 76, borderRadius: 18)
          else
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: metrology.primaryFixed,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, size: 36, color: scheme.primary),
            ),
          const SizedBox(height: 18),
          MetrologyStatusPill(label: badge, foregroundColor: scheme.tertiary),
          const SizedBox(height: 10),
          Text(title, style: AppTextStyles.headlineMd(scheme.onSurface)),
          const SizedBox(height: 10),
          Text(
            description,
            style: AppTextStyles.bodyMd(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              children: highlights.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 18,
                        color: scheme.tertiary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item,
                          style: AppTextStyles.bodyMd(scheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferencesSlide extends StatelessWidget {
  const _PreferencesSlide({
    required this.useMetric,
    required this.themeMode,
    required this.defaultMaterialId,
    required this.alloys,
    required this.onMetricChanged,
    required this.onThemeChanged,
    required this.onMaterialChanged,
  });

  final bool useMetric;
  final ThemeMode themeMode;
  final String defaultMaterialId;
  final List<({String id, String label})> alloys;
  final ValueChanged<bool> onMetricChanged;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<String> onMaterialChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetrologyStatusPill(
            label: 'STEP 3 • INITIAL PREFERENCES',
            foregroundColor: scheme.primary,
          ),
          const SizedBox(height: 10),
          Text(
            'Configure Shop Defaults',
            style: AppTextStyles.headlineMd(scheme.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            'You can adjust units, theme, and materials anytime in Settings.',
            style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Measurement Unit System',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        label: Text('Metric (mm / m / kg)'),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Text('Imperial (in / ft / lb)'),
                      ),
                    ],
                    selected: {useMetric},
                    onSelectionChanged: (sel) => onMetricChanged(sel.first),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Interface Contrast Theme',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (sel) => onThemeChanged(sel.first),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Default Material',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: alloys.map((alloy) {
                    return ChoiceChip(
                      label: Text(alloy.label),
                      selected: defaultMaterialId == alloy.id,
                      onSelected: (_) => onMaterialChanged(alloy.id),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
