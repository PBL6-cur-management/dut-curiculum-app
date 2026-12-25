import 'package:flutter/material.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/app_dimens.dart';
import '../../../../common/utils/decimal_format.dart';
import '../../domain/model/curriculum_course.dart';
import '../components/portal_labels.dart';

class CourseDetailsPanel extends StatelessWidget {
  const CourseDetailsPanel({super.key, required this.course});
  final CurriculumCourse course;

  static const _meta = TextStyle(
    fontSize: AppDimens.portalMetaSize,
    color: AppColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final flags = <String>[
      if (course.htDa) strings.htDaLabel,
      if (course.tqDa) strings.tqDaLabel,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: AppDimens.portalSpaceLg * 2),
        if (course.blockSymbol != null)
          Text(
            knowledgeBlockLabel(course.blockSymbol, strings),
            style: _meta,
          ),
        if (course.trackName != null)
          Text(
            strings.fieldValue(strings.track, course.trackName!),
            style: _meta,
          ),
        if (flags.isNotEmpty)
          Text(flags.join(' \u00b7 '), style: _meta),
        if (course.requisites.isNotEmpty) ...[
          const SizedBox(height: AppDimens.portalSpaceSm),
          Text(
            strings.requisitesTitle,
            style: _meta.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          for (final req in course.requisites)
            Text(
              strings.bulletItem(
                '${req.type.tag(strings).label}: ${req.sourceCourseCode} — ${req.sourceCourseName}'
                '${req.minScore != null ? ' (${strings.minScoreShort(formatDecimal(req.minScore!))})' : ''}',
              ),
              style: _meta,
            ),
        ],
        if (course.note != null && course.note!.trim().isNotEmpty) ...[
          const SizedBox(height: AppDimens.portalSpaceSm),
          Text(
            strings.fieldValue(strings.noteLabel, course.note!.trim()),
            style: _meta,
          ),
        ],
      ],
    );
  }
}
