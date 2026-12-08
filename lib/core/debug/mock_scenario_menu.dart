import 'package:falik/core/di/injection.dart';
import 'package:falik/core/network/mock_server_config.dart';
import 'package:flutter/material.dart';


class MockScenarioMenu extends StatelessWidget {
  const MockScenarioMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final config = sl<MockServerConfig>();

    return ValueListenableBuilder<MockScenario>(
      valueListenable: config.scenarioListenable,
      builder: (context, active, _) => PopupMenuButton<MockScenario>(
        tooltip: 'Simulate backend',
        icon: const Icon(Icons.science_outlined),
        initialValue: active,
        onSelected: (scenario) => config.scenario = scenario,
        itemBuilder: (_) => [
          for (final scenario in MockScenario.values)
            CheckedPopupMenuItem(
              value: scenario,
              checked: scenario == active,
              child: Text(switch (scenario) {
                MockScenario.normal => 'Normal',
                MockScenario.timeout => 'Timeout',
                MockScenario.serverError => 'Server error (500)',
                MockScenario.stockChanged => 'Stock changed since loading',
              }),
            ),
        ],
      ),
    );
  }
}
