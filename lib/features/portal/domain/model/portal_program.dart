import 'package:equatable/equatable.dart';

class PortalProgram extends Equatable {
  const PortalProgram({
    required this.programCode,
    required this.programName,
    required this.majorCode,
    required this.majorName,
    required this.facultyCode,
    required this.facultyName,
    required this.versionNumber,
    required this.versionStatus,
    required this.decisionNumber,
    required this.effectiveSemesterCode,
    required this.totalCredits,
    this.trackCount = 0,
  });

  final String programCode;
  final String programName;
  final String majorCode;
  final String majorName;
  final String facultyCode;
  final String facultyName;
  final String versionNumber;
  final String versionStatus;
  final String? decisionNumber;
  final String? effectiveSemesterCode;
  final String totalCredits;
  final int trackCount;

  @override
  List<Object?> get props => [
    programCode,
    programName,
    majorCode,
    majorName,
    facultyCode,
    facultyName,
    versionNumber,
    versionStatus,
    decisionNumber,
    effectiveSemesterCode,
    totalCredits,
    trackCount,
  ];
}
