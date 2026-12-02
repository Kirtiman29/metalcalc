import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';

enum _ConverterDomain {
  length('Length'),
  weight('Weight'),
  density('Density');

  const _ConverterDomain(this.label);
  final String label;
}

/// Standalone metrology converter for Length, Weight, and Density units.
class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final TextEditingController _inputController = TextEditingController(
    text: '100',
  );

  _ConverterDomain _domain = _ConverterDomain.length;
  LengthUnit _fromLength = LengthUnit.mm;
  LengthUnit _toLength = LengthUnit.inch;
  WeightUnit _fromWeight = WeightUnit.kg;
  WeightUnit _toWeight = WeightUnit.lb;
  DensityUnit _fromDensity = DensityUnit.kgPerM3;
  DensityUnit _toDensity = DensityUnit.gPerCm3;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  double get _inputValue {
    final val = double.tryParse(_inputController.text.trim()) ?? 0.0;
    return val.isFinite ? val : 0.0;
  }

  String _densityLabel(DensityUnit u) => switch (u) {
        DensityUnit.kgPerM3 => 'kg/m³',
        DensityUnit.gPerCm3 => 'g/cm³',
        DensityUnit.lbPerIn3 => 'lb/in³',
      };

  double _convertCurrent() {
    final v = _inputValue;
    return switch (_domain) {
      _ConverterDomain.length => UnitConverter.mmToLength(
          UnitConverter.lengthToMm(v, _fromLength),
          _toLength,
        ),
      _ConverterDomain.weight => UnitConverter.kgToWeight(
          UnitConverter.weightToKg(v, _fromWeight),
          _toWeight,
        ),
      _ConverterDomain.density => UnitConverter.kgPerM3ToDensity(
          UnitConverter.densityToKgPerM3(v, _fromDensity),
          _toDensity,
        ),
    };
  }

  void _swapUnits() {
    setState(() {
      switch (_domain) {
        case _ConverterDomain.length:
          final tmp = _fromLength;
          _fromLength = _toLength;
          _toLength = tmp;
        case _ConverterDomain.weight:
          final tmp = _fromWeight;
          _fromWeight = _toWeight;
          _toWeight = tmp;
        case _ConverterDomain.density:
          final tmp = _fromDensity;
          _fromDensity = _toDensity;
          _toDensity = tmp;
      }
    });
  }

  List<({String unit, double value})> _allEquivalentRows() {
    final v = _inputValue;
    return switch (_domain) {
      _ConverterDomain.length => () {
          final mm = UnitConverter.lengthToMm(v, _fromLength);
          return LengthUnit.values
              .map((u) => (unit: u.name, value: UnitConverter.mmToLength(mm, u)))
              .toList();
        }(),
      _ConverterDomain.weight => () {
          final kg = UnitConverter.weightToKg(v, _fromWeight);
          return WeightUnit.values
              .map((u) => (unit: u.name, value: UnitConverter.kgToWeight(kg, u)))
              .toList();
        }(),
      _ConverterDomain.density => () {
          final kgM3 = UnitConverter.densityToKgPerM3(v, _fromDensity);
          return DensityUnit.values
              .map(
                (u) => (
                  unit: _densityLabel(u),
                  value: UnitConverter.kgPerM3ToDensity(kgM3, u),
                ),
              )
              .toList();
        }(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final converted = _convertCurrent();
    final rows = _allEquivalentRows();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unit Converter'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: MetrologyStatusPill(
                label: 'SI / IMPERIAL',
                foregroundColor: scheme.tertiary,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<_ConverterDomain>(
              segments: _ConverterDomain.values
                  .map((d) => ButtonSegment(value: d, label: Text(d.label)))
                  .toList(),
              selected: {_domain},
              onSelectionChanged: (sel) {
                setState(() {
                  _domain = sel.first;
                  _inputController.text =
                      _domain == _ConverterDomain.density ? '7850' : '100';
                });
              },
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('converter-value-input'),
                  controller: _inputController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  style: AppTextStyles.numericDisplay(scheme.onSurface),
                  decoration: const InputDecoration(
                    labelText: 'Input Value',
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildDropdown(isFrom: true)),
                    IconButton(
                      key: const Key('btn-swap-units'),
                      tooltip: 'Swap Units',
                      onPressed: _swapUnits,
                      icon: const Icon(Icons.swap_horiz),
                    ),
                    Expanded(child: _buildDropdown(isFrom: false)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONVERTED OUTPUT',
                  style: AppTextStyles.labelSm(scheme.onPrimaryContainer),
                ),
                const SizedBox(height: 6),
                Text(
                  AppFormatters.formatNumber(converted, decimals: 4),
                  key: const Key('converter-output-value'),
                  style: AppTextStyles.numericDisplay(scheme.onPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'ALL EQUIVALENT UNITS',
            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              children: rows.map((row) {
                return ListTile(
                  dense: true,
                  title: Text(row.unit.toUpperCase()),
                  trailing: Text(
                    AppFormatters.formatNumber(row.value, decimals: 4),
                    style: AppTextStyles.numericTable(scheme.onSurface),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({required bool isFrom}) {
    return switch (_domain) {
      _ConverterDomain.length => DropdownButtonFormField<LengthUnit>(
          initialValue: isFrom ? _fromLength : _toLength,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: isFrom ? 'From' : 'To',
            isDense: true,
          ),
          items: LengthUnit.values
              .map(
                (u) => DropdownMenuItem(
                  value: u,
                  child: Text(u.name, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            setState(() {
              if (isFrom) {
                _fromLength = v;
              } else {
                _toLength = v;
              }
            });
          },
        ),
      _ConverterDomain.weight => DropdownButtonFormField<WeightUnit>(
          initialValue: isFrom ? _fromWeight : _toWeight,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: isFrom ? 'From' : 'To',
            isDense: true,
          ),
          items: WeightUnit.values
              .map(
                (u) => DropdownMenuItem(
                  value: u,
                  child: Text(u.name, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            setState(() {
              if (isFrom) {
                _fromWeight = v;
              } else {
                _toWeight = v;
              }
            });
          },
        ),
      _ConverterDomain.density => DropdownButtonFormField<DensityUnit>(
          initialValue: isFrom ? _fromDensity : _toDensity,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: isFrom ? 'From' : 'To',
            isDense: true,
          ),
          items: DensityUnit.values
              .map(
                (u) => DropdownMenuItem(
                  value: u,
                  child: Text(
                    _densityLabel(u),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            setState(() {
              if (isFrom) {
                _fromDensity = v;
              } else {
                _toDensity = v;
              }
            });
          },
        ),
    };
  }
}
