import 'package:flutter/widgets.dart';
import 'package:dut_curriculum_app/features/auth/domain/model/session_user.dart';
import 'package:dut_curriculum_app/features/portal/data/remote/dto/ddut_v1_dtos.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/cohort.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/curriculum.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/plo.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/portal_program.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/semester.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/syllabus.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import 'fixtures.dart';

Future<AppLocalizations> loadStrings() =>
    AppLocalizations.delegate.load(const Locale('vi'));

SessionUser sessionUser({bool mustChangePassword = false}) => SessionUser(
  id: 'local:demo.sinhvien',
  username: 'demo.sinhvien',
  userCode: '102260001',
  fullName: 'Sinh viên dDUT (Mô phỏng)',
  email: 'demo.sinhvien@sv1.dut.udn.vn',
  mustChangePassword: mustChangePassword,
  roleNames: const ['Sinh viên dDUT'],
);

List<Semester> semestersSample() =>
    DdutV1Parsers.parseSemesters(objectFixture('semesters'));

List<Cohort> cohortsSample() =>
    DdutV1Parsers.parseCohorts(objectFixture('cohorts'));

List<PortalProgram> programsSample() =>
    DdutV1Parsers.parseProgramCatalog(objectFixture('programs')).items;

Curriculum curriculumSample() =>
    DdutV1Parsers.parseProgramVersion(objectFixture('curriculum'));

List<Plo> plosSample() => curriculumSample().plos;

Syllabus syllabusSample() =>
    DdutV1Parsers.parseSyllabus(objectFixture('syllabus'));
