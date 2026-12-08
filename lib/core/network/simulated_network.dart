import '../result/exceptions.dart';
import 'mock_server_config.dart';

class SimulatedNetwork {
  const SimulatedNetwork(this._config);

  final MockServerConfig _config;

  MockScenario get scenario => _config.scenario;

  Future<void> call() async {
    await Future<void>.delayed(_config.latency);

    switch (_config.scenario) {
      case MockScenario.normal:
      case MockScenario.stockChanged:
        return;
      case MockScenario.timeout:
        throw const NetworkException('Request timed out');
      case MockScenario.serverError:
        throw const ServerException();
    }
  }
}
