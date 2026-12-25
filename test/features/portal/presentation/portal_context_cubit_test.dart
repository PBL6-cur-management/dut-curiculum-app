import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/core/network/api_exception.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/portal_program.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_state.dart';

import '../../../support/domain_samples.dart';
import '../../../support/test_doubles.dart';

PortalProgram _program(String code, {String version = '1.0'}) => PortalProgram(
  programCode: code,
  programName: 'Chương trình $code',
  majorCode: '7480201',
  majorName: 'Công nghệ Thông tin',
  facultyCode: '102',
  facultyName: 'Khoa Công nghệ Thông tin',
  versionNumber: version,
  versionStatus: 'ACTIVE',
  decisionNumber: null,
  effectiveSemesterCode: '2610',
  totalCredits: '150',
);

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
        page: any(named: 'page'),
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
    '429 failure on cohort change keeps committed context, blocks stale program selection, and retries failed filter',
    build: () => PortalContextCubit(portal),
    act: (cubit) async {
      await cubit.load();
      when(
        () => portal.programs(
          cohortCode: 'K2025',
          semesterCode: '2610',
          search: '',
          page: any(named: 'page'),
        ),
      ).thenThrow(
        const ApiException(
          statusCode: 429,
          code: 'HTTP',
          message: 'Hệ thống đang bận, vui lòng thử lại sau 30 giây.',
          retryAfterSeconds: 30,
        ),
      );
      await cubit.selectCohort('K2025');
      // Attempting to tap an old K2026 program while K2025 failed must be blocked.
      cubit.selectProgram('CNTT-CN-CNPM');

      expect(cubit.state.selectedCohortCode, 'K2026');
      expect(cubit.state.selectedProgramCode, 'CNTT-KS-K26');
      expect(cubit.state.context?.cohortCode, 'K2026');
      expect(cubit.state.context?.versionNumber, '1.0');
      expect(cubit.state.hasPendingFilter, isTrue);
      expect(cubit.state.pendingCohortCode, 'K2025');
      expect(
        cubit.state.programsErrorMessage,
        'Hệ thống đang bận, vui lòng thử lại sau 30 giây.',
      );

      final k25Program = _program('CNTT-KS-K25', version: '2.0');
      when(
        () => portal.programs(
          cohortCode: 'K2025',
          semesterCode: '2610',
          search: '',
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => (items: [k25Program], total: 1));

      await cubit.retryPrograms();
    },
    verify: (cubit) {
      expect(cubit.state.selectedCohortCode, 'K2025');
      expect(cubit.state.selectedProgramCode, 'CNTT-KS-K25');
      expect(cubit.state.context?.cohortCode, 'K2025');
      expect(cubit.state.context?.versionNumber, '2.0');
      expect(cubit.state.hasPendingFilter, isFalse);
      expect(cubit.state.programsErrorMessage, isNull);
    },
  );

  blocTest<PortalContextCubit, PortalContextState>(
    'loadMorePrograms fetches page 2 when total exceeds page size',
    build: () {
      final page1 = [for (var i = 1; i <= 50; i++) _program('CT-$i')];
      final page2 = [for (var i = 51; i <= 55; i++) _program('CT-$i')];
      when(
        () => portal.programs(
          cohortCode: any(named: 'cohortCode'),
          semesterCode: any(named: 'semesterCode'),
          search: any(named: 'search'),
          page: 1,
        ),
      ).thenAnswer((_) async => (items: page1, total: 55));
      when(
        () => portal.programs(
          cohortCode: any(named: 'cohortCode'),
          semesterCode: any(named: 'semesterCode'),
          search: any(named: 'search'),
          page: 2,
        ),
      ).thenAnswer((_) async => (items: page2, total: 55));
      return PortalContextCubit(portal);
    },
    act: (cubit) async {
      await cubit.load();
      expect(cubit.state.programs, hasLength(50));
      expect(cubit.state.hasMorePrograms, isTrue);
      await cubit.loadMorePrograms();
    },
    verify: (cubit) {
      expect(cubit.state.programs, hasLength(55));
      expect(cubit.state.hasMorePrograms, isFalse);
      expect(cubit.state.currentPage, 2);
      verify(
        () => portal.programs(
          cohortCode: 'K2026',
          semesterCode: '2610',
          search: '',
          page: 2,
        ),
      ).called(1);
    },
  );

  blocTest<PortalContextCubit, PortalContextState>(
    'filter and search calls before initial metadata load are ignored',
    build: () => PortalContextCubit(portal),
    act: (cubit) async {
      await cubit.selectCohort('K2025');
      await cubit.selectSemester('2610');
      await cubit.searchPrograms('CNTT');
    },
    verify: (_) {
      verifyNever(
        () => portal.programs(
          cohortCode: any(named: 'cohortCode'),
          semesterCode: any(named: 'semesterCode'),
          search: any(named: 'search'),
          page: any(named: 'page'),
        ),
      );
    },
  );

  blocTest<PortalContextCubit, PortalContextState>(
    'searchPrograms caps query at 100 characters',
    build: () => PortalContextCubit(portal),
    act: (cubit) async {
      await cubit.load();
      await cubit.searchPrograms('a' * 150);
    },
    verify: (_) {
      verify(
        () => portal.programs(
          cohortCode: 'K2026',
          semesterCode: '2610',
          search: 'a' * 100,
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
