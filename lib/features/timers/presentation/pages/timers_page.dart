import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/system_notifier.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../domain/entities/countdown_timer_entity.dart';
import '../cubit/timers_cubit.dart';

/// Timers / Date Counters page matching the LifeOS Timers screenshot
/// with both Card Grid View and List View toggle.
class TimersPage extends StatelessWidget {
  const TimersPage({super.key});

  static const _filters = ['Overview', 'Active', 'Upcoming', 'Completed'];

  static const _iconMap = <String, IconData>{
    'timer': Icons.timer_outlined,
    'book': Icons.menu_book_rounded,
    'flight': Icons.flight_takeoff_rounded,
    'rocket': Icons.rocket_launch_outlined,
    'celebration': Icons.celebration_outlined,
    'work': Icons.work_outline_rounded,
  };

  Future<void> _showAddTimerDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    DateTime startDate = DateTime.now();
    DateTime endDate = DateTime.now().add(const Duration(days: 30));
    String selectedIcon = 'timer';
    int selectedColor = AppColors.primary.toARGB32();

    final colors = [
      AppColors.primary.toARGB32(),
      AppColors.success.toARGB32(),
      AppColors.purple.toARGB32(),
      AppColors.warning.toARGB32(),
      AppColors.error.toARGB32(),
      AppColors.info.toARGB32(),
    ];

    final created = await showDialog<CountdownTimerEntity>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Timer'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: titleCtrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Timer title *',
                      hintText: 'e.g. Final Exam Countdown',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: startDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) {
                              setState(() => startDate = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Start date',
                              prefixIcon:
                                  Icon(Icons.calendar_today_outlined, size: 16),
                            ),
                            child: Text(DateFormatters.mediumDate(startDate)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: endDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) {
                              setState(() => endDate = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'End date',
                              prefixIcon:
                                  Icon(Icons.event_available_outlined, size: 16),
                            ),
                            child: Text(DateFormatters.mediumDate(endDate)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Icon & Color',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _iconMap.entries.map((e) {
                      final active = selectedIcon == e.key;
                      return ChoiceChip(
                        label: Icon(e.value, size: 18),
                        selected: active,
                        onSelected: (_) => setState(() => selectedIcon = e.key),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: colors.map((c) {
                      final active = selectedColor == c;
                      return InkWell(
                        onTap: () => setState(() => selectedColor = c),
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: active
                                ? Border.all(color: Colors.black, width: 2)
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.of(ctx).pop(
                  CountdownTimerEntity(
                    id: const Uuid().v4(),
                    title: titleCtrl.text.trim(),
                    startDate: startDate,
                    endDate: endDate,
                    iconName: selectedIcon,
                    colorValue: selectedColor,
                    updatedAt: DateTime.now(),
                  ),
                );
              },
              child: const Text('Save Timer'),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();

    if (created != null && context.mounted) {
      context.read<TimersCubit>().addTimer(created);
      SystemNotifier.notify(
        title: 'Timer Started: ${created.title}',
        body: '${created.daysRemaining} days remaining (ends ${DateFormatters.mediumDate(created.endDate)}).',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimersCubit, TimersState>(
      builder: (context, state) {
        final cubit = context.read<TimersCubit>();
        return BaseFeatureScaffold(
          title: 'Timers',
          subtitle: 'Track important countdowns and milestones',
          primaryActionLabel: 'Add Timer',
          primaryActionIcon: Icons.add_rounded,
          onPrimaryAction: () => _showAddTimerDialog(context),
          headerExtras: [
            IconButton(
              tooltip: 'Enable System Notifications',
              onPressed: () async {
                final granted = await SystemNotifier.requestPermission();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        granted
                            ? 'System notifications enabled for Timers.'
                            : 'System notification permission not granted.',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.notifications_active_outlined, size: 20),
            ),
            const SizedBox(width: 6),
            // Card Grid / List View Toggle
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ViewToggleBtn(
                    icon: Icons.grid_view_rounded,
                    label: 'Cards',
                    active: state.isGridView,
                    onTap: () => cubit.setGridView(true),
                  ),
                  _ViewToggleBtn(
                    icon: Icons.view_list_rounded,
                    label: 'List',
                    active: !state.isGridView,
                    onTap: () => cubit.setGridView(false),
                  ),
                ],
              ),
            ),
          ],
          body: _buildBody(context, state, cubit),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    TimersState state,
    TimersCubit cubit,
  ) {
    final items = state.visibleTimers;
    final crossAxisCount = context.isDesktop
        ? 3
        : context.isTablet
            ? 2
            : 1;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter Tabs (Overview | Active | Upcoming | Completed)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((f) {
                final active = state.filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: active,
                    selectedColor: AppColors.primarySoftTint,
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active
                          ? AppColors.primary
                          : AppColors.textSecondaryLight,
                    ),
                    side: BorderSide(
                      color: active ? AppColors.primary : AppColors.borderLight,
                    ),
                    onSelected: (_) => cubit.setFilter(f),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          if (items.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                child: Column(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 42,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No timers yet',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Click "+ Add Timer" to start counting down to an important date.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (state.isGridView)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                mainAxisExtent: 235,
              ),
              itemBuilder: (context, index) => _TimerCard(
                timer: items[index],
                icon: _iconMap[items[index].iconName] ?? Icons.timer_outlined,
                onDelete: () => cubit.deleteTimer(items[index].id),
              ),
            )
          else
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) => _TimerListRow(
                  timer: items[index],
                  icon: _iconMap[items[index].iconName] ?? Icons.timer_outlined,
                  onDelete: () => cubit.deleteTimer(items[index].id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ViewToggleBtn extends StatelessWidget {
  const _ViewToggleBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primarySoftTint : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? AppColors.primary : AppColors.textSecondaryLight,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color:
                    active ? AppColors.primary : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerCard extends StatelessWidget {
  const _TimerCard({
    required this.timer,
    required this.icon,
    required this.onDelete,
  });

  final CountdownTimerEntity timer;
  final IconData icon;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final accent = Color(timer.colorValue);
    final status = timer.status;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accent, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    timer.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete timer',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Started',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    Text(
                      DateFormatters.mediumDate(timer.startDate),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      status == 'Completed' ? 'Ended' : 'Ends',
                      style: TextStyle(
                        fontSize: 11,
                        color: status == 'Completed'
                            ? AppColors.primary
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                    Text(
                      DateFormatters.mediumDate(timer.endDate),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${timer.daysRemaining}',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'days remaining',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: timer.progressFraction,
                    minHeight: 7,
                    color: AppColors.primary,
                    backgroundColor: AppColors.primarySoftTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${timer.progressPercent}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoftTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Text(
                  DateFormatters.mediumDate(timer.updatedAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerListRow extends StatelessWidget {
  const _TimerListRow({
    required this.timer,
    required this.icon,
    required this.onDelete,
  });

  final CountdownTimerEntity timer;
  final IconData icon;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final accent = Color(timer.colorValue);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  timer.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${DateFormatters.mediumDate(timer.startDate)} → ${DateFormatters.mediumDate(timer.endDate)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          if (!context.isMobile) ...[
            SizedBox(
              width: 120,
              child: LinearProgressIndicator(
                value: timer.progressFraction,
                minHeight: 6,
                color: AppColors.primary,
                backgroundColor: AppColors.primarySoftTint,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 40,
              child: Text(
                '${timer.progressPercent}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          Text(
            '${timer.daysRemaining}d left',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Delete timer',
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
