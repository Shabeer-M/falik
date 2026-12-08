import 'package:equatable/equatable.dart';

class Order extends Equatable {
  const Order({
    required this.id,
    required this.totalMinor,
    required this.placedAt,
  });

  final String id;

  /// In minor units.
  final int totalMinor;
  final DateTime placedAt;

  @override
  List<Object?> get props => [id, totalMinor, placedAt];
}
