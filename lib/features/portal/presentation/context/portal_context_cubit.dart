import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/model/cohort.dart';
import '../../domain/model/portal_program.dart';
import '../../domain/model/semester.dart';
import '../../domain/use_case/portal_use_cases.dart';
import 'portal_context_state.dart';

@injectable
class PortalContextCubit extends Cubit<PortalContextState> {
  PortalContextCubit(this._portal) : super(const PortalContextState());

  static const int maxSearchLength = 100;

  final PortalUseCases _portal;
  int _revision = 0;

  Future<void> load() async {
    final revision = ++_revision;
    emit(const PortalContextState());
    try {
      final results = await Future.wait<Object>([
        _portal.semesters(),
        _portal.cohorts(),
      ]);
      if (isClosed || revision != _revision) return;

      final semesters = results[0] as List<Semester>;
      final cohorts = results[1] as List<Cohort>;
      final defaultSemester =
          semesters.where((s) => s.isStarted).firstOrNull ??
          semesters.firstOrNull;
      final defaultCohort =
          cohorts.where((c) => c.programCount > 0).firstOrNull ??
          cohorts.firstOrNull;

      final page = await _portal.programs(
        cohortCode: defaultCohort?.cohortCode,
        semesterCode: defaultSemester?.code,
      );
      if (isClosed || revision != _revision) return;

      final chosen = _pickPreferredProgram(page.items, null);
      emit(
        PortalContextState(
          isLoading: false,
          semesters: List.unmodifiable(semesters),
          cohorts: List.unmodifiable(cohorts),
          programs: List.unmodifiable(page.items),
          totalPrograms: page.total,
          selectedCohortCode: defaultCohort?.cohortCode,
          selectedSemesterCode: defaultSemester?.code,
          selectedProgramCode: chosen?.programCode,
        ),
      );
    } catch (error) {
      if (!isClosed && revision == _revision) {
        emit(
          PortalContextState(isLoading: false, errorMessage: error.toString()),
        );
      }
    }
  }

  Future<void> selectCohort(String? cohortCode) {
    if (!state.isMetadataReady) return Future<void>.value();
    return _reloadPrograms(
      cohortCode: cohortCode,
      clearCohort: cohortCode == null,
      semesterCode: state.activeSemesterCode,
      searchQuery: state.activeSearchQuery,
    );
  }

  Future<void> selectSemester(String semesterCode) {
    if (!state.isMetadataReady) return Future<void>.value();
    return _reloadPrograms(
      cohortCode: state.activeCohortCode,
      clearCohort: state.activeCohortCode == null,
      semesterCode: semesterCode,
      searchQuery: state.activeSearchQuery,
    );
  }

  Future<void> searchPrograms(String query) {
    if (!state.isMetadataReady) return Future<void>.value();
    return _reloadPrograms(
      cohortCode: state.activeCohortCode,
      clearCohort: state.activeCohortCode == null,
      semesterCode: state.activeSemesterCode,
      searchQuery: _normalizeSearch(query),
    );
  }

  Future<void> retryPrograms() {
    if (!state.isMetadataReady) {
      return load();
    }
    if (state.hasPendingFilter) {
      return _reloadPrograms(
        cohortCode: state.pendingCohortCode,
        clearCohort: state.pendingCohortCode == null,
        semesterCode: state.pendingSemesterCode,
        searchQuery: state.pendingSearchQuery ?? state.searchQuery,
      );
    }
    if (state.programsErrorMessage != null && state.hasMorePrograms) {
      return loadMorePrograms();
    }
    return _reloadPrograms(
      cohortCode: state.selectedCohortCode,
      clearCohort: state.selectedCohortCode == null,
      semesterCode: state.selectedSemesterCode,
      searchQuery: state.searchQuery,
    );
  }

