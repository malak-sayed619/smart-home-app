import 'package:flutter/material.dart';
import 'app_models.dart';

/// Abstract Creator for building smart-home devices.
abstract class SmartDeviceFactory {
  const SmartDeviceFactory();

  AppDeviceState createDevice({
    required String id,
    required String name,
    required bool isOn,
    IconData? icon,
    String? onSubtitle,
    String offSubtitle = 'Off',
  });
}

/// Creates light devices.
class LightFactory extends SmartDeviceFactory {
  const LightFactory();

  @override
  AppDeviceState createDevice({
    required String id,
    required String name,
    required bool isOn,
    IconData? icon,
    String? onSubtitle,
    String offSubtitle = 'Off',
  }) {
    return AppDeviceState(
      id: id,
      name: name,
      icon: icon ?? Icons.lightbulb,
      isOn: isOn,
      onSubtitle: onSubtitle ?? 'On',
      offSubtitle: offSubtitle,
    );
  }
}

/// Creates fan devices.
class FanFactory extends SmartDeviceFactory {
  const FanFactory();

  @override
  AppDeviceState createDevice({
    required String id,
    required String name,
    required bool isOn,
    IconData? icon,
    String? onSubtitle,
    String offSubtitle = 'Off',
  }) {
    return AppDeviceState(
      id: id,
      name: name,
      icon: icon ?? Icons.air,
      isOn: isOn,
      onSubtitle: onSubtitle ?? 'On',
      offSubtitle: offSubtitle,
    );
  }
}

/// Creates air conditioner devices.
class AirConditionerFactory extends SmartDeviceFactory {
  const AirConditionerFactory();

  @override
  AppDeviceState createDevice({
    required String id,
    required String name,
    required bool isOn,
    IconData? icon,
    String? onSubtitle,
    String offSubtitle = 'Off',
  }) {
    return AppDeviceState(
      id: id,
      name: name,
      icon: icon ?? Icons.thermostat,
      isOn: isOn,
      onSubtitle: onSubtitle ?? 'Cooling',
      offSubtitle: offSubtitle,
    );
  }
}

/// Creates other smart devices.
class OtherDeviceFactory extends SmartDeviceFactory {
  const OtherDeviceFactory();

  @override
  AppDeviceState createDevice({
    required String id,
    required String name,
    required bool isOn,
    IconData? icon,
    String? onSubtitle,
    String offSubtitle = 'Off',
  }) {
    return AppDeviceState(
      id: id,
      name: name,
      icon: icon ?? Icons.devices,
      isOn: isOn,
      onSubtitle: onSubtitle ?? 'On',
      offSubtitle: offSubtitle,
    );
  }
}
