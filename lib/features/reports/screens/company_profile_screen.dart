import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../settings/providers/preferences_provider.dart';

/// Optional business letterhead details embedded in generated PDF reports.
class CompanyProfileScreen extends ConsumerStatefulWidget {
  const CompanyProfileScreen({super.key});

  @override
  ConsumerState<CompanyProfileScreen> createState() =>
      _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends ConsumerState<CompanyProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _gstinController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(appPreferencesProvider);
    _nameController.text = prefs.companyName;
    _gstinController.text = prefs.companyGstin;
    _phoneController.text = prefs.companyPhone;
    _emailController.text = prefs.companyEmail;
    _addressController.text = prefs.companyAddress;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gstinController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    await ref.read(appPreferencesProvider.notifier).saveCompanyProfile(
          companyName: _nameController.text,
          companyGstin: _gstinController.text,
          companyPhone: _phoneController.text,
          companyEmail: _emailController.text,
          companyAddress: _addressController.text,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Company profile saved for PDF letterheads.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final previewName = _nameController.text.trim().isEmpty
        ? 'Your Fabrication / Trading Co.'
        : _nameController.text.trim();
    final initials = previewName
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Scaffold(
      appBar: AppBar(title: const Text('Company Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Live Letterhead Preview
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MetrologyStatusPill(
                  label: 'PDF LETTERHEAD PREVIEW',
                  icon: Icons.business_outlined,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        initials.isEmpty ? 'MC' : initials,
                        style: AppTextStyles.headlineSm(scheme.onPrimary),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            previewName,
                            style: AppTextStyles.bodyMd(scheme.onSurface)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (_gstinController.text.trim().isNotEmpty)
                            Text(
                              'GSTIN: ${_gstinController.text.trim().toUpperCase()}',
                              style: AppTextStyles.labelSm(scheme.primary),
                            ),
                          if (_addressController.text.trim().isNotEmpty)
                            Text(
                              _addressController.text.trim(),
                              style:
                                  AppTextStyles.bodySm(scheme.onSurfaceVariant),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              children: [
                TextField(
                  key: const ValueKey('input-company-name'),
                  controller: _nameController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Company / Workshop Name',
                    hintText: 'e.g. Kashi Steel & Alloys Pvt. Ltd.',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('input-company-gstin'),
                  controller: _gstinController,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'GSTIN / Tax ID (Optional)',
                    hintText: 'e.g. 09AABCU9603R1ZM',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('input-company-phone'),
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Contact Phone (Optional)',
                    hintText: '+91 98XXXXXXXX',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('input-company-email'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Contact Email (Optional)',
                    hintText: 'sales@company.in',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('input-company-address'),
                  controller: _addressController,
                  maxLines: 2,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Office / Works Address (Optional)',
                    hintText: 'Industrial Estate, Plot 14...',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('btn-save-company-profile'),
            onPressed: _saveProfile,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Company Profile'),
          ),
        ],
      ),
    );
  }
}
