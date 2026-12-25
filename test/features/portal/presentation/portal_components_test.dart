import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dut_curriculum_app/common/theme/app_colors.dart';
import 'package:dut_curriculum_app/common/theme/app_dimens.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/credit_summary_panel.dart';
import 'package:dut_curriculum_app/features/portal/presentation/components/portal_page.dart';
import 'package:dut_curriculum_app/features/portal/presentation/context/portal_context_state.dart';

import '../../../support/portal_widget_harness.dart';

void main() {
  testWidgets('PortalPage applies scoped brand AppBar theme', (tester) async {
    final contextCubit = MockPortalContextCubit();
    whenListen(
      contextCubit,
      const Stream<PortalContextState>.empty(),
      initialState: portalContextStateSample(),
    );
    await tester.pumpWidget(
      portalHarness(
        contextCubit: contextCubit,
        child: const PortalPage(
          title: 'Mẫu',
          body: CreditSummaryPanel(total: '155', compulsory: '125', elective: '30'),
        ),
      ),
    );
    final toolbar = tester.widget<AppBar>(find.byType(AppBar));
    final scoped = Theme.of(tester.element(find.byType(AppBar)));
    expect(scoped.appBarTheme.backgroundColor, AppColors.brand);
    expect(scoped.appBarTheme.foregroundColor, AppColors.surface);
    expect(scoped.appBarTheme.centerTitle, isTrue);
    expect(
      toolbar.toolbarHeight ?? scoped.appBarTheme.toolbarHeight,
      AppDimens.portalToolbarHeight,
    );
    expect(find.textContaining('155'), findsOneWidget);
  });
}
