import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/core/auth/login.dart';
import 'package:smart_home_app/core/auth/register.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/features/bedroomscreen.dart';
import 'package:smart_home_app/features/dashboardscreen.dart';
import 'package:smart_home_app/features/homescreen.dart';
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

  setUp(() {
    AppState.instance.reset();
  });

  testWidgets('Register updates user and home info across all screens',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Register()));
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your full name'),
      'Nour Hassan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email'),
      'nour@home.io',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a password'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm your password'),
      'secret123',
    );

    final termsCheckbox = find.byType(CheckboxListTile);
    await tester.ensureVisible(termsCheckbox);
    await tester.tap(termsCheckbox);
    await tester.pump();

    final createBtn = find.widgetWithText(ElevatedButton, 'Create Account');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text("Nour's Smart Home"), findsOneWidget);
    expect(find.text('Nour Hassan'), findsOneWidget);
    expect(find.text('NH'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(Homescreen), findsOneWidget);
    expect(find.text('Good Evening Nour'), findsOneWidget);
    expect(find.text("Nour's Smart Home"), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(CustomDrawer), findsOneWidget);
    expect(find.text('nour@home.io'), findsOneWidget);

    await tester.tap(find.descendant(
      of: find.byType(CustomDrawer),
      matching: find.text('Settings'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Nour Hassan'), findsNWidgets(3));
    expect(find.text('nour@home.io'), findsOneWidget);
    expect(find.text('12 devices paired · 8 on'), findsOneWidget);

    final signOutTile = find.text('Sign Out');
    await tester.ensureVisible(signOutTile);
    await tester.tap(signOutTile);
    await tester.pumpAndSettle();
    expect(find.byType(Login), findsOneWidget);
  });

  testWidgets('Editing Dashboard info and room devices syncs app-wide',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pump();

    await tester.tap(find.byTooltip('Edit Home Info'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, "Malak's Smart Home"),
      'Sunset Villa',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Malak Sayed'),
      'Omar Adel',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'HomeNet_5G'),
      'VillaNet_6G',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Sunset Villa'), findsOneWidget);
    expect(find.text('Omar Adel'), findsOneWidget);
    expect(find.text('VillaNet_6G'), findsOneWidget);
    expect(find.text('8/12 Devices On'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Good Evening Omar'), findsOneWidget);
    expect(find.text('4 Devices · 2 On'), findsOneWidget);

    await tester.tap(find.text('Bedroom'));
    await tester.pumpAndSettle();
    expect(find.byType(BedroomScreen), findsOneWidget);

    final firstSwitch = find.byType(Switch).first;
    await tester.ensureVisible(firstSwitch);
    await tester.pumpAndSettle();
    await tester.tap(firstSwitch);
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('4 Devices · 3 On'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dashboard_outlined));
    await tester.pumpAndSettle();
    expect(find.text('9/12 Devices On'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('VillaNet_6G'), findsOneWidget);
    expect(find.text('12 devices paired · 9 on'), findsOneWidget);
  });
}
