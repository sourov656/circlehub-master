import 'package:dartz/dartz.dart';

/// Domain-layer failure type.
///
/// Every repository method returns `Either<Failure, T>`:
/// - `Left(Failure(...))` on error
/// - `Right(data)` on success
class Failure {
  const Failure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'Failure($statusCode): $message';
}

/// Convenience typedef used throughout the domain layer.
typedef EitherF<T> = Either<Failure, T>;
