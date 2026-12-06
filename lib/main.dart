import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'core/constants/hive_boxes.dart';
import 'core/navigation/navigation_cubit.dart';
import 'core/responsive/responsive_breakpoints.dart';
import 'core/router/app_router.dart';
import 'core/settings/app_settings_cubit.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/daily_goals/data/models/daily_goal_model.dart';
import 'features/money_management/data/models/transaction_model.dart';
import 'features/notes/data/models/note_attachment_model.dart';
import 'features/notes/data/models/note_folder_model.dart';
import 'features/notes/data/models/note_model.dart';
import 'features/notices/data/models/notice_model.dart';
import 'features/prayer/data/models/mosque_model.dart';
import 'features/resources/data/models/resource_models.dart';
import 'features/timers/data/models/countdown_timer_model.dart';
import 'injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive (offline-first local persistence)
  await Hive.initFlutter();

  // Register TypeAdapters (strictly unique typeIds)
  if (!Hive.isAdapterRegistered(HiveBoxes.transactionTypeId)) {
    Hive.registerAdapter(TransactionModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveBoxes.noticeTypeId)) {
    Hive.registerAdapter(NoticeModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveBoxes.dailyGoalTypeId)) {
    Hive.registerAdapter(DailyGoalModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveBoxes.noteFolderTypeId)) {
    Hive.registerAdapter(NoteFolderModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveBoxes.noteTypeId)) {
    Hive.registerAdapter(NoteModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveBoxes.noteAttachmentTypeId)) {
    Hive.registerAdapter(NoteAttachmentModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveBoxes.timerTypeId)) {
    Hive.registerAdapter(CountdownTimerModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveBoxes.resourceFolderTypeId)) {
    Hive.registerAdapter(ResourceFolderModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveBoxes.resourceItemTypeId)) {
    Hive.registerAdapter(ResourceItemModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveBoxes.mosqueTypeId)) {
    Hive.registerAdapter(MosqueModelAdapter());
  }

  // Open Hive Boxes
  await Future.wait([
    Hive.openBox<TransactionModel>(HiveBoxes.transactionsBox),
    Hive.openBox<NoticeModel>(HiveBoxes.noticesBox),
    Hive.openBox<DailyGoalModel>(HiveBoxes.dailyGoalsBox),
    Hive.openBox<NoteFolderModel>(HiveBoxes.noteFoldersBox),
    Hive.openBox<NoteModel>(HiveBoxes.notesBox),
    Hive.openBox<NoteAttachmentModel>(HiveBoxes.noteAttachmentsBox),
    Hive.openBox<CountdownTimerModel>(HiveBoxes.timersBox),
    Hive.openBox<ResourceFolderModel>(HiveBoxes.resourceFoldersBox),
    Hive.openBox<ResourceItemModel>(HiveBoxes.resourcesBox),
    Hive.openBox<MosqueModel>(HiveBoxes.mosquesBox),
    Hive.openBox<dynamic>(HiveBoxes.settingsBox),
  ]);

  await initDependencies();

  runApp(const OrbitApp());
}

class OrbitApp extends StatefulWidget {
  const OrbitApp({super.key});

  @override
  State<OrbitApp> createState() => _OrbitAppState();
}

class _OrbitAppState extends State<OrbitApp> {
  late final GoRouter _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
        BlocProvider<NavigationCubit>.value(value: sl<NavigationCubit>()),
        BlocProvider<AppSettingsCubit>.value(value: sl<AppSettingsCubit>()),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth > 0 ? constraints.maxWidth : 375.0;
          return ScreenUtilInit(
            designSize: ResponsiveBreakpoints.designSizeForWidth(width),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, _) {
              return BlocBuilder<AppSettingsCubit, AppSettingsState>(
                builder: (context, settings) {
                  final ThemeData activeTheme = switch (settings.appearance) {
                    AppAppearance.dark => AppTheme.dark,
                    AppAppearance.sepia => AppTheme.sepia,
                    AppAppearance.light => AppTheme.light,
                  };
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      alwaysUse24HourFormat: settings.is24Hour,
                    ),
                    child: Directionality(
                      textDirection: settings.isRtl
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: MaterialApp.router(
                        title: 'Orbit — Personal Life OS',
                        debugShowCheckedModeBanner: false,
                        theme: activeTheme,
                        darkTheme: AppTheme.dark,
                        themeMode: settings.appearance == AppAppearance.dark
                            ? ThemeMode.dark
                            : ThemeMode.light,
                        locale: settings.locale,
                        routerConfig: _router,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
