import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/usecase.dart';
import '../../domain/usecases/add_daily_goal_usecase.dart';
import '../../domain/usecases/delete_daily_goal_usecase.dart';
import '../../domain/usecases/get_daily_goals_usecase.dart';
import '../../domain/usecases/toggle_daily_goal_usecase.dart';
import 'daily_goals_event.dart';
import 'daily_goals_state.dart';

class DailyGoalsBloc extends Bloc<DailyGoalsEvent, DailyGoalsState> {
  DailyGoalsBloc({
    required GetDailyGoalsUseCase getDailyGoals,
    required AddDailyGoalUseCase addDailyGoal,
    required ToggleDailyGoalUseCase toggleDailyGoal,
    required DeleteDailyGoalUseCase deleteDailyGoal,
  })  : _getDailyGoals = getDailyGoals,
        _addDailyGoal = addDailyGoal,
        _toggleDailyGoal = toggleDailyGoal,
        _deleteDailyGoal = deleteDailyGoal,
        super(const DailyGoalsInitial()) {
    on<LoadGoalsEvent>(_onLoadGoals);
    on<AddGoalEvent>(_onAddGoal);
    on<ToggleGoalCompletionEvent>(_onToggleGoal);
    on<DeleteGoalEvent>(_onDeleteGoal);
    on<FilterGoalsByDateEvent>(_onFilterByDate);
    on<ChangeTaskHorizonEvent>(_onChangeHorizon);
    on<ChangeStatusFilterEvent>(_onChangeStatusFilter);
  }

  final GetDailyGoalsUseCase _getDailyGoals;
  final AddDailyGoalUseCase _addDailyGoal;
  final ToggleDailyGoalUseCase _toggleDailyGoal;
  final DeleteDailyGoalUseCase _deleteDailyGoal;

  Future<void> _onLoadGoals(
    LoadGoalsEvent event,
    Emitter<DailyGoalsState> emit,
  ) async {
    final current = state;
    final selectedDate =
        current is DailyGoalsLoaded ? current.selectedDate : DateTime.now();
    final horizon = event.initialHorizon ??
        (current is DailyGoalsLoaded ? current.horizon : TaskHorizon.daily);
    final filter = current is DailyGoalsLoaded ? current.statusFilter : 'All';

    if (current is! DailyGoalsLoaded) {
      emit(const DailyGoalsLoading());
    }

    final result = await _getDailyGoals(const NoParams());
    result.fold(
      (failure) => emit(DailyGoalsError(failure.message)),
      (goals) => emit(
        DailyGoalsLoaded(
          allGoals: goals,
          selectedDate: selectedDate,
          horizon: horizon,
          statusFilter: filter,
        ),
      ),
    );
  }

  Future<void> _onAddGoal(
    AddGoalEvent event,
    Emitter<DailyGoalsState> emit,
  ) async {
    final result = await _addDailyGoal(event.goal);
    result.fold(
      (failure) => emit(DailyGoalsError(failure.message)),
      (_) => add(const LoadGoalsEvent()),
    );
  }

  Future<void> _onToggleGoal(
    ToggleGoalCompletionEvent event,
    Emitter<DailyGoalsState> emit,
  ) async {
    final result = await _toggleDailyGoal(event.goalId);
    result.fold(
      (failure) => emit(DailyGoalsError(failure.message)),
      (_) => add(const LoadGoalsEvent()),
    );
  }

  Future<void> _onDeleteGoal(
    DeleteGoalEvent event,
    Emitter<DailyGoalsState> emit,
  ) async {
    final result = await _deleteDailyGoal(event.goalId);
    result.fold(
      (failure) => emit(DailyGoalsError(failure.message)),
      (_) => add(const LoadGoalsEvent()),
    );
  }

  void _onFilterByDate(
    FilterGoalsByDateEvent event,
    Emitter<DailyGoalsState> emit,
  ) {
    final current = state;
    if (current is DailyGoalsLoaded) {
      emit(current.copyWith(selectedDate: event.date));
    }
  }

  void _onChangeHorizon(
    ChangeTaskHorizonEvent event,
    Emitter<DailyGoalsState> emit,
  ) {
    final current = state;
    if (current is DailyGoalsLoaded) {
      emit(current.copyWith(horizon: event.horizon, statusFilter: 'All'));
    }
  }

  void _onChangeStatusFilter(
    ChangeStatusFilterEvent event,
    Emitter<DailyGoalsState> emit,
  ) {
    final current = state;
    if (current is DailyGoalsLoaded) {
      emit(current.copyWith(statusFilter: event.filter));
    }
  }
}
