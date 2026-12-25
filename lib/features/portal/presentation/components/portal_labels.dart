import 'package:flutter/material.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../../common/theme/app_colors.dart';
import '../../domain/model/course_requisite.dart';
import '../../domain/model/material_kind.dart';

String knowledgeBlockLabel(String? symbol, AppLocalizations strings) =>
    switch (symbol?.trim().toUpperCase()) {
      'GDDC' => strings.blockGeneral,
      'CSN' => strings.blockFoundation,
      'CN' => strings.blockSpecialized,
      'TC' => strings.blockElective,
      'TT' => strings.blockInternship,
      'DATN' => strings.blockThesis,
      'KTC' => strings.blockCommon,
      _ => strings.blockOther,
    };

extension MaterialPresentation on MaterialKind {
  String label(AppLocalizations strings) => switch (this) {
    MaterialKind.signedSyllabus => strings.signedSyllabus,
    MaterialKind.textbook => strings.textbook,
    MaterialKind.lectureSlides => strings.lectureSlides,
    MaterialKind.other => strings.otherMaterial,
  };
}

extension RequisitePresentation on RequisiteType {
  ({String label, Color color}) tag(AppLocalizations strings) => switch (this) {
    RequisiteType.prerequisite => (
      label: strings.prerequisiteLabel,
      color: AppColors.stateFailed,
    ),
    RequisiteType.prior => (
      label: strings.priorLabel,
      color: AppColors.stateInProgress,
    ),
    RequisiteType.corequisite => (
      label: strings.corequisiteLabel,
      color: AppColors.stateWarning,
    ),
  };
}
