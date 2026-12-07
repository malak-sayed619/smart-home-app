import 'package:flutter/material.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/core/services/device_control_bridge.dart';
import 'package:smart_home_app/core/services/device_flyweight.dart';

/// Event payload emitted by [DeviceStateSubject] whenever a smart device
/// changes its power state.
class DeviceStateEvent {
  final String deviceId;
  final String deviceName;
  final String roomName;
  final bool previousState;
  final bool newState;
  final String protocol;
  final int ratedWatts;
  final DateTime timestamp;

  const DeviceStateEvent({
    required this.deviceId,
    required this.deviceName,
    required this.roomName,
    required this.previousState,
    required this.newState,
    required this.protocol,
    required this.ratedWatts,
    required this.timestamp,
  });

  String get stateLabel => newState ? 'ON' : 'OFF';
}

/// Observer Pattern — Observer interface implemented by monitoring,
/// notification, and security components.
abstract class DeviceStateObserver {
  void onDeviceStateChanged(DeviceStateEvent event);
}

/// Notification record produced by [MonitoringNotificationObserver].
class DeviceNotificationItem {
  final String title;
  final String detail;
  final IconData icon;
  final bool isWarning;
  final DateTime timestamp;

  const DeviceNotificationItem({
    required this.title,
    required this.detail,
    required this.icon,
    required this.isWarning,
    required this.timestamp,
  });
}

/// Concrete Observer that generates user notifications when devices change state
/// (respecting [AppState.pushAlerts]).
class MonitoringNotificationObserver implements DeviceStateObserver {
  final List<DeviceNotificationItem> _notifications = [];

  List<DeviceNotificationItem> get notifications =>
      List.unmodifiable(_notifications);

  @override
  void onDeviceStateChanged(DeviceStateEvent event) {
    if (!AppState.instance.pushAlerts) return;

    _notifications.insert(
      0,
      DeviceNotificationItem(
        title: '${event.deviceName} turned ${event.stateLabel}',
        detail:
            '${event.roomName} · ${event.protocol} · ${event.ratedWatts}W',
        icon: event.newState
            ? Icons.notifications_active_outlined
            : Icons.power_settings_new,
        isWarning: false,
        timestamp: event.timestamp,
      ),
    );
  }

  void clear() => _notifications.clear();
}

/// Concrete Observer that watches for security-sensitive device state changes
/// while the home security system is armed.
class SecurityAlertObserver implements DeviceStateObserver {
  final List<DeviceNotificationItem> _securityEvents = [];

  List<DeviceNotificationItem> get securityEvents =>
      List.unmodifiable(_securityEvents);

  @override
  void onDeviceStateChanged(DeviceStateEvent event) {
    if (!AppState.instance.securityArmed) return;

    final isDoorOrSecurityDevice =
        event.deviceId.toLowerCase().contains('door') ||
        event.deviceName.toLowerCase().contains('door');

    if (isDoorOrSecurityDevice && event.newState) {
      _securityEvents.insert(
        0,
        DeviceNotificationItem(
          title: 'Security Alert: ${event.deviceName} activated while Armed',
          detail: '${event.roomName} · Immediate check recommended',
          icon: Icons.shield_outlined,
          isWarning: true,
          timestamp: event.timestamp,
        ),
      );
    }
  }

  void clear() => _securityEvents.clear();
}

/// Concrete Observer that monitors device transitions and live wattage load.
class EnergyLoadObserver implements DeviceStateObserver {
  int _totalObservedTransitions = 0;
  int _lastReportedWatts = 0;

  int get totalObservedTransitions => _totalObservedTransitions;
  int get lastReportedWatts => _lastReportedWatts;

  @override
  void onDeviceStateChanged(DeviceStateEvent event) {
    _totalObservedTransitions += 1;
    _lastReportedWatts = DeviceManagementRegistry.totalActiveRoomWatts();
  }

  void reset() {
    _totalObservedTransitions = 0;
    _lastReportedWatts = DeviceManagementRegistry.totalActiveRoomWatts();
  }
}

