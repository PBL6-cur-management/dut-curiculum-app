import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/common/routes/app_router.dart';
import 'package:dut_curriculum_app/common/routes/go_router_refresh_stream.dart';
import 'package:dut_curriculum_app/common/routes/route_paths.dart';
import 'package:dut_curriculum_app/core/di/getit_utils.dart';
import 'package:dut_curriculum_app/core/session/session_events.dart';
import 'package:dut_curriculum_app/features/auth/presentation/session/session_cubit.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/cohort.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/portal_context.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/semester.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/syllabus_target.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/portal_page.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_bar.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_sheet.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_state.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_route.dart';
import 'package:dut_curriculum_app/features/portal/presentation/curriculum/curriculum_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/plos/plos_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/syllabus/syllabus_cubit.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../support/domain_samples.dart';
import '../../../support/portal_widget_harness.dart';
import '../../../support/test_doubles.dart';

void main() {
  final base = portalContextStateSample();

  group('real router context ownership', () {
    late MockPortalUseCases service;
    late SessionEvents events;
    late SessionCubit session;
    late PortalContextCubit contextCubit;
    late GoRouter router;
    late GoRouterRefreshStream refresh;
    final created = <BlocBase<dynamic>>[];
    final requested = <PortalContext>[];

    setUpAll(() {
      registerFallbackValue(portalContext);
      registerFallbackValue(syllabusTarget);
    });

    setUp(() async {
      service = MockPortalUseCases();
      final auth = MockAuthUseCases();
      events = SessionEvents();
      session = SessionCubit(auth, events);
      when(() => auth.currentUser()).thenAnswer((_) async => sessionUser());
      await session.restore();

      when(() => service.semesters()).thenAnswer((_) async => base.semesters);
      when(() => service.cohorts()).thenAnswer((_) async => base.cohorts);
      when(
        () => service.programs(
          cohortCode: any(named: 'cohortCode'),
          semesterCode: any(named: 'semesterCode'),
          search: any(named: 'search'),
          page: any(named: 'page'),
        ),
      ).thenAnswer(
        (_) async => (items: base.programs, total: base.programs.length),
      );
      when(() => service.curriculum(any())).thenAnswer((call) async {
        requested.add(call.positionalArguments.first as PortalContext);
        return curriculumSample();
      });
      when(
        () => service.syllabus(
          any(),
          any(),
          trackCode: any(named: 'trackCode'),
        ),
      ).thenAnswer((call) async {
        requested.add(call.positionalArguments.first as PortalContext);
        return syllabusSample();
      });
      when(() => service.plos(any())).thenAnswer((call) async {
        requested.add(call.positionalArguments.first as PortalContext);
        return plosSample();
      });

      contextCubit = PortalContextCubit(service);
      getIt.registerFactory<PortalContextCubit>(() => contextCubit);
      getIt.registerFactoryParam<CurriculumCubit, PortalContext, void>((
        context,
        _,
      ) {
        final cubit = CurriculumCubit(service, context);
        created.add(cubit);
        return cubit;
      });
      getIt.registerFactoryParam<SyllabusCubit, PortalContext, SyllabusTarget>((
        context,
        target,
      ) {
        final cubit = SyllabusCubit(
          service,
          MockAttachmentViewer(),
          context,
          target,
        );
        created.add(cubit);
        return cubit;
      });
      getIt.registerFactoryParam<PlosCubit, PortalContext, void>((context, _) {
        final cubit = PlosCubit(service, context);
        created.add(cubit);
        return cubit;
      });
      refresh = GoRouterRefreshStream(session.stream);
      router = buildRouter(session, refresh: refresh);
    });

    tearDown(() async {
      router.dispose();
      refresh.dispose();
      await getIt.reset();
      await session.close();
      await events.dispose();
      created.clear();
      requested.clear();
    });

    Future<void> pumpApp(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(
        const Size(portalTestWidth, portalTestHeight),
      );
      addTearDown(() => tester.binding.setSurfaceSize(null));
      router.go(RoutePaths.curriculum);
      await tester.pumpWidget(
        BlocProvider.value(
          value: session,
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('curriculum routes share one context owner', (tester) async {
      await pumpApp(tester);
      final context = contextCubit.state.context!;
      for (final path in [
        RoutePaths.curriculum,
        RoutePaths.curriculumProgram,
        RoutePaths.syllabusFor('1025060'),
        RoutePaths.plos,
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(find.byType(PortalContextBar), findsOneWidget);
        expect(
          tester
              .element(find.byType(PortalContextBar))
              .read<PortalContextCubit>(),
          same(contextCubit),
        );
        expect(contextCubit.state.context, context);
        expect(tester.takeException(), isNull);
      }
      expect(requested, isNotEmpty);
      expect(requested.every((value) => value == context), isTrue);
    });

    testWidgets('switching program in sheet disposes previous screen cubit', (
      tester,
    ) async {
      await pumpApp(tester);
      router.go(RoutePaths.curriculumProgram);
      await tester.pumpAndSettle();
      final old = created.last;
      final alternate = base.programs[1];

      await tester.tap(find.byType(PortalContextBar));
      await tester.pumpAndSettle();
      expect(find.byType(PortalContextSheet), findsOneWidget);
      await tester.ensureVisible(find.text(alternate.programName).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(alternate.programName).last);
      await tester.pumpAndSettle();

      expect(contextCubit.state.selectedProgramCode, alternate.programCode);
      expect(old.isClosed, isTrue);
      expect(requested.last.programCode, alternate.programCode);
    });
  });

  testWidgets('context bar shows cohort, semester, and version', (
    tester,
  ) async {
    final cubit = MockPortalContextCubit();
    whenListen(
      cubit,
      const Stream<PortalContextState>.empty(),
      initialState: base,
    );
    await tester.pumpWidget(
      portalHarness(
        contextCubit: cubit,
        child: PortalRoute(
          builder: (_, _) =>
              const PortalPage(title: 'Mẫu', body: Text('Nội dung')),
        ),
      ),
    );
    final strings = await loadStrings();
    expect(find.text('K2026'), findsOneWidget);
    expect(find.text('2610'), findsOneWidget);
    expect(find.text(strings.fieldValue(strings.version, '1.0')), findsOneWidget);
  });

  testWidgets('error gate retries shared owner without leaking body', (
    tester,
  ) async {
    final cubit = MockPortalContextCubit();
    whenListen(
      cubit,
      const Stream<PortalContextState>.empty(),
      initialState: const PortalContextState(
        isLoading: false,
        errorMessage: 'Lỗi ngữ cảnh',
      ),
    );
    when(() => cubit.load()).thenAnswer((_) async {});
    await tester.pumpWidget(
      portalHarness(
        contextCubit: cubit,
        child: PortalRoute(builder: (_, _) => const Text('Nội dung ẩn')),
      ),
    );
    expect(find.text('Nội dung ẩn'), findsNothing);
    await tester.tap(find.text((await loadStrings()).retry));
    verify(() => cubit.load()).called(1);
  });

  testWidgets('PortalRoute blocks child body while isLoadingPrograms is true', (
    tester,
  ) async {
    final cubit = MockPortalContextCubit();
    whenListen(
      cubit,
      const Stream<PortalContextState>.empty(),
      initialState: base.copyWith(isLoadingPrograms: true),
    );
    await tester.pumpWidget(
      portalHarness(
        contextCubit: cubit,
        child: PortalRoute(builder: (_, _) => const Text('Nội dung lệch')),
      ),
    );
    expect(find.text('Nội dung lệch'), findsNothing);
  });

  testWidgets(
    'sheet shows error banner with retry and hides stale programs on failed filter switch',
    (tester) async {
      final cubit = MockPortalContextCubit();
      whenListen(
        cubit,
        const Stream<PortalContextState>.empty(),
        initialState: base.copyWith(
          hasPendingFilter: true,
          pendingCohortCode: 'K2025',
          pendingSemesterCode: '2610',
          programsErrorMessage: 'Hệ thống đang bận, vui lòng thử lại sau 30 giây.',
        ),
      );
      when(() => cubit.retryPrograms()).thenAnswer((_) async {});

      await tester.pumpWidget(
        portalHarness(
          contextCubit: cubit,
          child: const Scaffold(body: PortalContextSheet()),
        ),
      );
      final strings = await loadStrings();

      expect(
        find.text('Hệ thống đang bận, vui lòng thử lại sau 30 giây.'),
        findsOneWidget,
      );
      expect(find.text(base.programs.first.programName), findsNothing);
      expect(find.text(base.programs[1].programName), findsNothing);

      await tester.tap(find.text(strings.retry));
      verify(() => cubit.retryPrograms()).called(1);
    },
  );

  testWidgets(
    'sheet renders >12 cohorts and semesters, enforces 100-char search, and loads more programs',
    (tester) async {
      final cohorts = [
        for (var i = 0; i < 15; i++)
          Cohort(
            cohortCode: 'K${2026 - i}',
            intakeYear: 2026 - i,
            programCount: 10,
          ),
      ];
      final semesters = [
        for (var i = 0; i < 15; i++)
          Semester(
            code: '${2610 - i * 10}',
            academicYear: '2025-2026',
            termInYear: 1,
            startDateMs: 1700000000000 - i * 1000,
            isStarted: true,
          ),
      ];
      final cubit = MockPortalContextCubit();
      whenListen(
        cubit,
        const Stream<PortalContextState>.empty(),
        initialState: base.copyWith(
          cohorts: cohorts,
          semesters: semesters,
          totalPrograms: 55,
        ),
      );
      when(() => cubit.loadMorePrograms()).thenAnswer((_) async {});
      when(() => cubit.searchPrograms(any())).thenAnswer((_) async {});
      var beforeChangeCalls = 0;

      await tester.pumpWidget(
        portalHarness(
          contextCubit: cubit,
          child: Scaffold(
            body: PortalContextSheet(onBeforeChange: () => beforeChangeCalls++),
          ),
        ),
      );
      final strings = await loadStrings();

      expect(find.text('K2012'), findsOneWidget);
      expect(find.text('2470'), findsOneWidget);

      final searchField = tester.widget<TextField>(find.byType(TextField));
      expect(searchField.maxLength, 100);

      await tester.enterText(find.byType(TextField), 'CNPM');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(beforeChangeCalls, 1);
      verify(() => cubit.searchPrograms('CNPM')).called(1);

      await tester.ensureVisible(find.text(strings.loadMorePrograms));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.loadMorePrograms));
      verify(() => cubit.loadMorePrograms()).called(1);
    },
  );
}
