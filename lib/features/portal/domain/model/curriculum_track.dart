import 'package:equatable/equatable.dart';

class CurriculumTrack extends Equatable {
  const CurriculumTrack({
    required this.code,
    required this.name,
    this.englishName,
    this.description,
    this.sortOrder,
    this.compulsoryCredits,
    this.electiveCredits,
  });

  final String code;
  final String name;
  final String? englishName;
  final String? description;
  final int? sortOrder;
  final String? compulsoryCredits;
  final String? electiveCredits;

  @override
  List<Object?> get props => [
    code,
    name,
    englishName,
    description,
    sortOrder,
    compulsoryCredits,
    electiveCredits,
  ];
}
