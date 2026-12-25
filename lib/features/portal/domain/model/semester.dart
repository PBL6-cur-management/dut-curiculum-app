import 'package:equatable/equatable.dart';

class Semester extends Equatable {
  const Semester({
    required this.code,
    required this.academicYear,
    required this.termInYear,
    required this.startDateMs,
    this.isStarted = true,
  });

  final String code;
  final String academicYear;
  final int termInYear;
  final int? startDateMs;
  final bool isStarted;

  @override
  List<Object?> get props => [code, academicYear, termInYear, startDateMs, isStarted];
}
