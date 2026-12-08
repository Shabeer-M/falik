import 'package:falik/features/checkout/data/models/json_field.dart';
import 'package:falik/features/checkout/data/models/order_request_model.dart';
import 'package:falik/features/checkout/data/models/order_response_model.dart';
import 'package:falik/features/checkout/data/models/product_model.dart';
import 'package:falik/features/checkout/data/models/promo_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('readField returns the value or throws on a wrong type', () {
    expect(readField<int>({'n': 1}, 'n'), 1);
    expect(() => readField<int>({'n': '1'}, 'n'), throwsFormatException);
    expect(() => readField<int>({}, 'n'), throwsFormatException);
  });

  group('ProductModel', () {
    const json = {'id': 'a', 'name': 'A', 'price_minor': 100, 'stock': 2};

    test('reads the required fields and defaults the extras', () {
      final entity = ProductModel.fromJson(json).toEntity();

      expect(entity.unitPriceMinor, 100);
      expect(entity.stock, 2);
      expect(entity.description, '');
      expect(entity.thumbnailUrl, isNull);
      expect(entity.imageUrls, isEmpty);
    });

    test('reads description and photos', () {
      final entity = ProductModel.fromJson({
        ...json,
        'description': 'Nice',
        'thumbnail': 't.webp',
        'images': <dynamic>['1.webp', '2.webp'],
      }).toEntity();

      expect(entity.description, 'Nice');
      expect(entity.thumbnailUrl, 't.webp');
      expect(entity.imageUrls, ['1.webp', '2.webp']);
    });

    test('rejects a missing price', () {
      expect(
        () => ProductModel.fromJson({'id': 'a', 'name': 'A', 'stock': 1}),
        throwsFormatException,
      );
    });
  });

  test('PromoModel maps to a Promo', () {
    final promo = PromoModel.fromJson({'code': 'SAVE10', 'discountPercent': 10})
        .toEntity();

    expect(promo, save10);
  });

  test('OrderRequestModel sends ids, quantities and code, never prices', () {
    final request = OrderRequestModel.fromCart(
      cartOf([item('a', 2)], promo: save10),
    ).toJson();

    expect(request, {
      'items': [
        {'productId': 'a', 'quantity': 2},
      ],
      'promoCode': 'SAVE10',
    });
  });

  group('OrderResponseModel', () {
    test('maps to an Order', () {
      final order = OrderResponseModel.fromJson({
        'orderId': 'ORD-1',
        'subtotal_minor': 1000,
        'discount_minor': 100,
        'delivery_fee_minor': 1500,
        'vat_minor': 45,
        'total_minor': 2445,
        'placedAt': '2026-01-02T03:04:05.000Z',
      }).toEntity();

      expect(order.id, 'ORD-1');
      expect(
        [
          order.subtotalMinor,
          order.discountMinor,
          order.deliveryFeeMinor,
          order.vatMinor,
          order.totalMinor,
        ],
        [1000, 100, 1500, 45, 2445],
      );
      expect(order.placedAt, DateTime.utc(2026, 1, 2, 3, 4, 5));
    });

    test('rejects an unreadable date', () {
      expect(
        () => OrderResponseModel.fromJson({
          'orderId': 'ORD-1',
          'subtotal_minor': 1,
          'discount_minor': 0,
          'delivery_fee_minor': 0,
          'vat_minor': 0,
          'total_minor': 1,
          'placedAt': 'yesterday',
        }),
        throwsFormatException,
      );
    });
  });
}
