import 'package:get_it/get_it.dart';

import 'core/navigation/navigation_cubit.dart';
import 'core/settings/app_settings_cubit.dart';
import 'core/theme/theme_cubit.dart';
import 'features/daily_goals/data/datasources/daily_goals_local_datasource.dart';
import 'features/daily_goals/data/repositories/daily_goals_repository_impl.dart';
import 'features/daily_goals/domain/repositories/daily_goals_repository.dart';
import 'features/daily_goals/domain/usecases/add_daily_goal_usecase.dart';
import 'features/daily_goals/domain/usecases/delete_daily_goal_usecase.dart';
import 'features/daily_goals/domain/usecases/get_daily_goals_usecase.dart';
import 'features/daily_goals/domain/usecases/toggle_daily_goal_usecase.dart';
import 'features/daily_goals/presentation/bloc/daily_goals_bloc.dart';
import 'features/money_management/presentation/cubit/money_cubit.dart';
import 'features/notes/data/datasources/notes_local_datasource.dart';
import 'features/notes/data/repositories/notes_repository_impl.dart';
import 'features/notes/domain/repositories/notes_repository.dart';
import 'features/notes/presentation/bloc/notes_bloc.dart';
import 'features/notices/data/datasources/notices_local_datasource.dart';
import 'features/notices/data/repositories/notices_repository_impl.dart';
import 'features/notices/domain/repositories/notices_repository.dart';
import 'features/notices/presentation/bloc/notices_bloc.dart';
import 'features/prayer/presentation/cubit/prayer_cubit.dart';
import 'features/resources/presentation/cubit/resources_cubit.dart';
import 'features/timers/presentation/cubit/timers_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core Cubits
  if (!sl.isRegistered<ThemeCubit>()) {
    sl.registerLazySingleton<ThemeCubit>(() => ThemeCubit());
  }
  if (!sl.isRegistered<NavigationCubit>()) {
    sl.registerLazySingleton<NavigationCubit>(() => NavigationCubit());
  }
  if (!sl.isRegistered<AppSettingsCubit>()) {
    sl.registerLazySingleton<AppSettingsCubit>(
      () => AppSettingsCubit()..loadSettings(),
    );
  }

  // Feature: Daily Goals / Tasks
  if (!sl.isRegistered<DailyGoalsLocalDataSource>()) {
    sl.registerLazySingleton<DailyGoalsLocalDataSource>(
      () => DailyGoalsLocalDataSourceImpl.fromHive(),
    );
  }
  if (!sl.isRegistered<DailyGoalsRepository>()) {
    sl.registerLazySingleton<DailyGoalsRepository>(
      () => DailyGoalsRepositoryImpl(sl()),
    );
  }
  if (!sl.isRegistered<GetDailyGoalsUseCase>()) {
    sl.registerLazySingleton(() => GetDailyGoalsUseCase(sl()));
  }
  if (!sl.isRegistered<AddDailyGoalUseCase>()) {
    sl.registerLazySingleton(() => AddDailyGoalUseCase(sl()));
  }
  if (!sl.isRegistered<ToggleDailyGoalUseCase>()) {
    sl.registerLazySingleton(() => ToggleDailyGoalUseCase(sl()));
  }
  if (!sl.isRegistered<DeleteDailyGoalUseCase>()) {
    sl.registerLazySingleton(() => DeleteDailyGoalUseCase(sl()));
  }
  if (!sl.isRegistered<DailyGoalsBloc>()) {
    sl.registerFactory(
      () => DailyGoalsBloc(
        getDailyGoals: sl(),
        addDailyGoal: sl(),
        toggleDailyGoal: sl(),
        deleteDailyGoal: sl(),
      ),
    );
  }

  // Feature: Notes, Folders & Local Attachments
  if (!sl.isRegistered<NotesLocalDataSource>()) {
    sl.registerLazySingleton<NotesLocalDataSource>(
      () => NotesLocalDataSourceImpl.fromHive(),
    );
  }
  if (!sl.isRegistered<NotesRepository>()) {
    sl.registerLazySingleton<NotesRepository>(
      () => NotesRepositoryImpl(sl()),
    );
  }
  if (!sl.isRegistered<NotesBloc>()) {
    sl.registerFactory(() => NotesBloc(sl()));
  }

  // Feature: Notices & Announcements
  if (!sl.isRegistered<NoticesLocalDataSource>()) {
    sl.registerLazySingleton<NoticesLocalDataSource>(
      () => NoticesLocalDataSourceImpl.fromHive(),
    );
  }
  if (!sl.isRegistered<NoticesRepository>()) {
    sl.registerLazySingleton<NoticesRepository>(
      () => NoticesRepositoryImpl(sl()),
    );
  }
  if (!sl.isRegistered<NoticesBloc>()) {
    sl.registerFactory(() => NoticesBloc(sl()));
  }

  // Feature: Timers (Date Counters)
  if (!sl.isRegistered<TimersCubit>()) {
    sl.registerFactory(() => TimersCubit());
  }

  // Feature: Resources (Local Knowledge Assets)
  if (!sl.isRegistered<ResourcesCubit>()) {
    sl.registerFactory(() => ResourcesCubit());
  }

  // Feature: Prayer Timetable (Mosque Folders & Jamaat Times)
  if (!sl.isRegistered<PrayerCubit>()) {
    sl.registerFactory(() => PrayerCubit());
  }

  // Feature: Money Management
  if (!sl.isRegistered<MoneyCubit>()) {
    sl.registerFactory(() => MoneyCubit());
  }
}
