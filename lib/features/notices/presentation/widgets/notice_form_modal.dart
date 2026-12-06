import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/folder_customization_dialog.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/notice_entity.dart';
import '../../domain/repositories/notices_repository.dart';

/// Add Notice modal supporting expiry date, category, priority, pin toggle,
/// and local machine file attachments (PPT, PDF, DOC, Excel, photos, or any file).
Future<NoticeEntity?> showAddNoticeModal(BuildContext context) {
  return showDialog<NoticeEntity>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSpacing.desktopDialogMaxWidth,
        ),
        child: Material(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          elevation: 8,
          child: const _AddNoticeForm(),
        ),
      ),
    ),
  );
}

class _AddNoticeForm extends StatefulWidget {
  const _AddNoticeForm();

  @override
  State<_AddNoticeForm> createState() => _AddNoticeFormState();
}

class _AddNoticeFormState extends State<_AddNoticeForm> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _category = 'Events';
  String _priority = 'Medium';
  int _priorityColor = AppColors.warning.toARGB32();
  DateTime _expiresAt = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  bool _isPinned = false;
  final List<String> _attachmentNames = [];
  final List<String> _attachmentPaths = [];

  final List<String> _categories = [
    'Facilities',
    'Security',
    'Events',
    'HR',
    'IT & Systems',
    'Compliance',
    'Personal',
  ];
  final List<String> _priorities = ['High', 'Medium', 'Low'];

  Future<String?> _promptCustomTag(BuildContext context, String label) async {
    final ctrl = TextEditingController();
    final val = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add Custom $label'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: 'Enter $label name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return (val != null && val.isNotEmpty) ? val : null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    final res = await sl<NoticesRepository>().pickAndSaveLocalAttachment();
    res.fold((_) {}, (file) {
      if (file != null && mounted) {
        setState(() {
          _attachmentNames.add(file.name);
          _attachmentPaths.add(file.path);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Add Notice',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Notice title *',
              hintText: 'e.g. Office Renovation Update',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Details',
              hintText: 'Write announcement details...',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    ..._categories.map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const DropdownMenuItem(
                      value: '__custom_cat__',
                      child: Text(
                        '+ Custom Category...',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) async {
                    if (v == '__custom_cat__') {
                      final custom = await _promptCustomTag(context, 'Category');
                      if (custom != null) {
                        setState(() {
                          if (!_categories.contains(custom)) {
                            _categories.add(custom);
                          }
                          _category = custom;
                        });
                      }
                    } else if (v != null) {
                      setState(() => _category = v);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _priority,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Priority'),
                  items: [
                    ..._priorities.map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: p == _priority
                                    ? Color(_priorityColor)
                                    : AppColors.priorityColor(p),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(p, overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const DropdownMenuItem(
                      value: '__custom_pri__',
                      child: Text(
                        '+ Custom Priority...',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) async {
                    if (v == '__custom_pri__') {
                      final custom = await _promptCustomTag(context, 'Priority');
                      if (custom != null) {
                        setState(() {
                          if (!_priorities.contains(custom)) {
                            _priorities.add(custom);
                          }
                          _priority = custom;
                        });
                      }
                    } else if (v != null) {
                      setState(() {
                        _priority = v;
                        _priorityColor = AppColors.priorityColor(v).toARGB32();
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Priority Color Tag',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FolderVisuals.colors.map((c) {
              final active = _priorityColor == c;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _priorityColor = c),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Color(c),
                    shape: BoxShape.circle,
                    border: active
                        ? Border.all(
                            color: AppColors.textPrimaryLight,
                            width: 2.2,
                          )
                        : null,
                  ),
                  child: active
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 13,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _expiresAt,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) setState(() => _expiresAt = picked);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Expires on',
                      prefixIcon:
                          Icon(Icons.calendar_today_outlined, size: 16),
                    ),
                    child: Text(DateFormatters.mediumDate(_expiresAt)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _endTime,
                    );
                    if (picked != null) setState(() => _endTime = picked);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'End time',
                      prefixIcon: Icon(Icons.schedule_rounded, size: 16),
                    ),
                    child: Text(_endTime.format(context)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              label: const Text('Pin Notice'),
              selected: _isPinned,
              selectedColor: AppColors.primarySoftTint,
              onSelected: (v) => setState(() => _isPinned = v),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attachments (${_attachmentNames.length})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              OutlinedButton.icon(
                onPressed: _pickAttachment,
                icon: const Icon(Icons.attach_file_rounded, size: 16),
                label: const Text('Add anything'),
              ),
            ],
          ),
          if (_attachmentNames.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (int i = 0; i < _attachmentNames.length; i++)
                  Chip(
                    label: Text(
                      _attachmentNames[i],
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    onDeleted: () => setState(() {
                      _attachmentNames.removeAt(i);
                      _attachmentPaths.removeAt(i);
                    }),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  if (_titleController.text.trim().isEmpty) return;
                  final combinedExpiry = DateTime(
                    _expiresAt.year,
                    _expiresAt.month,
                    _expiresAt.day,
                    _endTime.hour,
                    _endTime.minute,
                  );
                  Navigator.of(context).pop(
                    NoticeEntity(
                      id: const Uuid().v4(),
                      title: _titleController.text.trim(),
                      description: _descController.text.trim(),
                      category: _category,
                      priority: _priority,
                      expiresAt: combinedExpiry,
                      isPinned: _isPinned,
                      attachmentNames: _attachmentNames,
                      attachmentPaths: _attachmentPaths,
                      createdAt: DateTime.now(),
                      colorValue: _priorityColor,
                    ),
                  );
                },
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Save Notice'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
