import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';

/// Global Settings page controlling Time Format (12h/24h), Language (English, Bangla, Arabic),
/// and App Appearance (Light, Sepia, Dark).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppSettingsCubit, AppSettingsState>(
      builder: (context, settings) {
        final cubit = context.read<AppSettingsCubit>();
        return BaseFeatureScaffold(
          title: AppStrings.t(
            context,
            en: 'Settings',
            bn: 'সেটিংস',
            ar: 'الإعدادات',
          ),
          subtitle: AppStrings.t(
            context,
            en: 'Customize global time format, language, and app appearance.',
            bn: 'সময়ের ফরম্যাট, ভাষা এবং অ্যাপের থিম পরিবর্তন করুন।',
            ar: 'تخصيص تنسيق الوقت واللغة ومظهر التطبيق.',
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Appearance Card (Light / Sepia / Dark)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Appearance',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Choose how Orbit looks across all screens.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _AppearanceOptionCard(
                              label: 'Light',
                              icon: Icons.light_mode_rounded,
                              previewBg: const Color(0xFFF7F9F8),
                              previewFg: const Color(0xFF111827),
                              selected:
                                  settings.appearance == AppAppearance.light,
                              onTap: () =>
                                  cubit.setAppearance(AppAppearance.light),
                            ),
                            _AppearanceOptionCard(
                              label: 'Sepia',
                              icon: Icons.auto_stories_rounded,
                              previewBg: const Color(0xFFF4ECD8),
                              previewFg: const Color(0xFF3E2F1C),
                              selected:
                                  settings.appearance == AppAppearance.sepia,
                              onTap: () =>
                                  cubit.setAppearance(AppAppearance.sepia),
                            ),
                            _AppearanceOptionCard(
                              label: 'Dark',
                              icon: Icons.dark_mode_rounded,
                              previewBg: const Color(0xFF0F1414),
                              previewFg: const Color(0xFFF3F4F6),
                              selected:
                                  settings.appearance == AppAppearance.dark,
                              onTap: () =>
                                  cubit.setAppearance(AppAppearance.dark),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Time Format Card (12-Hour / 24-Hour)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Global Time Format',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Switch between 12-hour (AM/PM) and 24-hour clock globally.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(
                              value: false,
                              label: Text('12-Hour (08:00 PM)'),
                              icon: Icon(Icons.schedule_rounded, size: 17),
                            ),
                            ButtonSegment(
                              value: true,
                              label: Text('24-Hour (20:00)'),
                              icon: Icon(Icons.access_time_filled_rounded,
                                  size: 17),
                            ),
                          ],
                          selected: {settings.is24Hour},
                          onSelectionChanged: (s) => cubit.set24Hour(s.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Language Card (English / Bangla / Arabic)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Language',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Change the global app language (Arabic automatically enables RTL layout).',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            ChoiceChip(
                              label: const Text('English'),
                              selected: settings.languageCode == 'en',
                              selectedColor: AppColors.primarySoftTint,
                              onSelected: (_) => cubit.setLanguage('en'),
                            ),
                            ChoiceChip(
                              label: const Text('বাংলা (Bangla)'),
                              selected: settings.languageCode == 'bn',
                              selectedColor: AppColors.primarySoftTint,
                              onSelected: (_) => cubit.setLanguage('bn'),
                            ),
                            ChoiceChip(
                              label: const Text('العربية (Arabic)'),
                              selected: settings.languageCode == 'ar',
                              selectedColor: AppColors.primarySoftTint,
                              onSelected: (_) => cubit.setLanguage('ar'),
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
          ),
        );
      },
    );
  }
}

class _AppearanceOptionCard extends StatelessWidget {
  const _AppearanceOptionCard({
    required this.label,
    required this.icon,
    required this.previewBg,
    required this.previewFg,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color previewBg;
  final Color previewFg;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: onTap,
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: previewBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderLight,
            width: selected ? 2.2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: previewFg, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: previewFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
