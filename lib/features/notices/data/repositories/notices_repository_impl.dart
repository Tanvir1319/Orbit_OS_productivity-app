import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/notice_entity.dart';
import '../../domain/repositories/notices_repository.dart';
import '../datasources/notices_local_datasource.dart';
import '../models/notice_model.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  const NoticesRepositoryImpl(this._localDataSource);

  final NoticesLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<NoticeEntity>>> getNotices() async {
    try {
      final list = await _localDataSource.getNotices();
      return Right(list.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, NoticeEntity>> saveNotice(NoticeEntity notice) async {
    try {
      final saved =
          await _localDataSource.saveNotice(NoticeModel.fromEntity(notice));
      return Right(saved.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteNotice(String id) async {
    try {
      await _localDataSource.deleteNotice(id);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, ({String name, String path})?>>
      pickAndSaveLocalAttachment() async {
    try {
      final picked = await _localDataSource.pickAndSaveLocalAttachment();
      return Right(picked);
    } on FileStorageException catch (e) {
      return Left(FileStorageFailure(e.message));
    }
  }
}
