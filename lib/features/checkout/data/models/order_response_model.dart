import 'package:falik/features/checkout/data/models/json_field.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';

class OrderResponseModel {
  const OrderResponseModel({
    required this.orderId,
    required this.totalMinor,
    required this.placedAt,
  });

  factory OrderResponseModel.fromJson(Map<String, dynamic> json) =>
      OrderResponseModel(
        orderId: readField<String>(json, 'orderId'),
        totalMinor: readField<int>(json, 'total_minor'),
        placedAt: DateTime.parse(readField<String>(json, 'placedAt')),
      );

  final String orderId;
  final int totalMinor;
  final DateTime placedAt;

  Order toEntity() =>
      Order(id: orderId, totalMinor: totalMinor, placedAt: placedAt);
}
