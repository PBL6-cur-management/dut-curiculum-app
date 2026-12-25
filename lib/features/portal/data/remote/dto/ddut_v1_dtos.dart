import '../../../../../common/extensions/date_parsing.dart';
import '../../../../../core/network/contract_exception.dart';
import '../../../domain/model/cohort.dart';
import '../../../domain/model/course_requisite.dart';
import '../../../domain/model/curriculum.dart';
import '../../../domain/model/curriculum_course.dart';
import '../../../domain/model/curriculum_term.dart';
import '../../../domain/model/curriculum_track.dart';
import '../../../domain/model/material_kind.dart';
import '../../../domain/model/plo.dart';
import '../../../domain/model/portal_program.dart';
import '../../../domain/model/semester.dart';
import '../../../domain/model/syllabus.dart';
import '../../../domain/model/syllabus_assessment.dart';
import '../../../domain/model/syllabus_attachment.dart';
import '../../../domain/model/syllabus_clo.dart';
import '../../../domain/model/syllabus_week.dart';

String _reqString(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is String) return value;
  throw ContractException('$key expected String');
}

String? _optString(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw ContractException('$key expected String?');
}

int _reqInt(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw ContractException('$key expected int');
}

bool _optBool(Map<String, dynamic> map, String key, {bool fallback = false}) {
  final value = map[key];
  if (value == null) return fallback;
  if (value is bool) return value;
  throw ContractException('$key expected bool');
}

Map<String, dynamic> _reqMap(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is Map<String, dynamic>) return value;
  throw ContractException('$key expected Map');
}

List<Map<String, dynamic>> _reqMapList(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is! List) throw ContractException('$key expected List');
  return value.map((item) {
    if (item is Map<String, dynamic>) return item;
    throw ContractException('$key element expected Map');
  }).toList();
}

List<Map<String, dynamic>> _optMapList(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value == null) return const [];
  if (value is! List) throw ContractException('$key expected List');
  return value.map((item) {
    if (item is Map<String, dynamic>) return item;
    throw ContractException('$key element expected Map');
  }).toList();
}

abstract final class DdutV1Parsers {
  static List<Semester> parseSemesters(Map<String, dynamic> body) {
    final items = _reqMapList(body, 'items');
    return List.unmodifiable(
      items.map((row) {
        final rawStart = _optString(row, 'startDate');
        return Semester(
          code: _reqString(row, 'semesterCode'),
          academicYear: _reqString(row, 'academicYear'),
          termInYear: _reqInt(row, 'termInYear'),
          startDateMs: rawStart == null ? null : parseDateOnly(rawStart),
          isStarted: _optBool(row, 'isStarted', fallback: rawStart != null),
        );
      }),
    );
  }

  static List<Cohort> parseCohorts(Map<String, dynamic> body) {
    final items = _reqMapList(body, 'items');
    return List.unmodifiable(
      items.map(
        (row) => Cohort(
          cohortCode: _reqString(row, 'cohortCode'),
          intakeYear: _reqInt(row, 'intakeYear'),
          programCount: _reqInt(row, 'programCount'),
        ),
      ),
    );
  }

  static ({
    String? cohortCode,
    String? semesterCode,
    List<PortalProgram> items,
    int total,
  })
  parseProgramCatalog(Map<String, dynamic> body) {
    final items = _reqMapList(body, 'items');
    return (
      cohortCode: _optString(body, 'cohortCode'),
      semesterCode: _optString(body, 'semesterCode'),
      total: _reqInt(body, 'total'),
      items: List.unmodifiable(
        items.map(
          (row) => PortalProgram(
            programCode: _reqString(row, 'programCode'),
            programName: _reqString(row, 'programName'),
            majorCode: _reqString(row, 'majorCode'),
            majorName: _reqString(row, 'majorName'),
            facultyCode: _reqString(row, 'facultyCode'),
            facultyName: _reqString(row, 'facultyName'),
            versionNumber: _reqString(row, 'versionNumber'),
            versionStatus: _reqString(row, 'versionStatus'),
            decisionNumber: _optString(row, 'decisionNumber'),
            effectiveSemesterCode: _optString(row, 'effectiveSemesterCode'),
            totalCredits: _reqString(row, 'totalCredits'),
            trackCount: _reqInt(row, 'trackCount'),
          ),
        ),
      ),
    );
  }

