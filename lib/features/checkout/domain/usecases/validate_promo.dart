import 'package:falik/core/result/result.dart';
import 'package:falik/core/usecase/usecase.dart';
import 'package:falik/features/checkout/domain/entities/promo.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:falik/features/checkout/domain/value_objects/promo_code.dart';

class ValidatePromo implements UseCase<Promo, String> {
  const ValidatePromo(this._repository);

  final CheckoutRepository _repository;

  @override
  Future<Result<Promo>> call(String code) async {
    if (!PromoCode.isValidFormat(code)) {
      return const Failed(
        ValidationFailure([RuleViolation(ViolationType.invalidPromoFormat)]),
      );
    }
    return _repository.validatePromo(code);
  }
}
