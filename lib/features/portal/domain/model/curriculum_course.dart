import 'package:equatable/equatable.dart';
import 'course_state.dart';

class CurriculumCourse extends Equatable {
  const CurriculumCourse({
    required this.itemId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.isElective,
    required this.groupName,
    required this.blockSymbol,
    required this.state,
    required this.attemptCount,
    required this.score10,
    required this.score4,
    required this.letterGrade,
    required this.hasSyllabus,
    this.trackId,
    this.trackCode,
    this.trackName,
  });

  final String itemId;
  final String courseCode;
  final String courseName;
  final String credits;
  final bool isElective;
  final String? groupName;
  final String? blockSymbol;
  final CourseState state;
  final int attemptCount;
  final String? score10;
  final String? score4;
  final String? letterGrade;
  final bool hasSyllabus;
  final String? trackId;
  final String? trackCode;
  final String? trackName;

  @override
  List<Object?> get props => [
    itemId,
    courseCode,
    courseName,
    credits,
    isElective,
    groupName,
    blockSymbol,
    state,
    attemptCount,
    score10,
    score4,
    letterGrade,
    hasSyllabus,
    trackId,
    trackCode,
    trackName,
  ];
}