  Future<void> loadMorePrograms() async {
    if (!state.isMetadataReady ||
        state.isLoadingPrograms ||
        state.isLoadingMorePrograms ||
        state.hasPendingFilter ||
        !state.hasMorePrograms) {
      return;
    }
    final revision = ++_revision;
    final nextPage = state.currentPage + 1;
    emit(
      state.copyWith(isLoadingMorePrograms: true, clearProgramsError: true),
    );
    try {
      final page = await _portal.programs(
        cohortCode: state.selectedCohortCode,
        semesterCode: state.selectedSemesterCode,
        search: state.searchQuery,
        page: nextPage,
      );
      if (isClosed || revision != _revision) return;
      final existingCodes = state.programs.map((p) => p.programCode).toSet();
      final merged = <PortalProgram>[
        ...state.programs,
        for (final item in page.items)
          if (existingCodes.add(item.programCode)) item,
      ];
      emit(
        state.copyWith(
          isLoadingMorePrograms: false,
          programs: List.unmodifiable(merged),
          totalPrograms: page.total,
          currentPage: nextPage,
          clearProgramsError: true,
        ),
      );
    } catch (error) {
      if (!isClosed && revision == _revision) {
        emit(
          state.copyWith(
            isLoadingMorePrograms: false,
            programsErrorMessage: error.toString(),
          ),
        );
      }
    }
  }

  void selectProgram(String programCode) {
    if (!state.isMetadataReady ||
        state.isLoadingPrograms ||
        state.hasPendingFilter) {
      return;
    }
    final exists = state.programs.any((p) => p.programCode == programCode);
    if (!exists) return;
    emit(
      state.copyWith(selectedProgramCode: programCode, clearError: true),
    );
  }

  Future<void> _reloadPrograms({
    required String? cohortCode,
    required bool clearCohort,
    required String? semesterCode,
    required String searchQuery,
  }) async {
    final revision = ++_revision;
    final previousProgramCode = state.selectedProgramCode;
    final normalizedSearch = _normalizeSearch(searchQuery);
    emit(
      state.copyWith(
        isLoadingPrograms: true,
        isLoadingMorePrograms: false,
        hasPendingFilter: true,
        pendingCohortCode: cohortCode,
        clearPendingCohort: clearCohort,
        pendingSemesterCode: semesterCode,
        clearPendingSemester: semesterCode == null,
        pendingSearchQuery: normalizedSearch,
        clearError: true,
        clearProgramsError: true,
      ),
    );
    try {
      final page = await _portal.programs(
        cohortCode: cohortCode,
        semesterCode: semesterCode,
        search: normalizedSearch,
      );
      if (isClosed || revision != _revision) return;
      final chosen = _pickPreferredProgram(page.items, previousProgramCode);
      emit(
        state.copyWith(
          isLoading: false,
          isLoadingPrograms: false,
          isLoadingMorePrograms: false,
          programs: List.unmodifiable(page.items),
          totalPrograms: page.total,
          currentPage: 1,
          selectedCohortCode: cohortCode,
          clearCohort: clearCohort,
          selectedSemesterCode: semesterCode,
          clearSemester: semesterCode == null,
          selectedProgramCode: chosen?.programCode,
          clearProgram: chosen == null,
          searchQuery: normalizedSearch,
          clearPendingFilter: true,
          clearError: true,
          clearProgramsError: true,
        ),
      );
    } catch (error) {
      if (!isClosed && revision == _revision) {
        emit(
          state.copyWith(
            isLoading: false,
            isLoadingPrograms: false,
            isLoadingMorePrograms: false,
            programsErrorMessage: error.toString(),
          ),
        );
      }
    }
  }

  static String _normalizeSearch(String query) =>
      query.length > maxSearchLength ? query.substring(0, maxSearchLength) : query;

  static PortalProgram? _pickPreferredProgram(
    List<PortalProgram> items,
    String? currentCode,
  ) {
    if (items.isEmpty) return null;
    if (currentCode != null) {
      final kept = items.where((p) => p.programCode == currentCode).firstOrNull;
      if (kept != null) return kept;
    }
    return items.where((p) => p.programCode == 'CNTT-KS-K26').firstOrNull ??
        items.where((p) => p.programCode == 'CNTT-KS-CNPM').firstOrNull ??
        items.where((p) => p.programCode.startsWith('CNTT-')).firstOrNull ??
        items.first;
  }
}
