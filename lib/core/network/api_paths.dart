abstract final class ApiPaths {
  static const v1Prefix = '/v1/';
  static const v1Semesters = '/v1/hoc-ky';
  static const v1Cohorts = '/v1/khoa';
  static const v1Programs = '/v1/chuong-trinh';

  static String v1ProgramVersion(String programCode, String versionNumber) =>
      '/v1/chuong-trinh/${Uri.encodeComponent(programCode)}'
      '/phien-ban/${Uri.encodeComponent(versionNumber)}';

  static String v1Syllabus(String courseCode) =>
      '/v1/hoc-phan/${Uri.encodeComponent(courseCode)}/de-cuong';

  static String v1SyllabusAttachment(String courseCode, String fileName) =>
      '${v1Syllabus(courseCode)}/tep/${Uri.encodeComponent(fileName)}';
}
