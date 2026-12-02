import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_logo_mark.dart';
import '../../core/widgets/metrology_badge.dart';

/// Branded launch splash screen displaying the MetalCalc emblem and tagline
/// before transitioning to Onboarding or Home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    required this.nextRoute,
    this.duration = const Duration(milliseconds: 900),
    super.key,
  });

  final String nextRoute;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
      ),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateNext();
      }
    });
    _controller.forward();
  }

  void _navigateNext() {
    if (_navigated || !mounted) return;
    _navigated = true;
    context.go(widget.nextRoute);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _navigateNext,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 48).clamp(0.0, 2000.0),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: 12),
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: ScaleTransition(
                          scale: _scaleAnimation,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(32),
                                  boxShadow: [
                                    BoxShadow(
                                      color: scheme.primary
                                          .withValues(alpha: 0.14),
                                      blurRadius: 28,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: const AppLogoMark(
                                  size: 132,
                                  borderRadius: 28,
                                ),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                AppConstants.appName,
                                style: AppTextStyles.headlineLg(
                                  scheme.onSurface,
                                ).copyWith(letterSpacing: -0.5),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Calculate Smart. Work Better.',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyLg(
                                  scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 14),
                              MetrologyStatusPill(
                                label:
                                    'METROLOGY CORE ${AppConstants.coreVersion}',
                                icon: Icons.verified_outlined,
                                foregroundColor: scheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 180,
                            child: AnimatedBuilder(
                              animation: _controller,
                              builder: (context, _) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: _controller.value,
                                    minHeight: 4,
                                    backgroundColor:
                                        metrology.surfaceContainerHigh,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '20 Profiles • 20+ Alloys • IS 808 Standards',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.labelSm(
                              scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
