import 'package:injectable/injectable.dart';

import '../domain/model/cohort.dart';
import '../domain/model/curriculum.dart';
import '../domain/model/plo.dart';
import '../domain/model/portal_context.dart';
import '../domain/model/portal_program.dart';
import '../domain/model/semester.dart';
import '../domain/model/syllabus.dart';
import '../domain/model/syllabus_attachment.dart';
import '../domain/repository/portal_repository.dart';
import 'remote/portal_api.dart';

@Singleton(as: PortalRepository)
class PortalRepositoryImpl implements PortalRepository {
  PortalRepositoryImpl(this._api);

  final PortalApi _api;
  final Map<String, Curriculum> _versionCache = {};

  @override
  Future<List<Semester>> semesters() async {
    final items = (await _api.semesters()).toList();
    items.sort((left, right) {
      final leftMs = left.startDateMs ?? -1;
      final rightMs = right.startDateMs ?? -1;
      if (leftMs != rightMs) return rightMs.compareTo(leftMs);
      return right.code.compareTo(left.code);
    });
    return List.unmodifiable(items);
  }

  @override
  Future<List<Cohort>> cohorts() async {
    final items = (await _api.cohorts()).toList();
    items.sort((left, right) {
      if (left.intakeYear != right.intakeYear) {
        return right.intakeYear.compareTo(left.intakeYear);
      }
      return right.cohortCode.compareTo(left.cohortCode);
    });
    return List.unmodifiable(items);
  }

  @override
  Future<({List<PortalProgram> items, int total})> programs({
    String? cohortCode,
    String? semesterCode,
    String? search,
    int page = 1,
  }) async {
    final result = await _api.programs(
      cohortCode: cohortCode,
      semesterCode: semesterCode,
      search: search,
      page: page,
    );
    return (items: result.items, total: result.total);
  }

  @override
  Future<Curriculum> curriculum(PortalContext context) async {
    final key = '${context.programCode}@${context.versionNumber}';
    final cached = _versionCache[key];
    if (cached != null) return cached;
    final loaded = await _api.programVersion(
      context.programCode,
      context.versionNumber,
    );
    _versionCache[key] = loaded;
    return loaded;
  }

  @override
  Future<List<Plo>> plos(PortalContext context) async =>
      (await curriculum(context)).plos;

  @override
  Future<Syllabus> syllabus(
    PortalContext context,
    String courseCode, {
    String? trackCode,
  }) => _api.syllabus(context, courseCode, trackCode: trackCode);

  @override
  Future<String> downloadAttachment(
    PortalContext context,
    String courseCode,
    SyllabusAttachment attachment, {
    String? trackCode,
    int? revisionNumber,
    void Function(int received, int total)? onProgress,
  }) => _api.downloadAttachment(
    context,
    courseCode,
    attachment,
    trackCode: trackCode,
    revisionNumber: revisionNumber,
    onProgress: onProgress,
  );
}
