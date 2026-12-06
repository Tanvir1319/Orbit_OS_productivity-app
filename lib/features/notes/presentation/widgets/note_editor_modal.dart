import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../domain/entities/note_attachment_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/entities/note_folder_entity.dart';
import '../bloc/notes_bloc.dart';
import '../bloc/notes_event.dart';
import '../bloc/notes_state.dart';

/// Rich Note Editor popup matching the LifeOS Note Editor design.
/// Supports formatting toolbar, folder assignment, tags, and local file attachments.
Future<void> showNoteEditorModal(
  BuildContext context, {
  NoteEntity? existingNote,
  required String defaultFolderId,
}) {
  final notesBloc = context.read<NotesBloc>();
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: notesBloc,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(context.isMobile ? 10 : 28),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 1020,
            maxHeight: context.screenHeight * 0.88,
          ),
          child: Material(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            elevation: 10,
            clipBehavior: Clip.antiAlias,
            child: _NoteEditorContent(
              existingNote: existingNote,
              defaultFolderId: defaultFolderId,
            ),
          ),
        ),
      ),
    ),
  );
}

class _NoteEditorContent extends StatefulWidget {
  const _NoteEditorContent({
    required this.existingNote,
    required this.defaultFolderId,
  });

  final NoteEntity? existingNote;
  final String defaultFolderId;

  @override
  State<_NoteEditorContent> createState() => _NoteEditorContentState();
}

class _NoteEditorContentState extends State<_NoteEditorContent> {
  late final String _noteId;
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  final _tagController = TextEditingController();
  late String _folderId;
  late bool _isFavorite;
  late List<String> _tags;
  late DateTime _createdAt;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingNote;
    _noteId = existing?.id ?? const Uuid().v4();
    _titleController = TextEditingController(text: existing?.title ?? '');
    _contentController = TextEditingController(text: existing?.content ?? '');
    _folderId = existing?.folderId ?? widget.defaultFolderId;
    _isFavorite = existing?.isFavorite ?? false;
    _tags = List<String>.from(existing?.tags ?? const []);
    _createdAt = existing?.createdAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _insertMarkdown(String prefix, [String suffix = '']) {
    final text = _contentController.text;
    final sel = _contentController.selection;
    final start = sel.start < 0 ? text.length : sel.start;
    final end = sel.end < 0 ? text.length : sel.end;
    final selected = text.substring(start, end);
    final replacement = '$prefix$selected$suffix';
    _contentController.value = TextEditingValue(
      text: text.replaceRange(start, end, replacement),
      selection: TextSelection.collapsed(
        offset: start + prefix.length + selected.length,
      ),
    );
  }

