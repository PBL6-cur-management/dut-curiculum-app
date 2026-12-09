import 'package:equatable/equatable.dart';
import 'syllabus_assessment.dart';
import 'syllabus_attachment.dart';
import 'syllabus_clo.dart';
import 'syllabus_week.dart';

class Syllabus extends Equatable {
  const Syllabus({
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.revisionNumber,
    required this.publishedAtMs,
    required this.courseDescription,
    required this.objectives,
    required this.teachingMethods,
    required this.assessmentMethods,
    required this.references,
    required this.clos,
    required this.weeks,
    required this.assessments,
    required this.attachments,
    this.primaryReferences,
    this.academicEthics,
    this.otherContent,
    this.studentDuties,
    this.timeAllocation,
    this.lecturers,
  });

  final String courseCode;
  final String courseName;
  final String credits;
  final int revisionNumber;
  final int? publishedAtMs;
  final String? courseDescription;
  final String? objectives;
  final String? teachingMethods;
  final String? assessmentMethods;
  final String? references;
  final String? primaryReferences;
  final String? academicEthics;
  final String? otherContent;
  final String? studentDuties;
  final Object? timeAllocation;
  final Object? lecturers;
  final List<SyllabusClo> clos;
  final List<SyllabusWeek> weeks;
  final List<SyllabusAssessment> assessments;
  final List<SyllabusAttachment> attachments;

  @override
  List<Object?> get props => [
    courseCode,
    courseName,
    credits,
    revisionNumber,
    publishedAtMs,
    courseDescription,
    objectives,
    teachingMethods,
    assessmentMethods,
    references,
    primaryReferences,
    academicEthics,
    otherContent,
    studentDuties,
    timeAllocation,
    lecturers,
    clos,
    weeks,
    assessments,
    attachments,
  ];
}
