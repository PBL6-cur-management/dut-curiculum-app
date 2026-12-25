import 'package:equatable/equatable.dart';

import '../../domain/model/curriculum.dart';
import '../../domain/model/curriculum_course.dart';
import '../../domain/model/curriculum_term.dart';
import '../../domain/model/curriculum_track.dart';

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

  CurriculumTrack? get selectedTrack {
    final code = trackCode;
    if (code == null) return null;
    for (final track in data?.tracks ?? const <CurriculumTrack>[]) {
      if (track.code == code) return track;
    }
    return null;
  }

  List<CurriculumTerm> get terms => [
    for (final term in data?.terms ?? const <CurriculumTerm>[])
      if (term.courses.any(_matches))
        CurriculumTerm(
          plannedSemester: term.plannedSemester,
          credits: _compulsoryCreditsForTerm(term),
          courses: List.unmodifiable(term.courses.where(_matches)),
        ),
  ];

  String _compulsoryCreditsForTerm(CurriculumTerm term) {
    var total = 0.0;
    for (final course in term.courses) {
      if (_inTrack(course) && !course.isElective) {
        total += double.tryParse(course.credits) ?? 0;
      }
    }
    if (total == total.truncate()) {
      return total.toInt().toString();
    }
    return total.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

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
