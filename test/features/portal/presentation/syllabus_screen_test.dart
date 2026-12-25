import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/assessment_table.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/attachment_tile.dart';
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
