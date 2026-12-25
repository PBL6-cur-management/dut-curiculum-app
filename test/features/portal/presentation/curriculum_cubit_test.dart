import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/core/network/api_exception.dart';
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
