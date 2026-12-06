import 'package:equatable/equatable.dart';

/// Base class for all domain-level failures (pure Dart, zero Flutter imports).
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Failure representing a local Hive database error.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Failed to access local storage.']);
}

/// Failure representing a local file attachment read/write error.
class FileStorageFailure extends Failure {
  const FileStorageFailure([super.message = 'Failed to manage local file.']);
}

/// Failure representing invalid user input or domain validation error.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
