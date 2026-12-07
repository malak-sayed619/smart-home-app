import 'package:smart_home_app/core/services/app_state.dart';

/// Bridge Pattern — Implementor interface decoupling device operations
/// from the device control abstraction hierarchy.
abstract class DeviceControlImplementation {
  const DeviceControlImplementation();

  /// Communication protocol used by this controller implementation.
  String get protocolName;

  /// Whether this implementation uses low-power eco throttling.
  bool get isLowPowerMode;

  /// Applies an ON/OFF command to a device inside a room.
  void applyRoomDevicePower({
    required String roomId,
    required String deviceId,
    required bool turnOn,
  });

  /// Applies an ON/OFF command to a quick-access dashboard/home device.
  void applyQuickDevicePower({
    required String title,
    required bool turnOn,
  });
}

/// Concrete Implementor for standard Wi-Fi 5GHz device control.
class WiFiDeviceControlImpl extends DeviceControlImplementation {
  const WiFiDeviceControlImpl();

  @override
  String get protocolName => 'Wi-Fi 5GHz';

  @override
  bool get isLowPowerMode => false;

  @override
  void applyRoomDevicePower({
    required String roomId,
    required String deviceId,
    required bool turnOn,
  }) {
    AppState.instance.setRoomDeviceState(roomId, deviceId, turnOn);
  }

  @override
  void applyQuickDevicePower({
    required String title,
    required bool turnOn,
  }) {
    final appState = AppState.instance;
    if (appState.isQuickDeviceOn(title) != turnOn) {
      appState.toggleQuickDevice(title);
    }
  }
}

/// Concrete Implementor for low-power Zigbee Eco Mesh device control.
class EcoZigbeeDeviceControlImpl extends DeviceControlImplementation {
  const EcoZigbeeDeviceControlImpl();

  @override
  String get protocolName => 'Zigbee Eco Mesh';

  @override
  bool get isLowPowerMode => true;

  @override
  void applyRoomDevicePower({
    required String roomId,
    required String deviceId,
    required bool turnOn,
  }) {
    AppState.instance.setRoomDeviceState(roomId, deviceId, turnOn);
  }

  @override
  void applyQuickDevicePower({
    required String title,
    required bool turnOn,
  }) {
    final appState = AppState.instance;
    if (appState.isQuickDeviceOn(title) != turnOn) {
      appState.toggleQuickDevice(title);
    }
  }
}

/// Bridge Pattern — Abstraction representing high-level smart device control.
///
/// Holds a reference to [DeviceControlImplementation] so device categories
/// and communication protocols can vary independently.
abstract class SmartDeviceBridge {
  DeviceControlImplementation implementation;

  SmartDeviceBridge({required this.implementation});

  /// Human-readable device label.
  String get deviceLabel;

  /// Current ON/OFF state of the controlled device.
  bool get isOn;

  /// Turns the device ON through the linked [implementation].
  void turnOn();

  /// Turns the device OFF through the linked [implementation].
  void turnOff();

  /// Sets the device power to [value] via [turnOn] or [turnOff].
  void setPower(bool value) {
    if (value) {
      turnOn();
    } else {
      turnOff();
    }
  }

  /// Toggles the device's current power state.
  void toggle() => setPower(!isOn);
}

/// Refined Abstraction for controlling a room-scoped [AppDeviceState].
class RoomDeviceBridge extends SmartDeviceBridge {
  final String roomId;
  final AppDeviceState device;

  RoomDeviceBridge({
    required this.roomId,
    required this.device,
    required super.implementation,
  });

  @override
  String get deviceLabel => device.name;

  @override
  bool get isOn => device.isOn;

  @override
  void turnOn() {
    implementation.applyRoomDevicePower(
      roomId: roomId,
      deviceId: device.id,
      turnOn: true,
    );
  }

  @override
  void turnOff() {
    implementation.applyRoomDevicePower(
      roomId: roomId,
      deviceId: device.id,
      turnOn: false,
    );
  }
}

/// Refined Abstraction specialized for smart lighting devices.
class LightDeviceBridge extends RoomDeviceBridge {
  LightDeviceBridge({
    required super.roomId,
    required super.device,
    required super.implementation,
  });

  bool get supportsDimming => true;
}

/// Refined Abstraction specialized for climate devices (AC & Fans).
class ClimateDeviceBridge extends RoomDeviceBridge {
  ClimateDeviceBridge({
    required super.roomId,
    required super.device,
    required super.implementation,
  });

  bool get supportsEcoThrottling => implementation.isLowPowerMode;
}

/// Refined Abstraction for controlling quick-access home devices.
class QuickDeviceBridge extends SmartDeviceBridge {
  final String title;

  QuickDeviceBridge({
    required this.title,
    required super.implementation,
  });

  @override
  String get deviceLabel => title;

  @override
  bool get isOn => AppState.instance.isQuickDeviceOn(title);

  @override
  void turnOn() {
    implementation.applyQuickDevicePower(title: title, turnOn: true);
  }

  @override
  void turnOff() {
    implementation.applyQuickDevicePower(title: title, turnOn: false);
  }
}

/// Selects the appropriate [DeviceControlImplementation] and [SmartDeviceBridge]
/// for active room and quick-access devices without altering [AppState].
abstract final class DeviceControlCoordinator {
  static const WiFiDeviceControlImpl wifiImpl = WiFiDeviceControlImpl();
  static const EcoZigbeeDeviceControlImpl ecoZigbeeImpl =
      EcoZigbeeDeviceControlImpl();

  /// Chooses the active controller implementation based on Energy Saver mode.
  static DeviceControlImplementation resolveImplementation({
    bool? energySaver,
  }) {
    final useEco = energySaver ?? AppState.instance.energySaver;
    return useEco ? ecoZigbeeImpl : wifiImpl;
  }

  /// Creates the matching [RoomDeviceBridge] connected to [implementation].
  static RoomDeviceBridge forRoomDevice({
    required String roomId,
    required AppDeviceState device,
    DeviceControlImplementation? implementation,
  }) {
    final impl = implementation ?? resolveImplementation();
    final lowerName = device.name.toLowerCase();
    final lowerId = device.id.toLowerCase();

    if (lowerName.contains('light') ||
        lowerName.contains('lamp') ||
        lowerName.contains('chandelier') ||
        lowerId.contains('light')) {
      return LightDeviceBridge(
        roomId: roomId,
        device: device,
        implementation: impl,
      );
    }

    if (lowerName.contains('ac') ||
        lowerName.contains('fan') ||
        lowerName.contains('purifier') ||
        lowerName.contains('hood')) {
      return ClimateDeviceBridge(
        roomId: roomId,
        device: device,
        implementation: impl,
      );
    }

    return RoomDeviceBridge(
      roomId: roomId,
      device: device,
      implementation: impl,
    );
  }

  /// Creates a [QuickDeviceBridge] for quick-access devices on [Homescreen].
  static QuickDeviceBridge forQuickDevice({
    required String title,
    DeviceControlImplementation? implementation,
  }) {
    return QuickDeviceBridge(
      title: title,
      implementation: implementation ?? resolveImplementation(),
    );
  }
}
