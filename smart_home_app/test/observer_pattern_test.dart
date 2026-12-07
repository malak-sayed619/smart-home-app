import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/core/services/device_state_observer.dart';
import 'package:smart_home_app/features/bedroomscreen.dart';
import 'package:smart_home_app/features/homescreen.dart';
import 'package:smart_home_app/features/monitoring_alerts_screen.dart';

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

class _RecordingObserver implements DeviceStateObserver {
  final List<DeviceStateEvent> events = [];

  @override
  void onDeviceStateChanged(DeviceStateEvent event) {
    events.add(event);
  }
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _FakeHttpOverrides();
  });

  setUp(() {
    AppState.instance.reset();
    DeviceStateSubject.shared.ensureInitialized();
    DeviceStateSubject.shared.reset();
  });

  test('Subject registers, notifies, and unregisters observers', () {
    final subject = DeviceStateSubject();
    final observer = _RecordingObserver();

    subject.registerObserver(observer);
    expect(subject.observerCount, 1);

    final event = DeviceStateEvent(
      deviceId: 'bedroom_light',
      deviceName: 'Ceiling Light',
      roomName: 'Bedroom',
      previousState: false,
      newState: true,
      protocol: 'Zigbee Eco Mesh',
      ratedWatts: 12,
      timestamp: DateTime(2026),
    );

    subject.notifyObservers(event);
    expect(observer.events.length, 1);
    expect(observer.events.first.stateLabel, 'ON');

    subject.unregisterObserver(observer);
    expect(subject.observerCount, 0);

    subject.notifyObservers(event);
    expect(observer.events.length, 1);
  });

  test('AppState device change automatically notifies registered observers', () {
    final observer = _RecordingObserver();
    DeviceStateSubject.shared.registerObserver(observer);
    addTearDown(() => DeviceStateSubject.shared.unregisterObserver(observer));

    AppState.instance.setRoomDeviceState('bedroom', 'bedroom_light', true);

    expect(observer.events.length, 1);
    expect(observer.events.first.deviceId, 'bedroom_light');
    expect(observer.events.first.previousState, isFalse);
    expect(observer.events.first.newState, isTrue);

    expect(
      DeviceStateSubject.shared.notificationObserver.notifications.first.title,
      'Ceiling Light turned ON',
    );
    expect(
      DeviceStateSubject.shared.energyObserver.totalObservedTransitions,
      1,
    );
  });

  testWidgets(
    'Toggling light on BedroomScreen appears in MonitoringAlertsScreen via Observer',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: BedroomScreen()));
      await tester.pump();

      final firstSwitch = find.byType(Switch).first;
      await tester.ensureVisible(firstSwitch);
      await tester.pumpAndSettle();
      await tester.tap(firstSwitch);
      await tester.pumpAndSettle();

      await tester.pumpWidget(const MaterialApp(home: Homescreen()));
      await tester.pump();
      await tester.ensureVisible(find.text('Front Door'));
      await tester.tap(find.text('Front Door'));
      await tester.pump();

      await tester.pumpWidget(
        const MaterialApp(home: MonitoringAlertsScreen()),
      );
      await tester.pump();

      expect(find.text('DEVICE STATE NOTIFICATIONS'), findsOneWidget);
      expect(find.text('Ceiling Light turned ON'), findsOneWidget);
      expect(
        find.text('Security Alert: Front Door activated while Armed'),
        findsOneWidget,
      );

      final clearBtn = find.text('Clear');
      await tester.ensureVisible(clearBtn);
      await tester.tap(clearBtn);
      await tester.pumpAndSettle();

      expect(find.text('No recent device transitions'), findsOneWidget);
    },
  );
}
