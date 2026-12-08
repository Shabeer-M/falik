import 'package:flutter/foundation.dart';

enum MockScenario {
  normal,
  timeout,
  serverError,

  stockChanged,
}

class MockServerConfig {
  Duration latency = const Duration(milliseconds: 800);

  final ValueNotifier<MockScenario> scenarioListenable = ValueNotifier(
    MockScenario.normal,
  );

  MockScenario get scenario => scenarioListenable.value;
  set scenario(MockScenario value) => scenarioListenable.value = value;
}
