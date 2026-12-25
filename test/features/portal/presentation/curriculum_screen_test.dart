import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/course_row.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/credit_summary_panel.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_state.dart';
import 'package:dut_curriculum_app/features/portal/presentation/curriculum/curriculum_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/curriculum/curriculum_screen.dart';
import 'package:dut_curriculum_app/features/portal/presentation/curriculum/curriculum_state.dart';

import '../../../support/domain_samples.dart';
import '../../../support/portal_widget_harness.dart';

void main() {
  late MockCurriculumCubit cubit;

  Future<void> pump(WidgetTester tester, CurriculumState state) async {
    await tester.binding.setSurfaceSize(
      const Size(portalTestWidth, portalTestHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    cubit = MockCurriculumCubit();
    whenListen(cubit, const Stream<CurriculumState>.empty(), initialState: state);
    final contextCubit = MockPortalContextCubit();
    whenListen(
      contextCubit,
      const Stream<PortalContextState>.empty(),
      initialState: portalContextStateSample(),
    );
    await tester.pumpWidget(
      portalHarness(
        contextCubit: contextCubit,
        child: BlocProvider<CurriculumCubit>.value(
          value: cubit,
          child: const CurriculumScreen(),
        ),
      ),
    );
  }

  testWidgets(
    'renders credit summary, track filters, elective group rules, requisites, and no grade shortcuts',
    (tester) async {
      await pump(
        tester,
        CurriculumState(isLoading: false, data: curriculumSample()),
      );
      final strings = await loadStrings();

      expect(find.byType(CreditSummaryPanel), findsOneWidget);
      expect(find.text(strings.plos), findsOneWidget);
      expect(find.text(strings.shortcutProgress), findsNothing);
      expect(find.text(strings.shortcutGraduation), findsNothing);
      expect(find.text('Công nghệ phần mềm'), findsWidgets);
      expect(find.byType(CourseRow), findsWidgets);
      expect(find.text('Tiên quyết: 1025060'), findsOneWidget);
      expect(
        find.text(
          strings.electiveGroupRequirement(
            '${strings.electiveGroupMinCredits('6')} \u00b7 ${strings.electiveGroupMinCourses(2)}',
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('error state retries cleanly', (tester) async {
    await pump(
      tester,
      const CurriculumState(isLoading: false, errorMessage: 'Lỗi khung'),
    );
    when(() => cubit.load()).thenAnswer((_) async {});
    await tester.tap(find.text((await loadStrings()).retry));
    verify(() => cubit.load()).called(1);
  });
}
