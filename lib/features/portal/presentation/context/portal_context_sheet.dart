import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/app_dimens.dart';
import '../../../../common/utils/decimal_format.dart';
import '../components/course_filter_bar.dart';
import '../components/portal_state_panel.dart';
import '../components/portal_theme.dart';
import 'portal_context_cubit.dart';
import 'portal_context_state.dart';

Future<void> showPortalContextSheet(
  BuildContext context, {
  VoidCallback? onBeforeChange,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => Theme(
    data: PortalTheme.from(Theme.of(context)),
    child: BlocProvider.value(
      value: context.read<PortalContextCubit>(),
      child: PortalContextSheet(onBeforeChange: onBeforeChange),
    ),
  ),
);

class PortalContextSheet extends StatefulWidget {
  const PortalContextSheet({super.key, this.onBeforeChange});
  final VoidCallback? onBeforeChange;

  @override
  State<PortalContextSheet> createState() => _PortalContextSheetState();
}

class _PortalContextSheetState extends State<PortalContextSheet> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<PortalContextCubit>().state.activeSearchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectProgram(BuildContext context, bool changed, VoidCallback select) {
    Navigator.of(context).pop();
    if (changed) {
      widget.onBeforeChange?.call();
      select();
    }
  }

  void _submitSearch(PortalContextCubit cubit, String query) {
    widget.onBeforeChange?.call();
    cubit.searchPrograms(query);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PortalContextCubit, PortalContextState>(
        builder: (context, state) {
          final strings = AppLocalizations.of(context);
          final cubit = context.read<PortalContextCubit>();
          final controlsEnabled = state.isMetadataReady;
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.85,
              ),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.fromLTRB(
                  AppDimens.portalPageInset,
                  AppDimens.portalSpaceSm,
                  AppDimens.portalPageInset,
                  MediaQuery.viewInsetsOf(context).bottom +
                      AppDimens.portalPageInset,
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          strings.portalContext,
                          style: const TextStyle(
                            fontSize: AppDimens.portalPanelTitleSize,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  Text(
                    strings.selectCohort,
                    style: const TextStyle(
                      fontSize: AppDimens.portalSectionSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.portalSpaceXs),
                  CourseFilterBar(
                    enabled: controlsEnabled,
                    items: [
                      (id: null, label: strings.allCohorts),
                      for (final cohort in state.cohorts)
                        (id: cohort.cohortCode, label: cohort.cohortCode),
                    ],
                    selectedId: state.activeCohortCode,
                    onSelected: (code) {
                      widget.onBeforeChange?.call();
                      cubit.selectCohort(code);
                    },
                  ),
                  const SizedBox(height: AppDimens.portalSpaceMd),
                  Text(
                    strings.semesterView,
                    style: const TextStyle(
                      fontSize: AppDimens.portalSectionSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.portalSpaceXs),
                  CourseFilterBar(
                    enabled: controlsEnabled,
                    items: [
                      for (final semester in state.semesters)
                        (id: semester.code, label: semester.code),
                    ],
                    selectedId:
                        state.activeSemesterCode ?? state.selectedSemester?.code,
                    onSelected: (code) {
                      if (code == null) return;
                      widget.onBeforeChange?.call();
                      cubit.selectSemester(code);
                    },
                  ),
                  const SizedBox(height: AppDimens.portalSpaceMd),
                  Text(
                    strings.selectProgram,
                    style: const TextStyle(
                      fontSize: AppDimens.portalSectionSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimens.portalSpaceXs),
                  TextField(
                    controller: _searchController,
                    enabled: controlsEnabled,
                    maxLength: PortalContextCubit.maxSearchLength,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: strings.searchProgramHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty ||
                              !controlsEnabled
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                _submitSearch(cubit, '');
                                setState(() {});
                              },
                              icon: const Icon(Icons.clear),
                            ),
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (value) => _submitSearch(cubit, value),
                  ),
                  const SizedBox(height: AppDimens.portalSpaceSm),
                  _ProgramResultsSection(
                    state: state,
                    strings: strings,
                    onRetry: cubit.retryPrograms,
                    onLoadMore: cubit.loadMorePrograms,
                    onSelectProgram: (programCode) => _selectProgram(
                      context,
                      programCode != state.selectedProgramCode,
                      () => cubit.selectProgram(programCode),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
}

class _ProgramResultsSection extends StatelessWidget {
  const _ProgramResultsSection({
    required this.state,
    required this.strings,
    required this.onRetry,
    required this.onLoadMore,
    required this.onSelectProgram,
  });

  final PortalContextState state;
  final AppLocalizations strings;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final ValueChanged<String> onSelectProgram;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading || state.isLoadingPrograms) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppDimens.portalSpaceMd),
        child: LinearProgressIndicator(),
      );
    }
    if (state.hasPendingFilter && state.programsErrorMessage != null) {
      return PortalStatePanel(
        message: state.programsErrorMessage!,
        isError: true,
        onRetry: onRetry,
      );
    }
    if (state.errorMessage != null && state.programs.isEmpty) {
      return PortalStatePanel(
        message: state.errorMessage!,
        isError: true,
        onRetry: onRetry,
      );
    }
    if (state.programs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.portalSpaceMd),
        child: Text(
          strings.noProgramsFound,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final program in state.programs)
          _Option(
            selected: program.programCode == state.selectedProgramCode,
            showCheck: true,
            title: program.programName,
            lines: [
              '${program.programCode} \u00b7 ${program.facultyName}',
              '${strings.fieldValue(strings.version, program.versionNumber)} \u00b7 ${strings.creditsValue(formatDecimal(program.totalCredits))}',
              if (program.decisionNumber != null)
                strings.fieldValue(strings.decision, program.decisionNumber!),
            ],
            onTap: () => onSelectProgram(program.programCode),
          ),
        if (state.programsErrorMessage != null)
          PortalStatePanel(
            message: state.programsErrorMessage!,
            isError: true,
            onRetry: onRetry,
          )
        else if (state.isLoadingMorePrograms)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppDimens.portalSpaceMd),
            child: LinearProgressIndicator(),
          )
        else if (state.hasMorePrograms)
          Padding(
            padding: const EdgeInsets.only(top: AppDimens.portalSpaceXs),
            child: OutlinedButton(
              onPressed: onLoadMore,
              child: Text(strings.loadMorePrograms),
            ),
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.selected,
    required this.showCheck,
    required this.title,
    required this.lines,
    required this.onTap,
  });

  final bool selected;
  final bool showCheck;
  final String title;
  final List<String> lines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppDimens.portalSpaceSm),
    child: Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? AppColors.portalSummarySurface
            : AppColors.portalCourseSurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.portalCardRadius),
          side: selected
              ? const BorderSide(
                  color: AppColors.brand,
                  width: AppDimens.portalOutlineWidth,
                )
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.portalSpaceLg,
              vertical: AppDimens.portalSpaceMd,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: AppDimens.portalCourseNameSize,
                          fontWeight: FontWeight.w500,
                          color: selected
                              ? AppColors.brand
                              : AppColors.textPrimary,
                        ),
                      ),
                      for (final line in lines)
                        Text(
                          line,
                          style: const TextStyle(
                            fontSize: AppDimens.portalMetaSize,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (showCheck && selected)
                  const Icon(Icons.check_circle, color: AppColors.brand),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
