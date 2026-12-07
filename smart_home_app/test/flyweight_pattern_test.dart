import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/core/services/device_flyweight.dart';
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

void main() {
  setUpAll(() {
    HttpOverrides.global = _FakeHttpOverrides();
  });

  setUp(() {
    AppState.instance.reset();
    DeviceFlyweightFactory.clearCache();
  });

  test('DeviceFlyweightFactory reuses shared flyweight objects across devices', () {
    final bedroom = AppState.instance.roomById('bedroom');
    final livingRoom = AppState.instance.roomById('living_room');

    final ceilingLight = bedroom.devices.firstWhere(
      (d) => d.id == 'bedroom_light',
    );
    final bedsideLamp = bedroom.devices.firstWhere(
      (d) => d.id == 'bedroom_lamp',
    );
    final livingChandelier = livingRoom.devices.firstWhere(
      (d) => d.id == 'living_chandelier',
    );

    final f1 = DeviceFlyweightFactory.forDevice(ceilingLight);
    final f2 = DeviceFlyweightFactory.forDevice(bedsideLamp);
    final f3 = DeviceFlyweightFactory.forDevice(livingChandelier);

    expect(identical(f1, f2), isTrue);
    expect(identical(f1, f3), isTrue);
    expect(f1.typeKey, 'light');
    expect(f1.ratedWatts, 12);

    // 12 total devices across 3 rooms only allocate at most 4 shared flyweights.
    final managed = DeviceManagementRegistry.allManagedDevices();
    expect(managed.length, 12);
    expect(DeviceFlyweightFactory.cachedTypeCount, 4);

    final bedroomAc = bedroom.devices.firstWhere((d) => d.id == 'bedroom_ac');
    final livingAc = livingRoom.devices.firstWhere((d) => d.id == 'living_ac');
    expect(
      identical(
        DeviceFlyweightFactory.forDevice(bedroomAc),
        DeviceFlyweightFactory.forDevice(livingAc),
      ),
      isTrue,
    );
  });

  test('Flyweight combines intrinsic config with extrinsic device state', () {
    final bedroom = AppState.instance.roomById('bedroom');
    final light = bedroom.devices.firstWhere((d) => d.id == 'bedroom_light');
    final flyweight = DeviceFlyweightFactory.forDevice(light);

    expect(flyweight.activeWatts(isOn: false), 0);
    expect(flyweight.activeWatts(isOn: true), 12);
    expect(
      flyweight.describeDevice(
        deviceId: light.id,
        deviceName: light.name,
        roomName: bedroom.name,
        isOn: false,
      ),
      '[bedroom_light] Ceiling Light in Bedroom · Lighting · OFF (0.5W standby)',
    );
  });

  testWidgets('BedroomScreen and Homescreen display shared Flyweight specs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: BedroomScreen()));
    await tester.pump();

    expect(find.text('12W · Zigbee'), findsNWidgets(2));
    expect(find.text('45W · Wi-Fi'), findsOneWidget);
    expect(find.text('1200W · Matter'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: Homescreen()));
    await tester.pump();

    expect(find.text('12W · Zigbee'), findsOneWidget);
    expect(find.text('1200W · Matter'), findsNWidgets(2));
    expect(find.text('150W · Wi-Fi'), findsOneWidget);
  });
}
