import 'package:falik/features/checkout/data/models/json_field.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';

class OrderResponseModel {
  const OrderResponseModel({
    required this.orderId,
    required this.total,
    required this.placedAt,
  });

  factory OrderResponseModel.fromJson(Map<String, dynamic> json) =>
      OrderResponseModel(
        orderId: readField<String>(json, 'orderId'),
        total: readField<int>(json, 'total'),
        placedAt: DateTime.parse(readField<String>(json, 'placedAt')),
      );

  final String orderId;
  final int total;
  final DateTime placedAt;

  Order toEntity() => Order(id: orderId, total: total, placedAt: placedAt);
}
