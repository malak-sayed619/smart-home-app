import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/features/bedroomscreen.dart';
import 'package:smart_home_app/features/homescreen.dart';
import 'package:smart_home_app/features/kitchenscreen.dart';
import 'package:smart_home_app/features/livingroomscreen.dart';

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

  testWidgets('Bedroom and Living Room screens show different info and images',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: BedroomScreen()));
    await tester.pump();
    final bedroomImage = tester.widget<Image>(find.byType(Image).first);
    final bedroomUrl = (bedroomImage.image as NetworkImage).url;
    expect(find.text('Bedroom'), findsOneWidget);
    expect(find.text('4 devices · 20°C'), findsOneWidget);
    expect(find.text('Bedside Lamp'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: LivingRoomScreen()));
    await tester.pump();
    final livingRoomImage = tester.widget<Image>(find.byType(Image).first);
    final livingRoomUrl = (livingRoomImage.image as NetworkImage).url;

    expect(livingRoomUrl, isNot(equals(bedroomUrl)));
    expect(find.text('Living Room'), findsOneWidget);
    expect(find.text('5 devices · 23°C'), findsOneWidget);
    expect(find.text('23°C'), findsOneWidget);
    expect(find.text('48%'), findsOneWidget);
    expect(find.text('Excellent'), findsOneWidget);
    expect(find.text('Smart TV'), findsOneWidget);
    expect(find.text('Bedside Lamp'), findsNothing);
  });

  testWidgets('Tapping Living Room on Homescreen opens LivingRoomScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Homescreen()));
    await tester.pump();

    await tester.tap(find.text('Living Room'));
    await tester.pumpAndSettle();

    expect(find.byType(LivingRoomScreen), findsOneWidget);
    expect(find.text('5 devices · 23°C'), findsOneWidget);
    expect(find.text('Smart TV'), findsOneWidget);
  });

  testWidgets('Kitchen screen shows kitchen info and distinct image',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: BedroomScreen()));
    await tester.pump();
    final bedroomUrl =
        (tester.widget<Image>(find.byType(Image).first).image as NetworkImage)
            .url;

    await tester.pumpWidget(const MaterialApp(home: LivingRoomScreen()));
    await tester.pump();
    final livingRoomUrl =
        (tester.widget<Image>(find.byType(Image).first).image as NetworkImage)
            .url;

    await tester.pumpWidget(const MaterialApp(home: KitchenScreen()));
    await tester.pump();
    final kitchenUrl =
        (tester.widget<Image>(find.byType(Image).first).image as NetworkImage)
            .url;

    expect(kitchenUrl, isNot(equals(bedroomUrl)));
    expect(kitchenUrl, isNot(equals(livingRoomUrl)));
    expect(find.text('Kitchen'), findsOneWidget);
    expect(find.text('3 devices · 24°C'), findsOneWidget);
    expect(find.text('24°C'), findsOneWidget);
    expect(find.text('45%'), findsOneWidget);
    expect(find.text('Fresh'), findsOneWidget);
    expect(find.text('Smart Fridge'), findsOneWidget);
    expect(find.text('Coffee Maker'), findsOneWidget);
    expect(find.text('Range Hood'), findsOneWidget);
  });

  testWidgets('Tapping Kitchen on Homescreen opens KitchenScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Homescreen()));
    await tester.pump();

    await tester.ensureVisible(find.text('Kitchen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kitchen'));
    await tester.pumpAndSettle();

    expect(find.byType(KitchenScreen), findsOneWidget);
    expect(find.text('3 devices · 24°C'), findsOneWidget);
    expect(find.text('Smart Fridge'), findsOneWidget);
  });
}
