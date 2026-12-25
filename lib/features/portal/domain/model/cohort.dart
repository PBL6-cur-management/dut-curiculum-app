import 'package:equatable/equatable.dart';

class Cohort extends Equatable {
  const Cohort({
    required this.cohortCode,
    required this.intakeYear,
    required this.programCount,
  });

  final String cohortCode;
  final int intakeYear;
  final int programCount;

  @override
  List<Object?> get props => [cohortCode, intakeYear, programCount];
}
