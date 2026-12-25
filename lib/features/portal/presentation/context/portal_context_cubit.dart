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

  Future<void> selectCohort(String? cohortCode) => _reloadPrograms(
    cohortCode: cohortCode,
    clearCohort: cohortCode == null,
    semesterCode: state.selectedSemesterCode,
    searchQuery: state.searchQuery,
  );

  Future<void> selectSemester(String semesterCode) => _reloadPrograms(
    cohortCode: state.selectedCohortCode,
    clearCohort: state.selectedCohortCode == null,
    semesterCode: semesterCode,
    searchQuery: state.searchQuery,
  );

  Future<void> searchPrograms(String query) => _reloadPrograms(
    cohortCode: state.selectedCohortCode,
    clearCohort: state.selectedCohortCode == null,
    semesterCode: state.selectedSemesterCode,
    searchQuery: query,
  );

  void selectProgram(String programCode) {
    if (state.isLoading || state.isLoadingPrograms) return;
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
    emit(
      state.copyWith(
        isLoadingPrograms: true,
        selectedCohortCode: cohortCode,
        clearCohort: clearCohort,
        selectedSemesterCode: semesterCode,
        searchQuery: searchQuery,
        clearError: true,
      ),
    );
    try {
      final page = await _portal.programs(
        cohortCode: cohortCode,
        semesterCode: semesterCode,
        search: searchQuery,
      );
      if (isClosed || revision != _revision) return;
      final chosen = _pickPreferredProgram(page.items, previousProgramCode);
      emit(
        state.copyWith(
          isLoading: false,
          isLoadingPrograms: false,
          programs: List.unmodifiable(page.items),
          totalPrograms: page.total,
          selectedProgramCode: chosen?.programCode,
          clearProgram: chosen == null,
          clearError: true,
        ),
      );
    } catch (error) {
      if (!isClosed && revision == _revision) {
        emit(
          state.copyWith(
            isLoading: false,
            isLoadingPrograms: false,
            errorMessage: error.toString(),
          ),
        );
      }
    }
  }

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
