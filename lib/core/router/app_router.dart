import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/backup/presentation/pages/backup_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/daily_goals/presentation/bloc/daily_goals_bloc.dart';
import '../../features/daily_goals/presentation/bloc/daily_goals_event.dart';
import '../../features/daily_goals/presentation/pages/daily_goals_page.dart';
import '../../features/money_management/presentation/cubit/money_cubit.dart';
import '../../features/money_management/presentation/pages/money_management_page.dart';
import '../../features/notes/presentation/bloc/notes_bloc.dart';
import '../../features/notes/presentation/bloc/notes_event.dart';
import '../../features/notes/presentation/pages/notes_page.dart';
import '../../features/notices/presentation/bloc/notices_bloc.dart';
import '../../features/notices/presentation/bloc/notices_event.dart';
import '../../features/notices/presentation/pages/notices_page.dart';
import '../../features/prayer/presentation/cubit/prayer_cubit.dart';
import '../../features/prayer/presentation/pages/prayer_page.dart';
import '../../features/resources/presentation/cubit/resources_cubit.dart';
import '../../features/resources/presentation/pages/resources_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../../features/timers/presentation/cubit/timers_cubit.dart';
import '../../features/timers/presentation/pages/timers_page.dart';
import '../../injection_container.dart';
import '../constants/nav_items.dart';
import '../navigation/main_shell_page.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

StatefulShellBranch _taskHorizonBranch({
  required String path,
  required TaskHorizon horizon,
}) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: path,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<DailyGoalsBloc>()
            ..add(LoadGoalsEvent(initialHorizon: horizon)),
          child: const DailyGoalsPage(),
        ),
      ),
    ],
  );
}

/// Centralized GoRouter configuration with separate top-level tabs for
/// Daily, Weekly, Monthly, Quarterly, Half-Yearly, Yearly, Money, Notes, Notices, and Backup.
GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: NavItems.dashboardRoute,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellPage(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.dashboardRoute,
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          _taskHorizonBranch(
            path: NavItems.dailyTasksRoute,
            horizon: TaskHorizon.daily,
          ),
          _taskHorizonBranch(
            path: NavItems.weeklyTasksRoute,
            horizon: TaskHorizon.weekly,
          ),
          _taskHorizonBranch(
            path: NavItems.monthlyTasksRoute,
            horizon: TaskHorizon.monthly,
          ),
          _taskHorizonBranch(
            path: NavItems.quarterlyTasksRoute,
            horizon: TaskHorizon.quarterly,
          ),
          _taskHorizonBranch(
            path: NavItems.halfYearlyTasksRoute,
            horizon: TaskHorizon.halfYearly,
          ),
          _taskHorizonBranch(
            path: NavItems.yearlyTasksRoute,
            horizon: TaskHorizon.yearly,
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.moneyManagementRoute,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<MoneyCubit>()..loadTransactions(),
                  child: const MoneyManagementPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.notesRoute,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      sl<NotesBloc>()..add(const LoadNotesWorkspaceEvent()),
                  child: const NotesPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.noticesRoute,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      sl<NoticesBloc>()..add(const LoadNoticesEvent()),
                  child: const NoticesPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.timersRoute,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<TimersCubit>()..loadTimers(),
                  child: const TimersPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.statisticsRoute,
                builder: (context, state) => const StatisticsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.resourcesRoute,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<ResourcesCubit>()..loadResources(),
                  child: const ResourcesPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.prayerRoute,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<PrayerCubit>()..loadMosques(),
                  child: const PrayerPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.backupRoute,
                builder: (context, state) => const BackupPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: NavItems.settingsRoute,
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
