import 'package:equatable/equatable.dart';

class SyllabusTarget extends Equatable {
  const SyllabusTarget({required this.courseCode, this.trackCode});

  final String courseCode;
  final String? trackCode;

  @override
  List<Object?> get props => [courseCode, trackCode];
}
