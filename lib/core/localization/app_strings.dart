import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/nav_items.dart';
import '../settings/app_settings_cubit.dart';

/// Lightweight global localization helper for English (en), Bangla (bn), and Arabic (ar).
abstract final class AppStrings {
  static String lang(BuildContext context) =>
      context.watch<AppSettingsCubit>().state.languageCode;

  static const Map<String, Map<String, String>> _navTranslations = {
    NavItems.dashboardRoute: {
      'en': 'Dashboard',
      'bn': 'ড্যাশবোর্ড',
      'ar': 'لوحة التحكم',
    },
    NavItems.dailyTasksRoute: {
      'en': 'Daily Tasks',
      'bn': 'দৈনিক কাজ',
      'ar': 'المهام اليومية',
    },
    NavItems.weeklyTasksRoute: {
      'en': 'Weekly Tasks',
      'bn': 'সাপ্তাহিক কাজ',
      'ar': 'المهام الأسبوعية',
    },
    NavItems.monthlyTasksRoute: {
      'en': 'Monthly Tasks',
      'bn': 'মাসিক কাজ',
      'ar': 'المهام الشهرية',
    },
    NavItems.quarterlyTasksRoute: {
      'en': 'Quarterly Tasks',
      'bn': 'ত্রৈমাসিক কাজ',
      'ar': 'المهام الفصلية',
    },
    NavItems.halfYearlyTasksRoute: {
      'en': 'Half-Yearly Tasks',
      'bn': 'অর্ধবার্ষিক কাজ',
      'ar': 'نصف سنوية',
    },
    NavItems.yearlyTasksRoute: {
      'en': 'Yearly Tasks',
      'bn': 'বার্ষিক কাজ',
      'ar': 'المهام السنوية',
    },
    NavItems.moneyManagementRoute: {
      'en': 'Money Management',
      'bn': 'অর্থ ব্যবস্থাপনা',
      'ar': 'إدارة الأموال',
    },
    NavItems.notesRoute: {
      'en': 'Notes',
      'bn': 'নোটস',
      'ar': 'الملاحظات',
    },
    NavItems.noticesRoute: {
      'en': 'Notices',
      'bn': 'নোটিশ',
      'ar': 'الإشعارات',
    },
    NavItems.timersRoute: {
      'en': 'Timers',
      'bn': 'টাইমার',
      'ar': 'المؤقتات',
    },
    NavItems.statisticsRoute: {
      'en': 'Statistics',
      'bn': 'পরিসংখ্যান',
      'ar': 'الإحصائيات',
    },
    NavItems.resourcesRoute: {
      'en': 'Resources',
      'bn': 'রিসোর্স',
      'ar': 'الموارد',
    },
    NavItems.prayerRoute: {
      'en': 'Prayer Timetable',
      'bn': 'নামাজের সময়সূচী',
      'ar': 'أوقات الصلاة',
    },
    NavItems.backupRoute: {
      'en': 'Backup',
      'bn': 'ব্যাকআপ',
      'ar': 'النسخ الاحتياطي',
    },
    NavItems.settingsRoute: {
      'en': 'Settings',
      'bn': 'সেটিংস',
      'ar': 'الإعدادات',
    },
  };

  static String navLabel(BuildContext context, NavDestinationItem item) {
    final code = lang(context);
    return _navTranslations[item.route]?[code] ?? item.label;
  }

  static String t(
    BuildContext context, {
    required String en,
    required String bn,
    required String ar,
  }) {
    final code = lang(context);
    if (code == 'bn') return bn;
    if (code == 'ar') return ar;
    return en;
  }
}
