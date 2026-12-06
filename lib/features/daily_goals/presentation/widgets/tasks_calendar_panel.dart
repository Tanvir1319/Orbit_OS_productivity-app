import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../domain/entities/daily_goal_entity.dart';

/// Interactive monthly calendar panel displaying color-coded task status dots
/// and allowing direct date selection across Daily, Weekly, and Monthly views.
class TasksCalendarPanel extends StatelessWidget {
  const TasksCalendarPanel({
    super.key,
    required this.selectedDate,
    required this.allGoals,
    required this.onSelectDate,
    this.highlightWeek = false,
  });

  final DateTime selectedDate;
  final List<DailyGoalEntity> allGoals;
  final ValueChanged<DateTime> onSelectDate;
  final bool highlightWeek;

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    final daysInMonth =
        DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
    final startOffset = firstOfMonth.weekday - 1; // Mon = 0
    final totalCells = ((startOffset + daysInMonth + 6) ~/ 7) * 7;
    final weekStart = DateFormatters.startOfWeek(selectedDate);
    final weekEnd = weekStart.add(const Duration(days: 6));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Month Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () => onSelectDate(
                    DateTime(selectedDate.year, selectedDate.month - 1, 1),
                  ),
                  icon: const Icon(Icons.chevron_left_rounded, size: 20),
                ),
                Text(
                  DateFormatters.monthYear(selectedDate),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: () => onSelectDate(
                    DateTime(selectedDate.year, selectedDate.month + 1, 1),
                  ),
                  icon: const Icon(Icons.chevron_right_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Weekday Headers
            Row(
              children: const ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),

            // Calendar Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                final dayNumber = index - startOffset + 1;
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const SizedBox.shrink();
                }
                final cellDate =
                    DateTime(selectedDate.year, selectedDate.month, dayNumber);
                final isSelected =
                    DateFormatters.isSameDay(cellDate, selectedDate);
                final inSelectedWeek = highlightWeek &&
                    !cellDate.isBefore(weekStart) &&
                    !cellDate.isAfter(weekEnd);

                final dayGoals = allGoals
                    .where((g) => DateFormatters.isSameDay(g.targetDate, cellDate))
                    .toList();

                return InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  onTap: () => onSelectDate(cellDate),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : inSelectedWeek
                              ? AppColors.primarySoftTint
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: inSelectedWeek && !isSelected
                          ? Border.all(
                              color: AppColors.primaryBorderTint,
                              width: 1,
                            )
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayNumber',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected ? Colors.white : null,
                          ),
                        ),
                        if (dayGoals.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: dayGoals.take(3).map((g) {
                              final dotColor = isSelected
                                  ? Colors.white
                                  : g.isCompleted
                                      ? AppColors.primary
                                      : g.isOverdue
                                          ? AppColors.error
                                          : AppColors.priorityColor(g.priority);
                              return Container(
                                width: 5,
                                height: 5,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // Legend
            const Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _LegendDot(color: AppColors.primary, label: 'Completed'),
                _LegendDot(color: AppColors.warning, label: 'Pending'),
                _LegendDot(color: AppColors.error, label: 'Overdue'),
                _LegendDot(color: AppColors.success, label: 'Low Priority'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}
