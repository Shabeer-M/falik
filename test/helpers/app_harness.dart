import 'package:falik/app.dart';
import 'package:falik/core/di/injection.dart';
import 'package:falik/core/network/mock_server_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<MockServerConfig> pumpApp(WidgetTester tester) async {
  await sl.reset();
  await configureDependencies();
  final config = sl<MockServerConfig>()..latency = Duration.zero;
  tester.view.physicalSize = const Size(412, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const App());
  await tester.pumpAndSettle();
  return config;
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}
