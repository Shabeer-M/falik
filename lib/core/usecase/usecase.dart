import 'package:falik/core/result/result.dart';

abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}
