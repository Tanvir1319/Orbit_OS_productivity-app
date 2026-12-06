import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../domain/entities/daily_goal_entity.dart';
import '../bloc/daily_goals_bloc.dart';
import '../bloc/daily_goals_event.dart';
import '../bloc/daily_goals_state.dart';
import '../widgets/goal_form_modal.dart';
import '../widgets/tasks_calendar_panel.dart';

/// Complete responsive Tasks & Goals page supporting all 6 horizons:
/// Daily | Weekly | Monthly | Quarterly | Half-Yearly | Yearly
/// with List, Timeline, and Calendar views + unified Add Task modal.
class DailyGoalsPage extends StatefulWidget {
  const DailyGoalsPage({super.key});

  @override
  State<DailyGoalsPage> createState() => _DailyGoalsPageState();
}

class _DailyGoalsPageState extends State<DailyGoalsPage> {
  String _viewMode = 'List'; // List, Timeline, Calendar

  static const _statusFilters = [
    'All',
    'Completed',
    'Pending',
    'Overdue',
    'High Priority',
    'Medium',
    'Low',
  ];

  Future<void> _openAddTask(
    BuildContext context,
    DailyGoalsLoaded state, {
    DateTime? overrideDate,
  }) async {
    final newGoals = await showAddTaskModal(
      context,
      initialDate: overrideDate ?? state.selectedDate,
      defaultPlanningPeriod: state.horizon.defaultPlanningPeriod,
      lockDateAndRequireTime: state.horizon == TaskHorizon.daily,
      existingDayGoals: state.allGoals,
    );
    if (newGoals != null && newGoals.isNotEmpty && context.mounted) {
      final bloc = context.read<DailyGoalsBloc>();
      for (final goal in newGoals) {
        bloc.add(AddGoalEvent(goal));
      }
    }
  }

  void _shiftPeriod(BuildContext context, DailyGoalsLoaded state, int delta) {
    final d = state.selectedDate;
    final DateTime next;
    switch (state.horizon) {
      case TaskHorizon.daily:
        next = d.add(Duration(days: delta));
      case TaskHorizon.weekly:
        next = d.add(Duration(days: delta * 7));
      case TaskHorizon.monthly:
        next = DateTime(d.year, d.month + delta, 1);
      case TaskHorizon.quarterly:
        next = DateTime(d.year, d.month + (delta * 3), 1);
      case TaskHorizon.halfYearly:
        next = DateTime(d.year, d.month + (delta * 6), 1);
      case TaskHorizon.yearly:
        next = DateTime(d.year + delta, 1, 1);
    }
    context.read<DailyGoalsBloc>().add(FilterGoalsByDateEvent(next));
  }

  String _periodLabel(DailyGoalsLoaded state) {
    final d = state.selectedDate;
    switch (state.horizon) {
      case TaskHorizon.daily:
        return DateFormatters.fullDayDate(d);
      case TaskHorizon.weekly:
        return 'Fri–Thu: ${DateFormatters.weekRange(d)}';
      case TaskHorizon.monthly:
        return DateFormatters.exactMonthRange(d);
      case TaskHorizon.quarterly:
        return DateFormatters.exactQuarterRange(d);
      case TaskHorizon.halfYearly:
        return DateFormatters.exactHalfYearRange(d);
      case TaskHorizon.yearly:
        return DateFormatters.exactYearRange(d);
    }
  }

