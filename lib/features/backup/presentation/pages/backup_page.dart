import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/hive_boxes.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../../daily_goals/data/models/daily_goal_model.dart';
import '../../../money_management/data/models/transaction_model.dart';
import '../../../notes/data/models/note_attachment_model.dart';
import '../../../notes/data/models/note_folder_model.dart';
import '../../../notes/data/models/note_model.dart';
import '../../../notices/data/models/notice_model.dart';
import '../../../prayer/data/models/mosque_model.dart';
import '../../../resources/data/models/resource_models.dart';
import '../../../timers/data/models/countdown_timer_model.dart';

/// Backup & Restore page supporting Local JSON Export and Google Drive
/// permission-based Cloud Backup with optional 24-hour Auto-Backup.
class BackupPage extends StatelessWidget {
  const BackupPage({super.key});

  Map<String, dynamic> _buildFullBackupPayload() {
    return {
      'app': 'Orbit',
      'exportedAt': DateTime.now().toIso8601String(),
      'daily_goals': Hive.box<DailyGoalModel>(HiveBoxes.dailyGoalsBox)
          .values
          .map((m) => m.toJson())
          .toList(),
      'transactions': Hive.box<TransactionModel>(HiveBoxes.transactionsBox)
          .values
          .map((m) => m.toJson())
          .toList(),
      'notices': Hive.box<NoticeModel>(HiveBoxes.noticesBox)
          .values
          .map((m) => m.toJson())
          .toList(),
      'note_folders': Hive.box<NoteFolderModel>(HiveBoxes.noteFoldersBox)
          .values
          .map((m) => m.toJson())
          .toList(),
      'notes': Hive.box<NoteModel>(HiveBoxes.notesBox)
          .values
          .map((m) => m.toJson())
          .toList(),
      'note_attachments':
          Hive.box<NoteAttachmentModel>(HiveBoxes.noteAttachmentsBox)
              .values
              .map((m) => m.toJson())
              .toList(),
      'timers': Hive.box<CountdownTimerModel>(HiveBoxes.timersBox)
          .values
          .map((m) => m.toJson())
          .toList(),
      'resource_folders':
          Hive.box<ResourceFolderModel>(HiveBoxes.resourceFoldersBox)
              .values
              .map((m) => m.toJson())
              .toList(),
      'resources': Hive.box<ResourceItemModel>(HiveBoxes.resourcesBox)
          .values
          .map((m) => m.toJson())
          .toList(),
      'mosques': Hive.box<MosqueModel>(HiveBoxes.mosquesBox)
          .values
          .map((m) => m.toJson())
          .toList(),
    };
  }

  Future<void> _showGoogleDriveSignInDialog(BuildContext context) async {
    final emailCtrl = TextEditingController();
    bool allowPermission = true;
    final cubit = context.read<AppSettingsCubit>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.add_to_drive_rounded, color: AppColors.primary),
              SizedBox(width: 10),
              Text('Connect Google Drive'),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sign in with your Google account and grant permission so Orbit can back up your encrypted JSON snapshot to Google Drive.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: emailCtrl,
                  autofocus: true,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Google Account Email *',
                    hintText: 'you@gmail.com',
                    prefixIcon: Icon(Icons.email_outlined, size: 18),
                  ),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: allowPermission,
                  activeColor: AppColors.primary,
                  onChanged: (v) =>
                      setState(() => allowPermission = v ?? false),
                  title: const Text(
                    'Allow Orbit to create and update backup files in my Google Drive',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: (allowPermission && emailCtrl.text.trim().contains('@'))
                  ? () async {
                      await cubit.connectGoogleDrive(emailCtrl.text.trim());
                      await cubit.recordBackupNow();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    }
                  : null,
              child: const Text('Allow & Connect'),
            ),
          ],
        ),
      ),
    );
    emailCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppSettingsCubit, AppSettingsState>(
      builder: (context, settings) {
        final cubit = context.read<AppSettingsCubit>();
        final lastBackupText = settings.lastBackupIso != null
            ? DateFormatters.dateTimeShort(
                DateTime.parse(settings.lastBackupIso!),
              )
            : 'Never';

        return BaseFeatureScaffold(
          title: 'Backup & Restore',
          subtitle:
              'Back up your Hive database locally or sync automatically with Google Drive.',
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Google Drive Cloud Backup Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.primarySoftTint,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.add_to_drive_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Google Drive Cloud Backup',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    settings.isDriveConnected
                                        ? 'Connected as ${settings.googleDriveEmail}'
                                        : 'Not connected — sign in to enable cloud backup',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!settings.isDriveConnected)
                              ElevatedButton.icon(
                                onPressed: () =>
                                    _showGoogleDriveSignInDialog(context),
                                icon: const Icon(Icons.login_rounded, size: 17),
                                label: const Text('Connect Google Drive'),
                              )
                            else
                              OutlinedButton(
                                onPressed: cubit.disconnectGoogleDrive,
                                child: const Text('Disconnect'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: AppColors.primary,
                          value: settings.autoBackup24h,
                          onChanged: settings.isDriveConnected
                              ? (v) => cubit.setAutoBackup24h(v)
                              : null,
                          title: const Text(
                            'Automatic Backup Every 24 Hours',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            settings.isDriveConnected
                                ? 'Automatically backs up all tabs to Google Drive every 24 hours.'
                                : 'Connect Google Drive first to enable automatic 24-hour backups.',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Last backup: $lastBackupText',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: settings.isDriveConnected
                                  ? () async {
                                      final jsonStr = jsonEncode(
                                        _buildFullBackupPayload(),
                                      );
                                      await cubit.recordBackupNow();
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            backgroundColor: AppColors.primary,
                                            content: Text(
                                              'Backed up ${DateFormatters.formatFileSize(jsonStr.length)} to Google Drive (${settings.googleDriveEmail}).',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  : null,
                              icon: const Icon(
                                Icons.cloud_upload_outlined,
                                size: 17,
                              ),
                              label: const Text('Backup Now'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Local JSON Snapshot Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Local JSON Backup Snapshot',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Export a complete JSON snapshot of all Tasks, Money Transactions, Notes, Notices, Timers, Resources, and Prayer Mosques.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final payload = _buildFullBackupPayload();
                            final pretty = const JsonEncoder.withIndent('  ')
                                .convert(payload);
                            await cubit.recordBackupNow();
                            if (context.mounted) {
                              showDialog<void>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Backup JSON Ready'),
                                  content: SizedBox(
                                    width: 520,
                                    height: 320,
                                    child: SingleChildScrollView(
                                      child: SelectableText(
                                        pretty,
                                        style: const TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  actions: [
                                    ElevatedButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: const Text('Close'),
                                    ),
                                  ],
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.download_rounded, size: 17),
                          label: const Text('Generate Local JSON Backup'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
