import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/hive_boxes.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../../daily_goals/data/models/daily_goal_model.dart';
import '../../../daily_goals/domain/entities/daily_goal_entity.dart';
import '../../../notes/data/models/note_model.dart';
import '../../../notices/data/models/notice_model.dart';
import '../../../timers/data/models/countdown_timer_model.dart';

/// Statistics & Productivity Insights dashboard matching the LifeOS Statistics design.
/// Dynamically reacts to Hive changes and supports filtering by Horizon, Category, Priority, and Status.
class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  String _horizonFilter = 'All';
  String _priorityFilter = 'All';
  String _categoryFilter = 'All';
  String _statusFilter = 'All';

  static const _horizons = [
    'All',
    'Daily',
    'Weekly',
    'Monthly',
    'Quarterly',
    'Half-Yearly',
    'Yearly',
  ];

  static const _priorities = ['All', 'High', 'Medium', 'Low'];
  static const _statuses = ['All', 'Completed', 'Pending', 'Overdue'];

  bool _matchesHorizon(DailyGoalEntity g) {
    final now = DateTime.now();
    switch (_horizonFilter) {
      case 'Daily':
        return DateFormatters.isSameDay(g.targetDate, now);
      case 'Weekly':
        final start = DateFormatters.startOfWeek(now);
        final end = start.add(const Duration(days: 7));
        final d = DateTime(g.targetDate.year, g.targetDate.month, g.targetDate.day);
        return !d.isBefore(start) && d.isBefore(end);
      case 'Monthly':
        return g.targetDate.year == now.year && g.targetDate.month == now.month;
      case 'Quarterly':
        final q = ((now.month - 1) ~/ 3) + 1;
        final gq = ((g.targetDate.month - 1) ~/ 3) + 1;
        return g.targetDate.year == now.year && gq == q;
      case 'Half-Yearly':
        final h = now.month <= 6 ? 1 : 2;
        final gh = g.targetDate.month <= 6 ? 1 : 2;
        return g.targetDate.year == now.year && gh == h;
      case 'Yearly':
        return g.targetDate.year == now.year;
      case 'All':
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final goalsBox = Hive.box<DailyGoalModel>(HiveBoxes.dailyGoalsBox);
    return BaseFeatureScaffold(
      title: 'Statistics',
      subtitle: 'Track your progress and productivity insights across all tabs.',
      body: ValueListenableBuilder<Box<DailyGoalModel>>(
        valueListenable: goalsBox.listenable(),
        builder: (context, box, _) {
          final allGoals = box.values.map((m) => m.toEntity()).toList();
          final categories = <String>{
            'All',
            ...allGoals.map((g) => g.category),
          }.toList();
          if (!categories.contains(_categoryFilter)) {
            _categoryFilter = 'All';
          }

          final filtered = allGoals.where((g) {
            if (!_matchesHorizon(g)) return false;
            if (_priorityFilter != 'All' && g.priority != _priorityFilter) {
              return false;
            }
            if (_categoryFilter != 'All' && g.category != _categoryFilter) {
              return false;
            }
            if (_statusFilter == 'Completed' && !g.isCompleted) return false;
            if (_statusFilter == 'Pending' && (g.isCompleted || g.isOverdue)) {
              return false;
            }
            if (_statusFilter == 'Overdue' && !g.isOverdue) return false;
            return true;
          }).toList();

          final total = filtered.length;
          final completed = filtered.where((g) => g.isCompleted).length;
          final overdue = filtered.where((g) => g.isOverdue).length;
          final pending =
              filtered.where((g) => !g.isCompleted && !g.isOverdue).length;
          final rate = total == 0 ? 0.0 : (completed / total) * 100.0;

          final highCount = filtered.where((g) => g.priority == 'High').length;
          final medCount = filtered.where((g) => g.priority == 'Medium').length;
          final lowCount = filtered.where((g) => g.priority == 'Low').length;

          final notesCount = Hive.box<NoteModel>(HiveBoxes.notesBox).length;
          final noticesCount =
              Hive.box<NoticeModel>(HiveBoxes.noticesBox).length;
          final timersCount =
              Hive.box<CountdownTimerModel>(HiveBoxes.timersBox).length;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Unified Sleek Filter Toolbar Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _horizons.map((h) {
                              final active = _horizonFilter == h;
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () =>
                                      setState(() => _horizonFilter = h),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      h,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: active
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: active
                                            ? Colors.white
                                            : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _CompactFilterPill(
                              icon: Icons.sell_outlined,
                              label: 'Category',
                              value: _categoryFilter,
                              items: categories,
                              onChanged: (v) =>
                                  setState(() => _categoryFilter = v),
                            ),
                            _CompactFilterPill(
                              icon: Icons.flag_outlined,
                              label: 'Priority',
                              value: _priorityFilter,
                              items: _priorities,
                              onChanged: (v) =>
                                  setState(() => _priorityFilter = v),
                            ),
                            _CompactFilterPill(
                              icon: Icons.check_circle_outline_rounded,
                              label: 'Status',
                              value: _statusFilter,
                              items: _statuses,
                              onChanged: (v) =>
                                  setState(() => _statusFilter = v),
                            ),
                            if (_horizonFilter != 'All' ||
                                _categoryFilter != 'All' ||
                                _priorityFilter != 'All' ||
                                _statusFilter != 'All')
                              TextButton.icon(
                                onPressed: () => setState(() {
                                  _horizonFilter = 'All';
                                  _categoryFilter = 'All';
                                  _priorityFilter = 'All';
                                  _statusFilter = 'All';
                                }),
                                icon: const Icon(Icons.refresh_rounded, size: 15),
                                label: const Text('Reset',
                                    style: TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 5-Card KPI Strip
                _buildKpiGrid(
                  context,
                  total: total,
                  completed: completed,
                  pending: pending,
                  overdue: overdue,
                  rate: rate,
                ),
                const SizedBox(height: 16),

                // 3 Charts Row
                if (context.isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _CompletedVsPendingCard(
                          completed: completed,
                          pending: pending,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _PriorityBarCard(
                          high: highCount,
                          medium: medCount,
                          low: lowCount,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _ProductivityTrendCard(rate: rate),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _CompletedVsPendingCard(
                        completed: completed,
                        pending: pending,
                      ),
                      const SizedBox(height: 14),
                      _PriorityBarCard(
                        high: highCount,
                        medium: medCount,
                        low: lowCount,
                      ),
                      const SizedBox(height: 14),
                      _ProductivityTrendCard(rate: rate),
                    ],
                  ),
                const SizedBox(height: 16),

                // Cross-Tab Workspace Summary & Planning Period Breakdown
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Planning Period & Workspace Breakdown',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 14,
                          runSpacing: 12,
                          children: [
                            _BreakdownTile(
                              label: 'Today',
                              goals: allGoals
                                  .where((g) => g.planningPeriod == 'Today')
                                  .toList(),
                            ),
                            _BreakdownTile(
                              label: 'This Week',
                              goals: allGoals
                                  .where((g) => g.planningPeriod == 'This Week')
                                  .toList(),
                            ),
                            _BreakdownTile(
                              label: 'This Month',
                              goals: allGoals
                                  .where(
                                      (g) => g.planningPeriod == 'This Month')
                                  .toList(),
                            ),
                            _BreakdownTile(
                              label: 'This Quarter',
                              goals: allGoals
                                  .where(
                                      (g) => g.planningPeriod == 'This Quarter')
                                  .toList(),
                            ),
                            _BreakdownTile(
                              label: 'Half-Yearly',
                              goals: allGoals
                                  .where(
                                      (g) => g.planningPeriod == 'Half-Yearly')
                                  .toList(),
                            ),
                            _BreakdownTile(
                              label: 'Yearly',
                              goals: allGoals
                                  .where((g) => g.planningPeriod == 'Yearly')
                                  .toList(),
                            ),
                            _SimpleModuleTile(
                              label: 'Notes',
                              count: notesCount,
                              icon: Icons.description_outlined,
                            ),
                            _SimpleModuleTile(
                              label: 'Notices',
                              count: noticesCount,
                              icon: Icons.campaign_outlined,
                            ),
                            _SimpleModuleTile(
                              label: 'Timers',
                              count: timersCount,
                              icon: Icons.timer_outlined,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildKpiGrid(
    BuildContext context, {
    required int total,
    required int completed,
    required int pending,
    required int overdue,
    required double rate,
  }) {
    final cards = [
      _StatKpi(
        label: 'Total Tasks',
        value: '$total',
        icon: Icons.assignment_outlined,
        color: AppColors.primary,
      ),
      _StatKpi(
        label: 'Completed',
        value: '$completed',
        icon: Icons.check_circle_outline_rounded,
        color: AppColors.success,
      ),
      _StatKpi(
        label: 'Pending',
        value: '$pending',
        icon: Icons.schedule_rounded,
        color: AppColors.warning,
      ),
      _StatKpi(
        label: 'Overdue',
        value: '$overdue',
        icon: Icons.error_outline_rounded,
        color: AppColors.error,
      ),
      _StatKpi(
        label: 'Completion Rate',
        value: '${rate.toStringAsFixed(1)}%',
        icon: Icons.emoji_events_outlined,
        color: AppColors.primary,
      ),
    ];

    if (context.isMobile) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.9,
        children: cards,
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
}

class _CompactFilterPill extends StatelessWidget {
  const _CompactFilterPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final active = value != 'All';
    return PopupMenuButton<String>(
      onSelected: onChanged,
      itemBuilder: (_) => items
          .map(
            (i) => PopupMenuItem<String>(
              value: i,
              child: Text(
                i,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: i == value ? FontWeight.w700 : FontWeight.w400,
                  color: i == value ? AppColors.primary : null,
                ),
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primarySoftTint
              : Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: active ? AppColors.primary : Theme.of(context).dividerColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? AppColors.primary : AppColors.textSecondaryLight,
            ),
            const SizedBox(width: 6),
            Text(
              '$label: $value',
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? AppColors.primaryDark : null,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: active ? AppColors.primary : AppColors.textSecondaryLight,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatKpi extends StatelessWidget {
  const _StatKpi({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondaryLight,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: label == 'Completion Rate' ? AppColors.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletedVsPendingCard extends StatelessWidget {
  const _CompletedVsPendingCard({
    required this.completed,
    required this.pending,
  });

  final int completed;
  final int pending;

  @override
  Widget build(BuildContext context) {
    final total = completed + pending;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Completed vs Pending',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 170,
              child: total == 0
                  ? const Center(
                      child: Text(
                        'No task data yet',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    )
                  : PieChart(
                      PieChartData(
                        centerSpaceRadius: 42,
                        sectionsSpace: 2,
                        sections: [
                          PieChartSectionData(
                            value: completed.toDouble(),
                            color: AppColors.primary,
                            title: '$completed',
                            radius: 30,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          PieChartSectionData(
                            value: pending.toDouble(),
                            color: AppColors.borderLight,
                            title: '$pending',
                            radius: 26,
                            titleStyle: const TextStyle(
                              color: AppColors.textPrimaryLight,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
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

class _PriorityBarCard extends StatelessWidget {
  const _PriorityBarCard({
    required this.high,
    required this.medium,
    required this.low,
  });

  final int high;
  final int medium;
  final int low;

  @override
  Widget build(BuildContext context) {
    final maxY = [high, medium, low, 4].reduce((a, b) => a > b ? a : b) + 2;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Priority Distribution',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 170,
              child: BarChart(
                BarChartData(
                  maxY: maxY.toDouble(),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          const labels = ['High', 'Medium', 'Low'];
                          final idx = val.toInt();
                          if (idx < 0 || idx >= labels.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              labels[idx],
                              style: const TextStyle(fontSize: 11.5),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: high.toDouble(),
                          color: AppColors.primary,
                          width: 24,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: medium.toDouble(),
                          color: AppColors.info,
                          width: 24,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 2,
                      barRods: [
                        BarChartRodData(
                          toY: low.toDouble(),
                          color: AppColors.warning,
                          width: 24,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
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

class _ProductivityTrendCard extends StatelessWidget {
  const _ProductivityTrendCard({required this.rate});

  final double rate;

  @override
  Widget build(BuildContext context) {
    final base = rate.clamp(10.0, 100.0);
    final spots = [
      FlSpot(0, (base * 0.72).clamp(0, 100)),
      FlSpot(1, (base * 0.85).clamp(0, 100)),
      FlSpot(2, (base * 0.78).clamp(0, 100)),
      FlSpot(3, (base * 0.92).clamp(0, 100)),
      FlSpot(4, base),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Productivity Trends',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 170,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 100,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.primary.withValues(alpha: 0.14),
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

class _BreakdownTile extends StatelessWidget {
  const _BreakdownTile({required this.label, required this.goals});

  final String label;
  final List<DailyGoalEntity> goals;

  @override
  Widget build(BuildContext context) {
    final done = goals.where((g) => g.isCompleted).length;
    final pct = goals.isEmpty ? 0.0 : done / goals.length;
    return Container(
      width: 170,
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
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${goals.length} tasks',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: pct,
            minHeight: 5,
            color: AppColors.primary,
            backgroundColor: AppColors.primarySoftTint,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 4),
          Text(
            '${(pct * 100).round()}% completed',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleModuleTile extends StatelessWidget {
  const _SimpleModuleTile({
    required this.label,
    required this.count,
    required this.icon,
  });

  final String label;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySoftTint.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.primaryBorderTint),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
