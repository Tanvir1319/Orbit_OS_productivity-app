import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/hive_boxes.dart';
import '../../../../core/constants/nav_items.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../../daily_goals/data/models/daily_goal_model.dart';
import '../../../daily_goals/domain/entities/daily_goal_entity.dart';
import '../../../notes/data/models/note_model.dart';
import '../../../notices/data/models/notice_model.dart';
import '../../../prayer/data/models/mosque_model.dart';
import '../../../timers/data/models/countdown_timer_model.dart';

/// Main Dashboard landing tab pulling live data dynamically from all Orbit modules.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final goalsBox = Hive.box<DailyGoalModel>(HiveBoxes.dailyGoalsBox);
    final noticesBox = Hive.box<NoticeModel>(HiveBoxes.noticesBox);
    final timersBox = Hive.box<CountdownTimerModel>(HiveBoxes.timersBox);
    final mosquesBox = Hive.box<MosqueModel>(HiveBoxes.mosquesBox);
    final notesBox = Hive.box<NoteModel>(HiveBoxes.notesBox);

    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
    final yearFraction = (dayOfYear / 365.0).clamp(0.0, 1.0);

    return BaseFeatureScaffold(
      title: _greeting(),
      subtitle: DateFormatters.fullDayDate(now),
      primaryActionLabel: 'Quick Add',
      primaryActionIcon: Icons.add_rounded,
      onPrimaryAction: () => context.go(NavItems.dailyTasksRoute),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          goalsBox.listenable(),
          noticesBox.listenable(),
          timersBox.listenable(),
          mosquesBox.listenable(),
          notesBox.listenable(),
        ]),
        builder: (context, _) {
          final allGoals = goalsBox.values.map((m) => m.toEntity()).toList();
          final todayGoals = allGoals
              .where((g) => DateFormatters.isSameDay(g.targetDate, now))
              .toList();
          final weekStart = DateFormatters.startOfWeek(now);
          final weekEnd = weekStart.add(const Duration(days: 7));
          final weekGoals = allGoals.where((g) {
            final d =
                DateTime(g.targetDate.year, g.targetDate.month, g.targetDate.day);
            return !d.isBefore(weekStart) && d.isBefore(weekEnd);
          }).toList();
          final monthGoals = allGoals
              .where(
                (g) =>
                    g.targetDate.year == now.year &&
                    g.targetDate.month == now.month,
              )
              .toList();
          final upcomingGoals = allGoals
              .where((g) => !g.isCompleted && g.targetDate.isAfter(now))
              .toList()
            ..sort((a, b) => a.targetDate.compareTo(b.targetDate));

          final activeNotices = noticesBox.values
              .map((m) => m.toEntity())
              .where((n) => n.isActive)
              .toList();
          final activeTimers = timersBox.values
              .map((m) => m.toEntity())
              .where((t) => t.status != 'Completed')
              .toList();
          final mosque =
              mosquesBox.isNotEmpty ? mosquesBox.values.first : null;
          final recentNotes = notesBox.values.map((m) => m.toEntity()).toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

          return LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final middleCards = [
                _TodayTasksCard(
                  goals: todayGoals,
                  onViewAll: () => context.go(NavItems.dailyTasksRoute),
                ),
                _UpcomingTasksCard(
                  goals: upcomingGoals,
                  onViewAll: () => context.go(NavItems.weeklyTasksRoute),
                ),
                _RecentNotesCard(
                  notes: recentNotes,
                  onViewAll: () => context.go(NavItems.notesRoute),
                ),
              ];
              final bottomCards = [
                _NoticesSummaryCard(
                  noticesCount: activeNotices.length,
                  items: activeNotices.take(3).toList(),
                  onViewAll: () => context.go(NavItems.noticesRoute),
                ),
                _TimersSummaryCard(
                  timers: activeTimers.take(2).toList(),
                  onViewAll: () => context.go(NavItems.timersRoute),
                ),
                _PrayerSummaryCard(
                  mosque: mosque,
                  onViewAll: () => context.go(NavItems.prayerRoute),
                ),
              ];

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Responsive KPI Ring Strip based on actual available width
                    _buildKpiStrip(
                      w,
                      todayGoals: todayGoals,
                      weekGoals: weekGoals,
                      monthGoals: monthGoals,
                      noticesCount: activeNotices.length,
                      timersCount: activeTimers.length,
                      dayOfYear: dayOfYear,
                      yearFraction: yearFraction,
                    ),
                    const SizedBox(height: 16),

                    // Middle Section: 3 cols (>=980), 2+1 cols (>=620), 1 col (<620)
                    _buildResponsiveSection(w, middleCards),
                    const SizedBox(height: 16),

                    // Bottom Section: 3 cols (>=980), 2+1 cols (>=620), 1 col (<620)
                    _buildResponsiveSection(w, bottomCards),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildResponsiveSection(double width, List<Widget> cards) {
    if (width >= 980) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: 14),
          Expanded(child: cards[1]),
          const SizedBox(width: 14),
          Expanded(child: cards[2]),
        ],
      );
    }
    if (width >= 620) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 14),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: 14),
          cards[2],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cards[0],
        const SizedBox(height: 14),
        cards[1],
        const SizedBox(height: 14),
        cards[2],
      ],
    );
  }

  Widget _buildKpiStrip(
    double availableWidth, {
    required List<DailyGoalEntity> todayGoals,
    required List<DailyGoalEntity> weekGoals,
    required List<DailyGoalEntity> monthGoals,
    required int noticesCount,
    required int timersCount,
    required int dayOfYear,
    required double yearFraction,
  }) {
    final todayDone = todayGoals.where((g) => g.isCompleted).length;
    final weekDone = weekGoals.where((g) => g.isCompleted).length;
    final monthDone = monthGoals.where((g) => g.isCompleted).length;

    final cards = [
      _RingKpiCard(
        title: "Today's Tasks",
        fraction: todayGoals.isEmpty ? 0 : todayDone / todayGoals.length,
        subtitle: '$todayDone/${todayGoals.length} completed',
      ),
      _RingKpiCard(
        title: 'Weekly Progress',
        fraction: weekGoals.isEmpty ? 0 : weekDone / weekGoals.length,
        subtitle: '$weekDone/${weekGoals.length} completed',
      ),
      _RingKpiCard(
        title: 'Monthly Goals',
        fraction: monthGoals.isEmpty ? 0 : monthDone / monthGoals.length,
        subtitle: '$monthDone/${monthGoals.length} achieved',
      ),
      _CountKpiCard(
        title: 'Active Notices',
        count: '$noticesCount',
        subtitle: 'Review soon',
      ),
      _CountKpiCard(
        title: 'Active Timers',
        count: '$timersCount',
        subtitle: 'Countdowns running',
      ),
      _RingKpiCard(
        title: 'Year Progress',
        fraction: yearFraction,
        subtitle: '$dayOfYear/365 days',
      ),
    ];

    final cols = availableWidth >= 1120
        ? 6
        : availableWidth >= 720
            ? 3
            : availableWidth >= 360
                ? 2
                : 1;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 108,
      ),
      itemBuilder: (_, i) => cards[i],
    );
  }
}

