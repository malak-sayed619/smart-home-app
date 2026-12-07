import 'package:flutter/material.dart';
import 'app_models.dart';

/// Component
abstract class SmartDeviceComponent {
  AppDeviceState get device;

  void turnOn();
  void turnOff();
}

/// Concrete Component
class BaseSmartDevice implements SmartDeviceComponent {
  @override
  final AppDeviceState device;

  BaseSmartDevice(this.device);

  @override
  void turnOn() {
    device.isOn = true;
  }

  @override
  void turnOff() {
    device.isOn = false;
  }
}

/// Base Decorator
abstract class DeviceDecorator implements SmartDeviceComponent {
  final SmartDeviceComponent wrappedDevice;

  DeviceDecorator(this.wrappedDevice);

  @override
  AppDeviceState get device => wrappedDevice.device;

  @override
  void turnOn() => wrappedDevice.turnOn();

  @override
  void turnOff() => wrappedDevice.turnOff();
}

/// RGB Decorator
class RGBDecorator extends DeviceDecorator {
  Color color = Colors.white;

  RGBDecorator(super.device);

  void changeColor(Color newColor) {
    color = newColor;
  }
}

/// Brightness Decorator
class BrightnessDecorator extends DeviceDecorator {
  int brightness = 100;

  BrightnessDecorator(super.device);

  void setBrightness(int level) {
    brightness = level.clamp(0, 100);
  }
}
