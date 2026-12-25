import 'package:equatable/equatable.dart';

class CurriculumTrack extends Equatable {
  const CurriculumTrack({
    required this.code,
    required this.name,
    this.description,
    this.compulsoryCredits,
    this.electiveCredits,
  });

  final String code;
  final String name;
  final String? description;
  final String? compulsoryCredits;
  final String? electiveCredits;

  @override
  List<Object?> get props => [
    code,
    name,
    description,
    compulsoryCredits,
    electiveCredits,
  ];
}
