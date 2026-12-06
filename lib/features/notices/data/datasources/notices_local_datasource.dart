import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../../../core/error/exceptions.dart';
import '../models/notice_model.dart';

abstract interface class NoticesLocalDataSource {
  Future<List<NoticeModel>> getNotices();
  Future<NoticeModel> saveNotice(NoticeModel notice);
  Future<void> deleteNotice(String id);
  Future<({String name, String path})?> pickAndSaveLocalAttachment();
}

class NoticesLocalDataSourceImpl implements NoticesLocalDataSource {
  NoticesLocalDataSourceImpl(this._box);

  final Box<NoticeModel> _box;

  factory NoticesLocalDataSourceImpl.fromHive() {
    return NoticesLocalDataSourceImpl(
      Hive.box<NoticeModel>(HiveBoxes.noticesBox),
    );
  }

  @override
  Future<List<NoticeModel>> getNotices() async {
    try {
      final list = _box.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    } catch (e) {
      throw CacheException('Failed to read notices: $e');
    }
  }

  @override
  Future<NoticeModel> saveNotice(NoticeModel notice) async {
    try {
      await _box.put(notice.id, notice);
      return notice;
    } catch (e) {
      throw CacheException('Failed to save notice: $e');
    }
  }

  @override
  Future<void> deleteNotice(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw CacheException('Failed to delete notice: $e');
    }
  }

  @override
  Future<({String name, String path})?> pickAndSaveLocalAttachment() async {
    try {
      final files = await FilePicker.pickFiles(type: FileType.any);
      if (files.isEmpty) return null;

      final picked = files.first;
      String savedPath = picked.path ?? picked.name;

      if (!kIsWeb && picked.path != null) {
        final docsDir = await getApplicationDocumentsDirectory();
        final targetDir = Directory(
          '${docsDir.path}${Platform.pathSeparator}orbit_notice_attachments',
        );
        if (!await targetDir.exists()) {
          await targetDir.create(recursive: true);
        }
        final dest = File(
          '${targetDir.path}${Platform.pathSeparator}${const Uuid().v4()}_${picked.name}',
        );
        await File(picked.path!).copy(dest.path);
        savedPath = dest.path;
      }

      return (name: picked.name, path: savedPath);
    } catch (e) {
      throw FileStorageException('Failed to save notice attachment: $e');
    }
  }
}
