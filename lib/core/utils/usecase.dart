import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../error/failures.dart';

/// Pure-Dart base contract for all domain use cases.
abstract interface class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// Parameter placeholder for use cases that require no input.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const [];
}
