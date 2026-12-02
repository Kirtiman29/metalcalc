import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';

/// Technical numeric input field with integrated unit pill matching Stitch UI.
class DimensionInputField extends StatefulWidget {
  const DimensionInputField({
    required this.label,
    required this.value,
    required this.unitLabel,
    required this.onChanged,
    this.hintLabel,
    this.icon = Icons.straighten,
    this.fieldKey,
    super.key,
  });

  final String label;
  final String value;
  final String unitLabel;
  final ValueChanged<String> onChanged;
  final String? hintLabel;
  final IconData icon;
  final Key? fieldKey;

  @override
  State<DimensionInputField> createState() => _DimensionInputFieldState();
}

class _DimensionInputFieldState extends State<DimensionInputField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant DimensionInputField oldWidget) {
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
            Flexible(
              child: Text(
                widget.label,
                style: AppTextStyles.labelMd(scheme.onSurface).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (widget.hintLabel != null)
              Text(
                widget.hintLabel!,
                style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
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
                child: Icon(widget.icon, size: 18, color: scheme.secondary),
              ),
              Expanded(
                child: TextField(
                  key: widget.fieldKey,
                  controller: _controller,
                  onChanged: widget.onChanged,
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainer,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(AppTheme.radiusDefault),
                    bottomRight: Radius.circular(AppTheme.radiusDefault),
                  ),
                ),
                child: Text(
                  widget.unitLabel,
                  style: AppTextStyles.labelMd(scheme.onSurfaceVariant).copyWith(
                    fontWeight: FontWeight.w600,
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
