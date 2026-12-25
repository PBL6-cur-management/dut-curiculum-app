import 'package:equatable/equatable.dart';
import 'syllabus_assessment.dart';
import 'syllabus_attachment.dart';
import 'syllabus_clo.dart';
import 'syllabus_week.dart';

class SyllabusLecturer extends Equatable {
  const SyllabusLecturer({
    required this.fullName,
    this.email,
    this.department,
    this.isPrimary = false,
  });

  final String fullName;
  final String? email;
  final String? department;
  final bool isPrimary;

  bool get hasContent =>
      fullName.trim().isNotEmpty ||
      (email?.trim().isNotEmpty ?? false) ||
      (department?.trim().isNotEmpty ?? false);

  @override
  List<Object?> get props => [fullName, email, department, isPrimary];
}

class SyllabusTimeAllocation extends Equatable {
  const SyllabusTimeAllocation({
    this.theory,
    this.pbl,
    this.practice,
    this.internship,
    this.project,
    this.selfStudy,
  });

  final String? theory;
  final String? pbl;
  final String? practice;
  final String? internship;
  final String? project;
  final String? selfStudy;

  bool get isEmpty =>
      theory == null &&
      pbl == null &&
      practice == null &&
      internship == null &&
      project == null &&
      selfStudy == null;

  bool get isNotEmpty => !isEmpty;

  @override
  List<Object?> get props => [
    theory,
    pbl,
    practice,
    internship,
    project,
    selfStudy,
  ];
}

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
    this.lecturers = const [],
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
  final SyllabusTimeAllocation? timeAllocation;
  final List<SyllabusLecturer> lecturers;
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
