import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/app_dimens.dart';
import '../../domain/model/syllabus.dart';

const _supportedMapKeys = <String>{
  'theory',
  'theoryHours',
  'lectureHours',
  'pbl',
  'practice',
  'practiceHours',
  'practicalHours',
  'labHours',
  'internship',
  'project',
  'selfStudy',
  'selfStudyHours',
  'total',
  'totalHours',
  'name',
  'fullName',
  'lecturerName',
  'email',
  'phone',
  'department',
  'orgUnitName',
  'contact',
};

bool hasSyllabusContent(Object? content) => switch (content) {
  null => false,
  String value => value.trim().isNotEmpty,
  SyllabusTimeAllocation value => value.isNotEmpty,
  SyllabusLecturer value => value.hasContent,
  List values => values.any(hasSyllabusContent),
  Map values => values.entries.any(
    (entry) =>
        _supportedMapKeys.contains(entry.key) &&
        hasSyllabusContent(entry.value),
  ),
  num _ || bool _ => true,
  _ => false,
};

/// Renders narrative HTML and structured time/lecturer metadata without
/// exposing JSON keys or English metadata labels to students.
class SyllabusContent extends StatelessWidget {
  const SyllabusContent({super.key, required this.content});
  final Object content;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final value = content;
    if (value is String) return HtmlWidget(value);
    if (value is num || value is bool) return Text('$value');
    if (value is SyllabusTimeAllocation) {
      return _buildTimeAllocation(context, value, strings);
    }
    if (value is SyllabusLecturer) {
      return _buildLecturer(context, value, strings);
    }
    if (value is List) {
      final items = value
          .whereType<Object>()
          .where(hasSyllabusContent)
          .toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, item) in items.indexed) ...[
            if (index > 0) const Divider(),
            SyllabusContent(content: item),
          ],
        ],
      );
    }
    if (value is Map) {
      final labels = {
        'theory': strings.theoryHours,
        'theoryHours': strings.theoryHours,
        'lectureHours': strings.theoryHours,
        'pbl': strings.pblHours,
        'practice': strings.practiceHours,
        'practiceHours': strings.practiceHours,
        'practicalHours': strings.practiceHours,
        'labHours': strings.practiceHours,
        'internship': strings.internshipHours,
        'project': strings.projectHours,
        'selfStudy': strings.selfStudyHours,
        'selfStudyHours': strings.selfStudyHours,
        'total': strings.totalHours,
        'totalHours': strings.totalHours,
        'name': strings.lecturerName,
        'fullName': strings.lecturerName,
        'lecturerName': strings.lecturerName,
        'email': strings.email,
        'phone': strings.phoneNumber,
        'department': strings.department,
        'orgUnitName': strings.department,
        'contact': strings.contact,
      };
      final children = <Widget>[];
      for (final entry in value.entries) {
        final label = labels[entry.key];
        if (label == null || !hasSyllabusContent(entry.value)) continue;
        children.add(Text(label, style: Theme.of(context).textTheme.titleSmall));
        final entryValue = entry.value;
        if (entryValue is String) {
          children.add(Text(entryValue.trim()));
        } else if (entryValue != null) {
          children.add(SyllabusContent(content: entryValue));
        }
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildTimeAllocation(
    BuildContext context,
    SyllabusTimeAllocation allocation,
    AppLocalizations strings,
  ) {
    final entries = <(String, String)>[
      if (allocation.theory != null) (strings.theoryHours, allocation.theory!),
      if (allocation.pbl != null) (strings.pblHours, allocation.pbl!),
      if (allocation.practice != null)
        (strings.practiceHours, allocation.practice!),
      if (allocation.internship != null)
        (strings.internshipHours, allocation.internship!),
      if (allocation.project != null)
        (strings.projectHours, allocation.project!),
      if (allocation.selfStudy != null)
        (strings.selfStudyHours, allocation.selfStudy!),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (label, amount) in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimens.portalSpaceXs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: AppDimens.portalSpaceSm),
                Text(amount),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildLecturer(
    BuildContext context,
    SyllabusLecturer lecturer,
    AppLocalizations strings,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (lecturer.fullName.trim().isNotEmpty || lecturer.isPrimary)
        Wrap(
          spacing: AppDimens.portalSpaceSm,
          runSpacing: AppDimens.portalSpaceXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (lecturer.fullName.trim().isNotEmpty)
              Text(
                lecturer.fullName.trim(),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            if (lecturer.isPrimary)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.portalSummarySurface,
                  borderRadius: BorderRadius.circular(
                    AppDimens.portalButtonRadius,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.portalSpaceSm,
                    vertical: 2,
                  ),
                  child: Text(
                    strings.primaryLecturer,
                    style: const TextStyle(
                      fontSize: AppDimens.portalMetaSize,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brand,
                    ),
                  ),
                ),
              ),
          ],
        ),
      if (lecturer.department != null)
        Text(strings.fieldValue(strings.department, lecturer.department!)),
      if (lecturer.email != null)
        Text(strings.fieldValue(strings.email, lecturer.email!)),
    ],
  );
}
