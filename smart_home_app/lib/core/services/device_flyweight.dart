import 'package:smart_home_app/core/services/app_state.dart';

/// Flyweight Pattern — Flyweight interface representing intrinsic (shared)
/// configuration data for smart-home devices of the same type.
///
/// Extrinsic data (unique device id, name, room, and ON/OFF state) remains
/// outside the flyweight in [AppDeviceState] and [AppRoomState].
abstract class DeviceTypeFlyweight {
  const DeviceTypeFlyweight();

  /// Unique type identifier used as the flyweight cache key.
  String get typeKey;

  /// Functional device category shared across all devices of this type.
  String get category;

  /// Default communication protocol shared by this device type.
  String get protocol;

  /// Typical active power draw in watts.
  int get ratedWatts;

  /// Standby power consumption label.
  String get standbyProfile;

  /// Short UI badge summarizing shared intrinsic specs without duplicating state.
  String get compactBadgeLabel => '${ratedWatts}W · $protocol';

  /// Computes active power draw given extrinsic [isOn] state.
  int activeWatts({required bool isOn}) => isOn ? ratedWatts : 0;

  /// Formats a full status summary by combining intrinsic configuration
  /// with extrinsic device state.
  String describeDevice({
    required String deviceId,
    required String deviceName,
    required String roomName,
    required bool isOn,
  }) {
    final powerState = isOn ? 'ON (${ratedWatts}W)' : 'OFF ($standbyProfile)';
    return '[$deviceId] $deviceName in $roomName · $category · $powerState';
  }
}

/// Concrete Flyweight shared by all smart lighting devices.
class LightDeviceFlyweight extends DeviceTypeFlyweight {
  const LightDeviceFlyweight();

  @override
  String get typeKey => 'light';

  @override
  String get category => 'Lighting';

  @override
  String get protocol => 'Zigbee';

  @override
  int get ratedWatts => 12;

  @override
  String get standbyProfile => '0.5W standby';
}

/// Concrete Flyweight shared by all fan, purifier, and hood devices.
class FanDeviceFlyweight extends DeviceTypeFlyweight {
  const FanDeviceFlyweight();

  @override
  String get typeKey => 'fan';

  @override
  String get category => 'Ventilation';

  @override
  String get protocol => 'Wi-Fi';

  @override
  int get ratedWatts => 45;

  @override
  String get standbyProfile => '1W standby';
}

/// Concrete Flyweight shared by all air-conditioning and thermostat devices.
class AirConditionerFlyweight extends DeviceTypeFlyweight {
  const AirConditionerFlyweight();

  @override
  String get typeKey => 'ac';

  @override
  String get category => 'Climate';

  @override
  String get protocol => 'Matter';

  @override
  int get ratedWatts => 1200;

  @override
  String get standbyProfile => '2W standby';
}

/// Concrete Flyweight shared by general smart appliances (TV, Fridge, Lock, etc.).
class ApplianceDeviceFlyweight extends DeviceTypeFlyweight {
  const ApplianceDeviceFlyweight();

  @override
  String get typeKey => 'appliance';

  @override
  String get category => 'Appliance';

  @override
  String get protocol => 'Wi-Fi';

  @override
  int get ratedWatts => 150;

  @override
  String get standbyProfile => '1.5W standby';
}

/// Flyweight Factory — completely separate from [SmartDeviceFactory]
/// (Factory Method pattern in `devices_factory.dart`).
///
/// Reuses one cached [DeviceTypeFlyweight] instance per device type key
/// so devices of the same type share intrinsic metadata in memory.
abstract final class DeviceFlyweightFactory {
  static final Map<String, DeviceTypeFlyweight> _cache = {};

  /// Returns a shared [DeviceTypeFlyweight] for [typeKey], creating and
  /// caching it only on the first request.
  static DeviceTypeFlyweight getFlyweight(String typeKey) {
    final normalized = typeKey.trim().toLowerCase();
    return _cache.putIfAbsent(normalized, () {
      switch (normalized) {
        case 'light':
          return const LightDeviceFlyweight();
        case 'fan':
          return const FanDeviceFlyweight();
        case 'ac':
          return const AirConditionerFlyweight();
        default:
          return const ApplianceDeviceFlyweight();
      }
    });
  }

  /// Resolves and reuses the shared flyweight for an [AppDeviceState].
  static DeviceTypeFlyweight forDevice(AppDeviceState device) {
    return getFlyweight(_resolveTypeKey('${device.id} ${device.name}'));
  }

  /// Resolves and reuses the shared flyweight for a quick-access device title.
  static DeviceTypeFlyweight forQuickDevice(String title) {
    return getFlyweight(_resolveTypeKey(title));
  }

  static String _resolveTypeKey(String descriptor) {
    final lower = descriptor.toLowerCase();
    if (lower.contains('light') ||
        lower.contains('lamp') ||
        lower.contains('chandelier')) {
      return 'light';
    }
    if (lower.contains('fan') ||
        lower.contains('purifier') ||
        lower.contains('hood')) {
      return 'fan';
    }
    if (lower.contains('ac') || lower.contains('thermostat')) {
      return 'ac';
    }
    return 'appliance';
  }

  /// Number of unique flyweight instances currently cached in memory.
  static int get cachedTypeCount => _cache.length;

  /// Clears cached flyweights (intended for isolated unit tests).
  static void clearCache() => _cache.clear();
}

/// Pairs an extrinsic [AppDeviceState] with its shared [DeviceTypeFlyweight].
class ManagedDeviceEntry {
  final String roomId;
  final AppDeviceState device;
  final DeviceTypeFlyweight flyweight;

  const ManagedDeviceEntry({
    required this.roomId,
    required this.device,
    required this.flyweight,
  });

  int get currentWatts => flyweight.activeWatts(isOn: device.isOn);
}

/// Device Management helper that binds all rooms' devices to shared flyweights
/// without duplicating intrinsic device configuration per device.
abstract final class DeviceManagementRegistry {
  /// Returns all room devices paired with their shared [DeviceTypeFlyweight].
  static List<ManagedDeviceEntry> allManagedDevices() {
    final entries = <ManagedDeviceEntry>[];
    for (final room in AppState.instance.rooms) {
      for (final device in room.devices) {
        entries.add(
          ManagedDeviceEntry(
            roomId: room.id,
            device: device,
            flyweight: DeviceFlyweightFactory.forDevice(device),
          ),
        );
      }
    }
    return entries;
  }

  /// Computes total live power load (in watts) across all active room devices.
  static int totalActiveRoomWatts() {
    return allManagedDevices().fold(
      0,
      (sum, entry) => sum + entry.currentWatts,
    );
  }
}
