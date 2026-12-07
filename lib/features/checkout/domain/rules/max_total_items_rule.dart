import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/rules/order_rule.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';

class MaxTotalItemsRule implements OrderRule {
  const MaxTotalItemsRule({required this.max});

  final int max;

  @override
  List<RuleViolation> validate(Cart cart) => [
    if (cart.totalQuantity > max)
      const RuleViolation(ViolationType.totalItemsExceeded),
  ];
}
