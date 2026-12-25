import 'package:equatable/equatable.dart';

class PortalContext extends Equatable {
  const PortalContext({
    required this.programCode,
    required this.versionNumber,
    required this.semesterCode,
    this.cohortCode,
  });

  final String programCode;
  final String versionNumber;
  final String semesterCode;
  final String? cohortCode;

  @override
  List<Object?> get props => [
    programCode,
    versionNumber,
    semesterCode,
    cohortCode,
  ];
}
