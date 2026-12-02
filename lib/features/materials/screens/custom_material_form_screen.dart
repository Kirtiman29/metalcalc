import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../../data/models/metal_material_model.dart';
import '../providers/materials_provider.dart';

/// Add / Edit form for custom metal alloys persisted in Drift SQLite.
class CustomMaterialFormScreen extends ConsumerStatefulWidget {
  const CustomMaterialFormScreen({
    this.editMaterialId,
    super.key,
  });

  final String? editMaterialId;

  @override
  ConsumerState<CustomMaterialFormScreen> createState() =>
      _CustomMaterialFormScreenState();
}

class _CustomMaterialFormScreenState
    extends ConsumerState<CustomMaterialFormScreen> {
  static const List<String> _categories = [
    'Carbon Steel',
    'Stainless',
    'Alloy Steel',
    'Tool Steel',
    'Aluminium',
    'Copper & Brass',
    'Titanium Alloys',
    'Other Metals',
    'Custom',
  ];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _gradeController = TextEditingController();
  final TextEditingController _densityController = TextEditingController(
    text: '7850',
  );
  final TextEditingController _priceController = TextEditingController(
    text: '0',
  );

  String _selectedCategory = 'Custom';
  DensityUnit _densityUnit = DensityUnit.kgPerM3;
  bool _isFavorite = true;
  bool _seededFromEdit = false;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditMode =>
      widget.editMaterialId != null && widget.editMaterialId!.isNotEmpty;

  @override
  void dispose() {
    _nameController.dispose();
    _gradeController.dispose();
    _densityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  double get _densityKgPerM3 {
    final parsed = double.tryParse(_densityController.text.trim()) ?? 0.0;
    if (!parsed.isFinite || parsed <= 0) return 0.0;
    return UnitConverter.densityToKgPerM3(parsed, _densityUnit);
  }

  void _populateForEdit(List<MetalMaterialModel> materials) {
    if (_seededFromEdit || !_isEditMode) return;
    final match = materials.where((m) => m.id == widget.editMaterialId);
    if (match.isEmpty) return;

    final m = match.first;
    _seededFromEdit = true;
    _nameController.text = m.name;
    _gradeController.text = m.gradeCode;
    _densityController.text = m.densityKgPerM3.toStringAsFixed(0);
    _priceController.text = m.defaultPricePerKg.toStringAsFixed(2);
    _selectedCategory =
        _categories.contains(m.category) ? m.category : 'Custom';
    _isFavorite = m.isFavorite;
  }

  String _unitLabel(DensityUnit unit) => switch (unit) {
        DensityUnit.kgPerM3 => 'kg/m³',
        DensityUnit.gPerCm3 => 'g/cm³',
        DensityUnit.lbPerIn3 => 'lb/in³',
      };

  Future<void> _saveMaterial(List<MetalMaterialModel> existing) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Alloy name is required.');
      return;
    }

    final densityKgM3 = _densityKgPerM3;
    if (densityKgM3 <= 0) {
      setState(() => _errorMessage = 'Density must be greater than 0.');
      return;
    }

    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    if (!price.isFinite || price < 0) {
      setState(() => _errorMessage = 'Default price/kg cannot be negative.');
      return;
    }

    final duplicate = existing.any(
      (m) =>
          m.name.trim().toLowerCase() == name.toLowerCase() &&
          m.id != widget.editMaterialId,
    );
    if (duplicate) {
      setState(
        () => _errorMessage =
            'An alloy named "$name" already exists. Choose a distinct designation.',
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final id = _isEditMode
        ? widget.editMaterialId!
        : 'custom-${DateTime.now().millisecondsSinceEpoch}';

    final model = MetalMaterialModel(
      id: id,
      name: name,
      gradeCode: _gradeController.text.trim().isEmpty
          ? 'Custom Spec'
          : _gradeController.text.trim(),
      category: _selectedCategory,
      densityKgPerM3: densityKgM3,
      defaultPricePerKg: price,
      isCustom: true,
      isFavorite: _isFavorite,
    );

    await ref.read(materialRepositoryProvider).saveMaterial(model);
    ref.read(selectedMaterialIdProvider.notifier).select(id);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditMode ? 'Custom alloy updated.' : 'Custom alloy saved to vault.',
        ),
      ),
    );
    context.pop(model);
  }

  Future<void> _deleteMaterial() async {
    if (!_isEditMode) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Custom Alloy'),
        content: const Text(
          'Remove this custom alloy from your local library? Saved historical calculations remain intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ref
        .read(materialRepositoryProvider)
        .deleteCustomMaterial(widget.editMaterialId!);
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final materialsAsync = ref.watch(materialsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditMode ? 'Edit Custom Material' : 'Add Custom Material',
        ),
        actions: [
          if (_isEditMode)
            IconButton(
              key: const Key('btn-delete-custom-material'),
              tooltip: 'Delete Custom Alloy',
              onPressed: _deleteMaterial,
              icon: Icon(Icons.delete_outline, color: scheme.error),
            ),
        ],
      ),
      body: materialsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading materials: $err')),
        data: (materials) {
          _populateForEdit(materials);
          final dKgM3 = _densityKgPerM3;
          final gCm3 = UnitConverter.kgPerM3ToDensity(
            dKgM3,
            DensityUnit.gPerCm3,
          );
          final lbIn3 = UnitConverter.kgPerM3ToDensity(
            dKgM3,
            DensityUnit.lbPerIn3,
          );
          final spectrumPct = (dKgM3 / 22600.0).clamp(0.0, 1.0);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Offline Vault Status Banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.storage_outlined,
                        color: scheme.onTertiaryContainer,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Local Offline Alloy Vault',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            'SQLITE PERSISTENT • AVAILABLE IN ALL CALCULATORS',
                            style: AppTextStyles.labelSm(scheme.tertiary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 1. Material Identity Card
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Material Identity',
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        MetrologyStatusPill(
                          label: 'MANDATORY',
                          foregroundColor: scheme.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('custom-material-name'),
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Alloy Name / Designation *',
                        hintText: 'e.g. Inconel 718 / Custom SS Grade',
                      ),
                      onChanged: (_) => setState(() => _errorMessage = null),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('custom-material-grade'),
                      controller: _gradeController,
                      decoration: const InputDecoration(
                        labelText: 'Standard / Grade Code',
                        hintText: 'e.g. AMS 5662 / UNS N07718',
                        prefixIcon: Icon(Icons.verified_outlined, size: 18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Metallurgical Category',
                      ),
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedCategory = v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Metrological Density Card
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Metrological Density',
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        MetrologyStatusPill(
                          label: 'CALIBRATED',
                          foregroundColor: scheme.tertiary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<DensityUnit>(
                      segments: const [
                        ButtonSegment(
                          value: DensityUnit.kgPerM3,
                          label: Text('kg/m³'),
                        ),
                        ButtonSegment(
                          value: DensityUnit.gPerCm3,
                          label: Text('g/cm³'),
                        ),
                        ButtonSegment(
                          value: DensityUnit.lbPerIn3,
                          label: Text('lb/in³'),
                        ),
                      ],
                      selected: {_densityUnit},
                      onSelectionChanged: (sel) {
                        final next = sel.first;
                        final currentKgM3 = _densityKgPerM3;
                        setState(() {
                          _densityUnit = next;
                          if (currentKgM3 > 0) {
                            final converted = UnitConverter.kgPerM3ToDensity(
                              currentKgM3,
                              next,
                            );
                            _densityController.text = switch (next) {
                              DensityUnit.kgPerM3 =>
                                converted.toStringAsFixed(0),
                              DensityUnit.gPerCm3 =>
                                converted.toStringAsFixed(3),
                              DensityUnit.lbPerIn3 =>
                                converted.toStringAsFixed(4),
                            };
                          }
                        });
                      },
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('custom-material-density'),
                      controller: _densityController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Volumetric Mass Density *',
                        suffixText: _unitLabel(_densityUnit),
                      ),
                      onChanged: (_) => setState(() => _errorMessage = null),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: metrology.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.sync_alt,
                            size: 16,
                            color: scheme.secondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${AppFormatters.formatNumber(dKgM3, decimals: 0)} kg/m³ = ${gCm3.toStringAsFixed(3)} g/cm³ = ${lbIn3.toStringAsFixed(4)} lb/in³',
                              style: AppTextStyles.labelSm(scheme.onSurface),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: spectrumPct,
                        minHeight: 8,
                        backgroundColor: metrology.surfaceContainerHigh,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Al 2,700',
                            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            'Fe 7,850',
                            style: AppTextStyles.labelSm(scheme.primary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            'Pb 11,340+',
                            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3. Costing & Frequent Pin
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: metrology.calibratedBorder),
                ),
                child: Column(
                  children: [
                    TextField(
                      key: const Key('custom-material-price'),
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Default Rate / kg (Optional INR ₹)',
                        prefixText: '₹ ',
                        suffixText: '/ kg',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pin as Frequent Alloy',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                'Keeps this alloy pinned at the top of selectors',
                                style: AppTextStyles.bodySm(
                                  scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isFavorite,
                          onChanged: (v) => setState(() => _isFavorite = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: AppTextStyles.bodySm(scheme.onErrorContainer),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              ElevatedButton.icon(
                key: const Key('btn-save-custom-material'),
                onPressed: _isSaving ? null : () => _saveMaterial(materials),
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  _isEditMode ? 'Update Custom Alloy' : 'Save Custom Alloy',
                ),
              ),
              ],
            ),
          );
        },
      ),
    );
  }
}
