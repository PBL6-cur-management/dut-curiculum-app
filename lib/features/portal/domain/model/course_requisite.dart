import 'package:equatable/equatable.dart';

import '../../../../core/network/contract_exception.dart';

enum RequisiteType {
  prerequisite,
  prior,
  corequisite;

  static RequisiteType parse(String wire) => switch (wire) {
    'PREREQUISITE' => prerequisite,
    'PRIOR' => prior,
    'COREQUISITE' => corequisite,
    _ => throw ContractException(wire),
  };
}

class CourseRequisite extends Equatable {
  const CourseRequisite({
    required this.sourceCourseCode,
    required this.sourceCourseName,
    required this.type,
    this.minScore,
  });

  final String sourceCourseCode;
  final String sourceCourseName;
  final RequisiteType type;
  final String? minScore;

  @override
  List<Object?> get props => [sourceCourseCode, sourceCourseName, type, minScore];
}
