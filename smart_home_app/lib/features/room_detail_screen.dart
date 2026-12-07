import 'package:flutter/material.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/core/services/device_control_bridge.dart';
import 'package:smart_home_app/core/services/device_decorator.dart';
import 'package:smart_home_app/core/services/device_flyweight.dart';
import 'package:smart_home_app/core/services/device_state_observer.dart';

class RoomDetailScreen extends StatefulWidget {
  final String roomId;

  const RoomDetailScreen({super.key, required this.roomId});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final Map<String, BrightnessDecorator> _decorators = {};

  @override
  void initState() {
    super.initState();
    DeviceStateSubject.shared.ensureInitialized();
  }

  BrightnessDecorator getDecorator(AppDeviceState device) {
    if (!_decorators.containsKey(device.id)) {
      final baseDevice = BaseSmartDevice(device);

      final rgbDecorator = RGBDecorator(baseDevice);

      final brightnessDecorator = BrightnessDecorator(rgbDecorator);

      _decorators[device.id] = brightnessDecorator;
    }

    return _decorators[device.id]!;
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;

    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final room = appState.roomById(widget.roomId);

        return Scaffold(
          appBar: AppBar(title: Text(room.name)),

          body: ListView(
            padding: const EdgeInsets.all(16),

            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  room.imageUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Icon(Icons.meeting_room, size: 48),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Text(room.summary, style: const TextStyle(color: Colors.grey)),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _RoomStatItem(
                      icon: Icons.thermostat,
                      iconColor: Colors.red,
                      value: room.temperature,
                      label: 'Temperature',
                    ),

                    _RoomStatItem(
                      icon: Icons.water_drop,
                      iconColor: Colors.cyan,
                      value: room.humidity,
                      label: 'Humidity',
                    ),

                    _RoomStatItem(
                      icon: Icons.air,
                      iconColor: Colors.blueGrey,
                      value: room.airQuality,
                      label: 'Air Quality',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Devices',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,

                children: room.devices.map((device) {
                  final isLight = device.name.toLowerCase().contains('light');

                  final decorator = isLight ? getDecorator(device) : null;
                  final flyweight = DeviceFlyweightFactory.forDevice(device);
                  final deviceBridge = DeviceControlCoordinator.forRoomDevice(
                    roomId: room.id,
                    device: device,
                  );

                  return _RoomDeviceCard(
                    device: device,
                    decorator: decorator,
                    flyweight: flyweight,

                    onChanged: (value) {
                      deviceBridge.setPower(value);
                    },

                    onSettingsChanged: () {
                      setState(() {});
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RoomStatItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _RoomStatItem({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label),
      ],
    );
  }
}

class _RoomDeviceCard extends StatelessWidget {
  final AppDeviceState device;
  final BrightnessDecorator? decorator;
  final DeviceTypeFlyweight flyweight;
  final ValueChanged<bool> onChanged;
  final VoidCallback onSettingsChanged;

  const _RoomDeviceCard({
    required this.device,
    required this.decorator,
    required this.flyweight,
    required this.onChanged,
    required this.onSettingsChanged,
  });

  void showLightSettings(BuildContext context) {
    if (decorator == null) return;

    final rgb = decorator!.wrappedDevice as RGBDecorator;

    showDialog(
      context: context,

      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Light Settings'),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Choose Light Color'),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 12,
                    children:
                        [
                          Colors.white,
                          Colors.red,
                          Colors.blue,
                          Colors.green,
                          Colors.yellow,
                          Colors.purple,
                        ].map((color) {
                          return GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                rgb.changeColor(color);
                              });

                              onSettingsChanged();
                            },

                            child: CircleAvatar(
                              backgroundColor: color,
                              radius: 18,
                              child: rgb.color == color
                                  ? const Icon(Icons.check, color: Colors.black)
                                  : null,
                            ),
                          );
                        }).toList(),
                  ),

                  const SizedBox(height: 24),

                  const Text('Brightness'),

                  Slider(
                    value: decorator!.brightness.toDouble(),
                    min: 0,
                    max: 100,

                    label: '${decorator!.brightness}%',

                    onChanged: (value) {
                      setDialogState(() {
                        decorator!.setBrightness(value.round());
                      });

                      onSettingsChanged();
                    },
                  ),

                  Text('${decorator!.brightness}%'),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOn = device.isOn;

    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: isOn ? Colors.green[800] : Colors.white,
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(device.icon, color: isOn ? Colors.white : Colors.black),
              Text(
                flyweight.compactBadgeLabel,
                style: TextStyle(
                  fontSize: 10,
                  color: isOn ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ],
          ),

          const Spacer(),

          Text(
            device.name,
            style: TextStyle(
              color: isOn ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            isOn ? device.onSubtitle : device.offSubtitle,
            style: TextStyle(color: isOn ? Colors.white70 : Colors.grey),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Switch(value: isOn, onChanged: onChanged),

              if (decorator != null)
                IconButton(
                  onPressed: () => showLightSettings(context),
                  icon: Icon(
                    Icons.tune,
                    color: isOn ? Colors.white : Colors.black,
                  ),
                  tooltip: 'Light Settings',
                ),
            ],
          ),
        ],
      ),
    );
  }
}
