import 'package:get_it/get_it.dart';

import '../network/mock_server_config.dart';
import '../network/simulated_network.dart';


final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  // Core
  sl
    ..registerLazySingleton<MockServerConfig>(MockServerConfig.new)
    ..registerLazySingleton<SimulatedNetwork>(() => SimulatedNetwork(sl()));

  // Features (added as they are built)
  // initProductsFeature(sl);
  // initCheckoutFeature(sl);
}