  void _saveAndClose() {
    final title = _titleController.text.trim().isEmpty
        ? 'Untitled Note'
        : _titleController.text.trim();
    final note = NoteEntity(
      id: _noteId,
      folderId: _folderId,
      title: title,
      content: _contentController.text,
      tags: _tags,
      isFavorite: _isFavorite,
      createdAt: _createdAt,
      updatedAt: DateTime.now(),
    );
    context.read<NotesBloc>().add(SaveNoteEvent(note));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotesBloc, NotesState>(
      builder: (context, state) {
        final folders = state is NotesLoaded
            ? state.folders
            : const <NoteFolderEntity>[];
        final attachments = state is NotesLoaded
            ? state.attachments
                .where((a) => a.noteId == _noteId || a.folderId == _folderId)
                .toList()
            : const <NoteAttachmentEntity>[];

        if (folders.isNotEmpty && !folders.any((f) => f.id == _folderId)) {
          _folderId = folders.first.id;
        }

        return Column(
          children: [
            // Top Editor Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _titleController,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Note title...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (!context.isMobile && folders.isNotEmpty) ...[
                    SizedBox(
                      width: 170,
                      child: DropdownButtonFormField<String>(
                        initialValue: _folderId,
                        isDense: true,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        items: folders
                            .map(
                              (f) => DropdownMenuItem(
                                value: f.id,
                                child: Text(
                                  f.name,
                                  style: const TextStyle(fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _folderId = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  IconButton(
                    tooltip: 'Favorite',
                    onPressed: () => setState(() => _isFavorite = !_isFavorite),
                    icon: Icon(
                      _isFavorite
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: _isFavorite ? AppColors.warning : null,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _saveAndClose,
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Save'),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Formatting Toolbar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                children: [
                  _ToolbarBtn(
                    icon: Icons.title_rounded,
                    tooltip: 'Heading',
                    onTap: () => _insertMarkdown('\n## '),
                  ),
                  _ToolbarBtn(
                    icon: Icons.format_bold_rounded,
                    tooltip: 'Bold',
                    onTap: () => _insertMarkdown('**', '**'),
                  ),
                  _ToolbarBtn(
                    icon: Icons.format_italic_rounded,
                    tooltip: 'Italic',
                    onTap: () => _insertMarkdown('_', '_'),
                  ),
                  _ToolbarBtn(
                    icon: Icons.format_list_bulleted_rounded,
                    tooltip: 'Bullet list',
                    onTap: () => _insertMarkdown('\n• '),
                  ),
                  _ToolbarBtn(
                    icon: Icons.check_box_outlined,
                    tooltip: 'Checklist',
                    onTap: () => _insertMarkdown('\n[ ] '),
                  ),
                  _ToolbarBtn(
                    icon: Icons.format_quote_rounded,
                    tooltip: 'Quote',
                    onTap: () => _insertMarkdown('\n> '),
                  ),
                  _ToolbarBtn(
                    icon: Icons.code_rounded,
                    tooltip: 'Code block',
                    onTap: () => _insertMarkdown('\n```\n', '\n```'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => context.read<NotesBloc>().add(
                          PickLocalAttachmentEvent(
                            folderId: _folderId,
                            noteId: _noteId,
                          ),
                        ),
                    icon: const Icon(Icons.attach_file_rounded, size: 16),
                    label: const Text('Attach File'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Split Workspace: Editor Canvas + Right Attachments & Properties Panel
            Expanded(
              child: context.isMobile
                  ? _buildEditorField()
                  : Row(
                      children: [
                        Expanded(flex: 7, child: _buildEditorField()),
                        const VerticalDivider(width: 1),
                        SizedBox(
                          width: 280,
                          child: _buildInspectorPanel(context, attachments),
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEditorField() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: TextField(
        controller: _contentController,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: const TextStyle(fontSize: 14.5, height: 1.6),
        decoration: const InputDecoration(
          hintText: 'Start typing or use the toolbar above to format your note...',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
        ),
      ),
    );
  }

  Widget _buildInspectorPanel(
    BuildContext context,
    List<NoteAttachmentEntity> attachments,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attachments (${attachments.length})',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                onPressed: () => context.read<NotesBloc>().add(
                      PickLocalAttachmentEvent(
                        folderId: _folderId,
                        noteId: _noteId,
                      ),
                    ),
                icon: const Icon(Icons.add_rounded, size: 15),
                label: const Text('Add', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (attachments.isEmpty)
            const Text(
              'Attach PPT, DOC, Excel, PDF, photos, or any file. Files are saved locally on your machine.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
              ),
            )
          else
            ...attachments.map(
              (a) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtleLight,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.insert_drive_file_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${a.fileExtension.toUpperCase()} • ${DateFormatters.formatFileSize(a.fileSizeBytes)}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => context
                          .read<NotesBloc>()
                          .add(DeleteAttachmentEvent(a.id)),
                      icon: const Icon(Icons.close_rounded, size: 15),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 12),
          const Text(
            'Tags',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _tags
                .map(
                  (t) => Chip(
                    label: Text(t, style: const TextStyle(fontSize: 11.5)),
                    onDeleted: () => setState(() => _tags.remove(t)),
                    visualDensity: VisualDensity.compact,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _tagController,
            decoration: const InputDecoration(
              hintText: 'Add tag & press Enter',
              isDense: true,
            ),
            onSubmitted: (val) {
              final cleaned = val.trim();
              if (cleaned.isNotEmpty && !_tags.contains(cleaned)) {
                setState(() => _tags.add(cleaned));
              }
              _tagController.clear();
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Created ${DateFormatters.dateTimeShort(_createdAt)}',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolbarBtn extends StatelessWidget {
  const _ToolbarBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      icon: Icon(icon, size: 18),
    );
  }
}
