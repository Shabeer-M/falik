class NetworkException implements Exception {
  const NetworkException([this.message = 'Network error']);
  final String message;
}

class ServerException implements Exception {
  const ServerException({this.statusCode = 500});
  final int statusCode;
}
