import 'package:fieldsync_pro/core/errors/failure.dart';

sealed class Result<T> {
  const Result();

  const factory Result.success(T value) = Success<T>;

  const factory Result.failure(Failure failure) = Failed<T>;

  bool get isSuccess => this is Success<T>;

  bool get isFailure => this is Failed<T>;

  T? get valueOrNull => switch (this) {
        Success<T>(value: final v) => v,
        Failed<T>() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        Failed<T>(failure: final f) => f,
      };

  R fold<R>(R Function(T value) onSuccess, R Function(Failure failure) onFailure) {
    return switch (this) {
      Success<T>(value: final v) => onSuccess(v),
      Failed<T>(failure: final f) => onFailure(f),
    };
  }

  Result<R> map<R>(R Function(T value) transform) {
    return switch (this) {
      Success<T>(value: final v) => Result<R>.success(transform(v)),
      Failed<T>(failure: final f) => Result<R>.failure(f),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failed<T> extends Result<T> {
  const Failed(this.failure);

  final Failure failure;
}
