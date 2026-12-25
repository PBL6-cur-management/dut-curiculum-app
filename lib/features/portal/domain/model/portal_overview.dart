import 'package:equatable/equatable.dart';

import 'portal_program.dart';
import 'semester.dart';

class PortalOverview extends Equatable {
  const PortalOverview({
    required this.cohortCode,
    required this.semester,
    required this.programs,
    required this.totalPrograms,
  });

  final String? cohortCode;
  final Semester? semester;
  final List<PortalProgram> programs;
  final int totalPrograms;

  @override
  List<Object?> get props => [cohortCode, semester, programs, totalPrograms];
}
