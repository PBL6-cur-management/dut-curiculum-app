import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

bool hasSyllabusContent(Object? content) => switch (content) {
  null => false,
  String value => value.trim().isNotEmpty,
  List values => values.any(hasSyllabusContent),
  Map values => values.values.any(hasSyllabusContent),
  _ => true,
};

/// Renders narrative HTML and structured time/lecturer metadata without
/// exposing JSON keys or English metadata labels to students.
class SyllabusContent extends StatelessWidget {
  const SyllabusContent({super.key, required this.content});
  final Object content;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final labels = {
      'theory': strings.theoryHours,
      'theoryHours': strings.theoryHours,
      'lectureHours': strings.theoryHours,
      'practice': strings.practiceHours,
      'practiceHours': strings.practiceHours,
      'practicalHours': strings.practiceHours,
      'labHours': strings.practiceHours,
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
    final value = content;
    if (value is String) return HtmlWidget(value);
    if (value is num || value is bool) return Text('$value');
    final children = <Widget>[];
    if (value is List) {
      for (final item in value.whereType<Object>()) {
        if (hasSyllabusContent(item)) children.add(SyllabusContent(content: item));
      }
    } else if (value is Map) {
      for (final entry in value.entries) {
        final label = labels[entry.key];
        if (label == null || !hasSyllabusContent(entry.value)) continue;
        children.add(Text(label, style: Theme.of(context).textTheme.titleSmall));
        children.add(SyllabusContent(content: entry.value as Object));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}
