import 'package:falik/core/network/mock_server_config.dart';
import 'package:falik/core/network/simulated_network.dart';
import 'package:falik/features/checkout/checkout_injection.dart';
import 'package:get_it/get_it.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl
    ..registerLazySingleton<MockServerConfig>(MockServerConfig.new)
    ..registerLazySingleton<SimulatedNetwork>(() => SimulatedNetwork(sl()));

  initCheckoutFeature(sl);
}
