import 'package:injectable/injectable.dart';

import '../model/cohort.dart';
import '../model/curriculum.dart';
import '../model/plo.dart';
import '../model/portal_context.dart';
import '../model/portal_program.dart';
import '../model/semester.dart';
import '../model/syllabus.dart';
import '../model/syllabus_attachment.dart';
import '../repository/portal_repository.dart';

@injectable
class PortalUseCases {
  PortalUseCases(this._repository);

  final PortalRepository _repository;

  Future<List<Semester>> semesters() => _repository.semesters();

  Future<List<Cohort>> cohorts() => _repository.cohorts();

  Future<({List<PortalProgram> items, int total})> programs({
    String? cohortCode,
    String? semesterCode,
    String? search,
    int page = 1,
  }) => _repository.programs(
    cohortCode: cohortCode,
    semesterCode: semesterCode,
    search: search,
    page: page,
  );

  Future<Curriculum> curriculum(PortalContext context) =>
      _repository.curriculum(context);

  Future<List<Plo>> plos(PortalContext context) => _repository.plos(context);

  Future<Syllabus> syllabus(
    PortalContext context,
    String courseCode, {
    String? trackCode,
  }) => _repository.syllabus(context, courseCode, trackCode: trackCode);

  Future<String> downloadAttachment(
    PortalContext context,
    String courseCode,
    SyllabusAttachment attachment, {
    String? trackCode,
    int? revisionNumber,
    void Function(int received, int total)? onProgress,
  }) => _repository.downloadAttachment(
    context,
    courseCode,
    attachment,
    trackCode: trackCode,
    revisionNumber: revisionNumber,
    onProgress: onProgress,
  );
}
