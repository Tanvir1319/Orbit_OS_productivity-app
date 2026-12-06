/// Centralized registry of Hive box names and TypeAdapter typeIds
/// to prevent ID collisions across features.
abstract final class HiveBoxes {
  // Box Names
  static const String dailyGoalsBox = 'daily_goals_box';
  static const String noteFoldersBox = 'note_folders_box';
  static const String notesBox = 'notes_box';
  static const String noteAttachmentsBox = 'note_attachments_box';
  static const String transactionsBox = 'transactions_box';
  static const String noticesBox = 'notices_box';
  static const String timersBox = 'timers_box';
  static const String resourceFoldersBox = 'resource_folders_box';
  static const String resourcesBox = 'resources_box';
  static const String mosquesBox = 'mosques_box';
  static const String settingsBox = 'settings_box';

  // TypeAdapter Type IDs (strictly unique)
  static const int transactionTypeId = 0;
  static const int noticeTypeId = 1;
  static const int dailyGoalTypeId = 2;
  static const int noteFolderTypeId = 3;
  static const int noteTypeId = 4;
  static const int noteAttachmentTypeId = 5;
  static const int timerTypeId = 6;
  static const int resourceFolderTypeId = 7;
  static const int resourceItemTypeId = 8;
  static const int mosqueTypeId = 9;
}
