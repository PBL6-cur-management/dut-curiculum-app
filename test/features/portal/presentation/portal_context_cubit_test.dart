import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/core/network/api_exception.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_state.dart';

import '../../../support/domain_samples.dart';
import '../../../support/test_doubles.dart';

void main() {
  late MockPortalUseCases portal;

  setUp(() {
    portal = MockPortalUseCases();
    when(() => portal.semesters()).thenAnswer((_) async => semestersSample());
    when(() => portal.cohorts()).thenAnswer((_) async => cohortsSample());
    when(
      () => portal.programs(
        cohortCode: any(named: 'cohortCode'),
        semesterCode: any(named: 'semesterCode'),
        search: any(named: 'search'),
      ),
    ).thenAnswer((_) async => (items: programsSample(), total: 2));
  });

  blocTest<PortalContextCubit, PortalContextState>(
    'load resolves default started semester, latest cohort, and preferred program',
    build: () => PortalContextCubit(portal),
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.selectedCohortCode, 'K2026');
      expect(cubit.state.selectedSemesterCode, '2610');
      expect(cubit.state.selectedProgramCode, 'CNTT-KS-K26');
      expect(cubit.state.context, portalContext);
    },
  );

  blocTest<PortalContextCubit, PortalContextState>(
    'selectCohort reloads programs for the chosen cohort',
    build: () => PortalContextCubit(portal),
    act: (cubit) async {
      await cubit.load();
      await cubit.selectCohort('K2025');
    },
    verify: (cubit) {
      expect(cubit.state.selectedCohortCode, 'K2025');
      verify(
        () => portal.programs(
          cohortCode: 'K2025',
          semesterCode: '2610',
          search: '',
        ),
      ).called(1);
    },
  );

  blocTest<PortalContextCubit, PortalContextState>(
    'load failure surfaces real error message',
    build: () {
      when(() => portal.semesters()).thenThrow(
        const ApiException(
          statusCode: 401,
          code: 'API_KEY_INVALID',
          message: 'Khóa API không hợp lệ',
        ),
      );
      return PortalContextCubit(portal);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const PortalContextState(),
      const PortalContextState(
        isLoading: false,
        errorMessage: 'Khóa API không hợp lệ',
      ),
    ],
  );
}
