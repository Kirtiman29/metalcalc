import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/calculation_batch_model.dart';
import '../../../data/models/saved_calculation_model.dart';
import '../../calculator/models/calculator_state.dart';
import '../../history/providers/history_provider.dart';
import '../../settings/providers/preferences_provider.dart';
import '../../shapes/providers/shape_selection_provider.dart';
import '../services/pdf_report_generator.dart';

/// Holds the active report draft items and metadata for [ReportsScreen]
/// and [PdfReportPreviewScreen].
class ReportDraftState {
  const ReportDraftState({
    this.title = 'Structural & Metal Weight Schedule',
    this.customerName = '',
    this.projectRef = '',
    this.notes = '',
    this.selectedHistoryIds = const {},
    this.adHocItem,
    this.batchItems = const [],
  });

  final String title;
  final String customerName;
  final String projectRef;
  final String notes;
  final Set<String> selectedHistoryIds;
  final ReportLineItem? adHocItem;
  final List<ReportLineItem> batchItems;

  ReportDraftState copyWith({
    String? title,
    String? customerName,
    String? projectRef,
    String? notes,
    Set<String>? selectedHistoryIds,
    ReportLineItem? adHocItem,
    bool clearAdHocItem = false,
    List<ReportLineItem>? batchItems,
  }) {
    return ReportDraftState(
      title: title ?? this.title,
      customerName: customerName ?? this.customerName,
      projectRef: projectRef ?? this.projectRef,
      notes: notes ?? this.notes,
      selectedHistoryIds: selectedHistoryIds ?? this.selectedHistoryIds,
      adHocItem: clearAdHocItem ? null : (adHocItem ?? this.adHocItem),
      batchItems: batchItems ?? this.batchItems,
    );
  }
}

class ReportDraftNotifier extends Notifier<ReportDraftState> {
  @override
  ReportDraftState build() => const ReportDraftState();

  void updateMetadata({
    String? title,
    String? customerName,
    String? projectRef,
    String? notes,
  }) {
    state = state.copyWith(
      title: title,
      customerName: customerName,
      projectRef: projectRef,
      notes: notes,
    );
  }

  void toggleHistoryItem(String id) {
    final next = Set<String>.from(state.selectedHistoryIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(
      selectedHistoryIds: next,
      clearAdHocItem: true,
      batchItems: const [],
    );
  }

  void selectAllHistory(List<SavedCalculationModel> items) {
    state = state.copyWith(
      selectedHistoryIds: items.map((e) => e.id).toSet(),
      clearAdHocItem: true,
      batchItems: const [],
    );
  }

  void clearSelection() {
    state = state.copyWith(
      selectedHistoryIds: const {},
      clearAdHocItem: true,
      batchItems: const [],
    );
  }

  /// Prepares a single-item report directly from an unsaved or just-finished calculation.
  void loadFromCalculatorState(CalculatorState calcState) {
    if (calcState.weightResult == null || calcState.calculatedMaterial == null) {
      return;
    }
    final shapeRepo = ref.read(shapeRepositoryProvider);
    final item = ReportLineItem.fromCalculatorState(calcState, shapeRepo);
    state = state.copyWith(
      title: '${item.title} — Spec Sheet',
      adHocItem: item,
      batchItems: const [],
      selectedHistoryIds: const {},
    );
  }

  /// Prepares a single-item report from a saved SQLite calculation record.
  void loadFromSavedCalculation(SavedCalculationModel saved) {
    final shapeRepo = ref.read(shapeRepositoryProvider);
    final item = ReportLineItem.fromSavedCalculation(saved, shapeRepo);
    state = state.copyWith(
      title: '${item.title} — Report',
      adHocItem: item,
      batchItems: const [],
      selectedHistoryIds: const {},
    );
  }

  /// Prepares a report directly from a standalone calculator valuation.
  void loadCustomReportItem(ReportLineItem item, {String? title}) {
    state = state.copyWith(
      title: title ?? '${item.title} — Quotation',
      adHocItem: item,
      batchItems: const [],
      selectedHistoryIds: const {},
    );
  }

  /// Prepares a multi-item BOQ report from a saved [CalculationBatchModel].
  void loadFromBatch(
    CalculationBatchModel batch,
    List<BatchItemModel> items,
  ) {
    final shapeRepo = ref.read(shapeRepositoryProvider);
    final lineItems =
        items.map((e) => ReportLineItem.fromBatchItem(e, shapeRepo)).toList();
    state = state.copyWith(
      title: batch.batchName,
      customerName: batch.customerName,
      notes: batch.notes,
      batchItems: lineItems,
      clearAdHocItem: true,
      selectedHistoryIds: const {},
    );
  }
}

final reportDraftProvider =
    NotifierProvider<ReportDraftNotifier, ReportDraftState>(
  ReportDraftNotifier.new,
);

/// Resolves the ordered list of [ReportLineItem]s for the current draft.
final activeReportItemsProvider = Provider<List<ReportLineItem>>((ref) {
  final draft = ref.watch(reportDraftProvider);
  if (draft.batchItems.isNotEmpty) {
    return draft.batchItems;
  }
  if (draft.adHocItem != null) {
    return [draft.adHocItem!];
  }

  final historyAsync = ref.watch(calculationHistoryProvider);
  final shapeRepo = ref.watch(shapeRepositoryProvider);

  return historyAsync.maybeWhen(
    data: (records) {
      if (draft.selectedHistoryIds.isEmpty) {
        return records
            .take(5)
            .map((r) => ReportLineItem.fromSavedCalculation(r, shapeRepo))
            .toList();
      }
      return records
          .where((r) => draft.selectedHistoryIds.contains(r.id))
          .map((r) => ReportLineItem.fromSavedCalculation(r, shapeRepo))
          .toList();
    },
    orElse: () => const [],
  );
});

/// Generates the vector PDF bytes for the current report draft and user prefs.
Future<Uint8List> buildActiveReportPdfBytes(WidgetRef ref) {
  final draft = ref.read(reportDraftProvider);
  final items = ref.read(activeReportItemsProvider);
  final prefs = ref.read(appPreferencesProvider);
  final now = DateTime.now();
  final refCode = '#MC-${now.year}-${now.millisecondsSinceEpoch % 10000}';

  return PdfReportGenerator.generatePdfBytes(
    items: items,
    metadata: PdfReportMetadata(
      reportRef: refCode,
      title: draft.title.trim().isEmpty
          ? 'MetalCalc Weight Schedule'
          : draft.title.trim(),
      customerName: draft.customerName,
      projectRef: draft.projectRef,
      notes: draft.notes,
      generatedAt: now,
      currencyCode: prefs.defaultCurrencyCode,
      companyProfile: PdfCompanyProfile(
        companyName: prefs.companyName,
        gstin: prefs.companyGstin,
        phone: prefs.companyPhone,
        email: prefs.companyEmail,
        address: prefs.companyAddress,
      ),
      config: PdfReportConfig(
        includeCompanyDetails: prefs.reportIncludeCompanyDetails,
        includeFormula: prefs.reportIncludeFormula,
        includeDimensions: prefs.reportIncludeDimensions,
        includeMaterialDetails: prefs.reportIncludeMaterialDetails,
        includeGst: prefs.reportIncludeGst,
        includeNotes: prefs.reportIncludeNotes,
        layout: prefs.reportLayout,
      ),
    ),
  );
}
