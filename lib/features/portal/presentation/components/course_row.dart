import 'package:flutter/material.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/app_dimens.dart';
import '../../../../common/utils/decimal_format.dart';
import '../../domain/model/curriculum_course.dart';
import 'portal_labels.dart';

class CourseRow extends StatefulWidget {
  const CourseRow({
    super.key,
    required this.course,
    required this.details,
    required this.onSyllabus,
  });

  final CurriculumCourse course;
  final Widget details;
  final VoidCallback? onSyllabus;

  @override
  State<CourseRow> createState() => _CourseRowState();
}

class _CourseRowState extends State<CourseRow> {
  var _expanded = false;

  void _toggle() => setState(() => _expanded = !_expanded);

  static const _meta = TextStyle(
    fontSize: AppDimens.portalMetaSize,
    color: AppColors.textSecondary,
  );
  static const _separator = '\u2022';

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final course = widget.course;
    final onSyllabus = widget.onSyllabus;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.portalSpaceMd),
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(AppDimens.portalPanelRadius),
        child: InkWell(
          onTap: _toggle,
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.portalSpaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppDimens.portalSpaceSm,
                  runSpacing: AppDimens.portalSpaceXs,
                  children: [
                    Text(course.courseCode, style: _meta),
                    const Text(_separator, style: _meta),
                    Text(
                      strings.creditsLong(formatDecimal(course.credits)),
                      style: _meta,
                    ),
                    if (course.isElective) ...[
                      const Text(_separator, style: _meta),
                      Text(strings.elective, style: _meta),
                    ],
                    if (course.trackName != null) ...[
                      const Text(_separator, style: _meta),
                      Text(course.trackName!, style: _meta),
                    ],
                  ],
                ),
                const SizedBox(height: AppDimens.portalSpaceSm),
                Text(
                  course.courseName,
                  style: const TextStyle(
                    fontSize: AppDimens.portalCourseNameSize,
                    fontWeight: FontWeight.w500,
                    color: AppColors.brand,
                  ),
                ),
                if (course.requisites.isNotEmpty) ...[
                  const SizedBox(height: AppDimens.portalSpaceXs),
                  Wrap(
                    spacing: AppDimens.portalSpaceXs,
                    runSpacing: AppDimens.portalSpaceXs,
                    children: [
                      for (final req in course.requisites)
                        _RequisitePill(
                          label:
                              '${req.type.tag(strings).label}: ${req.sourceCourseCode}',
                          color: req.type.tag(strings).color,
                        ),
                    ],
                  ),
                ],
                AnimatedSize(
                  duration: AppDimens.feedbackDuration,
                  alignment: Alignment.topCenter,
                  child: _expanded ? widget.details : const SizedBox.shrink(),
                ),
                const SizedBox(height: AppDimens.portalSpaceSm),
                Row(
                  children: [
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.brand,
                    ),
                    const Spacer(),
                    onSyllabus != null
                        ? OutlinedButton(
                            onPressed: onSyllabus,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.brand,
                              side: const BorderSide(
                                color: AppColors.brand,
                                width: AppDimens.portalOutlineWidth,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.portalButtonRadius,
                                ),
                              ),
                            ),
                            child: Text(strings.syllabusShort),
                          )
                        : Flexible(
                            child: Text(
                              strings.portalNoIssuedSyllabus,
                              textAlign: TextAlign.end,
                              style: _meta.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RequisitePill extends StatelessWidget {
  const _RequisitePill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppDimens.portalPillRadius),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: AppDimens.portalMetaSize - 1,
        fontWeight: FontWeight.w500,
        color: color,
      ),
    ),
  );
}
