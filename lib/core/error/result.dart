/// Sealed Result type for functional error handling.
///
/// Every operation in the app that can fail returns `Result<T>`.
/// Widgets/providers pattern-match using `.when()`.
///
/// Reference: error_handling.md §3.1
library;

sealed class Result<T> {
  const Result();
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(AppFailure failure) = Failure<T>;

  /// Pattern-match on success/failure
  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  }) {
    return switch (this) {
      Success<T>(data: final d) => success(d),
      Failure<T>(failure: final f) => failure(f),
    };
  }

  /// Map the success value
  Result<R> map<R>(R Function(T data) transform) {
    return when(
      success: (data) => Result.success(transform(data)),
      failure: (f) => Result.failure(f),
    );
  }

  /// Get value or null
  T? get valueOrNull => when(success: (d) => d, failure: (_) => null);

  /// Get failure or null
  AppFailure? get failureOrNull => when(success: (_) => null, failure: (f) => f);

  /// Whether this is a success
  bool get isSuccess => this is Success<T>;

  /// Whether this is a failure
  bool get isFailure => this is Failure<T>;
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Success<T> && data == other.data;

  @override
  int get hashCode => data.hashCode;

  @override
  String toString() => 'Success($data)';
}

final class Failure<T> extends Result<T> {
  final AppFailure failure;
  const Failure(this.failure);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Failure<T> && failure == other.failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Failure($failure)';
}

/// Base class for all typed application failures.
///
/// Every failure has a code, human-readable message, and
/// whether it's recoverable (show retry) or not (show go-back).
///
/// Reference: error_handling.md §3.2
abstract class AppFailure {
  const AppFailure();

  /// Machine-readable error code
  String get code;

  /// Whether the user can retry this operation
  bool get isRecoverable => true;

  /// Human-readable message (override per subclass)
  String get message;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}
