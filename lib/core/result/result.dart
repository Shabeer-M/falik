import 'package:equatable/equatable.dart';

import 'failures.dart';

sealed class Result<T> extends Equatable {
  const Result();

  R fold<R>({
    required R Function(Failure failure) onFailure,
    required R Function(T data) onSuccess,
  }) => switch (this) {
    Success<T>(:final data) => onSuccess(data),
    Failed<T>(:final failure) => onFailure(failure),
  };
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;

  @override
  List<Object?> get props => [data];
}

final class Failed<T> extends Result<T> {
  const Failed(this.failure);
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
