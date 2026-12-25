import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:dut_curriculum_app/common/routes/route_paths.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_state.dart';
import 'package:dut_curriculum_app/features/portal/presentation/overview/portal_overview_screen.dart';

import '../../../support/domain_samples.dart';
import '../../../support/portal_widget_harness.dart';

void main() {
  testWidgets('overview shows only Curriculum and PLO entries', (tester) async {
    final contextCubit = MockPortalContextCubit();
    whenListen(
      contextCubit,
      const Stream<PortalContextState>.empty(),
      initialState: portalContextStateSample(),
    );
    final navigated = <String>[];
    final router = GoRouter(
      initialLocation: RoutePaths.curriculum,
      routes: [
        GoRoute(
          path: RoutePaths.curriculum,
          builder: (_, _) => const PortalOverviewScreen(),
        ),
        GoRoute(
          path: RoutePaths.curriculumProgram,
          builder: (_, _) {
            navigated.add(RoutePaths.curriculumProgram);
            return const SizedBox.shrink();
          },
        ),
        GoRoute(
          path: RoutePaths.plos,
          builder: (_, _) {
            navigated.add(RoutePaths.plos);
            return const SizedBox.shrink();
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      portalHarness(
        contextCubit: contextCubit,
        router: router,
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pumpAndSettle();

    final strings = await loadStrings();
    expect(find.text(strings.myCurriculum), findsOneWidget);
    expect(find.text(strings.plos), findsOneWidget);
    expect(find.text(strings.progressResults), findsNothing);
    expect(find.text(strings.portalEligibilityTitle), findsNothing);
    expect(find.text(strings.graduation), findsNothing);

    await tester.tap(find.text(strings.plos));
    await tester.pumpAndSettle();
    expect(navigated, [RoutePaths.plos]);
  });
}
