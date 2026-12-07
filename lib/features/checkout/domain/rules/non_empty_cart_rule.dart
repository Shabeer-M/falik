import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/rules/order_rule.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';

class NonEmptyCartRule implements OrderRule {
  const NonEmptyCartRule();

  @override
  List<RuleViolation> validate(Cart cart) => [
    if (cart.isEmpty) const RuleViolation(ViolationType.emptyCart),
  ];
}
