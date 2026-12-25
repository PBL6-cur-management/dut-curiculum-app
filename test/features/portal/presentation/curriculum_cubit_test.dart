import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/core/network/api_exception.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/curriculum.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/curriculum_course.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/curriculum_term.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/curriculum_track.dart';
import 'package:dut_curriculum_app/features/portal/presentation/curriculum/curriculum_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/curriculum/curriculum_state.dart';

import '../../../support/domain_samples.dart';
import '../../../support/test_doubles.dart';

void main() {
  late MockPortalUseCases portal;

  setUp(() => portal = MockPortalUseCases());

  blocTest<CurriculumCubit, CurriculumState>(
    'load fetches curriculum and supports track + course filters',
    build: () {
      when(
        () => portal.curriculum(portalContext),
      ).thenAnswer((_) async => curriculumSample());
      return CurriculumCubit(portal, portalContext);
    },
    act: (cubit) async {
      await cubit.load();
      cubit.setTrack('CNPM');
      cubit.setFilter(CurriculumCourseFilter.elective);
    },
    verify: (cubit) {
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.trackCode, 'CNPM');
      expect(cubit.state.filter, CurriculumCourseFilter.elective);
      expect(cubit.state.terms, hasLength(1));
      expect(cubit.state.terms.single.courses.single.courseCode, '1025070');
    },
  );

  blocTest<CurriculumCubit, CurriculumState>(
    'recalculates term compulsory credits for common + selected track only',
    build: () {
      const multiTrackCurriculum = Curriculum(
        programCode: 'CNTT-KS-K26',
        programName: 'Kỹ sư CNTT',
        majorCode: '7480201',
        majorName: 'CNTT',
        versionNumber: '1.0',
        decisionNumber: null,
        totalCredits: '155',
        compulsoryCredits: '125',
        electiveCredits: '30',
        tracks: [
          CurriculumTrack(code: 'CNPM', name: 'Công nghệ phần mềm'),
          CurriculumTrack(code: 'HTTT', name: 'Hệ thống thông tin'),
        ],
        terms: [
          CurriculumTerm(
            plannedSemester: 1,
            credits: '17',
            courses: [
              CurriculumCourse(
                courseCode: 'COMMON1',
                courseName: 'Khung chung',
                credits: '10',
                sortOrder: 1,
                isElective: false,
                hasSyllabus: true,
              ),
              CurriculumCourse(
                courseCode: 'CNPM1',
                courseName: 'Bắt buộc CNPM',
                credits: '3',
                sortOrder: 2,
                isElective: false,
                hasSyllabus: true,
                trackCode: 'CNPM',
              ),
              CurriculumCourse(
                courseCode: 'HTTT1',
                courseName: 'Bắt buộc HTTT',
                credits: '4',
                sortOrder: 3,
                isElective: false,
                hasSyllabus: true,
                trackCode: 'HTTT',
              ),
              CurriculumCourse(
                courseCode: 'CNPM_E',
                courseName: 'Tự chọn CNPM',
                credits: '3',
                sortOrder: 4,
                isElective: true,
                hasSyllabus: false,
                trackCode: 'CNPM',
              ),
            ],
          ),
        ],
      );
      when(
        () => portal.curriculum(portalContext),
      ).thenAnswer((_) async => multiTrackCurriculum);
      return CurriculumCubit(portal, portalContext);
    },
    act: (cubit) async {
      await cubit.load();
      expect(cubit.state.terms.single.credits, '17');
      cubit.setTrack('CNPM');
      expect(cubit.state.terms.single.credits, '13');
      cubit.setTrack('HTTT');
      expect(cubit.state.terms.single.credits, '14');
    },
    verify: (cubit) {
      expect(cubit.state.terms.single.credits, '14');
    },
  );

  blocTest<CurriculumCubit, CurriculumState>(
    'failure surfaces real error message',
    build: () {
      when(() => portal.curriculum(portalContext)).thenThrow(
        const ApiException(
          statusCode: 500,
          code: 'HTTP',
          message: 'Lỗi tải khung CTĐT',
        ),
      );
      return CurriculumCubit(portal, portalContext);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const CurriculumState(),
      const CurriculumState(
        isLoading: false,
        errorMessage: 'Lỗi tải khung CTĐT',
      ),
    ],
  );
}
