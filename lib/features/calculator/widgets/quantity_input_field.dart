import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Pieces quantity stepper matching Stitch UI's batch multiplier control.
class QuantityInputField extends StatelessWidget {
  const QuantityInputField({
    required this.quantity,
    required this.onChanged,
    super.key,
  });

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pieces Quantity',
                style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Batch multiplier',
                style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepButton(
                key: const ValueKey('qty-minus'),
                icon: Icons.remove,
                onTap: quantity > 1 ? () => onChanged(quantity - 1) : null,
              ),
              SizedBox(
                width: 48,
                child: Text(
                  '$quantity',
                  key: const ValueKey('qty-value'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.numericTable(scheme.onSurface).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StepButton(
                key: const ValueKey('qty-plus'),
                icon: Icons.add,
                onTap: () => onChanged(quantity + 1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Material(
      color: metrology.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            icon,
            size: 18,
            color: onTap == null ? scheme.outline : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
