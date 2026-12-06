import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../../../core/widgets/folder_customization_dialog.dart';
import '../../domain/entities/note_attachment_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/entities/note_folder_entity.dart';
import '../bloc/notes_bloc.dart';
import '../bloc/notes_event.dart';
import '../bloc/notes_state.dart';
import '../widgets/note_editor_modal.dart';

/// Notes workspace matching the LifeOS Notes design:
/// Nested folders, rich notes popup editor, and local machine file attachments
/// (PPT, DOC, Excel, PDF, photos, or any file).
class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  bool _isGridView = false;

  Future<void> _showCreateFolderDialog(
    BuildContext context, {
    NoteFolderEntity? existing,
  }) async {
    final result = await showFolderCustomizationDialog(
      context,
      title: existing == null ? 'New Folder' : 'Edit Folder',
      initialName: existing?.name ?? '',
      initialColorValue: existing?.colorValue ?? 0xFF0F8B8D,
      initialIconName: existing?.iconName ?? 'folder',
    );
    if (result != null && context.mounted) {
      context.read<NotesBloc>().add(
            CreateFolderEvent(
              NoteFolderEntity(
                id: existing?.id ?? const Uuid().v4(),
                name: result.name,
                parentFolderId: existing?.parentFolderId,
                createdAt: existing?.createdAt ?? DateTime.now(),
                colorValue: result.colorValue,
                iconName: result.iconName,
              ),
            ),
          );
    }
  }

  Future<void> _confirmDeleteFolder(
    BuildContext context,
    NoteFolderEntity folder,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Folder'),
        content: Text(
          'Delete folder "${folder.name}"? Notes inside it will remain accessible under All Notes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<NotesBloc>().add(DeleteFolderEvent(folder.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotesBloc, NotesState>(
      builder: (context, state) {
        final loaded = state is NotesLoaded ? state : null;
        final activeFolderId = loaded?.selectedFolderId ??
            (loaded != null && loaded.folders.isNotEmpty
                ? loaded.folders.first.id
                : 'work');

        return BaseFeatureScaffold(
          title: 'Notes',
          subtitle: 'Folders, rich notes & local machine attachments',
          primaryActionLabel: 'New Note',
          primaryActionIcon: Icons.add_rounded,
          onPrimaryAction: loaded != null
              ? () => showNoteEditorModal(
                    context,
                    defaultFolderId: activeFolderId,
                  )
              : null,
          headerExtras: loaded != null
              ? [
                  OutlinedButton.icon(
                    onPressed: () => _showCreateFolderDialog(context),
                    icon: const Icon(Icons.create_new_folder_outlined, size: 17),
                    label: const Text('New Folder'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => context.read<NotesBloc>().add(
                          PickLocalAttachmentEvent(folderId: activeFolderId),
                        ),
                    icon: const Icon(Icons.attach_file_rounded, size: 17),
                    label: const Text('Attach File'),
                  ),
                ]
              : const [],
          body: _buildBody(context, state, activeFolderId),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    NotesState state,
    String activeFolderId,
  ) {
    if (state is NotesLoading || state is NotesInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is NotesError) {
      return Center(child: Text(state.message));
    }

    final loaded = state as NotesLoaded;

    if (context.isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 240,
            child: _buildFoldersCard(context, loaded),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildNotesMainArea(context, loaded, activeFolderId),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Horizontal Folder Chips on Mobile/Tablet
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text('All (${loaded.notes.length})'),
                  selected: loaded.selectedFolderId == null,
                  onSelected: (_) => context
                      .read<NotesBloc>()
                      .add(const SelectFolderEvent(null)),
                ),
                const SizedBox(width: 8),
                ...loaded.folders.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InputChip(
                      avatar: Icon(
                        FolderVisuals.iconFor(f.iconName),
                        size: 16,
                        color: Color(f.colorValue),
                      ),
                      label: Text('${f.name} (${loaded.countForFolder(f.id)})'),
                      selected: loaded.selectedFolderId == f.id,
                      onSelected: (_) => context
                          .read<NotesBloc>()
                          .add(SelectFolderEvent(f.id)),
                      onDeleted: () => _confirmDeleteFolder(context, f),
                      deleteButtonTooltipMessage: 'Delete folder',
                    ),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.create_new_folder_outlined, size: 16),
                  label: const Text('Folder'),
                  onPressed: () => _showCreateFolderDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildNotesMainArea(context, loaded, activeFolderId, shrinkWrap: true),
        ],
      ),
    );
  }

  Widget _buildFoldersCard(BuildContext context, NotesLoaded state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Folders',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                IconButton(
                  tooltip: 'New Folder',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _showCreateFolderDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _FolderRow(
              label: 'All Notes',
              count: state.notes.length + state.attachments.length,
              isSelected: state.selectedFolderId == null,
              onTap: () =>
                  context.read<NotesBloc>().add(const SelectFolderEvent(null)),
            ),
            const SizedBox(height: 4),
            ...state.folders.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _FolderRow(
                  label: f.name,
                  count: state.countForFolder(f.id),
                  isSelected: state.selectedFolderId == f.id,
                  icon: FolderVisuals.iconFor(f.iconName),
                  accentColor: Color(f.colorValue),
                  onTap: () => context
                      .read<NotesBloc>()
                      .add(SelectFolderEvent(f.id)),
                  onEdit: () => _showCreateFolderDialog(context, existing: f),
                  onDelete: () => _confirmDeleteFolder(context, f),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesMainArea(
    BuildContext context,
    NotesLoaded state,
    String activeFolderId, {
    bool shrinkWrap = false,
  }) {
    final visibleNotes = state.visibleNotes;
    final visibleAttachments = state.visibleAttachments;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search Bar
        TextField(
          onChanged: (q) =>
              context.read<NotesBloc>().add(SearchNotesEvent(q)),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded, size: 18),
            hintText: 'Search notes, folders, tags, and content...',
          ),
        ),
        const SizedBox(height: 16),

        // Folder Attachments Section
        if (visibleAttachments.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Local Attachments (${visibleAttachments.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton.icon(
                onPressed: () => context.read<NotesBloc>().add(
                      PickLocalAttachmentEvent(folderId: activeFolderId),
                    ),
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: const Text('Add File'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: visibleAttachments
                .map(
                  (a) => _AttachmentChipCard(
                    attachment: a,
                    folderName: state.folderNameFor(a.folderId),
                    onDelete: () => context
                        .read<NotesBloc>()
                        .add(DeleteAttachmentEvent(a.id)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
        ],

        // All Notes Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'All Notes (${visibleNotes.length})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (visibleNotes.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
              child: Column(
                children: [
                  const Icon(
                    Icons.note_add_outlined,
                    size: 40,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'No notes in this folder yet',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Click "+ New Note" to write a note or "Attach File" to save PPT, DOC, Excel, PDF, or photos locally.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (_isGridView)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleNotes.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: context.isMobile ? 1 : 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.45,
            ),
            itemBuilder: (context, index) {
              final note = visibleNotes[index];
              return _NoteCard(
                note: note,
                folderName: state.folderNameFor(note.folderId),
                onTap: () => showNoteEditorModal(
                  context,
                  existingNote: note,
                  defaultFolderId: note.folderId,
                ),
                onToggleFavorite: () => context
                    .read<NotesBloc>()
                    .add(ToggleFavoriteNoteEvent(note)),
                onDelete: () =>
                    context.read<NotesBloc>().add(DeleteNoteEvent(note.id)),
              );
            },
          )
        else
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleNotes.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final note = visibleNotes[index];
                return ListTile(
                  onTap: () => showNoteEditorModal(
                    context,
                    existingNote: note,
                    defaultFolderId: note.folderId,
                  ),
                  leading: IconButton(
                    onPressed: () => context
                        .read<NotesBloc>()
                        .add(ToggleFavoriteNoteEvent(note)),
                    icon: Icon(
                      note.isFavorite
                          ? Icons.star_rounded
                          : Icons.description_outlined,
                      color: note.isFavorite
                          ? AppColors.warning
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  title: Text(
                    note.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    note.content.isEmpty
                        ? 'Empty note'
                        : note.content.replaceAll('\n', ' '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!context.isMobile) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoftTint,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            state.folderNameFor(note.folderId),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          DateFormatters.mediumDate(note.updatedAt),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                      IconButton(
                        tooltip: 'Delete note',
                        onPressed: () => context
                            .read<NotesBloc>()
                            .add(DeleteNoteEvent(note.id)),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );

    if (shrinkWrap) return content;
    return SingleChildScrollView(child: content);
  }
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
    this.icon = Icons.folder_outlined,
    this.accentColor = AppColors.primary,
    this.onEdit,
    this.onDelete,
  });

  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 15, color: accentColor),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? accentColor : null,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
              ),
            ),
            if (onEdit != null) ...[
              const SizedBox(width: 4),
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: onEdit,
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 15,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
            ],
            if (onDelete != null) ...[
              const SizedBox(width: 2),
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: onDelete,
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.folderName,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onDelete,
  });

  final NoteEntity note;
  final String folderName;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: onToggleFavorite,
                    child: Icon(
                      note.isFavorite
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 18,
                      color: note.isFavorite
                          ? AppColors.warning
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onDelete,
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  note.content.isEmpty ? 'Empty note' : note.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primarySoftTint,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  folderName,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachmentChipCard extends StatelessWidget {
  const _AttachmentChipCard({
    required this.attachment,
    required this.folderName,
    required this.onDelete,
  });

  final NoteAttachmentEntity attachment;
  final String folderName;
  final VoidCallback onDelete;

  Color _extColor(String ext) {
    switch (ext) {
      case 'pdf':
        return AppColors.error;
      case 'ppt':
      case 'pptx':
        return AppColors.warning;
      case 'xls':
      case 'xlsx':
      case 'csv':
        return AppColors.success;
      case 'doc':
      case 'docx':
        return AppColors.info;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _extColor(attachment.fileExtension);
    return Container(
      width: 240,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                attachment.fileExtension.toUpperCase().substring(
                      0,
                      attachment.fileExtension.length > 4
                          ? 4
                          : attachment.fileExtension.length,
                    ),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: badgeColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$folderName • ${DateFormatters.formatFileSize(attachment.fileSizeBytes)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove attachment',
            visualDensity: VisualDensity.compact,
            onPressed: onDelete,
            icon: const Icon(Icons.close_rounded, size: 16),
          ),
        ],
      ),
    );
  }
}
