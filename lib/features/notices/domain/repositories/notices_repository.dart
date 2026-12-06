import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/notice_entity.dart';

abstract interface class NoticesRepository {
  Future<Either<Failure, List<NoticeEntity>>> getNotices();
  Future<Either<Failure, NoticeEntity>> saveNotice(NoticeEntity notice);
  Future<Either<Failure, Unit>> deleteNotice(String id);
  Future<Either<Failure, ({String name, String path})?>>
      pickAndSaveLocalAttachment();
}
