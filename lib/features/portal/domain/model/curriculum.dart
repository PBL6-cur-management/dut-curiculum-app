import 'package:equatable/equatable.dart';

import 'curriculum_term.dart';
import 'curriculum_track.dart';
import 'elective_group.dart';
import 'plo.dart';

class Curriculum extends Equatable {
  const Curriculum({
    required this.programCode,
    required this.programName,
    required this.majorCode,
    required this.majorName,
    required this.versionNumber,
    required this.decisionNumber,
    required this.totalCredits,
    required this.compulsoryCredits,
    required this.electiveCredits,
    required this.terms,
    this.tracks = const [],
    this.electiveGroups = const [],
    this.plos = const [],
  });

  final String programCode;
  final String programName;
  final String majorCode;
  final String majorName;
  final String versionNumber;
  final String? decisionNumber;
  final String totalCredits;
  final String compulsoryCredits;
  final String electiveCredits;
  final List<CurriculumTerm> terms;
  final List<CurriculumTrack> tracks;
  final List<ElectiveGroup> electiveGroups;
  final List<Plo> plos;

  @override
  List<Object?> get props => [
    programCode,
    programName,
    majorCode,
    majorName,
    versionNumber,
    decisionNumber,
    totalCredits,
    compulsoryCredits,
    electiveCredits,
    terms,
    tracks,
    electiveGroups,
    plos,
  ];
}
