import 'package:flutter/material.dart';
import 'app_models.dart';
import 'automation_rule_builder.dart';
import 'devices_factory.dart';

/// Default initial values and factory-built collections for [AppState].
abstract final class AppStateData {
  static const String defaultUserName = 'Malak Sayed';
  static const String defaultUserEmail = 'malak@smarthome.io';
  static const String defaultUserRole = 'Owner';

  static const String defaultHomeName = "Malak's Smart Home";
  static const String defaultAddress = 'New Cairo, Egypt';
  static const String defaultWifiNetwork = 'HomeNet_5G';
  static const String defaultEnergyBudget = '60 kWh / month';
  static const String defaultEmergencyContact = '+20 100 000 0000';
  static const String defaultActiveMode = 'At Home';

  static const bool defaultSecurityArmed = true;
  static const bool defaultEnergySaver = true;
  static const bool defaultGuestWifi = false;
  static const bool defaultPushAlerts = true;
  static const bool defaultNightSiren = false;
  static const bool defaultDarkMode = false;
  static const bool defaultSoundEffects = true;
  static const bool defaultLocationEnabled = true;

  static const LightFactory _lightFactory = LightFactory();
  static const FanFactory _fanFactory = FanFactory();
  static const AirConditionerFactory _acFactory = AirConditionerFactory();
  static const OtherDeviceFactory _otherFactory = OtherDeviceFactory();

  /// Returns a fresh mutable map of default quick-access home devices.
  static Map<String, bool> createDefaultQuickDevices() => {
    'Main Light': false,
    'Thermostat': false,
    'AC Unit': false,
    'Front Door': false,
  };

  /// Returns a fresh list of default rooms with factory-created devices.
  static List<AppRoomState> createDefaultRooms() => [
    AppRoomState(
      id: 'bedroom',
      name: 'Bedroom',
      imageUrl:
          'https://images.unsplash.com/photo-1505693314120-0d443867891c?auto=format&fit=crop&w=800&q=60',
      temperature: '20°C',
      humidity: '55%',
      airQuality: 'Good',
      devices: [
        _lightFactory.createDevice(
          id: 'bedroom_light',
          name: 'Ceiling Light',
          isOn: false,
          onSubtitle: 'On · 80%',
        ),
        _fanFactory.createDevice(
          id: 'bedroom_fan',
          name: 'Ceiling Fan',
          isOn: true,
          onSubtitle: 'On',
        ),
        _acFactory.createDevice(
          id: 'bedroom_ac',
          name: 'AC Unit',
          isOn: true,
          onSubtitle: 'Cool · 20°C',
        ),
        _lightFactory.createDevice(
          id: 'bedroom_lamp',
          name: 'Bedside Lamp',
          icon: Icons.wb_sunny,
          isOn: false,
          onSubtitle: 'On · 40%',
        ),
      ],
    ),
    AppRoomState(
      id: 'living_room',
      name: 'Living Room',
      imageUrl:
          'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=60',
      temperature: '23°C',
      humidity: '48%',
      airQuality: 'Excellent',
      devices: [
        _otherFactory.createDevice(
          id: 'living_tv',
          name: 'Smart TV',
          icon: Icons.tv,
          isOn: true,
          onSubtitle: 'On · HDMI 1',
        ),
        _lightFactory.createDevice(
          id: 'living_chandelier',
          name: 'Main Chandelier',
          isOn: true,
          onSubtitle: 'On · 75%',
        ),
        _acFactory.createDevice(
          id: 'living_ac',
          name: 'AC Unit',
          isOn: true,
          onSubtitle: 'Cool · 23°C',
        ),
        _otherFactory.createDevice(
          id: 'living_soundbar',
          name: 'Soundbar',
          icon: Icons.speaker,
          isOn: false,
          onSubtitle: 'On · 45%',
        ),
        _fanFactory.createDevice(
          id: 'living_purifier',
          name: 'Air Purifier',
          isOn: true,
          onSubtitle: 'Auto Mode',
        ),
      ],
    ),
    AppRoomState(
      id: 'kitchen',
      name: 'Kitchen',
      imageUrl:
          'https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=800&q=60',
      temperature: '24°C',
      humidity: '45%',
      airQuality: 'Fresh',
      devices: [
        _otherFactory.createDevice(
          id: 'kitchen_fridge',
          name: 'Smart Fridge',
          icon: Icons.kitchen,
          isOn: true,
          onSubtitle: 'Cooling · 4°C',
        ),
        _otherFactory.createDevice(
          id: 'kitchen_coffee',
          name: 'Coffee Maker',
          icon: Icons.coffee_maker,
          isOn: false,
          onSubtitle: 'Brewing',
        ),
        _fanFactory.createDevice(
          id: 'kitchen_hood',
          name: 'Range Hood',
          isOn: true,
          onSubtitle: 'On · Medium',
        ),
      ],
    ),
  ];

  /// Returns a fresh list of default monitoring alerts.
  static List<AppAlertItem> createDefaultAlerts() => [
    AppAlertItem(
      id: 'a1',
      title: 'Front Door Motion Detected',
      source: 'Entrance Camera',
      timeAgo: '2 mins ago',
      severity: AppAlertSeverity.critical,
      icon: Icons.videocam_outlined,
    ),
    AppAlertItem(
      id: 'a2',
      title: 'High Kitchen Humidity (72%)',
      source: 'Kitchen Sensor',
      timeAgo: '14 mins ago',
      severity: AppAlertSeverity.warning,
      icon: Icons.water_drop_outlined,
    ),
    AppAlertItem(
      id: 'a3',
      title: 'AC Unit Power Spike',
      source: 'Bedroom',
      timeAgo: '42 mins ago',
      severity: AppAlertSeverity.warning,
      icon: Icons.bolt_outlined,
    ),
    AppAlertItem(
      id: 'a4',
      title: 'Living Room Window Closed',
      source: 'Living Room',
      timeAgo: '1 hr ago',
      severity: AppAlertSeverity.info,
      icon: Icons.sensor_window_outlined,
      resolved: true,
    ),
  ];

  /// Returns a fresh list of default live monitoring sensors.
  static List<AppSensorItem> createDefaultSensors() => [
    AppSensorItem(
      id: 's1',
      name: 'Entrance Camera',
      detail: 'HD stream · Motion tracking',
      icon: Icons.videocam_outlined,
      active: true,
    ),
    AppSensorItem(
      id: 's2',
      name: 'Smoke & Gas Detector',
      detail: 'Kitchen · 0 ppm normal',
      icon: Icons.local_fire_department_outlined,
      active: true,
    ),
    AppSensorItem(
      id: 's3',
      name: 'Window & Door Sensors',
      detail: 'Living Room & Bedroom',
      icon: Icons.sensor_door_outlined,
      active: true,
    ),
    AppSensorItem(
      id: 's4',
      name: 'Water Leak Sensor',
      detail: 'Kitchen sink · Dry',
      icon: Icons.water_damage_outlined,
      active: false,
    ),
  ];

  /// Returns default automation rules constructed via the Builder pattern.
  static List<AutomationRule> createDefaultAutomationRules() => [
    AutomationRuleDirector.buildEcoModeRule(),
    AutomationRuleDirector.buildSleepModeRule(),
    AutomationRuleDirector.buildAwayModeRule(),
    AutomationRuleDirector.buildSecurityNightSirenRule(),
  ];
}
