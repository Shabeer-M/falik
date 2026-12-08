import 'package:falik/features/checkout/data/models/json_field.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';

class OrderResponseModel {
  const OrderResponseModel({
    required this.orderId,
    required this.subtotalMinor,
    required this.discountMinor,
    required this.deliveryFeeMinor,
    required this.vatMinor,
    required this.totalMinor,
    required this.placedAt,
  });

  factory OrderResponseModel.fromJson(Map<String, dynamic> json) =>
      OrderResponseModel(
        orderId: readField<String>(json, 'orderId'),
        subtotalMinor: readField<int>(json, 'subtotal_minor'),
        discountMinor: readField<int>(json, 'discount_minor'),
        deliveryFeeMinor: readField<int>(json, 'delivery_fee_minor'),
        vatMinor: readField<int>(json, 'vat_minor'),
        totalMinor: readField<int>(json, 'total_minor'),
        placedAt: DateTime.parse(readField<String>(json, 'placedAt')),
      );

  final String orderId;
  final int subtotalMinor;
  final int discountMinor;
  final int deliveryFeeMinor;
  final int vatMinor;
  final int totalMinor;
  final DateTime placedAt;

  Order toEntity() => Order(
    id: orderId,
    subtotalMinor: subtotalMinor,
    discountMinor: discountMinor,
    deliveryFeeMinor: deliveryFeeMinor,
    vatMinor: vatMinor,
    totalMinor: totalMinor,
    placedAt: placedAt,
  );
}
