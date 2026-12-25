import 'package:flutter_test/flutter_test.dart';
import 'package:dut_curriculum_app/core/network/contract_exception.dart';
import 'package:dut_curriculum_app/features/portal/data/remote/dto/ddut_v1_dtos.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/course_requisite.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/material_kind.dart';

import '../../../support/fixtures.dart';

void main() {
  test('parses /v1/hoc-ky semesters', () {
    final semesters = DdutV1Parsers.parseSemesters(objectFixture('semesters'));
    expect(semesters, hasLength(2));
    expect(semesters.first.code, '2610');
    expect(semesters.first.isStarted, isTrue);
    expect(semesters.first.startDateMs, isNotNull);
  });

  test('parses /v1/khoa cohorts', () {
    final cohorts = DdutV1Parsers.parseCohorts(objectFixture('cohorts'));
    expect(cohorts, hasLength(2));
    expect(cohorts.first.cohortCode, 'K2026');
    expect(cohorts.first.programCount, 59);
  });

  test('parses /v1/chuong-trinh catalog', () {
    final page = DdutV1Parsers.parseProgramCatalog(objectFixture('programs'));
    expect(page.cohortCode, 'K2026');
    expect(page.semesterCode, '2610');
    expect(page.total, 2);
    expect(page.items.first.programCode, 'CNTT-KS-K26');
    expect(page.items.first.versionNumber, '1.0');
  });

  test('parses /v1/chuong-trinh/:maCT/phien-ban/:soPB with tracks, requisites, and PLOs', () {
    final cur = DdutV1Parsers.parseProgramVersion(objectFixture('curriculum'));
    expect(cur.programCode, 'CNTT-KS-K26');
    expect(cur.tracks, hasLength(2));
    expect(cur.plos, hasLength(2));
    expect(cur.terms, hasLength(2));
    expect(cur.terms.first.credits, '3');
    final elective = cur.terms.first.courses[1];
    expect(elective.trackCode, 'CNPM');
    expect(elective.trackName, 'Công nghệ phần mềm');
    expect(elective.groupName, 'Tự chọn Công nghệ phần mềm');
    expect(elective.requisites.single.type, RequisiteType.prerequisite);
    expect(elective.requisites.single.minScore, '4');
  });

  test('parses /v1/hoc-phan/:maHP/de-cuong with 2026 fields and attachments', () {
    final syl = DdutV1Parsers.parseSyllabus(objectFixture('syllabus'));
    expect(syl.courseCode, '1025060');
    expect(syl.revisionNumber, 1);
    expect(syl.assessments, hasLength(2));
    expect(syl.attachments.single.fileName, 'de-cuong-1025060.pdf');
    expect(syl.attachments.single.kind, MaterialKind.signedSyllabus);
    expect(syl.primaryReferences, contains('Giáo trình chính'));
    expect(syl.lecturers, isNotNull);
  });

  test('throws ContractException on malformed /v1 payload', () {
    expect(
      () => DdutV1Parsers.parseSemesters({'items': 'invalid'}),
      throwsA(isA<ContractException>()),
    );
  });
}
