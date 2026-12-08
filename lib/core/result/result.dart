import 'package:equatable/equatable.dart';

import 'package:falik/core/result/failures.dart';

sealed class Result<T> extends Equatable {
  const Result();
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
