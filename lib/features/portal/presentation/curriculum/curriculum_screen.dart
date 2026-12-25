import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../../common/routes/route_paths.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/app_dimens.dart';
import '../../../../common/utils/decimal_format.dart';
import '../../../../common/widgets/loading_skeleton.dart';
import '../../domain/model/curriculum.dart';
import '../../domain/model/curriculum_course.dart';
import '../../domain/model/elective_group.dart';
import '../components/course_filter_bar.dart';
import '../components/course_row.dart';
import '../components/credit_summary_panel.dart';
import '../components/portal_page.dart';
import '../components/portal_pill_link.dart';
import '../components/portal_section_header.dart';
import '../components/portal_state_panel.dart';
import '../components/term_section.dart';
import '../context/portal_context_cubit.dart';
import 'course_details_panel.dart';
import 'curriculum_cubit.dart';
import 'curriculum_state.dart';

class CurriculumScreen extends StatelessWidget {
  const CurriculumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return PortalPage(
      title: strings.myCurriculum,
      body: BlocBuilder<CurriculumCubit, CurriculumState>(
        builder: (context, state) {
          if (state.isLoading) return const LoadingSkeleton();
          if (state.errorMessage case final message?) {
            return PortalStatePanel(
              message: message,
              isError: true,
              onRetry: context.read<CurriculumCubit>().load,
            );
          }
          final data = state.data;
          if (data == null) return PortalStatePanel(message: strings.noData);
          final selectedTrack = state.selectedTrack;
          return ListView(
            padding: const EdgeInsets.all(AppDimens.portalPageInset),
            children: [
              PortalPillLink(
                icon: Icons.flag_outlined,
                label: strings.plos,
                onTap: () {
                  context.push(RoutePaths.plos);
                },
              ),
              const SizedBox(height: AppDimens.portalSpaceMd),
              CreditSummaryPanel(
                total: data.totalCredits,
                compulsory:
                    selectedTrack?.compulsoryCredits ?? data.compulsoryCredits,
                elective:
                    selectedTrack?.electiveCredits ?? data.electiveCredits,
              ),
              const SizedBox(height: AppDimens.portalSpaceMd),
              if (data.tracks.isNotEmpty) ...[
                PortalSectionHeader(title: strings.track),
                CourseFilterBar(
                  items: [
                    (id: null, label: strings.allTracks),
                    for (final track in data.tracks)
                      (id: track.code, label: track.name),
                  ],
                  selectedId: state.trackCode,
                  onSelected: context.read<CurriculumCubit>().setTrack,
                ),
                const SizedBox(height: AppDimens.portalSpaceMd),
              ],
              CourseFilterBar(
                items: [
                  (
                    id: null,
                    label: strings.labelWithCount(
                      strings.allCourses,
                      state.countFor(null),
                    ),
                  ),
                  (
                    id: CurriculumCourseFilter.compulsory.name,
                    label: strings.labelWithCount(
                      strings.courseFilterCompulsory,
                      state.countFor(CurriculumCourseFilter.compulsory),
                    ),
                  ),
                  (
                    id: CurriculumCourseFilter.elective.name,
                    label: strings.labelWithCount(
                      strings.courseFilterElective,
                      state.countFor(CurriculumCourseFilter.elective),
                    ),
                  ),
                  (
                    id: CurriculumCourseFilter.withSyllabus.name,
                    label: strings.labelWithCount(
                      strings.courseFilterHasSyllabus,
                      state.countFor(CurriculumCourseFilter.withSyllabus),
                    ),
                  ),
                ],
                selectedId: state.filter?.name,
                onSelected: (id) => context.read<CurriculumCubit>().setFilter(
                  id == null
                      ? null
                      : CurriculumCourseFilter.values.byName(id),
                ),
              ),
              if (data.terms.isEmpty)
                PortalStatePanel(message: strings.portalNoTerms)
              else if (state.terms.isEmpty) ...[
                PortalStatePanel(message: strings.portalNoFilterMatches),
                TextButton(
                  onPressed: () =>
                      context.read<CurriculumCubit>().clearFilters(),
                  child: Text(strings.portalClearFilter),
                ),
              ],
              for (final term in state.terms)
                TermSection(
                  key: PageStorageKey((
                    context.read<PortalContextCubit>().state.context,
                    term.plannedSemester,
                    state.filter,
                    state.trackCode,
                  )),
                  title: strings.semesterNumber(term.plannedSemester),
                  credits: strings.portalCompulsoryCredits(
                    formatDecimal(term.credits),
                  ),
                  initiallyExpanded: state.expandedTerms.contains(
                    term.plannedSemester,
                  ),
                  children: [
                    for (final course in term.courses.where(
                      (course) => !course.isElective,
                    ))
                      _course(context, course),
                    for (final course in term.courses.where(
                      (course) =>
                          course.isElective &&
                          (course.groupName == null ||
                              course.groupName!.trim().isEmpty),
                    ))
                      _course(context, course),
                    for (final group
                        in term.courses
                            .where((course) => course.isElective)
                            .map((course) => course.groupName)
                            .whereType<String>()
                            .where((group) => group.trim().isNotEmpty)
                            .toSet())
                      ..._electiveGroupWidgets(
                        context,
                        strings,
                        data,
                        group,
                        term.courses
                            .where(
                              (course) =>
                                  course.isElective &&
                                  course.groupName == group,
                            )
                            .toList(),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _electiveGroupWidgets(
    BuildContext context,
    AppLocalizations strings,
    Curriculum data,
    String groupName,
    List<CurriculumCourse> groupCourses,
  ) {
    final meta = _findElectiveGroup(data, groupCourses, groupName);
    final minCredits = meta?.minCredits?.trim();
    final minCourses = meta?.minCourses;
    final requirements = <String>[
      if (minCredits != null && minCredits.isNotEmpty)
        strings.electiveGroupMinCredits(formatDecimal(minCredits)),
      if (minCourses != null && minCourses > 0)
        strings.electiveGroupMinCourses(minCourses),
    ];
    return [
      PortalSectionHeader(title: groupName),
      Text(strings.portalChooseWithinGroup),
      if (requirements.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: AppDimens.portalSpaceXs),
          child: Text(
            strings.electiveGroupRequirement(requirements.join(' \u00b7 ')),
            style: const TextStyle(
              fontSize: AppDimens.portalMetaSize,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      for (final course in groupCourses) _course(context, course),
    ];
  }

  ElectiveGroup? _findElectiveGroup(
    Curriculum data,
    List<CurriculumCourse> groupCourses,
    String groupName,
  ) {
    final code = groupCourses
        .map((course) => course.groupCode)
        .whereType<String>()
        .firstOrNull;
    for (final group in data.electiveGroups) {
      if (code != null && group.code == code) return group;
      if (group.name == groupName) return group;
    }
    return null;
  }

  Widget _course(BuildContext context, CurriculumCourse course) => CourseRow(
    key: ValueKey(course.uniqueKey),
    course: course,
    details: CourseDetailsPanel(course: course),
    onSyllabus: course.hasSyllabus
        ? () {
            context.push(
              RoutePaths.syllabusFor(
                course.courseCode,
                trackCode: course.trackCode,
              ),
            );
          }
        : null,
  );
}
