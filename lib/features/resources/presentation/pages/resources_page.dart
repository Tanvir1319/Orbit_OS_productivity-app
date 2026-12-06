import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../../../core/widgets/folder_customization_dialog.dart';
import '../../data/models/resource_models.dart';
import '../cubit/resources_cubit.dart';

/// Resources hub matching the LifeOS Resources screenshot:
/// Folder cards, Grid/List toggle, search, and local machine persistence for any file type.
class ResourcesPage extends StatelessWidget {
  const ResourcesPage({super.key});

  Future<void> _showCreateFolderDialog(
    BuildContext context, {
    ResourceFolderModel? existing,
  }) async {
    final result = await showFolderCustomizationDialog(
      context,
      title: existing == null ? 'New Resource Folder' : 'Edit Resource Folder',
      initialName: existing?.name ?? '',
      initialColorValue: existing?.colorValue ?? AppColors.primary.toARGB32(),
      initialIconName: existing?.iconName ?? 'folder',
    );
    if (result != null && context.mounted) {
      context.read<ResourcesCubit>().saveFolder(
            id: existing?.id,
            name: result.name,
            colorValue: result.colorValue,
            iconName: result.iconName,
          );
    }
  }

  Future<void> _showAddResourceDialog(
    BuildContext context,
    ResourcesState state,
    String defaultFolderId,
  ) async {
    final cubit = context.read<ResourcesCubit>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedFolderId = defaultFolderId;
    if (state.folders.isNotEmpty &&
        !state.folders.any((f) => f.id == selectedFolderId)) {
      selectedFolderId = state.folders.first.id;
    }
    PlatformFile? pickedFile;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add New Resource'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: titleCtrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Title *',
                      hintText: 'e.g. Q2 Strategy Presentation',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Add notes or details about this resource...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (state.folders.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: selectedFolderId,
                      decoration: const InputDecoration(
                        labelText: 'Folder',
                        prefixIcon: Icon(Icons.folder_outlined, size: 18),
                      ),
                      items: state.folders
                          .map(
                            (f) => DropdownMenuItem(
                              value: f.id,
                              child: Text(f.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => selectedFolderId = v);
                      },
                    ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final file = await cubit.pickFileOnly();
                      if (file != null) {
                        setState(() {
                          pickedFile = file;
                          if (titleCtrl.text.trim().isEmpty) {
                            titleCtrl.text = file.name;
                          }
                        });
                      }
                    },
                    icon: const Icon(Icons.attach_file_rounded, size: 17),
                    label: Text(
                      pickedFile == null
                          ? 'Attach File (PDF, PPT, DOC, Photo, etc.)'
                          : 'Attached: ${pickedFile!.name}',
                      overflow: TextOverflow.ellipsis,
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
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty && pickedFile == null) return;
                await cubit.saveNewResource(
                  title: titleCtrl.text,
                  description: descCtrl.text,
                  folderId: selectedFolderId,
                  pickedFile: pickedFile,
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save Resource'),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResourcesCubit, ResourcesState>(
      builder: (context, state) {
        final cubit = context.read<ResourcesCubit>();
        final activeFolderId = state.selectedFolderId ??
            (state.folders.isNotEmpty ? state.folders.first.id : 'course');

        return BaseFeatureScaffold(
          title: 'Resources',
          subtitle: 'Organize, discover, and manage your local knowledge assets.',
          primaryActionLabel: 'New Resource',
          primaryActionIcon: Icons.add_rounded,
          onPrimaryAction: () =>
              _showAddResourceDialog(context, state, activeFolderId),
          headerExtras: [
            OutlinedButton.icon(
              onPressed: () => _showCreateFolderDialog(context),
              icon: const Icon(Icons.create_new_folder_outlined, size: 17),
              label: const Text('New Folder'),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: state.isGridView ? 'Switch to List' : 'Switch to Grid',
              onPressed: () => cubit.setGridView(!state.isGridView),
              icon: Icon(
                state.isGridView
                    ? Icons.view_list_rounded
                    : Icons.grid_view_rounded,
              ),
            ),
          ],
          body: _buildBody(context, state, cubit),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ResourcesState state,
    ResourcesCubit cubit,
  ) {
    final visibleItems = state.visibleItems;
    final folderCols = context.isDesktop
        ? 5
        : context.isTablet
            ? 3
            : 2;
    final resourceCols = context.isDesktop
        ? 4
        : context.isTablet
            ? 2
            : 1;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search Bar
          TextField(
            onChanged: cubit.setSearch,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, size: 18),
              hintText: 'Search resources, folders, file types...',
            ),
          ),
          const SizedBox(height: 16),

          // Folder Cards Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.folders.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: folderCols,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 132,
            ),
            itemBuilder: (context, index) {
              final f = state.folders[index];
              final selected = state.selectedFolderId == f.id;
              final accent = Color(f.colorValue);
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.borderLight,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  onTap: () => cubit.selectFolder(selected ? null : f.id),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                FolderVisuals.iconFor(f.iconName),
                                color: accent,
                                size: 19,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => _showCreateFolderDialog(
                                    context,
                                    existing: f,
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(2),
                                    child: Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () => cubit.deleteFolder(f.id),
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
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          f.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${state.countForFolder(f.id)} resources',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // Recent Resources Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Resources (${visibleItems.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (state.selectedFolderId != null)
                TextButton(
                  onPressed: () => cubit.selectFolder(null),
                  child: const Text('Show All'),
                ),
            ],
          ),
          const SizedBox(height: 12),

          if (visibleItems.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 44, horizontal: 20),
                child: Column(
                  children: [
                    Icon(
                      Icons.upload_file_outlined,
                      size: 42,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No resources saved yet',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Click "+ New Resource" to attach PDF, PPT, DOC, Excel, photos, or any file locally.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (state.isGridView)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleItems.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: resourceCols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 124,
              ),
              itemBuilder: (context, index) => _ResourceCard(
                item: visibleItems[index],
                onFavorite: () => cubit.toggleFavorite(visibleItems[index]),
                onDelete: () => cubit.deleteResource(visibleItems[index]),
              ),
            )
          else
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visibleItems.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = visibleItems[index];
                  return ListTile(
                    leading: _ExtBadge(ext: item.fileExtension),
                    title: Text(
                      item.fileName,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${item.fileExtension.toUpperCase()} • ${DateFormatters.formatFileSize(item.fileSizeBytes)} • ${DateFormatters.mediumDate(item.addedAt)}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => cubit.toggleFavorite(item),
                          icon: Icon(
                            item.isFavorite
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: item.isFavorite ? AppColors.warning : null,
                          ),
                        ),
                        IconButton(
                          onPressed: () => cubit.deleteResource(item),
                          icon: const Icon(Icons.delete_outline_rounded),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({
    required this.item,
    required this.onFavorite,
    required this.onDelete,
  });

  final ResourceItemModel item;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ExtBadge(ext: item.fileExtension),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.description != null &&
                          item.description!.isNotEmpty)
                        Text(
                          item.description!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: onFavorite,
                  child: Icon(
                    item.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 18,
                    color: item.isFavorite
                        ? AppColors.warning
                        : AppColors.textMutedLight,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${item.fileExtension.toUpperCase()} • ${DateFormatters.formatFileSize(item.fileSizeBytes)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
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
          ],
        ),
      ),
    );
  }
}

class _ExtBadge extends StatelessWidget {
  const _ExtBadge({required this.ext});

  final String ext;

  Color _color() {
    switch (ext) {
      case 'pdf':
        return AppColors.error;
      case 'ppt':
      case 'pptx':
      case 'key':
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
    final c = _color();
    final label = ext.toUpperCase();
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          label.length > 4 ? label.substring(0, 4) : label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: c,
          ),
        ),
      ),
    );
  }
}
