import 'package:equatable/equatable.dart';

import '../../domain/model/cohort.dart';
import '../../domain/model/portal_context.dart';
import '../../domain/model/portal_program.dart';
import '../../domain/model/semester.dart';

class PortalContextState extends Equatable {
  const PortalContextState({
    this.isLoading = true,
    this.isLoadingPrograms = false,
    this.isLoadingMorePrograms = false,
    this.semesters = const [],
    this.cohorts = const [],
    this.programs = const [],
    this.totalPrograms = 0,
    this.currentPage = 1,
    this.selectedCohortCode,
    this.selectedSemesterCode,
    this.selectedProgramCode,
    this.searchQuery = '',
    this.hasPendingFilter = false,
    this.pendingCohortCode,
    this.pendingSemesterCode,
    this.pendingSearchQuery,
    this.errorMessage,
    this.programsErrorMessage,
  });

  final bool isLoading;
  final bool isLoadingPrograms;
  final bool isLoadingMorePrograms;
  final List<Semester> semesters;
  final List<Cohort> cohorts;
  final List<PortalProgram> programs;
  final int totalPrograms;
  final int currentPage;
  final String? selectedCohortCode;
  final String? selectedSemesterCode;
  final String? selectedProgramCode;
  final String searchQuery;
  final bool hasPendingFilter;
  final String? pendingCohortCode;
  final String? pendingSemesterCode;
  final String? pendingSearchQuery;
  final String? errorMessage;
  final String? programsErrorMessage;

  bool get isMetadataReady => !isLoading && semesters.isNotEmpty;

  bool get hasMorePrograms => programs.length < totalPrograms;

  String? get activeCohortCode =>
      hasPendingFilter ? pendingCohortCode : selectedCohortCode;

  String? get activeSemesterCode =>
      hasPendingFilter ? pendingSemesterCode : selectedSemesterCode;

  String get activeSearchQuery =>
      hasPendingFilter ? (pendingSearchQuery ?? searchQuery) : searchQuery;

  Semester? get selectedSemester {
    for (final semester in semesters) {
      if (semester.code == selectedSemesterCode) {
        return semester;
      }
    }
    return semesters.firstOrNull;
  }

  PortalProgram? get selectedProgram {
    for (final program in programs) {
      if (program.programCode == selectedProgramCode) {
        return program;
      }
    }
    return null;
  }

  PortalContext? get context {
    final semester = selectedSemester;
    final program = selectedProgram;
    if (semester == null || program == null) {
      return null;
    }
    return PortalContext(
      programCode: program.programCode,
      versionNumber: program.versionNumber,
      semesterCode: semester.code,
      cohortCode: selectedCohortCode,
    );
  }

  PortalContextState copyWith({
    bool? isLoading,
    bool? isLoadingPrograms,
    bool? isLoadingMorePrograms,
    List<Semester>? semesters,
    List<Cohort>? cohorts,
    List<PortalProgram>? programs,
    int? totalPrograms,
    int? currentPage,
    String? selectedCohortCode,
    bool clearCohort = false,
    String? selectedSemesterCode,
    bool clearSemester = false,
    String? selectedProgramCode,
    bool clearProgram = false,
    String? searchQuery,
    bool? hasPendingFilter,
    bool clearPendingFilter = false,
    String? pendingCohortCode,
    bool clearPendingCohort = false,
    String? pendingSemesterCode,
    bool clearPendingSemester = false,
    String? pendingSearchQuery,
    String? errorMessage,
    bool clearError = false,
    String? programsErrorMessage,
    bool clearProgramsError = false,
  }) => PortalContextState(
    isLoading: isLoading ?? this.isLoading,
    isLoadingPrograms: isLoadingPrograms ?? this.isLoadingPrograms,
    isLoadingMorePrograms: isLoadingMorePrograms ?? this.isLoadingMorePrograms,
    semesters: semesters ?? this.semesters,
    cohorts: cohorts ?? this.cohorts,
    programs: programs ?? this.programs,
    totalPrograms: totalPrograms ?? this.totalPrograms,
    currentPage: currentPage ?? this.currentPage,
    selectedCohortCode: clearCohort
        ? null
        : selectedCohortCode ?? this.selectedCohortCode,
    selectedSemesterCode: clearSemester
        ? null
        : selectedSemesterCode ?? this.selectedSemesterCode,
    selectedProgramCode: clearProgram
        ? null
        : selectedProgramCode ?? this.selectedProgramCode,
    searchQuery: searchQuery ?? this.searchQuery,
    hasPendingFilter: clearPendingFilter
        ? false
        : hasPendingFilter ?? this.hasPendingFilter,
    pendingCohortCode: clearPendingFilter || clearPendingCohort
        ? null
        : pendingCohortCode ?? this.pendingCohortCode,
    pendingSemesterCode: clearPendingFilter || clearPendingSemester
        ? null
        : pendingSemesterCode ?? this.pendingSemesterCode,
    pendingSearchQuery: clearPendingFilter
        ? null
        : pendingSearchQuery ?? this.pendingSearchQuery,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    programsErrorMessage: clearProgramsError
        ? null
        : programsErrorMessage ?? this.programsErrorMessage,
  );

  @override
  List<Object?> get props => [
    isLoading,
    isLoadingPrograms,
    isLoadingMorePrograms,
    semesters,
    cohorts,
    programs,
    totalPrograms,
    currentPage,
    selectedCohortCode,
    selectedSemesterCode,
    selectedProgramCode,
    searchQuery,
    hasPendingFilter,
    pendingCohortCode,
    pendingSemesterCode,
    pendingSearchQuery,
    errorMessage,
    programsErrorMessage,
  ];
}
