import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

/// Shared registry of colorful folder icons and swatch colors.
abstract final class FolderVisuals {
  static const Map<String, IconData> icons = {
    'folder': Icons.folder_rounded,
    'work': Icons.work_rounded,
    'school': Icons.school_rounded,
    'book': Icons.menu_book_rounded,
    'code': Icons.code_rounded,
    'idea': Icons.lightbulb_rounded,
    'favorite': Icons.favorite_rounded,
    'star': Icons.star_rounded,
    'design': Icons.palette_rounded,
    'science': Icons.science_rounded,
    'finance': Icons.account_balance_wallet_rounded,
    'health': Icons.fitness_center_rounded,
    'music': Icons.music_note_rounded,
    'travel': Icons.flight_takeoff_rounded,
    'home': Icons.home_rounded,
    'rocket': Icons.rocket_launch_rounded,
    'camera': Icons.photo_camera_rounded,
    'video': Icons.videocam_rounded,
    'headphones': Icons.headphones_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'restaurant': Icons.restaurant_rounded,
    'coffee': Icons.local_cafe_rounded,
    'medical': Icons.medical_services_rounded,
    'mosque': Icons.mosque_rounded,
    'sports': Icons.sports_soccer_rounded,
    'gaming': Icons.sports_esports_rounded,
    'cloud': Icons.cloud_rounded,
    'lock': Icons.lock_rounded,
    'calendar': Icons.calendar_month_rounded,
    'analytics': Icons.bar_chart_rounded,
    'trophy': Icons.emoji_events_rounded,
    'flag': Icons.flag_rounded,
    'bookmark': Icons.bookmark_rounded,
    'article': Icons.article_rounded,
    'people': Icons.groups_rounded,
    'globe': Icons.public_rounded,
  };

  static const List<int> colors = [
    0xFF0F8B8D, // Teal
    0xFF06B6D4, // Cyan
    0xFF0284C7, // Sky
    0xFF2563EB, // Blue
    0xFF4F46E5, // Indigo
    0xFF7C3AED, // Violet
    0xFF9333EA, // Purple
    0xFFC026D3, // Fuchsia
    0xFFDB2777, // Pink
    0xFFE11D48, // Rose
    0xFFEF4444, // Red
    0xFFF97316, // Orange
    0xFFF59E0B, // Amber
    0xFF65A30D, // Lime
    0xFF10B981, // Emerald
    0xFF475569, // Slate
  ];

  static IconData iconFor(String key) => icons[key] ?? Icons.folder_rounded;
}

class FolderCustomizationResult {
  const FolderCustomizationResult({
    required this.name,
    required this.colorValue,
    required this.iconName,
  });

  final String name;
  final int colorValue;
  final String iconName;
}

/// Reusable dialog for creating or editing a folder with custom name, color, and icon.
Future<FolderCustomizationResult?> showFolderCustomizationDialog(
  BuildContext context, {
  String title = 'New Folder',
  String initialName = '',
  int initialColorValue = 0xFF0F8B8D,
  String initialIconName = 'folder',
}) async {
  final nameCtrl = TextEditingController(text: initialName);
  int selectedColor = initialColorValue;
  String selectedIcon = initialIconName;

  final result = await showDialog<FolderCustomizationResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final accent = Color(selectedColor);
        return AlertDialog(
          title: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  FolderVisuals.iconFor(selectedIcon),
                  color: accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Folder Name *',
                      hintText: 'e.g. Course Materials, Projects, Ideas',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Folder & Icon Color',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: FolderVisuals.colors.map((c) {
                      final active = selectedColor == c;
                      return InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => setState(() => selectedColor = c),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: active
                                ? Border.all(
                                    color: AppColors.textPrimaryLight,
                                    width: 2.5,
                                  )
                                : null,
                          ),
                          child: active
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 15,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Choose Icon',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 170,
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: FolderVisuals.icons.entries.map((entry) {
                          final active = selectedIcon == entry.key;
                          return InkWell(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusSm),
                            onTap: () =>
                                setState(() => selectedIcon = entry.key),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: active
                                    ? accent.withValues(alpha: 0.18)
                                    : AppColors.surfaceSubtleLight,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusSm),
                                border: Border.all(
                                  color: active ? accent : AppColors.borderLight,
                                  width: active ? 1.8 : 1,
                                ),
                              ),
                              child: Icon(
                                entry.value,
                                size: 20,
                                color: accent,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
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
                final trimmed = nameCtrl.text.trim();
                if (trimmed.isEmpty) return;
                Navigator.of(ctx).pop(
                  FolderCustomizationResult(
                    name: trimmed,
                    colorValue: selectedColor,
                    iconName: selectedIcon,
                  ),
                );
              },
              child: const Text('Save Folder'),
            ),
          ],
        );
      },
    ),
  );
  nameCtrl.dispose();
  return result;
}
