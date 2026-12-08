abstract interface class CheckoutRemoteDataSource {
  /// Returns `{'items': [...], 'has_more': bool}`.
  Future<Map<String, dynamic>> fetchProducts({
    required int offset,
    required int limit,
  });

  Future<Map<String, dynamic>> validatePromo(String code);

  Future<Map<String, dynamic>> placeOrder(Map<String, dynamic> request);
}
