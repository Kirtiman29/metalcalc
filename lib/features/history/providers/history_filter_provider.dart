import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/metal_shape_model.dart';
import '../../../data/models/saved_calculation_model.dart';

enum HistoryDatePreset {
  all('All Dates'),
  today('Today'),
  last7Days('Last 7 Days'),
  thisMonth('This Month'),
  custom('Custom');

  const HistoryDatePreset(this.label);
  final String label;
}

/// Filter criteria for the Calculation History Register.
class HistoryFilterState {
  const HistoryFilterState({
    this.datePreset = HistoryDatePreset.all,
    this.fromDate,
    this.toDate,
    this.selectedShapeTypes = const {},
    this.selectedMaterialIds = const {},
    this.minWeightKg,
    this.maxWeightKg,
    this.onlyWithValuation = false,
  });

  final HistoryDatePreset datePreset;
  final DateTime? fromDate;
  final DateTime? toDate;
  final Set<MetalShapeType> selectedShapeTypes;
  final Set<String> selectedMaterialIds;
  final double? minWeightKg;
  final double? maxWeightKg;
  final bool onlyWithValuation;

  int get activeCount {
    var count = 0;
    if (datePreset != HistoryDatePreset.all) count++;
    if (selectedShapeTypes.isNotEmpty) count++;
    if (selectedMaterialIds.isNotEmpty) count++;
    if (minWeightKg != null || maxWeightKg != null) count++;
    if (onlyWithValuation) count++;
    return count;
  }

  bool matches(SavedCalculationModel item, {DateTime? referenceNow}) {
    if (selectedShapeTypes.isNotEmpty &&
        !selectedShapeTypes.contains(item.shapeType)) {
      return false;
    }
    if (selectedMaterialIds.isNotEmpty &&
        !selectedMaterialIds.contains(item.materialId)) {
      return false;
    }
    if (minWeightKg != null && item.totalWeightKg < minWeightKg!) {
      return false;
    }
    if (maxWeightKg != null && item.totalWeightKg > maxWeightKg!) {
      return false;
    }
    if (onlyWithValuation && (item.totalPrice == null || item.totalPrice! <= 0)) {
      return false;
    }

    final now = referenceNow ?? DateTime.now();
    final created = item.createdAt;
    switch (datePreset) {
      case HistoryDatePreset.all:
        break;
      case HistoryDatePreset.today:
        final startOfDay = DateTime(now.year, now.month, now.day);
        if (created.isBefore(startOfDay)) return false;
      case HistoryDatePreset.last7Days:
        final cutoff = now.subtract(const Duration(days: 7));
        if (created.isBefore(cutoff)) return false;
      case HistoryDatePreset.thisMonth:
        final startOfMonth = DateTime(now.year, now.month, 1);
        if (created.isBefore(startOfMonth)) return false;
      case HistoryDatePreset.custom:
        if (fromDate != null) {
          final start = DateTime(fromDate!.year, fromDate!.month, fromDate!.day);
          if (created.isBefore(start)) return false;
        }
        if (toDate != null) {
          final end =
              DateTime(toDate!.year, toDate!.month, toDate!.day, 23, 59, 59);
          if (created.isAfter(end)) return false;
        }
    }

    return true;
  }

  HistoryFilterState copyWith({
    HistoryDatePreset? datePreset,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearDates = false,
    Set<MetalShapeType>? selectedShapeTypes,
    Set<String>? selectedMaterialIds,
    double? minWeightKg,
    double? maxWeightKg,
    bool clearWeightRange = false,
    bool? onlyWithValuation,
  }) {
    return HistoryFilterState(
      datePreset: datePreset ?? this.datePreset,
      fromDate: clearDates ? null : (fromDate ?? this.fromDate),
      toDate: clearDates ? null : (toDate ?? this.toDate),
      selectedShapeTypes: selectedShapeTypes ?? this.selectedShapeTypes,
      selectedMaterialIds: selectedMaterialIds ?? this.selectedMaterialIds,
      minWeightKg: clearWeightRange ? null : (minWeightKg ?? this.minWeightKg),
      maxWeightKg: clearWeightRange ? null : (maxWeightKg ?? this.maxWeightKg),
      onlyWithValuation: onlyWithValuation ?? this.onlyWithValuation,
    );
  }
}

class HistoryFilterNotifier extends Notifier<HistoryFilterState> {
  @override
  HistoryFilterState build() => const HistoryFilterState();

  void setDatePreset(HistoryDatePreset preset) {
    state = state.copyWith(
      datePreset: preset,
      clearDates: preset != HistoryDatePreset.custom,
    );
  }

  void setCustomRange({DateTime? fromDate, DateTime? toDate}) {
    state = state.copyWith(
      datePreset: HistoryDatePreset.custom,
      fromDate: fromDate,
      toDate: toDate,
    );
  }

  void toggleShapeType(MetalShapeType type) {
    final next = Set<MetalShapeType>.from(state.selectedShapeTypes);
    if (next.contains(type)) {
      next.remove(type);
    } else {
      next.add(type);
    }
    state = state.copyWith(selectedShapeTypes: next);
  }

  void toggleMaterialId(String id) {
    final next = Set<String>.from(state.selectedMaterialIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(selectedMaterialIds: next);
  }

  void setWeightRange({double? minKg, double? maxKg}) {
    state = HistoryFilterState(
      datePreset: state.datePreset,
      fromDate: state.fromDate,
      toDate: state.toDate,
      selectedShapeTypes: state.selectedShapeTypes,
      selectedMaterialIds: state.selectedMaterialIds,
      minWeightKg: minKg,
      maxWeightKg: maxKg,
      onlyWithValuation: state.onlyWithValuation,
    );
  }

  void setOnlyWithValuation(bool value) {
    state = state.copyWith(onlyWithValuation: value);
  }

  void resetAll() {
    state = const HistoryFilterState();
  }
}

final historyFilterProvider =
    NotifierProvider<HistoryFilterNotifier, HistoryFilterState>(
  HistoryFilterNotifier.new,
);
