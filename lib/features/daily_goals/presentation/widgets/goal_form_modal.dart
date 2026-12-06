import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../domain/entities/daily_goal_entity.dart';
import '../cubit/goal_form_cubit.dart';
import '../cubit/goal_form_state.dart';

/// Unified Add Task modal matching the LifeOS popup design.
/// Renders as a centered dialog on Desktop/Tablet and a bottom sheet on Mobile.
Future<List<DailyGoalEntity>?> showAddTaskModal(
  BuildContext context, {
  required DateTime initialDate,
  required String defaultPlanningPeriod,
  bool lockDateAndRequireTime = false,
  List<DailyGoalEntity> existingDayGoals = const [],
}) {
  final content = BlocProvider(
    create: (_) => GoalFormCubit(
      initialDate: initialDate,
      defaultPlanningPeriod: defaultPlanningPeriod,
    ),
    child: _AddTaskModalContent(
      lockDateAndRequireTime: lockDateAndRequireTime,
      existingDayGoals: existingDayGoals,
    ),
  );

  if (context.isMobile) {
    return showModalBottomSheet<List<DailyGoalEntity>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          constraints: BoxConstraints(
            maxHeight: context.screenHeight * 0.9,
          ),
          child: content,
        ),
      ),
    );
  }

  return showDialog<List<DailyGoalEntity>>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSpacing.desktopDialogMaxWidth,
        ),
        child: Material(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          elevation: 8,
          child: content,
        ),
      ),
    ),
  );
}

class _AddTaskModalContent extends StatefulWidget {
  const _AddTaskModalContent({
    this.lockDateAndRequireTime = false,
    this.existingDayGoals = const [],
  });

  final bool lockDateAndRequireTime;
  final List<DailyGoalEntity> existingDayGoals;

  @override
  State<_AddTaskModalContent> createState() => _AddTaskModalContentState();
}

