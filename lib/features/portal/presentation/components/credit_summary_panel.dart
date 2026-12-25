import 'package:flutter/material.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/app_dimens.dart';
import '../../../../common/utils/decimal_format.dart';

class CreditSummaryPanel extends StatelessWidget {
  const CreditSummaryPanel({
    super.key,
    required this.total,
    required this.compulsory,
    required this.elective,
  });

  final String total;
  final String compulsory;
  final String elective;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.portalSummarySurface,
        borderRadius: BorderRadius.circular(AppDimens.portalPanelRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.portalSpaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.fieldValue(
                strings.totalCredits,
                strings.creditsValue(formatDecimal(total)),
              ),
              style: const TextStyle(
                fontSize: AppDimens.portalPanelTitleSize,
                fontWeight: FontWeight.w700,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: AppDimens.portalSpaceXs),
            Text(
              strings.compulsoryAndElectiveSummary(
                formatDecimal(compulsory),
                formatDecimal(elective),
              ),
              style: const TextStyle(
                fontSize: AppDimens.portalMetaSize,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
