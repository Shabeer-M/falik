import '../../../../core/models/product_view_data.dart';

/// Display arithmetic for the static UI. Moves to the domain layer later.
class OrderTotals {
  const OrderTotals._({
    required this.subtotal,
    required this.discount,
    required this.delivery,
    required this.tax,
  });

  factory OrderTotals.of(List<BasketLine> lines, {int discountPercent = 0}) {
    final subtotal = lines.fold(0, (sum, line) => sum + line.total);
    final discount = (subtotal * discountPercent / 100).round();
    final payable = subtotal - discount;

    return OrderTotals._(
      subtotal: subtotal,
      discount: discount,
      delivery: payable == 0 || payable >= freeDeliveryFrom ? 0 : deliveryFee,
      tax: (payable * taxPercent / 100).round(),
    );
  }

  static const int freeDeliveryFrom = 5000;
  static const int deliveryFee = 49;
  static const int taxPercent = 5;

  final int subtotal;
  final int discount;
  final int delivery;
  final int tax;

  int get total => subtotal - discount + delivery + tax;
}