class _AddTaskModalContentState extends State<_AddTaskModalContent> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _subtaskController = TextEditingController();
  final List<DailyGoalEntity> _queuedTasks = [];
  bool _showSubtaskInput = false;

  static const _priorities = ['High', 'Medium', 'Low'];
  final List<String> _categories = [
    'Wellness',
    'Health',
    'Planning',
    'Work',
    'Personal',
    'Growth',
    'Finance',
  ];
  static const _customTagSentinel = '__add_custom_tag__';

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
    BuildContext context, {
    required DateTime initial,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) onPicked(picked);
  }

  final List<String> _timetableSlots = [
    '06:00 AM – 07:00 AM',
    '07:00 AM – 08:00 AM',
    '08:00 AM – 09:00 AM',
    '09:00 AM – 10:00 AM',
    '10:00 AM – 11:00 AM',
    '11:00 AM – 12:00 PM',
    '12:00 PM – 01:00 PM',
    '01:00 PM – 02:00 PM',
    '02:00 PM – 03:00 PM',
    '03:00 PM – 04:00 PM',
    '04:00 PM – 05:00 PM',
    '05:00 PM – 06:00 PM',
    '06:00 PM – 07:00 PM',
    '07:00 PM – 08:00 PM',
    '08:00 PM – 09:00 PM',
    '09:00 PM – 10:00 PM',
    '10:00 PM – 11:00 PM',
  ];

  static int? _parseTimeToMinutes(String raw) {
    final cleaned = raw.trim().toUpperCase();
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(cleaned);
    if (match == null) return null;
    int hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final period = match.group(3)!;
    if (period == 'PM' && hour != 12) hour += 12;
    if (period == 'AM' && hour == 12) hour = 0;
    return hour * 60 + minute;
  }

  static ({int start, int end})? _parseRange(String? slot) {
    if (slot == null || slot.trim().isEmpty) return null;
    final parts = slot.split(RegExp(r'\s*[–-]\s*'));
    if (parts.length == 2) {
      final s = _parseTimeToMinutes(parts[0]);
      final e = _parseTimeToMinutes(parts[1]);
      if (s != null && e != null) return (start: s, end: e > s ? e : s + 60);
    }
    final single = _parseTimeToMinutes(slot);
    if (single != null) return (start: single, end: single + 60);
    return null;
  }

  DailyGoalEntity? _findOverlappingTask(GoalFormState state) {
    final currentRange = _parseRange(state.scheduledTime);
    if (currentRange == null) return null;

    final candidates = [
      ...widget.existingDayGoals
          .where((g) => DateFormatters.isSameDay(g.targetDate, state.dueDate)),
      ..._queuedTasks
          .where((g) => DateFormatters.isSameDay(g.targetDate, state.dueDate)),
    ];

    for (final task in candidates) {
      final other = _parseRange(task.scheduledTime);
      if (other == null) continue;
      if (currentRange.start < other.end && other.start < currentRange.end) {
        return task;
      }
    }
    return null;
  }

  void _queueCurrentTask(GoalFormState state, GoalFormCubit cubit) {
    final entity = DailyGoalEntity(
      id: const Uuid().v4(),
      title: state.title.trim(),
      description: state.description.trim().isEmpty
          ? null
          : state.description.trim(),
      isCompleted: false,
      targetDate: state.dueDate,
      startDate: state.startDate,
      scheduledTime: state.scheduledTime,
      priority: state.priority,
      category: state.category,
      planningPeriod: state.planningPeriod,
      subtasks: state.subtasks,
    );
    setState(() => _queuedTasks.add(entity));
    _titleController.clear();
    _descController.clear();
    cubit.updateTitle('');
    cubit.updateDescription('');
    cubit.clearScheduledTime();
  }

  Future<void> _pickCustomTimeRange(BuildContext context) async {
    final start = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      helpText: 'Select Start Time',
    );
    if (start == null || !context.mounted) return;
    final end = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: (start.hour + 1) % 24,
        minute: start.minute,
      ),
      helpText: 'Select End Time',
    );
    if (end == null || !context.mounted) return;
    final range = '${start.format(context)} – ${end.format(context)}';
    context.read<GoalFormCubit>().updateScheduledTime(range);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    return BlocBuilder<GoalFormCubit, GoalFormState>(
      builder: (context, state) {
        final cubit = context.read<GoalFormCubit>();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Add Task',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Task Input Row + Elegant Inline Queue Button
              const _FieldLabel('Add tasks to schedule', required: true),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _titleController,
                      onChanged: cubit.updateTitle,
                      decoration: const InputDecoration(
                        hintText:
                            'Type a task (e.g. Morning workout, Study, Read)...',
                        prefixIcon: Icon(Icons.playlist_add_rounded, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primarySoftTint,
                      foregroundColor: AppColors.primaryDark,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        side: const BorderSide(
                          color: AppColors.primaryBorderTint,
                        ),
                      ),
                    ),
                    onPressed: (state.isValid &&
                            (!widget.lockDateAndRequireTime ||
                                (state.scheduledTime != null &&
                                    state.scheduledTime!.isNotEmpty)))
                        ? () => _queueCurrentTask(state, cubit)
                        : null,
                    icon: const Icon(Icons.add_task_rounded, size: 17),
                    label: const Text(
                      'Add',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Row 1: Priority + Single Date Picker (Daily) OR Read-only Auto Period (Weekly..Yearly)
              if (widget.lockDateAndRequireTime)
                isMobile
                    ? Column(
                        children: [
                          _buildPriorityField(state, cubit),
                          const SizedBox(height: 12),
                          _buildDateField(
                            context,
                            label: 'Date',
                            required: true,
                            date: state.dueDate,
                            onTap: () => _pickDate(
                              context,
                              initial: state.dueDate,
                              onPicked: (d) {
                                cubit.updateStartDate(d);
                                cubit.updateDueDate(d);
                              },
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: _buildPriorityField(state, cubit)),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: _buildDateField(
                              context,
                              label: 'Date',
                              required: true,
                              date: state.dueDate,
                              onTap: () => _pickDate(
                                context,
                                initial: state.dueDate,
                                onPicked: (d) {
                                  cubit.updateStartDate(d);
                                  cubit.updateDueDate(d);
                                },
                              ),
                            ),
                          ),
                        ],
                      )
              else if (state.planningPeriod != 'Today')
                isMobile
                    ? Column(
                        children: [
                          _buildPriorityField(state, cubit),
                          const SizedBox(height: 12),
                          _buildReadOnlyAutoPeriodField(state),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: _buildPriorityField(state, cubit)),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: _buildReadOnlyAutoPeriodField(state),
                          ),
                        ],
                      )
              else if (isMobile)
                Column(
                  children: [
                    _buildPriorityField(state, cubit),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDateField(
                            context,
                            label: 'Start date',
                            date: state.startDate,
                            onTap: () => _pickDate(
                              context,
                              initial: state.startDate,
                              onPicked: cubit.updateStartDate,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildDateField(
                            context,
                            label: 'Due date',
                            required: true,
                            date: state.dueDate,
                            onTap: () => _pickDate(
                              context,
                              initial: state.dueDate,
                              onPicked: cubit.updateDueDate,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(child: _buildPriorityField(state, cubit)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDateField(
                        context,
                        label: 'Start date',
                        date: state.startDate,
                        onTap: () => _pickDate(
                          context,
                          initial: state.startDate,
                          onPicked: cubit.updateStartDate,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDateField(
                        context,
                        label: 'Due date',
                        required: true,
                        date: state.dueDate,
                        onTap: () => _pickDate(
                          context,
                          initial: state.dueDate,
                          onPicked: cubit.updateDueDate,
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 14),

              // Row 2: Timetable Slot Picker + Category (Daily ONLY) OR Category only (Weekly..Yearly)
              if (widget.lockDateAndRequireTime) ...[
                _buildTimetableSlotPicker(context, state, cubit),
                const SizedBox(height: 14),
                _buildCategoryField(context, state, cubit),
              ] else
                _buildCategoryField(context, state, cubit),
              const SizedBox(height: 18),

              // Subtasks Section
              Row(
                children: [
                  const Text(
                    'Subtasks',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Text(
                      '${state.subtasks.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () =>
                        setState(() => _showSubtaskInput = !_showSubtaskInput),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Add subtask'),
                  ),
                ],
              ),
              if (_showSubtaskInput) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _subtaskController,
                        decoration: const InputDecoration(
                          hintText: 'Enter subtask title...',
                        ),
                        onSubmitted: (val) {
                          cubit.addSubtask(val);
                          _subtaskController.clear();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        cubit.addSubtask(_subtaskController.text);
                        _subtaskController.clear();
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              if (state.subtasks.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(
                      color: AppColors.borderLight,
                      style: BorderStyle.solid,
                    ),
                    color: AppColors.surfaceSubtleLight,
                  ),
                  child: const Center(
                    child: Text(
                      'No subtasks yet. Add subtasks to break this task down.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    for (int i = 0; i < state.subtasks.length; i++)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.subdirectory_arrow_right_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        title: Text(state.subtasks[i]),
                        trailing: IconButton(
                          icon: const Icon(Icons.close_rounded, size: 16),
                          onPressed: () => cubit.removeSubtaskAt(i),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 22),

              // Queued Tasks Preview (Multi-task batch for the same day)
              if (_queuedTasks.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoftTint.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(color: AppColors.primaryBorderTint),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Queued for this day (${_queuedTasks.length})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (int i = 0; i < _queuedTasks.length; i++)
                            Chip(
                              visualDensity: VisualDensity.compact,
                              avatar: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: AppColors.priorityColor(
                                    _queuedTasks[i].priority,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              label: Text(
                                '${_queuedTasks[i].title} • ${_queuedTasks[i].category}${_queuedTasks[i].scheduledTime != null ? ' • ${_queuedTasks[i].scheduledTime}' : ''}',
                                style: const TextStyle(fontSize: 11),
                              ),
                              onDeleted: () =>
                                  setState(() => _queuedTasks.removeAt(i)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Footer Actions
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton.icon(
                        onPressed: (state.isValid &&
                                (!widget.lockDateAndRequireTime ||
                                    (state.scheduledTime != null &&
                                        state.scheduledTime!.isNotEmpty)))
                            ? () {
                                final entity = DailyGoalEntity(
                                  id: const Uuid().v4(),
                                  title: state.title.trim(),
                                  description: state.description.trim().isEmpty
                                      ? null
                                      : state.description.trim(),
                                  isCompleted: false,
                                  targetDate: state.dueDate,
                                  startDate: state.startDate,
                                  scheduledTime: state.scheduledTime,
                                  priority: state.priority,
                                  category: state.category,
                                  planningPeriod: state.planningPeriod,
                                  subtasks: state.subtasks,
                                );
                                setState(() => _queuedTasks.add(entity));
                                _titleController.clear();
                                _descController.clear();
                                cubit.updateTitle('');
                                cubit.updateDescription('');
                                cubit.clearScheduledTime();
                              }
                            : null,
                        icon: const Icon(Icons.add_rounded, size: 17),
                        label: const Text('Add Another'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: (_queuedTasks.isNotEmpty ||
                                (state.isValid &&
                                    (!widget.lockDateAndRequireTime ||
                                        (state.scheduledTime != null &&
                                            state.scheduledTime!.isNotEmpty))))
                            ? () {
                                final result = List<DailyGoalEntity>.from(
                                  _queuedTasks,
                                );
                                final currentValid = state.isValid &&
                                    (!widget.lockDateAndRequireTime ||
                                        (state.scheduledTime != null &&
                                            state.scheduledTime!.isNotEmpty));
                                if (currentValid) {
                                  result.add(
                                    DailyGoalEntity(
                                      id: const Uuid().v4(),
                                      title: state.title.trim(),
                                      description:
                                          state.description.trim().isEmpty
                                              ? null
                                              : state.description.trim(),
                                      isCompleted: false,
                                      targetDate: state.dueDate,
                                      startDate: state.startDate,
                                      scheduledTime: state.scheduledTime,
                                      priority: state.priority,
                                      category: state.category,
                                      planningPeriod: state.planningPeriod,
                                      subtasks: state.subtasks,
                                    ),
                                  );
                                }
                                Navigator.of(context).pop(result);
                              }
                            : null,
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: Text(
                          _queuedTasks.isEmpty
                              ? 'Save Task'
                              : 'Save All (${_queuedTasks.length + (state.isValid ? 1 : 0)})',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPriorityField(GoalFormState state, GoalFormCubit cubit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel('Priority', required: true),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: state.priority,
          isExpanded: true,
          items: _priorities
              .map(
                (p) => DropdownMenuItem(
                  value: p,
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.priorityColor(p),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(p, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) cubit.updatePriority(v);
          },
        ),
      ],
    );
  }

  Widget _buildTimetableSlotPicker(
    BuildContext context,
    GoalFormState state,
    GoalFormCubit cubit,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _FieldLabel('Schedule Time Slot', required: true),
            TextButton.icon(
              onPressed: () => _pickCustomTimeRange(context),
              icon: const Icon(Icons.schedule_rounded, size: 15),
              label: const Text('Custom Range', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        if (state.scheduledTime != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primarySoftTint,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: AppColors.primary),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.access_time_filled_rounded,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    state.scheduledTime!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: cubit.clearScheduledTime,
                    child: const Icon(
                      Icons.close_rounded,
                      size: 15,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        // Gentle Overlap Warning Banner
        Builder(
          builder: (_) {
            final conflict = _findOverlappingTask(state);
            if (conflict == null) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.warningSoft,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Gentle heads-up: this slot overlaps with "${conflict.title}" (${conflict.scheduledTime}). You can still schedule it or pick another slot.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        SizedBox(
          height: 108,
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _timetableSlots.map((slot) {
                final selected = state.scheduledTime == slot;
                return InputChip(
                  label: Text(slot, style: const TextStyle(fontSize: 11.5)),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primarySoftTint,
                  labelStyle: TextStyle(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondaryLight,
                  ),
                  side: BorderSide(
                    color:
                        selected ? AppColors.primary : AppColors.borderLight,
                  ),
                  onSelected: (_) => cubit.updateScheduledTime(slot),
                  onDeleted: () {
                    setState(() => _timetableSlots.remove(slot));
                    if (selected) cubit.clearScheduledTime();
                  },
                  deleteButtonTooltipMessage: 'Remove slot',
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyAutoPeriodField(GoalFormState state) {
    final isSameDay = DateFormatters.isSameDay(state.startDate, state.dueDate);
    final rangeText = isSameDay
        ? DateFormatters.fullDayDate(state.startDate)
        : '${DateFormatters.mediumDate(state.startDate)} – ${DateFormatters.mediumDate(state.dueDate)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel('Auto-determined period'),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.primarySoftTint.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(color: AppColors.primaryBorderTint),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lock_clock_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  rangeText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(
    BuildContext context, {
    required String label,
    bool required = false,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label, required: required),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: InputDecorator(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.calendar_today_outlined, size: 16),
            ),
            child: Text(
              DateFormatters.mediumDate(date),
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showCustomCategoryDialog(
    BuildContext context,
    GoalFormCubit cubit,
  ) async {
    final controller = TextEditingController();
    final custom = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Tag'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'e.g. Side Project, Study, Travel',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Add Tag'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (custom != null && custom.isNotEmpty) {
      if (!_categories.contains(custom)) {
        setState(() => _categories.add(custom));
      }
      cubit.updateCategory(custom);
    }
  }

  Widget _buildCategoryField(
    BuildContext context,
    GoalFormState state,
    GoalFormCubit cubit,
  ) {
    if (!_categories.contains(state.category)) {
      _categories.add(state.category);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel('Category / Tag'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: state.category,
          isExpanded: true,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.sell_outlined, size: 16),
          ),
          items: [
            ..._categories.map(
              (item) => DropdownMenuItem(
                value: item,
                child: Text(
                  item,
                  style: const TextStyle(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const DropdownMenuItem(
              value: _customTagSentinel,
              child: Row(
                children: [
                  Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text(
                    'Add custom tag...',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          onChanged: (v) {
            if (v == _customTagSentinel) {
              _showCustomCategoryDialog(context, cubit);
            } else if (v != null) {
              cubit.updateCategory(v);
            }
          },
        ),
      ],
    );
  }


}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).textTheme.bodyMedium?.color,
        ),
        children: required
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.error),
                ),
              ]
            : null,
      ),
    );
  }
}