class _RingKpiCard extends StatelessWidget {
  const _RingKpiCard({
    required this.title,
    required this.fraction,
    required this.subtitle,
  });

  final String title;
  final double fraction;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final pct = (fraction * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: fraction.clamp(0.0, 1.0),
                        strokeWidth: 5,
                        color: AppColors.primary,
                        backgroundColor: AppColors.primarySoftTint,
                      ),
                      Center(
                        child: Text(
                          '$pct%',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondaryLight,
                    ),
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

class _CountKpiCard extends StatelessWidget {
  const _CountKpiCard({
    required this.title,
    required this.count,
    required this.subtitle,
  });

  final String title;
  final String count;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  count,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondaryLight,
                    ),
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

class _TodayTasksCard extends StatelessWidget {
  const _TodayTasksCard({required this.goals, required this.onViewAll});

  final List<DailyGoalEntity> goals;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Today's Tasks",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                TextButton(onPressed: onViewAll, child: const Text('View All')),
              ],
            ),
            if (goals.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  'No tasks scheduled for today.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              )
            else
              ...goals.take(5).map(
                    (g) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            g.isCompleted
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            size: 18,
                            color: g.isCompleted
                                ? AppColors.primary
                                : AppColors.textMutedLight,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              g.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoftTint,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              g.category,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingTasksCard extends StatelessWidget {
  const _UpcomingTasksCard({required this.goals, required this.onViewAll});

  final List<DailyGoalEntity> goals;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Upcoming Tasks',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                TextButton(onPressed: onViewAll, child: const Text('View All')),
              ],
            ),
            if (goals.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  'No upcoming tasks yet.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              )
            else
              ...goals.take(4).map(
                    (g) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  g.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  g.planningPeriod,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            DateFormatters.shortMonthDay(g.targetDate),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _RecentNotesCard extends StatelessWidget {
  const _RecentNotesCard({required this.notes, required this.onViewAll});

  final List<dynamic> notes;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Notes',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                TextButton(onPressed: onViewAll, child: const Text('View All')),
              ],
            ),
            if (notes.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  'No notes created yet.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              )
            else
              ...notes.take(4).map(
                    (n) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              n.title as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _NoticesSummaryCard extends StatelessWidget {
  const _NoticesSummaryCard({
    required this.noticesCount,
    required this.items,
    required this.onViewAll,
  });

  final int noticesCount;
  final List<dynamic> items;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Important Notices',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                TextButton(onPressed: onViewAll, child: const Text('View All')),
              ],
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'No active notices.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              )
            else
              ...items.map(
                (n) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.campaign_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          n.title as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${n.daysRemaining}d left',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimersSummaryCard extends StatelessWidget {
  const _TimersSummaryCard({required this.timers, required this.onViewAll});

  final List<dynamic> timers;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Timers',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                TextButton(onPressed: onViewAll, child: const Text('View All')),
              ],
            ),
            if (timers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'No active timers.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              )
            else
              ...timers.map(
                (t) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtleLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          t.title as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${t.daysRemaining} days',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PrayerSummaryCard extends StatelessWidget {
  const _PrayerSummaryCard({required this.mosque, required this.onViewAll});

  final MosqueModel? mosque;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Prayer Timetable',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: onViewAll,
                  child: const Text('View Full'),
                ),
              ],
            ),
            if (mosque == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'Add a Mosque in the Prayer tab to display congregation times here.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              )
            else ...[
              Text(
                mosque!.name,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 10,
                children: [
                  _MiniPrayer('Fajr', mosque!.fajrJamaat),
                  _MiniPrayer('Dhuhr', mosque!.dhuhrJamaat),
                  _MiniPrayer('Asr', mosque!.asrJamaat),
                  _MiniPrayer('Maghrib', mosque!.maghribJamaat),
                  _MiniPrayer('Isha', mosque!.ishaJamaat),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniPrayer extends StatelessWidget {
  const _MiniPrayer(this.name, this.time);

  final String name;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 10.5,
            color: AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          time.replaceAll(' AM', '').replaceAll(' PM', ''),
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
