import 'package:equatable/equatable.dart';

import 'course_requisite.dart';

class CurriculumCourse extends Equatable {
  const CurriculumCourse({
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.sortOrder,
    required this.isElective,
    required this.hasSyllabus,
    this.blockSymbol,
    this.groupCode,
    this.groupName,
    this.trackCode,
    this.trackName,
    this.htDa = false,
    this.tqDa = false,
    this.minStudiedScore,
    this.minTransferScore,
    this.note,
    this.requisites = const [],
  });

  final String courseCode;
  final String courseName;
  final String credits;
  final int sortOrder;
  final bool isElective;
  final bool hasSyllabus;
  final String? blockSymbol;
  final String? groupCode;
  final String? groupName;
  final String? trackCode;
  final String? trackName;
  final bool htDa;
  final bool tqDa;
  final String? minStudiedScore;
  final String? minTransferScore;
  final String? note;
  final List<CourseRequisite> requisites;

  String get uniqueKey => '${trackCode ?? ''}:$courseCode:$sortOrder';

  @override
  List<Object?> get props => [
    courseCode,
    courseName,
    credits,
    sortOrder,
    isElective,
    hasSyllabus,
    blockSymbol,
    groupCode,
    groupName,
    trackCode,
    trackName,
    htDa,
    tqDa,
    minStudiedScore,
    minTransferScore,
    note,
    requisites,
  ];
}
