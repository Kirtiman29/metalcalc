import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/metrology_badge.dart';

/// Reusable Stitch-styled scaffold/view for feature module placeholders during
/// initial project setup.
class FeatureModulePlaceholder extends StatelessWidget {
  const FeatureModulePlaceholder({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.badge = 'MODULE READY',
    this.quickActions = const [],
    this.showAppBar = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String badge;
  final List<({String label, VoidCallback onTap})> quickActions;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: metrology.primaryFixed,
                  borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
                ),
                child: Icon(icon, color: scheme.primary, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MetrologyStatusPill(label: badge),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: AppTextStyles.headlineSm(scheme.onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (quickActions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'AVAILABLE ROUTES',
            style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: quickActions
                .map(
                  (action) => ActionChip(
                    label: Text(action.label),
                    avatar: Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: scheme.primary,
                    ),
                    onPressed: action.onTap,
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );

    if (!showAppBar) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: body,
    );
  }
}
