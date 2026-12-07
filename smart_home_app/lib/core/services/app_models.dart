import 'package:flutter/material.dart';

/// Severity levels for monitoring alerts.
enum AppAlertSeverity { critical, warning, info }

/// Mutable state for a smart-home device belonging to a room.
class AppDeviceState {
  final String id;
  final String name;
  final IconData icon;
  final String onSubtitle;
  final String offSubtitle;
  bool isOn;

  AppDeviceState({
    required this.id,
    required this.name,
    required this.icon,
    required this.onSubtitle,
    this.offSubtitle = 'Off',
    required this.isOn,
  });
}

/// Mutable state for a home room and its devices.
class AppRoomState {
  final String id;
  final String name;
  final String imageUrl;
  final String temperature;
  final String humidity;
  final String airQuality;
  final List<AppDeviceState> devices;

  const AppRoomState({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.temperature,
    required this.humidity,
    required this.airQuality,
    required this.devices,
  });

  int get onCount => devices.where((d) => d.isOn).length;

  String get summary => '${devices.length} devices · $temperature';
}

/// Mutable state for a monitoring alert.
class AppAlertItem {
  final String id;
  final String title;
  final String source;
  final String timeAgo;
  final AppAlertSeverity severity;
  final IconData icon;
  bool resolved;

  AppAlertItem({
    required this.id,
    required this.title,
    required this.source,
    required this.timeAgo,
    required this.severity,
    required this.icon,
    this.resolved = false,
  });
}

/// Mutable state for a live monitoring sensor.
class AppSensorItem {
  final String id;
  final String name;
  final String detail;
  final IconData icon;
  bool active;

  AppSensorItem({
    required this.id,
    required this.name,
    required this.detail,
    required this.icon,
    required this.active,
  });
}

/// Result of an authentication operation.
class AuthActionResult {
  final bool success;
  final String? errorMessage;

  const AuthActionResult({required this.success, this.errorMessage});
}
