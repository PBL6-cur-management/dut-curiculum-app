import 'package:equatable/equatable.dart';

import '../../domain/model/curriculum.dart';
import '../../domain/model/curriculum_course.dart';
import '../../domain/model/curriculum_term.dart';

enum CurriculumCourseFilter { compulsory, elective, withSyllabus }

class CurriculumState extends Equatable {
  const CurriculumState({
    this.isLoading = true,
    this.data,
    this.filter,
    this.trackCode,
    this.errorMessage,
  });

  final bool isLoading;
  final Curriculum? data;
  final CurriculumCourseFilter? filter;
  final String? trackCode;
  final String? errorMessage;

  CurriculumState copyWith({
    bool? isLoading,
    Curriculum? data,
    CurriculumCourseFilter? filter,
    bool clearFilter = false,
    String? trackCode,
    bool clearTrack = false,
    String? errorMessage,
    bool clearError = false,
  }) => CurriculumState(
    isLoading: isLoading ?? this.isLoading,
    data: data ?? this.data,
    filter: clearFilter ? null : filter ?? this.filter,
    trackCode: clearTrack ? null : trackCode ?? this.trackCode,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  List<CurriculumTerm> get terms => [
    for (final term in data?.terms ?? const <CurriculumTerm>[])
      if (term.courses.any(_matches))
        CurriculumTerm(
          plannedSemester: term.plannedSemester,
          credits: term.credits,
          courses: List.unmodifiable(term.courses.where(_matches)),
        ),
  ];

  bool _matches(CurriculumCourse course) =>
      _inTrack(course) && _matchesFilter(course, filter);

  // Shared courses (trackCode == null) belong to every track.
  bool _inTrack(CurriculumCourse course) =>
      trackCode == null ||
      course.trackCode == null ||
      course.trackCode == trackCode;

  static bool _matchesFilter(
    CurriculumCourse course,
    CurriculumCourseFilter? filter,
  ) => switch (filter) {
    null => true,
    CurriculumCourseFilter.compulsory => !course.isElective,
    CurriculumCourseFilter.elective => course.isElective,
    CurriculumCourseFilter.withSyllabus => course.hasSyllabus,
  };

  Iterable<CurriculumCourse> get _allCourses => [
    for (final term in data?.terms ?? const <CurriculumTerm>[]) ...term.courses,
  ];

  int countFor(CurriculumCourseFilter? target) => _allCourses
      .where((course) => _inTrack(course) && _matchesFilter(course, target))
      .length;

  Set<int> get expandedTerms {
    final first = terms.firstOrNull?.plannedSemester;
    return first == null ? const {} : {first};
  }

  @override
  List<Object?> get props => [isLoading, data, filter, trackCode, errorMessage];
}