  static Curriculum parseProgramVersion(Map<String, dynamic> body) {
    final trackRows = _optMapList(body, 'tracks');
    final tracks = List<CurriculumTrack>.unmodifiable(
      trackRows.map(
        (row) => CurriculumTrack(
          code: _reqString(row, 'trackCode'),
          name: _reqString(row, 'trackName'),
          description: _optString(row, 'description'),
          compulsoryCredits: _optString(row, 'compulsoryCredits'),
          electiveCredits: _optString(row, 'electiveCredits'),
        ),
      ),
    );
    final trackNameByCode = {for (final t in tracks) t.code: t.name};

    final groupRows = _optMapList(body, 'electiveGroups');
    final groupNameByCode = {
      for (final g in groupRows)
        _reqString(g, 'groupCode'): _reqString(g, 'groupName'),
    };

    final semesterRows = _reqMapList(body, 'semesters');
    final terms = List<CurriculumTerm>.unmodifiable(
      semesterRows.map((termRow) {
        final itemRows = _reqMapList(termRow, 'items');
        var compulsoryTotal = 0.0;
        final courses = List<CurriculumCourse>.unmodifiable(
          itemRows.map((row) {
            final course = _reqMap(row, 'course');
            final credits = _reqString(row, 'credits');
            final isElective = _optBool(row, 'isElective');
            if (!isElective) {
              compulsoryTotal += double.tryParse(credits) ?? 0;
            }
            final trackCode = _optString(row, 'trackCode');
            final groupCode = _optString(row, 'electiveGroupCode');
            final requisites = List<CourseRequisite>.unmodifiable(
              _optMapList(row, 'requisites').map((reqRow) {
                final source = _reqMap(reqRow, 'sourceCourse');
                return CourseRequisite(
                  sourceCourseCode: _reqString(source, 'courseCode'),
                  sourceCourseName: _reqString(source, 'courseName'),
                  type: RequisiteType.parse(_reqString(reqRow, 'relationType')),
                  minScore: _optString(reqRow, 'minScore'),
                );
              }),
            );
            return CurriculumCourse(
              courseCode: _reqString(course, 'courseCode'),
              courseName: _reqString(course, 'courseName'),
              credits: credits,
              sortOrder: _reqInt(row, 'sortOrder'),
              blockSymbol: _optString(row, 'blockSymbol'),
              isElective: isElective,
              groupCode: groupCode,
              groupName:
                  _optString(row, 'electiveGroupName') ??
                  (groupCode == null ? null : groupNameByCode[groupCode]),
              trackCode: trackCode,
              trackName:
                  _optString(row, 'trackName') ??
                  (trackCode == null ? null : trackNameByCode[trackCode]),
              htDa: _optBool(row, 'htDa'),
              tqDa: _optBool(row, 'tqDa'),
              minStudiedScore: _optString(row, 'minStudiedScore'),
              minTransferScore: _optString(row, 'minTransferScore'),
              note: _optString(row, 'note'),
              hasSyllabus: _optBool(row, 'hasSyllabus'),
              requisites: requisites,
            );
          }),
        );
        final formattedCredits = compulsoryTotal == compulsoryTotal.truncate()
            ? compulsoryTotal.toInt().toString()
            : compulsoryTotal.toStringAsFixed(2);
        return CurriculumTerm(
          plannedSemester: _reqInt(termRow, 'plannedSemester'),
          credits: formattedCredits,
          courses: courses,
        );
      }),
    );

    final plos = List<Plo>.unmodifiable(
      _optMapList(body, 'plos').map(
        (row) => Plo(
          code: _reqString(row, 'ploCode'),
          description: _reqString(row, 'description'),
          competencyGroup: _optString(row, 'competencyGroup'),
        ),
      ),
    );

    return Curriculum(
      programCode: _reqString(body, 'programCode'),
      programName: _reqString(body, 'programName'),
      majorCode: _reqString(body, 'majorCode'),
      majorName: _reqString(body, 'majorName'),
      versionNumber: _reqString(body, 'versionNumber'),
      decisionNumber: _optString(body, 'decisionNumber'),
      totalCredits: _reqString(body, 'totalCredits'),
      compulsoryCredits: _reqString(body, 'compulsoryCredits'),
      electiveCredits: _reqString(body, 'electiveCredits'),
      terms: terms,
      tracks: tracks,
      plos: plos,
    );
  }

  static Syllabus parseSyllabus(Map<String, dynamic> body) {
    final row = _reqMap(body, 'syllabus');
    final publishedAt = _optString(row, 'publishedAt');
    return Syllabus(
      courseCode: _reqString(row, 'courseCode'),
      courseName: _reqString(row, 'courseName'),
      credits: _reqString(row, 'credits'),
      revisionNumber: _reqInt(row, 'revisionNumber'),
      publishedAtMs: publishedAt == null ? null : parseTimestamp(publishedAt),
      courseDescription: _optString(row, 'courseDescription'),
      objectives: _optString(row, 'objectives'),
      teachingMethods: _optString(row, 'teachingMethods'),
      assessmentMethods: _optString(row, 'assessmentMethods'),
      references: _optString(row, 'references'),
      primaryReferences: _optString(row, 'primaryReferences'),
      academicEthics: _optString(row, 'academicEthics'),
      otherContent: _optString(row, 'otherContent'),
      studentDuties: _optString(row, 'studentDuties'),
      timeAllocation: row['timeAllocation'],
      lecturers: row['lecturers'],
      clos: List.unmodifiable(
        _optMapList(row, 'clos').map(
          (clo) => SyllabusClo(
            code: _reqString(clo, 'cloCode'),
            description: _reqString(clo, 'description'),
          ),
        ),
      ),
      weeks: List.unmodifiable(
        _optMapList(row, 'weeks').map(
          (week) => SyllabusWeek(
            label: _reqString(week, 'weekLabel'),
            content: _reqString(week, 'content'),
          ),
        ),
      ),
      assessments: List.unmodifiable(
        _optMapList(row, 'assessments').map(
          (item) => SyllabusAssessment(
            code: _reqString(item, 'componentCode'),
            name: _reqString(item, 'componentName'),
            weight: _reqString(item, 'weight'),
            form: _optString(item, 'assessmentForm'),
          ),
        ),
      ),
      attachments: List.unmodifiable(
        _optMapList(row, 'attachments').map(
          (att) => SyllabusAttachment(
            fileName: _reqString(att, 'fileName'),
            kind: MaterialKind.parse(_reqString(att, 'materialKind')),
            sizeBytes: _reqInt(att, 'sizeBytes'),
          ),
        ),
      ),
    );
  }
}
