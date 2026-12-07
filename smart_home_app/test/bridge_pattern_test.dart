import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/core/services/device_control_bridge.dart';
import 'package:smart_home_app/features/bedroomscreen.dart';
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

class _SpyDeviceControlImpl extends DeviceControlImplementation {
  int roomCalls = 0;
  int quickCalls = 0;
  bool? lastTurnOn;

  @override
  String get protocolName => 'SpyProtocol';

  @override
  bool get isLowPowerMode => false;

  @override
  void applyRoomDevicePower({
    required String roomId,
    required String deviceId,
    required bool turnOn,
  }) {
    roomCalls += 1;
    lastTurnOn = turnOn;
    AppState.instance.setRoomDeviceState(roomId, deviceId, turnOn);
  }

  @override
  void applyQuickDevicePower({required String title, required bool turnOn}) {
    quickCalls += 1;
    lastTurnOn = turnOn;
    if (AppState.instance.isQuickDeviceOn(title) != turnOn) {
      AppState.instance.toggleQuickDevice(title);
    }
  }
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _FakeHttpOverrides();
  });

  setUp(() {
    AppState.instance.reset();
  });

  test('Bridge decouples abstraction from implementation and switches impls', () {
    final bedroom = AppState.instance.roomById('bedroom');
    final light = bedroom.devices.firstWhere((d) => d.id == 'bedroom_light');
    final spyImpl = _SpyDeviceControlImpl();

    final bridge = DeviceControlCoordinator.forRoomDevice(
      roomId: 'bedroom',
      device: light,
      implementation: spyImpl,
    );

    expect(bridge, isA<LightDeviceBridge>());
    expect(light.isOn, isFalse);

    bridge.turnOn();
    expect(light.isOn, isTrue);
    expect(spyImpl.roomCalls, 1);
    expect(spyImpl.lastTurnOn, isTrue);

    // Swap implementation at runtime without recreating the abstraction.
    bridge.implementation = const EcoZigbeeDeviceControlImpl();
    expect(bridge.implementation.protocolName, 'Zigbee Eco Mesh');
    expect(bridge.implementation.isLowPowerMode, isTrue);

    bridge.turnOff();
    expect(light.isOn, isFalse);
    expect(spyImpl.roomCalls, 1);
  });

  test('QuickDeviceBridge controls quick devices idempotently', () {
    final appState = AppState.instance;
    final quickBridge = DeviceControlCoordinator.forQuickDevice(
      title: 'Main Light',
    );

    expect(quickBridge.isOn, isFalse);
    quickBridge.turnOn();
    expect(appState.isQuickDeviceOn('Main Light'), isTrue);
    quickBridge.turnOn();
    expect(appState.isQuickDeviceOn('Main Light'), isTrue);
    quickBridge.turnOff();
    expect(appState.isQuickDeviceOn('Main Light'), isFalse);
  });

  testWidgets('RoomDetailScreen and Homescreen toggle devices via Bridge', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: BedroomScreen()));
    await tester.pump();

    final firstSwitch = find.byType(Switch).first;
    await tester.ensureVisible(firstSwitch);
    await tester.pumpAndSettle();
    await tester.tap(firstSwitch);
    await tester.pumpAndSettle();

    final light = AppState.instance
        .roomById('bedroom')
        .devices
        .firstWhere((d) => d.id == 'bedroom_light');
    expect(light.isOn, isTrue);

    await tester.pumpWidget(const MaterialApp(home: Homescreen()));
    await tester.pump();
    await tester.ensureVisible(find.text('Main Light'));
    await tester.tap(find.text('Main Light'));
    await tester.pump();

    expect(AppState.instance.isQuickDeviceOn('Main Light'), isTrue);
  });
}
