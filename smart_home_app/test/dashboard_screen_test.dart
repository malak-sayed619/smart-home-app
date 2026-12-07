import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/core/auth/login.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/features/dashboardscreen.dart';
import 'package:smart_home_app/features/homescreen.dart';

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

  setUp(() {
    AppState.instance.reset();
  });

  testWidgets('DashboardScreen displays and edits basic home data',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pump();

    expect(find.text('Home Dashboard'), findsOneWidget);
    expect(find.text("Malak's Smart Home"), findsOneWidget);
    expect(find.text('New Cairo, Egypt'), findsOneWidget);
    expect(find.text('Malak Sayed'), findsOneWidget);
    expect(find.text('HomeNet_5G'), findsOneWidget);
    expect(find.text('Mode: At Home'), findsOneWidget);
    expect(find.byIcon(Icons.dashboard), findsOneWidget);

    await tester.tap(find.text('Eco'));
    await tester.pump();
    expect(find.text('Mode: Eco'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit Home Info'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Home Info'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, "Malak's Smart Home"),
      'Green Residence',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Green Residence'), findsOneWidget);
  });

  testWidgets('Login navigates to DashboardScreen and bottom bar switches tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Login()));
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email'),
      'malak@smarthome.io',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      '123456',
    );

    final signInBtn = find.widgetWithText(ElevatedButton, 'Sign In');
    await tester.ensureVisible(signInBtn);
    await tester.tap(signInBtn);
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(Homescreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dashboard_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
