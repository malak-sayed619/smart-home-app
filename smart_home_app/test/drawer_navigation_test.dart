import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/core/auth/login.dart';
import 'package:smart_home_app/features/analytics.dart';
import 'package:smart_home_app/features/dashboardscreen.dart';
import 'package:smart_home_app/features/homescreen.dart';
import 'package:smart_home_app/features/monitoring_alerts_screen.dart';
import 'package:smart_home_app/features/setting.dart';
import 'package:smart_home_app/widgets/widgetdrawer.dart';

final Uint8List _transparentPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

class _FakeHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient();
}

class _FakeHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _FakeHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _transparentPng.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_transparentPng]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _FakeHttpOverrides();
  });

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(CustomDrawer), findsOneWidget);
  }

  testWidgets('Sidebar opens and navigates to every screen and Sign Out',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pump();

    await openDrawer(tester);
    await tester.tap(find.descendant(
      of: find.byType(CustomDrawer),
      matching: find.text('Home'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Homescreen), findsOneWidget);

    await openDrawer(tester);
    await tester.tap(find.descendant(
      of: find.byType(CustomDrawer),
      matching: find.text('Monitoring & Alerts'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(MonitoringAlertsScreen), findsOneWidget);

    await openDrawer(tester);
    await tester.tap(find.descendant(
      of: find.byType(CustomDrawer),
      matching: find.text('Stats'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(AnalyticsScreen), findsOneWidget);

    await openDrawer(tester);
    await tester.tap(find.descendant(
      of: find.byType(CustomDrawer),
      matching: find.text('Settings'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    await openDrawer(tester);
    await tester.tap(find.descendant(
      of: find.byType(CustomDrawer),
      matching: find.text('Dashboard'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);

    await openDrawer(tester);
    await tester.tap(find.descendant(
      of: find.byType(CustomDrawer),
      matching: find.text('Sign Out'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Login), findsOneWidget);
  });
}
