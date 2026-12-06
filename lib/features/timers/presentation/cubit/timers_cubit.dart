import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../data/models/countdown_timer_model.dart';
import '../../domain/entities/countdown_timer_entity.dart';

class TimersState extends Equatable {
  const TimersState({
    this.timers = const [],
    this.filter = 'Overview',
    this.isGridView = true,
  });

  final List<CountdownTimerEntity> timers;
  final String filter; // Overview, Active, Upcoming, Completed
  final bool isGridView;

  List<CountdownTimerEntity> get visibleTimers {
    if (filter == 'Overview') return timers;
    return timers.where((t) => t.status == filter).toList();
  }

  TimersState copyWith({
    List<CountdownTimerEntity>? timers,
    String? filter,
    bool? isGridView,
  }) {
    return TimersState(
      timers: timers ?? this.timers,
      filter: filter ?? this.filter,
      isGridView: isGridView ?? this.isGridView,
    );
  }

  @override
  List<Object?> get props => [timers, filter, isGridView];
}

class TimersCubit extends Cubit<TimersState> {
  TimersCubit() : super(const TimersState());

  Box<CountdownTimerModel> get _box =>
      Hive.box<CountdownTimerModel>(HiveBoxes.timersBox);

  void loadTimers() {
    final list = _box.values.map((m) => m.toEntity()).toList()
      ..sort((a, b) => a.endDate.compareTo(b.endDate));
    emit(state.copyWith(timers: list));
  }

  Future<void> addTimer(CountdownTimerEntity timer) async {
    await _box.put(timer.id, CountdownTimerModel.fromEntity(timer));
    loadTimers();
  }

  Future<void> deleteTimer(String id) async {
    await _box.delete(id);
    loadTimers();
  }

  void setFilter(String filter) => emit(state.copyWith(filter: filter));

  void setGridView(bool grid) => emit(state.copyWith(isGridView: grid));
}
