import 'package:equatable/equatable.dart';

class Order extends Equatable {
  const Order({
    required this.id,
    required this.subtotalMinor,
    required this.discountMinor,
    required this.deliveryFeeMinor,
    required this.vatMinor,
    required this.totalMinor,
    required this.placedAt,
  });

  final String id;

  // What the backend charged, in minor units:
  // total = subtotal - discount + delivery fee + VAT.
  final int subtotalMinor;
  final int discountMinor;
  final int deliveryFeeMinor;
  final int vatMinor;
  final int totalMinor;
  final DateTime placedAt;

  @override
  List<Object?> get props => [
    id,
    subtotalMinor,
    discountMinor,
    deliveryFeeMinor,
    vatMinor,
    totalMinor,
    placedAt,
  ];
}
