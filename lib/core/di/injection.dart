import 'package:falik/features/checkout/checkout_injection.dart';
import 'package:get_it/get_it.dart';

import '../network/mock_server_config.dart';
import '../network/simulated_network.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl
    ..registerLazySingleton<MockServerConfig>(MockServerConfig.new)
    ..registerLazySingleton<SimulatedNetwork>(() => SimulatedNetwork(sl()));

  // Features
  initCheckoutFeature(sl);
}
