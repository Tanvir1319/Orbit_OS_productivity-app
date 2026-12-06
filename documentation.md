# Orbit — Production Flutter Architecture Documentation

## 1. Architecture Overview (Clean Architecture, Feature-First)

```text
Presentation (Pages, Responsive Widgets, BLoCs / Cubits)
        │  dispatches Events / calls Cubit methods
        ▼
Domain (Pure Dart: Entities, Repository Interfaces, Use Cases)
        │  implemented by
        ▼
Data (Hive Models + TypeAdapters, Local DataSources, Repository Impls)
```

- **Strict Layer Isolation:** `domain/` contains zero Flutter UI imports (`material.dart`, `cupertino.dart`). `presentation/` never calls data sources directly.

---

## 2. Multi-Platform Responsiveness & Unified Navigation Shell

### Breakpoints & Dynamic `ScreenUtil` Design Sizes
- **Mobile (`< 600px`):** `Size(375, 812)` — Bottom `NavigationBar`, top `AppBar`, `FloatingActionButton`, modal bottom sheets.
- **Tablet (`600px – 1024px`):** `Size(768, 1024)` — Left `NavigationRail` + `VerticalDivider` + standardized header bar.
- **Desktop & Web (`> 1024px`):** `Size(1440, 900)` — Collapsible `DesktopSidebar` (`NavigationCubit.toggleSidebar()`), max-width constrained content (`1360px`), centered modal dialogs (`560px`).
- Font sizes and widths are clamped via `ResponsiveContextX.clampedSp` / `clampedW` using `MediaQuery.sizeOf(context)`.

### Persistent Multi-Branch Routing (`GoRouter`)
- Configured in `lib/core/router/app_router.dart` with `StatefulShellRoute.indexedStack`.
- Single source of truth in `lib/core/constants/nav_items.dart`:
  1. `/daily-goals` — Daily Goals & Multi-Horizon Tasks
  2. `/money-management` — Money Management
  3. `/notes` — Notes, Folders & Local Attachments
  4. `/notices` — Notices
  5. `/backup` — Backup & Restore

---

## 3. Hive Box & TypeAdapter Registry (`lib/core/constants/hive_boxes.dart`)

| Feature | Box Name | Model | `typeId` |
| :--- | :--- | :--- | :---: |
| Money Management (reserved) | `transactions_box` | `TransactionModel` | `0` |
| Notices (reserved) | `notices_box` | `NoticeModel` | `1` |
| Daily Goals / Tasks | `daily_goals_box` | `DailyGoalModel` | `2` |
| Notes — Folders | `note_folders_box` | `NoteFolderModel` | `3` |
| Notes — Notes | `notes_box` | `NoteModel` | `4` |
| Notes — Local Attachments | `note_attachments_box` | `NoteAttachmentModel` | `5` |

All Hive models implement `toJson()` / `fromJson()` for unified JSON Backup & Restore.

---

## 4. Implemented Features

### A. Tasks & Goals (`lib/features/daily_goals/`)
- **Horizons:** Unified **Daily | Weekly | Monthly | Quarterly | Half-Yearly | Yearly** views sharing `DailyGoalEntity`, `DailyGoalModel` (`typeId: 2`), `DailyGoalsBloc`, `GoalFormCubit`, `showAddTaskModal`, and `TasksCalendarPanel`.
- **Use Cases:** `GetDailyGoalsUseCase`, `AddDailyGoalUseCase`, `ToggleDailyGoalUseCase`, `DeleteDailyGoalUseCase`.
- **Events:** `LoadGoalsEvent`, `AddGoalEvent`, `ToggleGoalCompletionEvent`, `DeleteGoalEvent`, `FilterGoalsByDateEvent`, `ChangeTaskHorizonEvent`, `ChangeStatusFilterEvent`.

### B. Notes, Nested Folders & Local Machine Attachments (`lib/features/notes/`)
- **Entities:** `NoteFolderEntity`, `NoteEntity`, `NoteAttachmentEntity`.
- **Local Machine Attachment Storage:** Files (`PPT`, `DOC`, `Excel`, `PDF`, `Photo`, or any format) picked via `file_picker` are copied into `<AppDocumentsDir>/orbit_attachments/<folderId>/` using `path_provider` and indexed in `note_attachments_box`.
- **UI:** `NotesPage` (Folders sidebar/chips, Search, Local Attachments strip, Grid/List All Notes) + `showNoteEditorModal` (rich formatting toolbar, folder picker, tags, and local attachments inspector).

---

## 5. Setup, Code Generation & Build Commands

```bash
# Install dependencies
flutter pub get

# Generate Hive TypeAdapters
dart run build_runner build --delete-conflicting-outputs

# Static analysis & tests
flutter analyze
flutter test

# Multi-platform builds
flutter build apk --release
flutter build web --release
flutter build windows --release
```
