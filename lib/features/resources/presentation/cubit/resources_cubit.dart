import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/hive_boxes.dart';
import '../../data/models/resource_models.dart';

class ResourcesState extends Equatable {
  const ResourcesState({
    this.folders = const [],
    this.items = const [],
    this.selectedFolderId,
    this.searchQuery = '',
    this.isGridView = true,
  });

  final List<ResourceFolderModel> folders;
  final List<ResourceItemModel> items;
  final String? selectedFolderId;
  final String searchQuery;
  final bool isGridView;

  List<ResourceItemModel> get visibleItems {
    final q = searchQuery.trim().toLowerCase();
    return items.where((item) {
      final matchesFolder =
          selectedFolderId == null || item.folderId == selectedFolderId;
      final matchesQuery = q.isEmpty ||
          item.fileName.toLowerCase().contains(q) ||
          item.fileExtension.toLowerCase().contains(q);
      return matchesFolder && matchesQuery;
    }).toList();
  }

  int countForFolder(String folderId) =>
      items.where((i) => i.folderId == folderId).length;

  ResourcesState copyWith({
    List<ResourceFolderModel>? folders,
    List<ResourceItemModel>? items,
    String? selectedFolderId,
    bool clearFolder = false,
    String? searchQuery,
    bool? isGridView,
  }) {
    return ResourcesState(
      folders: folders ?? this.folders,
      items: items ?? this.items,
      selectedFolderId:
          clearFolder ? null : (selectedFolderId ?? this.selectedFolderId),
      searchQuery: searchQuery ?? this.searchQuery,
      isGridView: isGridView ?? this.isGridView,
    );
  }

  @override
  List<Object?> get props =>
      [folders, items, selectedFolderId, searchQuery, isGridView];
}

class ResourcesCubit extends Cubit<ResourcesState> {
  ResourcesCubit() : super(const ResourcesState());

  Box<ResourceFolderModel> get _foldersBox =>
      Hive.box<ResourceFolderModel>(HiveBoxes.resourceFoldersBox);
  Box<ResourceItemModel> get _itemsBox =>
      Hive.box<ResourceItemModel>(HiveBoxes.resourcesBox);

  Future<void> loadResources() async {
    if (_foldersBox.isEmpty) {
      final now = DateTime.now();
      final defaults = [
        ResourceFolderModel(
          id: 'course',
          name: 'Course Materials',
          colorValue: AppColors.primary.toARGB32(),
          updatedAt: now,
        ),
        ResourceFolderModel(
          id: 'research',
          name: 'Research & Reports',
          colorValue: AppColors.purple.toARGB32(),
          updatedAt: now,
        ),
        ResourceFolderModel(
          id: 'growth',
          name: 'Personal Growth',
          colorValue: AppColors.info.toARGB32(),
          updatedAt: now,
        ),
        ResourceFolderModel(
          id: 'projects',
          name: 'Work Projects',
          colorValue: AppColors.warning.toARGB32(),
          updatedAt: now,
        ),
        ResourceFolderModel(
          id: 'design',
          name: 'Design System',
          colorValue: AppColors.success.toARGB32(),
          updatedAt: now,
        ),
      ];
      for (final f in defaults) {
        await _foldersBox.put(f.id, f);
      }
    }

    final folders = _foldersBox.values.toList();
    final items = _itemsBox.values.toList()
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    emit(state.copyWith(folders: folders, items: items));
  }

  Future<void> saveFolder({
    String? id,
    required String name,
    required int colorValue,
    required String iconName,
  }) async {
    final folder = ResourceFolderModel(
      id: id ?? const Uuid().v4(),
      name: name,
      colorValue: colorValue,
      iconName: iconName,
      updatedAt: DateTime.now(),
    );
    await _foldersBox.put(folder.id, folder);
    await loadResources();
  }

  Future<void> deleteFolder(String folderId) async {
    if (state.selectedFolderId == folderId) {
      emit(state.copyWith(clearFolder: true));
    }
    await _foldersBox.delete(folderId);
    await loadResources();
  }

  void selectFolder(String? folderId) {
    emit(
      state.copyWith(
        selectedFolderId: folderId,
        clearFolder: folderId == null,
      ),
    );
  }

  void setSearch(String query) => emit(state.copyWith(searchQuery: query));

  void setGridView(bool grid) => emit(state.copyWith(isGridView: grid));

  /// Picks a file via FilePicker and returns its metadata without saving yet.
  Future<PlatformFile?> pickFileOnly() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty) return null;
    return files.first;
  }

  /// Saves a new resource (with optional local file copied to machine storage)
  /// under the chosen folder with custom title and description.
  Future<void> saveNewResource({
    required String title,
    String? description,
    required String folderId,
    PlatformFile? pickedFile,
  }) async {
    final id = const Uuid().v4();
    final ext = (pickedFile?.extension ?? 'note').toLowerCase();
    String savedPath = pickedFile?.path ?? pickedFile?.name ?? '';
    int fileSizeBytes = 0;

    if (pickedFile != null && !kIsWeb && pickedFile.path != null) {
      final docsDir = await getApplicationDocumentsDirectory();
      final targetDir = Directory(
        '${docsDir.path}${Platform.pathSeparator}orbit_resources${Platform.pathSeparator}$folderId',
      );
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }
      final destFile = File(
        '${targetDir.path}${Platform.pathSeparator}${id}_${pickedFile.name}',
      );
      await File(pickedFile.path!).copy(destFile.path);
      savedPath = destFile.path;
      fileSizeBytes = await destFile.length();
    }

    final item = ResourceItemModel(
      id: id,
      folderId: folderId,
      fileName: title.trim().isEmpty
          ? (pickedFile?.name ?? 'Untitled Resource')
          : title.trim(),
      fileExtension: ext,
      localFilePath: savedPath,
      fileSizeBytes: fileSizeBytes,
      addedAt: DateTime.now(),
      description:
          description != null && description.trim().isNotEmpty
              ? description.trim()
              : null,
    );
    await _itemsBox.put(item.id, item);
    await loadResources();
  }

  Future<void> toggleFavorite(ResourceItemModel item) async {
    await _itemsBox.put(item.id, item.copyWith(isFavorite: !item.isFavorite));
    await loadResources();
  }

  Future<void> deleteResource(ResourceItemModel item) async {
    if (!kIsWeb) {
      final f = File(item.localFilePath);
      if (await f.exists()) {
        await f.delete();
      }
    }
    await _itemsBox.delete(item.id);
    await loadResources();
  }
}
