import 'package:falik/core/result/result.dart';
import 'package:falik/core/usecase/usecase.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/repositories/checkout_repository.dart';

class ValidatePromo implements UseCase<Promo, String> {
  const ValidatePromo(this._repository);

  final CheckoutRepository _repository;

  @override
  Future<Result<Promo>> call(String code) => _repository.validatePromo(code);
}
