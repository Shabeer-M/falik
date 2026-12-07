import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/rules/order_rule.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:falik/features/checkout/domain/value_objects/promo_code.dart';

class PromoFormatRule implements OrderRule {
  const PromoFormatRule();

  @override
  List<RuleViolation> validate(Cart cart) {
    final code = cart.promo?.code;

    return [
      if (code != null && !PromoCode.isValidFormat(code))
        const RuleViolation(ViolationType.invalidPromoFormat),
    ];
  }
}
