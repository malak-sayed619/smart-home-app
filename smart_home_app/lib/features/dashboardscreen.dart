import 'package:flutter/material.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/features/analytics.dart';
import 'package:smart_home_app/features/bedroomscreen.dart';
import 'package:smart_home_app/features/homescreen.dart';
import 'package:smart_home_app/features/kitchenscreen.dart';
import 'package:smart_home_app/features/livingroomscreen.dart';
import 'package:smart_home_app/features/monitoring_alerts_screen.dart';
import 'package:smart_home_app/widgets/appbarbottom.dart';
import 'package:smart_home_app/widgets/widgetdrawer.dart';

/// Main dashboard screen for managing core smart-home profile, modes, and controls.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const Color _bgColor = Color(0xffF5F4EF);
  static const Color _primaryGreen = Color(0xff214D3D);
  static const Color _accentGreen = Color(0xff4E8B72);
  static const Color _softBadge = Color(0xFFEFEDE5);

  static const List<_HomeModeOption> _modes = [
    _HomeModeOption(label: "At Home", icon: Icons.home_rounded),
    _HomeModeOption(label: "Away", icon: Icons.directions_walk_rounded),
    _HomeModeOption(label: "Sleep", icon: Icons.nightlight_round),
    _HomeModeOption(label: "Eco", icon: Icons.eco_rounded),
  ];

  void _openEditHomeSheet(BuildContext context, AppState appState) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _EditHomeSheet(
        initialName: appState.homeName,
        initialAddress: appState.address,
        initialOwner: appState.userName,
        initialWifi: appState.wifiNetwork,
        initialBudget: appState.energyBudget,
        initialContact: appState.emergencyContact,
        primaryColor: _primaryGreen,
        onSave: ({
          required String name,
          required String address,
          required String owner,
          required String wifi,
          required String budget,
          required String contact,
        }) async {
          await appState.updateHomeInfo(
            homeName: name,
            address: address,
            ownerName: owner,
            wifiNetwork: wifi,
            energyBudget: budget,
            emergencyContact: contact,
          );
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Home information updated")),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final detailItems = [
          _HomeDetailData(
            icon: Icons.person_outline,
            title: "Home Owner",
            value: appState.userName,
          ),
          _HomeDetailData(
            icon: Icons.wifi,
            title: "Primary Wi-Fi",
            value: appState.wifiNetwork,
          ),
          _HomeDetailData(
            icon: Icons.bolt_outlined,
            title: "Monthly Energy Target",
            value: appState.energyBudget,
          ),
          _HomeDetailData(
            icon: Icons.phone_outlined,
            title: "Emergency Contact",
            value: appState.emergencyContact,
          ),
        ];

        final bedroom = appState.roomById('bedroom');
        final livingRoom = appState.roomById('living_room');
        final kitchen = appState.roomById('kitchen');

        final quickRooms = [
          _QuickDestination(
            title: "All Rooms",
            subtitle: "${appState.totalOnDevices}/${appState.totalDevices} active",
            icon: Icons.grid_view_rounded,
            destination: const Homescreen(),
          ),
          _QuickDestination(
            title: "Bedroom",
            subtitle: "${bedroom.devices.length} devices · ${bedroom.onCount} on",
            icon: Icons.bed_outlined,
            destination: const BedroomScreen(),
          ),
          _QuickDestination(
            title: "Living Room",
            subtitle:
                "${livingRoom.devices.length} devices · ${livingRoom.onCount} on",
            icon: Icons.weekend_outlined,
            destination: const LivingRoomScreen(),
          ),
          _QuickDestination(
            title: "Kitchen",
            subtitle: "${kitchen.devices.length} devices · ${kitchen.onCount} on",
            icon: Icons.kitchen_outlined,
            destination: const KitchenScreen(),
          ),
        ];

        return Scaffold(
          backgroundColor: _bgColor,
          drawer: const CustomDrawer(activeSection: DrawerSection.dashboard),
          appBar: AppBar(
            backgroundColor: _bgColor,
            elevation: 0,
            centerTitle: true,
            leading: Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu, color: Colors.black),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            title: const Text(
              "Home Dashboard",
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  backgroundColor: _accentGreen,
                  child: Text(
                    appState.userInitials,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroCard(context, appState),
                const SizedBox(height: 24),
                const _SectionLabel(title: "HOME MODE"),
                const SizedBox(height: 10),
                Row(
                  children: _modes.map((mode) {
                    final isSelected = appState.activeMode == mode.label;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Material(
                          color: isSelected ? _primaryGreen : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected
                                  ? _primaryGreen
                                  : Colors.grey.shade300,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => appState.setActiveMode(mode.label),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Column(
                                children: [
                                  Icon(
                                    mode.icon,
                                    color: isSelected
                                        ? Colors.white
                                        : _primaryGreen,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    mode.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const _SectionLabel(title: "BASIC HOME DATA"),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _openEditHomeSheet(context, appState),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text("Edit"),
                      style: TextButton.styleFrom(
                        foregroundColor: _primaryGreen,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: List.generate(detailItems.length, (index) {
                      final item = detailItems[index];
                      return Column(
                        children: [
                          ListTile(
                            leading: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: _softBadge,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(item.icon, color: _primaryGreen),
                            ),
                            title: Text(
                              item.title,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                            ),
                            subtitle: Text(
                              item.value,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onTap: () => _openEditHomeSheet(context, appState),
                          ),
                          if (index < detailItems.length - 1)
                            const Divider(height: 1, indent: 70),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 24),
                const _SectionLabel(title: "HOME CONTROLS"),
                const SizedBox(height: 10),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      _ControlTile(
                        icon: Icons.shield_outlined,
                        title: "Smart Security",
                        subtitle: appState.securityArmed
                            ? "Armed · All doors locked"
                            : "Disarmed",
                        value: appState.securityArmed,
                        onChanged: appState.setSecurityArmed,
                      ),
                      const Divider(height: 1, indent: 70),
                      _ControlTile(
                        icon: Icons.energy_savings_leaf_outlined,
                        title: "Auto Energy Saver",
                        subtitle: appState.energySaver
                            ? "Optimizing AC & lighting"
                            : "Standard power mode",
                        value: appState.energySaver,
                        onChanged: appState.setEnergySaver,
                      ),
                      const Divider(height: 1, indent: 70),
                      _ControlTile(
                        icon: Icons.wifi_tethering,
                        title: "Guest Wi-Fi",
                        subtitle: appState.guestWifi
                            ? "Active for visitors"
                            : "Disabled",
                        value: appState.guestWifi,
                        onChanged: appState.setGuestWifi,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const _SectionLabel(title: "QUICK ACCESS"),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MonitoringAlertsScreen(),
                          ),
                        );
                      },
                      child: Text(
                        "Alerts (${appState.activeAlertCount})",
                        style: const TextStyle(color: _primaryGreen),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AnalyticsScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Energy Stats",
                        style: TextStyle(color: _primaryGreen),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.55,
                  children: quickRooms.map((item) {
                    return Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => item.destination),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: _softBadge,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: _primaryGreen,
                                      size: 20,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 14,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    item.subtitle,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          bottomNavigationBar: const Appbarbottom(currentIndex: 0),
        );
      },
    );
  }

  Widget _buildHeroCard(BuildContext context, AppState appState) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primaryGreen, Color(0xff355E4E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.home_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appState.homeName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: Colors.white70,
                          size: 15,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            appState.address,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _openEditHomeSheet(context, appState),
                tooltip: "Edit Home Info",
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                ),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroBadge(
                icon: Icons.meeting_room_outlined,
                label: "${appState.rooms.length} Rooms",
              ),
              _HeroBadge(
                icon: Icons.devices_other,
                label:
                    "${appState.totalOnDevices}/${appState.totalDevices} Devices On",
              ),
              _HeroBadge(
                icon: Icons.tune,
                label: "Mode: ${appState.activeMode}",
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ControlTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ControlTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFEFEDE5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xff214D3D)),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.white,
        activeTrackColor: const Color(0xff214D3D),
      ),
    );
  }
}

class _HomeModeOption {
  final String label;
  final IconData icon;

  const _HomeModeOption({required this.label, required this.icon});
}

class _HomeDetailData {
  final IconData icon;
  final String title;
  final String value;

  const _HomeDetailData({
    required this.icon,
    required this.title,
    required this.value,
  });
}

class _QuickDestination {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget destination;

  const _QuickDestination({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.destination,
  });
}

class _EditHomeSheet extends StatefulWidget {
  final String initialName;
  final String initialAddress;
  final String initialOwner;
  final String initialWifi;
  final String initialBudget;
  final String initialContact;
  final Color primaryColor;
  final Future<void> Function({
    required String name,
    required String address,
    required String owner,
    required String wifi,
    required String budget,
    required String contact,
  }) onSave;

  const _EditHomeSheet({
    required this.initialName,
    required this.initialAddress,
    required this.initialOwner,
    required this.initialWifi,
    required this.initialBudget,
    required this.initialContact,
    required this.primaryColor,
    required this.onSave,
  });

  @override
  State<_EditHomeSheet> createState() => _EditHomeSheetState();
}

class _EditHomeSheetState extends State<_EditHomeSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _wifiCtrl;
  late final TextEditingController _budgetCtrl;
  late final TextEditingController _contactCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _addressCtrl = TextEditingController(text: widget.initialAddress);
    _ownerCtrl = TextEditingController(text: widget.initialOwner);
    _wifiCtrl = TextEditingController(text: widget.initialWifi);
    _budgetCtrl = TextEditingController(text: widget.initialBudget);
    _contactCtrl = TextEditingController(text: widget.initialContact);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _ownerCtrl.dispose();
    _wifiCtrl.dispose();
    _budgetCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fields = [
      (controller: _nameCtrl, label: "Home Name", icon: Icons.home_outlined),
      (
        controller: _addressCtrl,
        label: "Address",
        icon: Icons.location_on_outlined,
      ),
      (
        controller: _ownerCtrl,
        label: "Owner Name",
        icon: Icons.person_outline,
      ),
      (controller: _wifiCtrl, label: "Wi-Fi Network", icon: Icons.wifi),
      (
        controller: _budgetCtrl,
        label: "Energy Budget",
        icon: Icons.bolt_outlined,
      ),
      (
        controller: _contactCtrl,
        label: "Emergency Contact",
        icon: Icons.phone_outlined,
      ),
    ];

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    "Edit Home Info",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final field in fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: field.controller,
                    decoration: InputDecoration(
                      labelText: field.label,
                      prefixIcon: Icon(field.icon),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter ${field.label}";
                      }
                      return null;
                    },
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    final navigator = Navigator.of(context);
                    await widget.onSave(
                      name: _nameCtrl.text.trim(),
                      address: _addressCtrl.text.trim(),
                      owner: _ownerCtrl.text.trim(),
                      wifi: _wifiCtrl.text.trim(),
                      budget: _budgetCtrl.text.trim(),
                      contact: _contactCtrl.text.trim(),
                    );
                    navigator.pop();
                  },
                  child: const Text(
                    "Save Changes",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
