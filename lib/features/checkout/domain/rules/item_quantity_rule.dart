import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/domain/rules/order_rule.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';

class ItemQuantityRule implements OrderRule {
  const ItemQuantityRule({required this.min, required this.max});

  final int min;
  final int max;

  @override
  List<RuleViolation> validate(Cart cart) {
    final totals = <String, int>{};
    final tooFew = <String>{};
    for (final item in cart.items) {
      final id = item.product.id;
      totals[id] = (totals[id] ?? 0) + item.quantity;
      if (item.quantity < min) tooFew.add(id);
    }

    return [
      for (final MapEntry(key: id, value: quantity) in totals.entries)
        if (tooFew.contains(id) || quantity > max)
          RuleViolation(ViolationType.quantityOutOfRange, productId: id),
    ];
  }
}
