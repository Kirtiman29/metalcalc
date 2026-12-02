import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/standard_section_model.dart';
import '../../../data/repositories/standard_section_repository.dart';

/// Provides the offline IS 808 standard section catalogue repository.
final standardSectionRepositoryProvider = Provider<StandardSectionRepository>(
  (ref) => const DefaultStandardSectionRepository(),
);

/// Provides all standard sections in the catalogue.
final allStandardSectionsProvider = Provider<List<StandardSectionModel>>((ref) {
  return ref.watch(standardSectionRepositoryProvider).getAllSections();
});
