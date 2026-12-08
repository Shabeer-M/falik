abstract interface class CheckoutRemoteDataSource {
  Future<List<Map<String, dynamic>>> fetchProducts();

  Future<Map<String, dynamic>> validatePromo(String code);

  Future<Map<String, dynamic>> placeOrder(Map<String, dynamic> request);
}
