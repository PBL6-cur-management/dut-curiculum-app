import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/common/theme/app_dimens.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/plo.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_state.dart';
import 'package:dut_curriculum_app/features/portal/presentation/plos/plo_description_tile.dart';
import 'package:dut_curriculum_app/features/portal/presentation/plos/plos_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/plos/plos_screen.dart';
import 'package:dut_curriculum_app/features/portal/presentation/plos/plos_state.dart';

import '../../../support/domain_samples.dart';
import '../../../support/portal_widget_harness.dart';

void main() {
  String long(String word) => List.filled(16, word).join(' ');
  final items = [
    Plo(
      code: 'PLO1',
      description: long('première'),
      competencyGroup: 'Groupe B',
    ),
    Plo(
      code: 'PLO1',
      description: long('seconde'),
      competencyGroup: 'Groupe A',
    ),
    Plo(
      code: 'PLO3',
      description: long('troisième'),
      competencyGroup: 'Groupe B',
    ),
  ];
  late MockPlosCubit cubit;
  late MockPortalContextCubit contextCubit;

  Future<void> pump(
    WidgetTester tester,
    PlosState state, {
    Stream<PlosState> stream = const Stream<PlosState>.empty(),
    double scale = portalNormalTextScale,
  }) async {
    cubit = MockPlosCubit();
    whenListen(cubit, stream, initialState: state);
    contextCubit = MockPortalContextCubit();
    whenListen(
      contextCubit,
      const Stream<PortalContextState>.empty(),
      initialState: portalContextStateSample(),
    );
    await tester.pumpWidget(
      portalHarness(
        contextCubit: contextCubit,
        textScale: scale,
        child: BlocProvider<PlosCubit>.value(
          value: cubit,
          child: const PlosScreen(),
        ),
      ),
    );
  }

  testWidgets('groups and order remain stable', (tester) async {
    await pump(tester, PlosState(isLoading: false, items: items));
    final tiles = tester
        .widgetList<PloDescriptionTile>(find.byType(PloDescriptionTile))
        .toList();
    expect(tiles.map((tile) => tile.description), [
      items[0].description,
      items[2].description,
      items[1].description,
    ]);
    expect(
      tester.getTopLeft(find.text('Groupe B')).dy,
      lessThan(tester.getTopLeft(find.text('Groupe A')).dy),
    );
  });

  testWidgets('changing context resets expanded PLO tiles', (tester) async {
    final stream = StreamController<PlosState>();
    addTearDown(stream.close);
    await pump(
      tester,
      PlosState(isLoading: false, items: items),
      stream: stream.stream,
    );
    await tester.tap(find.text('PLO1').first);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text(items.first.description)).maxLines,
      isNull,
    );
    final base = portalContextStateSample();
    when(() => contextCubit.state).thenReturn(
      base.copyWith(selectedProgramCode: base.programs[1].programCode),
    );
    stream.add(PlosState(isLoading: false, items: items));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text(items.first.description)).maxLines,
      AppDimens.portalOutcomePreviewLines,
    );
  });

  for (final error in [false, true]) {
    testWidgets('PLO ${error ? 'error with retry' : 'empty'} stays distinct', (
      tester,
    ) async {
      await pump(
        tester,
        PlosState(isLoading: false, errorMessage: error ? 'Lỗi PLO' : null),
      );
      final strings = await loadStrings();
      expect(find.text(error ? 'Lỗi PLO' : strings.noPlos), findsOneWidget);
      if (error) {
        when(() => cubit.load()).thenAnswer((_) async {});
        await tester.tap(find.text(strings.retry));
        verify(() => cubit.load()).called(1);
      }
    });
  }
}
