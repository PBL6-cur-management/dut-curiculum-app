import '../model/cohort.dart';
import '../model/curriculum.dart';
import '../model/plo.dart';
import '../model/portal_context.dart';
import '../model/portal_program.dart';
import '../model/semester.dart';
import '../model/syllabus.dart';
import '../model/syllabus_attachment.dart';

abstract class PortalRepository {
  Future<List<Semester>> semesters();
  Future<List<Cohort>> cohorts();
  Future<({List<PortalProgram> items, int total})> programs({
    String? cohortCode,
    String? semesterCode,
    String? search,
    int page = 1,
  });
  Future<Curriculum> curriculum(PortalContext context);
  Future<List<Plo>> plos(PortalContext context);
  Future<Syllabus> syllabus(
    PortalContext context,
    String courseCode, {
    String? trackCode,
  });
  Future<String> downloadAttachment(
    PortalContext context,
    String courseCode,
    SyllabusAttachment attachment, {
    String? trackCode,
    int? revisionNumber,
    void Function(int received, int total)? onProgress,
  });
}
