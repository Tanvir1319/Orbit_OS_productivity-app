import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/date_formatters.dart';
import 'goal_form_state.dart';

class GoalFormCubit extends Cubit<GoalFormState> {
  GoalFormCubit({
    required DateTime initialDate,
    required String defaultPlanningPeriod,
  }) : super(_buildInitialState(initialDate, defaultPlanningPeriod));

  static ({DateTime start, DateTime end}) _rangeForPeriod(
    DateTime anchor,
    String period,
  ) {
    final day = DateTime(anchor.year, anchor.month, anchor.day);
    switch (period) {
      case 'This Week':
        final fri = DateFormatters.startOfWeek(day);
        return (start: fri, end: fri.add(const Duration(days: 6)));
      case 'This Month':
        return (
          start: DateFormatters.startOfMonth(day),
          end: DateFormatters.endOfMonth(day),
        );
      case 'This Quarter':
        final q = ((day.month - 1) ~/ 3) + 1;
        final startMonth = ((q - 1) * 3) + 1;
        return (
          start: DateTime(day.year, startMonth, 1),
          end: DateTime(day.year, startMonth + 3, 0),
        );
      case 'Half-Yearly':
        final isH1 = day.month <= 6;
        return (
          start: DateTime(day.year, isH1 ? 1 : 7, 1),
          end: DateTime(day.year, isH1 ? 7 : 13, 0),
        );
      case 'Yearly':
        return (
          start: DateTime(day.year, 1, 1),
          end: DateTime(day.year, 12, 31),
        );
      case 'Today':
      default:
        return (start: day, end: day);
    }
  }

  static GoalFormState _buildInitialState(
    DateTime initialDate,
    String defaultPlanningPeriod,
  ) {
    final range = _rangeForPeriod(initialDate, defaultPlanningPeriod);
    return GoalFormState(
      startDate: range.start,
      dueDate: range.end,
      planningPeriod: defaultPlanningPeriod,
    );
  }

  void updateTitle(String value) => emit(state.copyWith(title: value));
  void updateDescription(String value) =>
      emit(state.copyWith(description: value));
  void updatePriority(String value) => emit(state.copyWith(priority: value));
  void updateStartDate(DateTime date) => emit(state.copyWith(startDate: date));
  void updateDueDate(DateTime date) => emit(state.copyWith(dueDate: date));
  void updateScheduledTime(String time) =>
      emit(state.copyWith(scheduledTime: time));
  void clearScheduledTime() => emit(state.copyWith(clearScheduledTime: true));
  void updateCategory(String category) =>
      emit(state.copyWith(category: category));

  /// Automatically recalculates Start Date and Due Date whenever the planning period changes.
  void updatePlanningPeriod(String period) {
    final range = _rangeForPeriod(state.startDate, period);
    emit(
      state.copyWith(
        planningPeriod: period,
        startDate: range.start,
        dueDate: range.end,
      ),
    );
  }

  void addSubtask(String subtask) {
    final trimmed = subtask.trim();
    if (trimmed.isEmpty) return;
    emit(state.copyWith(subtasks: [...state.subtasks, trimmed]));
  }

  void removeSubtaskAt(int index) {
    final updated = List<String>.from(state.subtasks)..removeAt(index);
    emit(state.copyWith(subtasks: updated));
  }
}
