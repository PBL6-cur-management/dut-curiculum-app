import 'package:equatable/equatable.dart';

import '../../domain/model/cohort.dart';
import '../../domain/model/portal_context.dart';
import '../../domain/model/portal_program.dart';
import '../../domain/model/semester.dart';

class PortalContextState extends Equatable {
  const PortalContextState({
    this.isLoading = true,
    this.isLoadingPrograms = false,
    this.semesters = const [],
    this.cohorts = const [],
    this.programs = const [],
    this.totalPrograms = 0,
    this.selectedCohortCode,
    this.selectedSemesterCode,
    this.selectedProgramCode,
    this.searchQuery = '',
    this.errorMessage,
  });

  final bool isLoading;
  final bool isLoadingPrograms;
  final List<Semester> semesters;
  final List<Cohort> cohorts;
  final List<PortalProgram> programs;
  final int totalPrograms;
  final String? selectedCohortCode;
  final String? selectedSemesterCode;
  final String? selectedProgramCode;
  final String searchQuery;
  final String? errorMessage;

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
    List<Semester>? semesters,
    List<Cohort>? cohorts,
    List<PortalProgram>? programs,
    int? totalPrograms,
    String? selectedCohortCode,
    bool clearCohort = false,
    String? selectedSemesterCode,
    String? selectedProgramCode,
    bool clearProgram = false,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) => PortalContextState(
    isLoading: isLoading ?? this.isLoading,
    isLoadingPrograms: isLoadingPrograms ?? this.isLoadingPrograms,
    semesters: semesters ?? this.semesters,
    cohorts: cohorts ?? this.cohorts,
    programs: programs ?? this.programs,
    totalPrograms: totalPrograms ?? this.totalPrograms,
    selectedCohortCode: clearCohort
        ? null
        : selectedCohortCode ?? this.selectedCohortCode,
    selectedSemesterCode: selectedSemesterCode ?? this.selectedSemesterCode,
    selectedProgramCode: clearProgram
        ? null
        : selectedProgramCode ?? this.selectedProgramCode,
    searchQuery: searchQuery ?? this.searchQuery,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    isLoading,
    isLoadingPrograms,
    semesters,
    cohorts,
    programs,
    totalPrograms,
    selectedCohortCode,
    selectedSemesterCode,
    selectedProgramCode,
    searchQuery,
    errorMessage,
  ];
}
