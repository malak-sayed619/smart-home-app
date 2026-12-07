import 'package:flutter/material.dart';
import 'package:smart_home_app/core/auth/login.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/features/analytics.dart';
import 'package:smart_home_app/features/dashboardscreen.dart';
import 'package:smart_home_app/features/homescreen.dart';
import 'package:smart_home_app/features/monitoring_alerts_screen.dart';
import 'package:smart_home_app/features/setting.dart';

/// Identifies which top-level screen is active so the drawer highlights it.
enum DrawerSection {
  dashboard,
  home,
  alerts,
  stats,
  settings,
}

class _DrawerEntry {
  final DrawerSection section;
  final IconData icon;
  final String title;
  final Widget Function() screenBuilder;

  const _DrawerEntry({
    required this.section,
    required this.icon,
    required this.title,
    required this.screenBuilder,
  });
}

class CustomDrawer extends StatelessWidget {
  final DrawerSection activeSection;

  const CustomDrawer({
    super.key,
    this.activeSection = DrawerSection.dashboard,
  });

  static final List<_DrawerEntry> _entries = [
    _DrawerEntry(
      section: DrawerSection.dashboard,
      icon: Icons.dashboard_outlined,
      title: "Dashboard",
      screenBuilder: () => const DashboardScreen(),
    ),
    _DrawerEntry(
      section: DrawerSection.home,
      icon: Icons.home_outlined,
      title: "Home",
      screenBuilder: () => const Homescreen(),
    ),
    _DrawerEntry(
      section: DrawerSection.alerts,
      icon: Icons.notifications_active_outlined,
      title: "Monitoring & Alerts",
      screenBuilder: () => const MonitoringAlertsScreen(),
    ),
    _DrawerEntry(
      section: DrawerSection.stats,
      icon: Icons.bar_chart,
      title: "Stats",
      screenBuilder: () => const AnalyticsScreen(),
    ),
    _DrawerEntry(
      section: DrawerSection.settings,
      icon: Icons.settings_outlined,
      title: "Settings",
      screenBuilder: () => const SettingsScreen(),
    ),
  ];

  void _navigateTo(BuildContext context, _DrawerEntry entry) {
    final navigator = Navigator.of(context);
    navigator.pop();
    if (entry.section == activeSection) return;
    navigator.pushReplacement(
      MaterialPageRoute(builder: (_) => entry.screenBuilder()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return Drawer(
          backgroundColor: const Color(0xff23473D),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: const Color(0xff4F7A6D),
                        child: Text(
                          appState.userInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appState.firstName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (appState.lastName.isNotEmpty)
                              Text(
                                appState.lastName,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView(
                      children: _entries.map((entry) {
                        final selected = entry.section == activeSection;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Material(
                            color:
                                selected ? Colors.white24 : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              leading: Icon(
                                entry.icon,
                                color: selected ? Colors.white : Colors.white70,
                              ),
                              title: Text(
                                entry.title,
                                style: TextStyle(
                                  color:
                                      selected ? Colors.white : Colors.white70,
                                  fontSize: 17,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              onTap: () => _navigateTo(context, entry),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const Divider(color: Colors.white24),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.logout, color: Colors.white70),
                    title: const Text(
                      "Sign Out",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    onTap: () async {
                      final navigator = Navigator.of(context);
                      await appState.signOut();
                      navigator.pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const Login()),
                        (route) => false,
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Logged in as",
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      appState.userEmail,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
