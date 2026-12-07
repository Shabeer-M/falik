enum MockScenario { normal, timeout, serverError }

class MockServerConfig {
  Duration latency = const Duration(milliseconds: 800);
  MockScenario scenario = MockScenario.normal;
}
