import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';

abstract interface class OrderRule {
  List<RuleViolation> validate(Cart cart);
}
