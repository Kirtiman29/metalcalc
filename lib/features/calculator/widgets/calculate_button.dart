import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Bottom action row with a utility Clear button and primary Calculate CTA.
class CalculateButtonBar extends StatelessWidget {
  const CalculateButtonBar({
    required this.onCalculate,
    required this.onClear,
    super.key,
  });

  final VoidCallback onCalculate;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Row(
      children: [
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            key: const ValueKey('btn-clear'),
            onPressed: onClear,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(104, 50),
              backgroundColor: metrology.surfaceContainerHighest,
              foregroundColor: scheme.onSurface,
              side: BorderSide(color: metrology.calibratedBorder),
            ),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Clear'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              key: const ValueKey('btn-calculate'),
              onPressed: onCalculate,
              icon: const Text('Calculate Weight'),
              label: const Icon(Icons.arrow_forward, size: 18),
            ),
          ),
        ),
      ],
    );
  }
}
