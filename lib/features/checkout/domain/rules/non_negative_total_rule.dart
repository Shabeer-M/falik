import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/rules/order_rule.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';

class NonNegativeTotalRule implements OrderRule {
  const NonNegativeTotalRule();

  @override
  List<RuleViolation> validate(Cart cart) => [
    if (cart.totalMinor < 0) const RuleViolation(ViolationType.negativeTotal),
  ];
}
