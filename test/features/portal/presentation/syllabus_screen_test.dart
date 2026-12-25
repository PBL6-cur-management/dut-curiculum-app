import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/syllabus.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/assessment_table.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/attachment_tile.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/syllabus_content.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/week_list.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_state.dart';
import 'package:dut_curriculum_app/features/portal/presentation/syllabus/syllabus_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/syllabus/syllabus_screen.dart';
import 'package:dut_curriculum_app/features/portal/presentation/syllabus/syllabus_state.dart';

import '../../../support/domain_samples.dart';
import '../../../support/portal_widget_harness.dart';

void main() {
  late MockSyllabusCubit cubit;

  Future<void> pump(
    WidgetTester tester,
    SyllabusState state, {
    double scale = portalNormalTextScale,
  }) async {
    await tester.binding.setSurfaceSize(
      const Size(portalTestWidth, portalTestHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    cubit = MockSyllabusCubit();
    whenListen(cubit, const Stream<SyllabusState>.empty(), initialState: state);
    final contextCubit = MockPortalContextCubit();
    whenListen(
      contextCubit,
      const Stream<PortalContextState>.empty(),
      initialState: portalContextStateSample(),
    );
    await tester.pumpWidget(
      portalHarness(
        contextCubit: contextCubit,
        textScale: scale,
        child: BlocProvider<SyllabusCubit>.value(
          value: cubit,
          child: const SyllabusScreen(),
        ),
      ),
    );
  }

  testWidgets('renders assessment table and collapsible 2026 sections', (
    tester,
  ) async {
    final data = syllabusSample();
    await pump(tester, SyllabusState(isLoading: false, data: data));
    final strings = await loadStrings();

    expect(find.byType(AssessmentTable), findsOneWidget);
    expect(find.text(strings.percentValue('40')), findsOneWidget);
    expect(find.text(strings.percentValue('60')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(strings.attachments),
      portalTestHeight / 2,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(strings.attachments));
    await tester.pumpAndSettle();
    expect(find.byType(AttachmentTile), findsOneWidget);
    expect(find.text('de-cuong-1025060.pdf'), findsOneWidget);
    expect(find.textContaining('2,0 KB'), findsOneWidget);
  });

  testWidgets(
    'renders WeekList with HtmlWidget, all 6 timeAllocation fields, and primary lecturer badge',
    (tester) async {
      final data = syllabusSample();
      await pump(tester, SyllabusState(isLoading: false, data: data));
      final strings = await loadStrings();

      await tester.scrollUntilVisible(
        find.text(strings.weeklyPlan),
        portalTestHeight / 2,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(strings.weeklyPlan));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(WeekList),
          matching: find.byType(HtmlWidget),
        ),
        findsOneWidget,
      );
      expect(find.text('<p>Tổng quan ngôn ngữ lập trình.</p>'), findsNothing);

      await tester.scrollUntilVisible(
        find.text(strings.timeAllocation),
        portalTestHeight / 2,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(strings.timeAllocation));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(strings.selfStudyHours),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(strings.theoryHours), findsOneWidget);
      expect(find.text(strings.pblHours), findsOneWidget);
      expect(find.text(strings.practiceHours), findsOneWidget);
      expect(find.text(strings.internshipHours), findsOneWidget);
      expect(find.text(strings.projectHours), findsOneWidget);
      expect(find.text(strings.selfStudyHours), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text('15 tiết'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
      expect(find.text('10 giờ'), findsOneWidget);
      expect(find.text('20 giờ'), findsOneWidget);
      expect(find.text('90 giờ'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text(strings.lecturers),
        portalTestHeight / 2,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(strings.lecturers));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('ThS. Trần Thị B'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('TS. Nguyễn Văn A'), findsOneWidget);
      expect(find.text('ThS. Trần Thị B'), findsOneWidget);
      expect(find.text(strings.primaryLecturer), findsOneWidget);
    },
  );

  test('hasSyllabusContent stays synchronized with renderer', () {
    expect(hasSyllabusContent(null), isFalse);
    expect(hasSyllabusContent('   '), isFalse);
    expect(hasSyllabusContent(const SyllabusTimeAllocation()), isFalse);
    expect(hasSyllabusContent(const SyllabusTimeAllocation(pbl: '15')), isTrue);
    expect(hasSyllabusContent(const SyllabusLecturer(fullName: '  ')), isFalse);
    expect(
      hasSyllabusContent(const SyllabusLecturer(fullName: 'TS. A')),
      isTrue,
    );
    expect(hasSyllabusContent(const {'unsupportedKey': 'value'}), isFalse);
    expect(hasSyllabusContent(const {'pbl': '15'}), isTrue);
  });

  testWidgets('in-flight download locks attachment open button', (
    tester,
  ) async {
    final data = syllabusSample();
    await pump(
      tester,
      SyllabusState(
        isLoading: false,
        data: data,
        openingAttachmentId: data.attachments.first.fileName,
        downloadProgress: 0.5,
      ),
    );
    final strings = await loadStrings();
    await tester.scrollUntilVisible(
      find.text(strings.attachments),
      portalTestHeight / 2,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(strings.attachments));
    await tester.pumpAndSettle();

    final tile = tester.widget<AttachmentTile>(find.byType(AttachmentTile));
    expect(tile.isDownloading, isTrue);
    expect(tile.onOpen, isNull);
    expect(tile.progress, 0.5);
  });

  testWidgets('initial request failure retries cleanly', (tester) async {
    await pump(
      tester,
      const SyllabusState(isLoading: false, errorMessage: 'Lỗi đề cương'),
    );
    when(() => cubit.load()).thenAnswer((_) async {});
    await tester.tap(find.text((await loadStrings()).retry));
    verify(() => cubit.load()).called(1);
  });
}
