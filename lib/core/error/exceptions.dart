/// Exception thrown when local Hive persistence fails.
class CacheException implements Exception {
  const CacheException([this.message = 'Local storage operation failed.']);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}

/// Exception thrown when local file/attachment I/O fails.
class FileStorageException implements Exception {
  const FileStorageException([this.message = 'File storage operation failed.']);

  final String message;

  @override
  String toString() => 'FileStorageException: $message';
}
