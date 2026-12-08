import 'package:falik/features/checkout/domain/entities/order.dart';

/// One AED 10 item: delivery AED 15 and VAT AED 0.50.
Order orderOf() => Order(
  id: 'ORD-1',
  subtotalMinor: 1000,
  discountMinor: 0,
  deliveryFeeMinor: 1500,
  vatMinor: 50,
  totalMinor: 2550,
  placedAt: DateTime.utc(2026),
);
