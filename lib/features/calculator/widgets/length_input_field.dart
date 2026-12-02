import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/theme/app_theme.dart';

/// Length input field with integrated unit selector (`m`, `ft`, `mm`).
class LengthInputField extends StatefulWidget {
  const LengthInputField({
    required this.value,
    required this.unit,
    required this.onValueChanged,
    required this.onUnitChanged,
    super.key,
  });

  final String value;
  final LengthUnit unit;
  final ValueChanged<String> onValueChanged;
  final ValueChanged<LengthUnit> onUnitChanged;

  @override
  State<LengthInputField> createState() => _LengthInputFieldState();
}

class _LengthInputFieldState extends State<LengthInputField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant LengthInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Length (L)',
                style: AppTextStyles.labelMd(scheme.onSurface).copyWith(
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Cut or Standard Stock',
                style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: 50),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 6),
                child: Icon(Icons.straighten, size: 18, color: scheme.secondary),
              ),
              Expanded(
                child: TextField(
                  key: const ValueKey('input-length'),
                  controller: _controller,
                  onChanged: widget.onValueChanged,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  style: AppTextStyles.numericTable(scheme.onSurface).copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: '0.0',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainer,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(AppTheme.radiusDefault),
                    bottomRight: Radius.circular(AppTheme.radiusDefault),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<LengthUnit>(
                    value: widget.unit,
                    onChanged: (u) {
                      if (u != null) widget.onUnitChanged(u);
                    },
                    style: AppTextStyles.labelMd(scheme.onSurface).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    items: const [
                      DropdownMenuItem(value: LengthUnit.m, child: Text('meters (m)')),
                      DropdownMenuItem(value: LengthUnit.ft, child: Text('feet (ft)')),
                      DropdownMenuItem(value: LengthUnit.mm, child: Text('mm')),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
