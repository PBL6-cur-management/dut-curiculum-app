import 'package:equatable/equatable.dart';

class ElectiveGroup extends Equatable {
  const ElectiveGroup({
    required this.code,
    required this.name,
    this.minCredits,
    this.minCourses,
  });

  final String code;
  final String name;
  final String? minCredits;
  final int? minCourses;

  @override
  List<Object?> get props => [code, name, minCredits, minCourses];
}
