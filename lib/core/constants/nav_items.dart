import 'package:flutter/material.dart';

/// Immutable descriptor for a top-level navigation destination.
class NavDestinationItem {
  const NavDestinationItem({
    required this.index,
    required this.label,
    required this.shortLabel,
    required this.route,
    required this.icon,
    required this.activeIcon,
  });

  final int index;
  final String label;
  final String shortLabel;
  final String route;
  final IconData icon;
  final IconData activeIcon;
}

/// Single source of truth for Orbit's separate top-level navigation tabs.
abstract final class NavItems {
  static const String dashboardRoute = '/dashboard';
  static const String dailyTasksRoute = '/daily-tasks';
  static const String weeklyTasksRoute = '/weekly-tasks';
  static const String monthlyTasksRoute = '/monthly-tasks';
  static const String quarterlyTasksRoute = '/quarterly-tasks';
  static const String halfYearlyTasksRoute = '/half-yearly-tasks';
  static const String yearlyTasksRoute = '/yearly-tasks';
  static const String moneyManagementRoute = '/money-management';
  static const String notesRoute = '/notes';
  static const String noticesRoute = '/notices';
  static const String timersRoute = '/timers';
  static const String statisticsRoute = '/statistics';
  static const String resourcesRoute = '/resources';
  static const String prayerRoute = '/prayer';
  static const String backupRoute = '/backup';
  static const String settingsRoute = '/settings';

  static const List<NavDestinationItem> destinations = [
    NavDestinationItem(
      index: 0,
      label: 'Dashboard',
      shortLabel: 'Home',
      route: dashboardRoute,
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    NavDestinationItem(
      index: 1,
      label: 'Daily Tasks',
      shortLabel: 'Daily',
      route: dailyTasksRoute,
      icon: Icons.today_outlined,
      activeIcon: Icons.today_rounded,
    ),
    NavDestinationItem(
      index: 1,
      label: 'Weekly Tasks',
      shortLabel: 'Weekly',
      route: weeklyTasksRoute,
      icon: Icons.view_week_outlined,
      activeIcon: Icons.view_week_rounded,
    ),
    NavDestinationItem(
      index: 2,
      label: 'Monthly Tasks',
      shortLabel: 'Monthly',
      route: monthlyTasksRoute,
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month_rounded,
    ),
    NavDestinationItem(
      index: 3,
      label: 'Quarterly Tasks',
      shortLabel: 'Quarterly',
      route: quarterlyTasksRoute,
      icon: Icons.date_range_outlined,
      activeIcon: Icons.date_range_rounded,
    ),
    NavDestinationItem(
      index: 4,
      label: 'Half-Yearly Tasks',
      shortLabel: 'Half-Year',
      route: halfYearlyTasksRoute,
      icon: Icons.event_note_outlined,
      activeIcon: Icons.event_note_rounded,
    ),
    NavDestinationItem(
      index: 5,
      label: 'Yearly Tasks',
      shortLabel: 'Yearly',
      route: yearlyTasksRoute,
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
    ),
    NavDestinationItem(
      index: 6,
      label: 'Money Management',
      shortLabel: 'Money',
      route: moneyManagementRoute,
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
    ),
    NavDestinationItem(
      index: 7,
      label: 'Notes',
      shortLabel: 'Notes',
      route: notesRoute,
      icon: Icons.description_outlined,
      activeIcon: Icons.description_rounded,
    ),
    NavDestinationItem(
      index: 8,
      label: 'Notices',
      shortLabel: 'Notices',
      route: noticesRoute,
      icon: Icons.campaign_outlined,
      activeIcon: Icons.campaign_rounded,
    ),
    NavDestinationItem(
      index: 9,
      label: 'Timers',
      shortLabel: 'Timers',
      route: timersRoute,
      icon: Icons.timer_outlined,
      activeIcon: Icons.timer_rounded,
    ),
    NavDestinationItem(
      index: 10,
      label: 'Statistics',
      shortLabel: 'Stats',
      route: statisticsRoute,
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart_rounded,
    ),
    NavDestinationItem(
      index: 11,
      label: 'Resources',
      shortLabel: 'Resources',
      route: resourcesRoute,
      icon: Icons.folder_copy_outlined,
      activeIcon: Icons.folder_copy_rounded,
    ),
    NavDestinationItem(
      index: 12,
      label: 'Prayer Timetable',
      shortLabel: 'Prayer',
      route: prayerRoute,
      icon: Icons.mosque_outlined,
      activeIcon: Icons.mosque_rounded,
    ),
    NavDestinationItem(
      index: 13,
      label: 'Backup',
      shortLabel: 'Backup',
      route: backupRoute,
      icon: Icons.cloud_sync_outlined,
      activeIcon: Icons.cloud_sync_rounded,
    ),
    NavDestinationItem(
      index: 14,
      label: 'Settings',
      shortLabel: 'Settings',
      route: settingsRoute,
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
    ),
  ];
}
