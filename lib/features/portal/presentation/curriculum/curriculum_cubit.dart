import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/model/portal_context.dart';
import '../../domain/use_case/portal_use_cases.dart';
import 'curriculum_state.dart';

@injectable
class CurriculumCubit extends Cubit<CurriculumState> {
  CurriculumCubit(this._portal, @factoryParam this.context)
    : super(const CurriculumState());

  final PortalUseCases _portal;
  final PortalContext context;
  int _revision = 0;

  Future<void> load() async {
    final revision = ++_revision;
    emit(const CurriculumState());
    try {
      final data = await _portal.curriculum(context);
      if (!isClosed && revision == _revision) {
        emit(CurriculumState(isLoading: false, data: data));
      }
    } catch (error) {
      if (!isClosed && revision == _revision) {
        emit(CurriculumState(isLoading: false, errorMessage: error.toString()));
      }
    }
  }

  void setFilter(CurriculumCourseFilter? filter) =>
      emit(state.copyWith(filter: filter, clearFilter: filter == null));

  void setTrack(String? trackCode) =>
      emit(state.copyWith(trackCode: trackCode, clearTrack: trackCode == null));

  void clearFilters() =>
      emit(state.copyWith(clearTrack: true, clearFilter: true));
}