  Future<void> _pickPeriodDate(
    BuildContext context,
    DailyGoalsLoaded state,
  ) async {
    final d = state.selectedDate;
    if (state.horizon == TaskHorizon.monthly) {
      final month = await showDialog<int>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text('Choose Month (${d.year})'),
          children: List.generate(12, (i) {
            final m = i + 1;
            final label =
                DateFormatters.exactMonthRange(DateTime(d.year, m, 1));
            return SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(m),
              child: Text(label),
            );
          }),
        ),
      );
      if (month != null && context.mounted) {
        context
            .read<DailyGoalsBloc>()
            .add(FilterGoalsByDateEvent(DateTime(d.year, month, 1)));
      }
      return;
    }

    if (state.horizon == TaskHorizon.quarterly) {
      final q = await showDialog<int>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text('Choose Quarter (${d.year})'),
          children: List.generate(4, (i) {
            final startM = (i * 3) + 1;
            final label =
                DateFormatters.exactQuarterRange(DateTime(d.year, startM, 1));
            return SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(startM),
              child: Text(label),
            );
          }),
        ),
      );
      if (q != null && context.mounted) {
        context
            .read<DailyGoalsBloc>()
            .add(FilterGoalsByDateEvent(DateTime(d.year, q, 1)));
      }
      return;
    }

    if (state.horizon == TaskHorizon.halfYearly) {
      final startM = await showDialog<int>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text('Choose Half-Year (${d.year})'),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(1),
              child: Text(DateFormatters.exactHalfYearRange(DateTime(d.year, 1, 1))),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(7),
              child: Text(DateFormatters.exactHalfYearRange(DateTime(d.year, 7, 1))),
            ),
          ],
        ),
      );
      if (startM != null && context.mounted) {
        context
            .read<DailyGoalsBloc>()
            .add(FilterGoalsByDateEvent(DateTime(d.year, startM, 1)));
      }
      return;
    }

    if (state.horizon == TaskHorizon.yearly) {
      final year = await showDialog<int>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Choose Year'),
          children: List.generate(7, (i) {
            final y = DateTime.now().year - 1 + i;
            return SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(y),
              child: Text('1 Jan – 31 Dec $y'),
            );
          }),
        ),
      );
      if (year != null && context.mounted) {
        context
            .read<DailyGoalsBloc>()
            .add(FilterGoalsByDateEvent(DateTime(year, 1, 1)));
      }
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: d,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Select ${state.horizon.label} Period',
    );
    if (picked != null && context.mounted) {
      context.read<DailyGoalsBloc>().add(FilterGoalsByDateEvent(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DailyGoalsBloc, DailyGoalsState>(
      builder: (context, state) {
        final loaded = state is DailyGoalsLoaded ? state : null;
        final title = loaded != null
            ? '${loaded.horizon.label} Tasks'
            : 'Daily Tasks';

        return BaseFeatureScaffold(
          title: title,
          subtitle: loaded != null ? _periodLabel(loaded) : null,
          primaryActionLabel: 'Add Task',
          primaryActionIcon: Icons.add_rounded,
          onPrimaryAction:
              loaded != null ? () => _openAddTask(context, loaded) : null,
          headerExtras: loaded != null
              ? [
                  _buildPeriodNavigator(context, loaded),
                  const SizedBox(width: 10),
                  _buildViewModeToggle(),
                ]
              : const [],
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildPeriodNavigator(BuildContext context, DailyGoalsLoaded state) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => _shiftPeriod(context, state, -1),
            icon: const Icon(Icons.chevron_left_rounded, size: 18),
          ),
          InkWell(
            onTap: () => _pickPeriodDate(context, state),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _periodLabel(state),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => _shiftPeriod(context, state, 1),
            icon: const Icon(Icons.chevron_right_rounded, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildViewModeToggle() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['List', 'Timeline', 'Calendar'].map((mode) {
          final active = _viewMode == mode;
          return InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => setState(() => _viewMode = mode),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: active ? AppColors.primarySoftTint : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                mode,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active
                      ? AppColors.primary
                      : AppColors.textSecondaryLight,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBody(BuildContext context, DailyGoalsState state) {
    if (state is DailyGoalsLoading || state is DailyGoalsInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is DailyGoalsError) {
      return Center(child: Text(state.message));
    }

    final loaded = state as DailyGoalsLoaded;
    final isDesktop = context.isDesktop;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // KPI Summary Strip
          _buildKpiRow(context, loaded),
          const SizedBox(height: 14),

          // Filter Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statusFilters.map((filter) {
                final active = loaded.statusFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: active,
                    showCheckmark: false,
                    selectedColor: AppColors.primarySoftTint,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active
                          ? AppColors.primary
                          : AppColors.textSecondaryLight,
                    ),
                    side: BorderSide(
                      color:
                          active ? AppColors.primary : AppColors.borderLight,
                    ),
                    onSelected: (_) => context
                        .read<DailyGoalsBloc>()
                        .add(ChangeStatusFilterEvent(filter)),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Horizon-Specific Overview Banner for Quarterly / Half-Yearly / Yearly
          if (loaded.horizon == TaskHorizon.quarterly) ...[
            _buildQuarterlyOverview(loaded),
            const SizedBox(height: 16),
          ] else if (loaded.horizon == TaskHorizon.halfYearly) ...[
            _buildHalfYearlyOverview(loaded),
            const SizedBox(height: 16),
          ] else if (loaded.horizon == TaskHorizon.yearly) ...[
            _buildYearlyOverview(loaded),
            const SizedBox(height: 16),
          ],

          // Main Content Area
          if (loaded.horizon == TaskHorizon.monthly)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TasksCalendarPanel(
                  selectedDate: loaded.selectedDate,
                  allGoals: loaded.allGoals,
                  onSelectDate: (date) => context
                      .read<DailyGoalsBloc>()
                      .add(FilterGoalsByDateEvent(date)),
                ),
                const SizedBox(height: 16),
                _buildMonthlyTasksTable(context, loaded),
              ],
            )
          else if (loaded.horizon == TaskHorizon.quarterly)
            _buildQuarterlyGoalsTable(context, loaded)
          else if (loaded.horizon == TaskHorizon.halfYearly)
            _buildHalfYearlyObjectivesTable(context, loaded)
          else if (loaded.horizon == TaskHorizon.yearly)
            _buildYearlyGoalsTable(context, loaded)
          else if (_viewMode == 'Calendar')
            TasksCalendarPanel(
              selectedDate: loaded.selectedDate,
              allGoals: loaded.allGoals,
              highlightWeek: loaded.horizon == TaskHorizon.weekly,
              onSelectDate: (date) {
                context
                    .read<DailyGoalsBloc>()
                    .add(FilterGoalsByDateEvent(date));
                if (loaded.horizon == TaskHorizon.daily) {
                  _openAddTask(context, loaded, overrideDate: date);
                }
              },
            )
          else if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 7,
                  child: _buildTaskListCard(context, loaded),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: loaded.horizon == TaskHorizon.daily
                      ? _buildTodayTimelineCard(context, loaded)
                      : TasksCalendarPanel(
                          selectedDate: loaded.selectedDate,
                          allGoals: loaded.allGoals,
                          highlightWeek: loaded.horizon == TaskHorizon.weekly,
                          onSelectDate: (date) => context
                              .read<DailyGoalsBloc>()
                              .add(FilterGoalsByDateEvent(date)),
                        ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTaskListCard(context, loaded),
                const SizedBox(height: 16),
                if (loaded.horizon == TaskHorizon.daily)
                  _buildTodayTimelineCard(context, loaded)
                else
                  TasksCalendarPanel(
                    selectedDate: loaded.selectedDate,
                    allGoals: loaded.allGoals,
                    highlightWeek: loaded.horizon == TaskHorizon.weekly,
                    onSelectDate: (date) => context
                        .read<DailyGoalsBloc>()
                        .add(FilterGoalsByDateEvent(date)),
                  ),
              ],
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildKpiRow(BuildContext context, DailyGoalsLoaded state) {
    final cards = [
      _KpiCard(
        label: 'Total',
        value: '${state.totalCount}',
        icon: Icons.assignment_outlined,
        accent: AppColors.primary,
      ),
      _KpiCard(
        label: 'Completed',
        value: '${state.completedCount}',
        icon: Icons.check_circle_outline_rounded,
        accent: AppColors.success,
      ),
      _KpiCard(
        label: 'Pending',
        value: '${state.pendingCount}',
        icon: Icons.schedule_rounded,
        accent: AppColors.warning,
      ),
      _KpiCard(
        label: 'Overdue',
        value: '${state.overdueCount}',
        icon: Icons.error_outline_rounded,
        accent: AppColors.error,
      ),
      _ProgressKpiCard(
        percentage: state.completionPercentage,
        streak: state.totalStreak,
      ),
    ];

    if (context.isMobile) {
      return Column(
        children: [
          _ProgressKpiCard(
            percentage: state.completionPercentage,
            streak: state.totalStreak,
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.1,
            children: cards.take(4).toList(),
          ),
        ],
      );
    }

    return Row(
      children: cards
          .map(
            (c) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: c,
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildYearlyGoalsTable(
    BuildContext context,
    DailyGoalsLoaded state,
  ) {
    final goals = state.filteredGoals;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Text(
                  'YEARLY GOALS',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 10),
                Text(
                  'Big picture goals for ${state.selectedDate.year}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            if (goals.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'No yearly goals yet. Click "+ Add Task" to add one.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: goals.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final goal = goals[index];
                  final pct = goal.isCompleted ? 1.0 : 0.5;
                  final status = goal.isCompleted
                      ? 'On Track'
                      : goal.isOverdue
                          ? 'Overdue'
                          : 'At Risk';
                  final statusColor = AppColors.statusColor(status);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => context
                              .read<DailyGoalsBloc>()
                              .add(ToggleGoalCompletionEvent(goal.id)),
                          child: Icon(
                            goal.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: goal.isCompleted
                                ? AppColors.primary
                                : AppColors.textMutedLight,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 4,
                          child: Text(
                            goal.title,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!context.isMobile) ...[
                          SizedBox(
                            width: 110,
                            child: Text(
                              goal.category,
                              style: const TextStyle(fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(
                            width: 82,
                            child: Text(
                              DateFormatters.shortMonthYear(goal.targetDate),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 6,
                              color: AppColors.primary,
                              backgroundColor: AppColors.primarySoftTint,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete goal',
                          onPressed: () => context
                              .read<DailyGoalsBloc>()
                              .add(DeleteGoalEvent(goal.id)),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuarterlyGoalsTable(
    BuildContext context,
    DailyGoalsLoaded state,
  ) {
    final goals = state.filteredGoals;
    const monthColors = [AppColors.primary, AppColors.warning, AppColors.info];
    final startMonth = (((state.selectedDate.month - 1) ~/ 3) * 3) + 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Quarterly Goals',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Showing ${goals.length} objectives',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            if (goals.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'No quarterly goals yet. Click "+ Add Task" to add one.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: goals.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final goal = goals[index];
                  final monthIdx =
                      (goal.targetDate.month - startMonth).clamp(0, 2);
                  final mColor = monthColors[monthIdx];
                  final monthAbbr = DateFormatters.shortMonthYear(
                    goal.targetDate,
                  ).split(' ').first;
                  final status = goal.isCompleted
                      ? 'Completed'
                      : goal.isOverdue
                          ? 'Overdue'
                          : 'In Progress';
                  final statusColor = AppColors.statusColor(status);

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Checkbox(
                          value: goal.isCompleted,
                          activeColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          onChanged: (_) => context
                              .read<DailyGoalsBloc>()
                              .add(ToggleGoalCompletionEvent(goal.id)),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            goal.title,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              decoration: goal.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!context.isMobile) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: mColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              monthAbbr,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: mColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtleLight,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Text(
                              goal.category,
                              style: const TextStyle(fontSize: 11.5),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 68,
                            child: Text(
                              DateFormatters.shortMonthDay(goal.targetDate),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete goal',
                          onPressed: () => context
                              .read<DailyGoalsBloc>()
                              .add(DeleteGoalEvent(goal.id)),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHalfYearlyObjectivesTable(
    BuildContext context,
    DailyGoalsLoaded state,
  ) {
    final goals = state.filteredGoals;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.track_changes_rounded,
                    size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'Half-Yearly Objectives',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            if (goals.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'No half-yearly objectives yet. Click "+ Add Task" to add one.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: goals.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final goal = goals[index];
                  final pct = goal.isCompleted ? 1.0 : 0.4;
                  final status = goal.isCompleted
                      ? 'On Track'
                      : goal.isOverdue
                          ? 'Overdue'
                          : 'At Risk';
                  final statusColor = AppColors.statusColor(status);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => context
                              .read<DailyGoalsBloc>()
                              .add(ToggleGoalCompletionEvent(goal.id)),
                          child: Icon(
                            goal.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: goal.isCompleted
                                ? AppColors.primary
                                : AppColors.textMutedLight,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 4,
                          child: Text(
                            goal.title,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!context.isMobile) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtleLight,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Text(
                              goal.category,
                              style: const TextStyle(fontSize: 11.5),
                            ),
                          ),
                          const SizedBox(width: 14),
                          SizedBox(
                            width: 100,
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 6,
                              color: AppColors.primary,
                              backgroundColor: AppColors.primarySoftTint,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 90,
                            child: Text(
                              DateFormatters.mediumDate(goal.targetDate),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete objective',
                          onPressed: () => context
                              .read<DailyGoalsBloc>()
                              .add(DeleteGoalEvent(goal.id)),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyTasksTable(BuildContext context, DailyGoalsLoaded state) {
    final goals = state.filteredGoals;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tasks for ${DateFormatters.monthYear(state.selectedDate)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${goals.length} tasks',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            if (goals.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'No tasks scheduled for this month yet. Click "+ Add Task" to add one.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: goals.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final goal = goals[index];
                  final status = goal.computedStatus;
                  final statusColor = AppColors.statusColor(status);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => context
                              .read<DailyGoalsBloc>()
                              .add(ToggleGoalCompletionEvent(goal.id)),
                          child: Icon(
                            goal.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: goal.isCompleted
                                ? AppColors.primary
                                : AppColors.textMutedLight,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 4,
                          child: Text(
                            goal.title,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              decoration: goal.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!context.isMobile) ...[
                          Expanded(
                            flex: 2,
                            child: Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.priorityColor(goal.priority),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${goal.priority} Priority',
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.folder_outlined,
                                  size: 14,
                                  color: AppColors.textSecondaryLight,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    goal.category,
                                    style: const TextStyle(fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 82,
                            child: Text(
                              DateFormatters.shortMonthDay(goal.targetDate),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete task',
                          onPressed: () => context
                              .read<DailyGoalsBloc>()
                              .add(DeleteGoalEvent(goal.id)),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskListCard(BuildContext context, DailyGoalsLoaded state) {
    final goals = state.filteredGoals;
    if (goals.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
          child: Column(
            children: [
              const Icon(
                Icons.task_alt_rounded,
                size: 42,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'No ${state.horizon.label.toLowerCase()} tasks yet',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Click "+ Add Task" to create your first task or goal.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: goals.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final goal = goals[index];
          return _GoalRowTile(
            goal: goal,
            onToggle: () => context
                .read<DailyGoalsBloc>()
                .add(ToggleGoalCompletionEvent(goal.id)),
            onDelete: () =>
                context.read<DailyGoalsBloc>().add(DeleteGoalEvent(goal.id)),
          );
        },
      ),
    );
  }

  Widget _buildTodayTimelineCard(
    BuildContext context,
    DailyGoalsLoaded state,
  ) {
    final goals = state.horizonGoals;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.schedule_rounded, size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  "Today's Timeline",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (goals.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Scheduled tasks for this day will appear on your timeline.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              )
            else
              Column(
                children: goals.map((g) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 96,
                          child: Text(
                            g.scheduledTime ?? 'Anytime',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondaryLight,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          g.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 18,
                          color: g.isCompleted
                              ? AppColors.primary
                              : AppColors.textMutedLight,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            g.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              decoration: g.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete scheduled task',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => context
                              .read<DailyGoalsBloc>()
                              .add(DeleteGoalEvent(g.id)),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 17,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuarterlyOverview(DailyGoalsLoaded state) {
    final startMonth = (((state.selectedDate.month - 1) ~/ 3) * 3) + 1;
    const laneColors = [AppColors.primary, AppColors.warning, AppColors.info];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Three-Month Overview',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < 3; i++)
              Builder(
                builder: (context) {
                  final m = startMonth + i;
                  final monthDate = DateTime(state.selectedDate.year, m, 1);
                  final count = state.horizonGoals
                      .where((g) => g.targetDate.month == m)
                      .length;
                  final done = state.horizonGoals
                      .where((g) => g.targetDate.month == m && g.isCompleted)
                      .length;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: laneColors[i].withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 100,
                          child: Text(
                            DateFormatters.monthYear(monthDate)
                                .split(' ')
                                .first
                                .toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: laneColors[i],
                            ),
                          ),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: count == 0 ? 0 : done / count,
                            color: laneColors[i],
                            backgroundColor:
                                laneColors[i].withValues(alpha: 0.2),
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$done / $count',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHalfYearlyOverview(DailyGoalsLoaded state) {
    final startMonth = state.selectedDate.month <= 6 ? 1 : 7;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Six-Month Overview',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(6, (i) {
                  final m = startMonth + i;
                  final mDate = DateTime(state.selectedDate.year, m, 1);
                  final items = state.horizonGoals
                      .where((g) => g.targetDate.month == m)
                      .toList();
                  final done = items.where((g) => g.isCompleted).length;
                  return Container(
                    width: 145,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtleLight,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormatters.shortMonthYear(mDate),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${items.length} tasks • $done done',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYearlyOverview(DailyGoalsLoaded state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Yearly Overview (${state.selectedDate.year})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(12, (i) {
                  final m = i + 1;
                  final mDate = DateTime(state.selectedDate.year, m, 1);
                  final count = state.horizonGoals
                      .where((g) => g.targetDate.month == m)
                      .length;
                  return Container(
                    width: 92,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtleLight,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      children: [
                        Text(
                          DateFormatters.shortMonthYear(mDate)
                              .split(' ')
                              .first
                              .toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$count goals',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Icon(icon, color: accent, size: 22),
          ],
        ),
      ),
    );
  }
}

class _ProgressKpiCard extends StatelessWidget {
  const _ProgressKpiCard({
    required this.percentage,
    required this.streak,
  });

  final double percentage;
  final int streak;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Progress',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                Text(
                  '🔥 $streak',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${percentage.round()}%',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: (percentage / 100).clamp(0.0, 1.0),
              minHeight: 6,
              color: AppColors.primary,
              backgroundColor: AppColors.primarySoftTint,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalRowTile extends StatelessWidget {
  const _GoalRowTile({
    required this.goal,
    required this.onToggle,
    required this.onDelete,
  });

  final DailyGoalEntity goal;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Checkbox(
            value: goal.isCompleted,
            activeColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            onChanged: (_) => onToggle(),
          ),
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: AppColors.priorityColor(goal.priority),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    decoration:
                        goal.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (goal.description != null &&
                    goal.description!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    goal.description!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!context.isMobile) ...[
            if (goal.scheduledTime != null) ...[
              const Icon(
                Icons.schedule_rounded,
                size: 14,
                color: AppColors.textSecondaryLight,
              ),
              const SizedBox(width: 4),
              Text(
                goal.scheduledTime!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(width: 14),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtleLight,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Text(
                goal.category,
                style: const TextStyle(fontSize: 11.5),
              ),
            ),
            const SizedBox(width: 8),
          ],
          IconButton(
            tooltip: 'Delete task',
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