/// Observer Pattern — Subject / Observable that tracks device state changes
/// and automatically notifies all registered [DeviceStateObserver] instances.
///
/// Connects to [AppState.instance] via `addListener` so [AppState] itself
/// remains completely unmodified.
class DeviceStateSubject {
  static final DeviceStateSubject shared = DeviceStateSubject._shared();

  final List<DeviceStateObserver> _observers = [];
  final Map<String, bool> _lastRoomStates = {};
  final Map<String, bool> _lastQuickStates = {};
  bool _initialized = false;

  /// Default concrete observers wired into the shared subject.
  final MonitoringNotificationObserver notificationObserver =
      MonitoringNotificationObserver();
  final SecurityAlertObserver securityObserver = SecurityAlertObserver();
  final EnergyLoadObserver energyObserver = EnergyLoadObserver();

  DeviceStateSubject() {
    _initialized = true;
  }

  DeviceStateSubject._shared() {
    registerObserver(notificationObserver);
    registerObserver(securityObserver);
    registerObserver(energyObserver);
  }

  /// Number of currently registered observers.
  int get observerCount => _observers.length;

  /// Registers [observer] if not already registered.
  void registerObserver(DeviceStateObserver observer) {
    if (!_observers.contains(observer)) {
      _observers.add(observer);
    }
  }

  /// Unregisters [observer] so it no longer receives state updates.
  void unregisterObserver(DeviceStateObserver observer) {
    _observers.remove(observer);
  }

  /// Notifies all registered observers about [event].
  void notifyObservers(DeviceStateEvent event) {
    for (final observer in List<DeviceStateObserver>.from(_observers)) {
      observer.onDeviceStateChanged(event);
    }
  }

  /// Attaches to [AppState.instance] once and records the initial device baseline.
  void ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    _captureSnapshot();
    energyObserver.reset();
    AppState.instance.addListener(_onAppStateChanged);
  }

  /// Resyncs baseline snapshots and clears built-in observer logs (for tests).
  void reset() {
    _captureSnapshot();
    notificationObserver.clear();
    securityObserver.clear();
    energyObserver.reset();
  }

  void _captureSnapshot() {
    final appState = AppState.instance;
    _lastRoomStates.clear();
    for (final room in appState.rooms) {
      for (final device in room.devices) {
        _lastRoomStates[device.id] = device.isOn;
      }
    }

    _lastQuickStates.clear();
    for (final title in const [
      'Main Light',
      'Thermostat',
      'AC Unit',
      'Front Door',
    ]) {
      _lastQuickStates[title] = appState.isQuickDeviceOn(title);
    }
  }

  void _onAppStateChanged() {
    final appState = AppState.instance;
    final impl = DeviceControlCoordinator.resolveImplementation();
    final now = DateTime.now();

    for (final room in appState.rooms) {
      for (final device in room.devices) {
        final previous = _lastRoomStates[device.id];
        if (previous != null && previous != device.isOn) {
          _lastRoomStates[device.id] = device.isOn;
          final flyweight = DeviceFlyweightFactory.forDevice(device);
          notifyObservers(
            DeviceStateEvent(
              deviceId: device.id,
              deviceName: device.name,
              roomName: room.name,
              previousState: previous,
              newState: device.isOn,
              protocol: impl.protocolName,
              ratedWatts: flyweight.ratedWatts,
              timestamp: now,
            ),
          );
        } else {
          _lastRoomStates[device.id] = device.isOn;
        }
      }
    }

    for (final title in const [
      'Main Light',
      'Thermostat',
      'AC Unit',
      'Front Door',
    ]) {
      final current = appState.isQuickDeviceOn(title);
      final previous = _lastQuickStates[title];
      if (previous != null && previous != current) {
        _lastQuickStates[title] = current;
        final flyweight = DeviceFlyweightFactory.forQuickDevice(title);
        notifyObservers(
          DeviceStateEvent(
            deviceId: 'quick_${title.toLowerCase().replaceAll(' ', '_')}',
            deviceName: title,
            roomName: 'Quick Access',
            previousState: previous,
            newState: current,
            protocol: impl.protocolName,
            ratedWatts: flyweight.ratedWatts,
            timestamp: now,
          ),
        );
      } else {
        _lastQuickStates[title] = current;
      }
    }
  }
}
