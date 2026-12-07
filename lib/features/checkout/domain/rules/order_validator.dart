import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/rules/order_rule.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';

class OrderValidator {
  const OrderValidator(this._rules);

  final List<OrderRule> _rules;

  List<RuleViolation> validate(Cart cart) => [
    for (final rule in _rules) ...rule.validate(cart),
  ];

  bool isValid(Cart cart) => validate(cart).isEmpty;
}
