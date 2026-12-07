import 'package:flutter/material.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/core/services/device_control_bridge.dart';
import 'package:smart_home_app/core/services/device_flyweight.dart';
import 'package:smart_home_app/core/services/device_state_observer.dart';
import 'package:smart_home_app/features/bedroomscreen.dart';
import 'package:smart_home_app/features/kitchenscreen.dart';
import 'package:smart_home_app/features/livingroomscreen.dart';
import 'package:smart_home_app/features/setting.dart';
import 'package:smart_home_app/widgets/appbarbottom.dart';
import 'package:smart_home_app/widgets/widgetdrawer.dart';

class Homescreen extends StatelessWidget {
  const Homescreen({super.key});

  void _toggleQuickDeviceViaBridge(String title) {
    DeviceControlCoordinator.forQuickDevice(title: title).toggle();
  }

  @override
  Widget build(BuildContext context) {
    DeviceStateSubject.shared.ensureInitialized();
    final appState = AppState.instance;
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final bedroom = appState.roomById('bedroom');
        final livingRoom = appState.roomById('living_room');
        final kitchen = appState.roomById('kitchen');

        return Scaffold(
          appBar: AppBar(
            title: const Text("Home page"),
            backgroundColor: const Color(0xff214D3D),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
                icon: const Icon(
                  Icons.person,
                  color: Color.fromARGB(255, 241, 235, 47),
                ),
              ),
            ],
          ),
          drawer: const CustomDrawer(activeSection: DrawerSection.home),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey, width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appState.homeName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Good Evening ${appState.firstName}",
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "You have ${appState.activeRoomsCount} rooms active and ${appState.totalOnDevices} devices running right now",
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Row(
                      children: [
                        Expanded(
                          child: InfoCard(
                            icon: Icons.thermostat,
                            iconColor: Colors.redAccent,
                            value: "22°C",
                            label: "Inside",
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: InfoCard(
                            icon: Icons.wb_sunny,
                            iconColor: Colors.orange,
                            value: "18°C",
                            label: "Outside",
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: InfoCard(
                            icon: Icons.water_drop,
                            iconColor: Colors.blue,
                            value: "58%",
                            label: "Humidity",
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),
                    Row(
                      children: [
                        const Text(
                          "Rooms",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {},
                          child: const Text(
                            "See all",
                            style: TextStyle(
                              color: Color.fromARGB(255, 5, 104, 51),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    RoomCard(
                      imagePath: bedroom.imageUrl,
                      roomName: bedroom.name,
                      devices:
                          "${bedroom.devices.length} Devices · ${bedroom.onCount} On",
                      destination: const BedroomScreen(),
                    ),
                    const SizedBox(height: 10),
                    RoomCard(
                      imagePath: livingRoom.imageUrl,
                      roomName: livingRoom.name,
                      devices:
                          "${livingRoom.devices.length} Devices · ${livingRoom.onCount} On",
                      destination: const LivingRoomScreen(),
                    ),
                    const SizedBox(height: 10),
                    RoomCard(
                      imagePath: kitchen.imageUrl,
                      roomName: kitchen.name,
                      devices:
                          "${kitchen.devices.length} Devices · ${kitchen.onCount} On",
                      destination: const KitchenScreen(),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "Devices",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1,
                      children: [
                        DeviceCard(
                          title: "Main Light",
                          icon: Icons.lightbulb_outline,
                          isOn: appState.isQuickDeviceOn("Main Light"),
                          onToggle: () =>
                              _toggleQuickDeviceViaBridge("Main Light"),
                        ),
                        DeviceCard(
                          title: "Thermostat",
                          icon: Icons.thermostat,
                          isOn: appState.isQuickDeviceOn("Thermostat"),
                          onToggle: () =>
                              _toggleQuickDeviceViaBridge("Thermostat"),
                        ),
                        DeviceCard(
                          title: "AC Unit",
                          icon: Icons.air,
                          isOn: appState.isQuickDeviceOn("AC Unit"),
                          onToggle: () => _toggleQuickDeviceViaBridge("AC Unit"),
                        ),
                        DeviceCard(
                          title: "Front Door",
                          icon: Icons.lock_outline,
                          isOn: appState.isQuickDeviceOn("Front Door"),
                          onToggle: () =>
                              _toggleQuickDeviceViaBridge("Front Door"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: const Appbarbottom(currentIndex: 1),
        );
      },
    );
  }
}

class InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const InfoCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  final String imagePath;
  final String roomName;
  final String devices;
  final Widget destination;

  const RoomCard({
    super.key,
    required this.imagePath,
    required this.roomName,
    required this.devices,
    this.destination = const BedroomScreen(),
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Image.network(imagePath),
        title: Text(roomName),
        subtitle: Text(devices),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
      ),
    );
  }
}

class DeviceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isOn;
  final VoidCallback onToggle;

  const DeviceCard({
    super.key,
    required this.title,
    required this.icon,
    required this.isOn,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final flyweight = DeviceFlyweightFactory.forQuickDevice(title);
    return InkWell(
      onTap: onToggle,
      child: Card(
        color: isOn ? Colors.green.shade900 : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    icon,
                    size: 35,
                    color: isOn ? Colors.white : Colors.black,
                  ),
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
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isOn ? Colors.white : Colors.black,
                ),
              ),
              Text(
                isOn ? "ON" : "OFF",
                style: TextStyle(color: isOn ? Colors.white70 : Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
