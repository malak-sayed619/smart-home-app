import 'package:flutter/material.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/core/services/device_state_observer.dart';
import 'package:smart_home_app/widgets/appbarbottom.dart';
import 'package:smart_home_app/widgets/widgetdrawer.dart';

/// Screen for monitoring live home sensors and managing security/system alerts.
class MonitoringAlertsScreen extends StatefulWidget {
  const MonitoringAlertsScreen({super.key});

  @override
  State<MonitoringAlertsScreen> createState() => _MonitoringAlertsScreenState();
}

class _MonitoringAlertsScreenState extends State<MonitoringAlertsScreen>
    implements DeviceStateObserver {
  static const Color _bgColor = Color(0xffF5F4EF);
  static const Color _primaryGreen = Color(0xff214D3D);
  static const Color _accentGreen = Color(0xff4E8B72);
  static const Color _softBadge = Color(0xFFEFEDE5);

  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    DeviceStateSubject.shared.ensureInitialized();
    DeviceStateSubject.shared.registerObserver(this);
  }

  @override
  void dispose() {
    DeviceStateSubject.shared.unregisterObserver(this);
    super.dispose();
  }

  @override
  void onDeviceStateChanged(DeviceStateEvent event) {
    if (mounted) {
      setState(() {});
    }
  }

  List<AppAlertItem> _filteredAlerts(List<AppAlertItem> alerts) {
    return alerts.where((alert) {
      switch (_selectedFilter) {
        case 'Critical':
          return alert.severity == AppAlertSeverity.critical;
        case 'Warning':
          return alert.severity == AppAlertSeverity.warning;
        case 'Info':
          return alert.severity == AppAlertSeverity.info;
        default:
          return true;
      }
    }).toList();
  }

  Color _severityColor(AppAlertSeverity severity) {
    switch (severity) {
      case AppAlertSeverity.critical:
        return const Color(0xFFC62828);
      case AppAlertSeverity.warning:
        return const Color(0xFFD97706);
      case AppAlertSeverity.info:
        return _primaryGreen;
    }
  }

  Color _severityBg(AppAlertSeverity severity) {
    switch (severity) {
      case AppAlertSeverity.critical:
        return const Color(0xFFFDECEC);
      case AppAlertSeverity.warning:
        return const Color(0xFFFEF3C7);
      case AppAlertSeverity.info:
        return _softBadge;
    }
  }

  String _severityLabel(AppAlertSeverity severity) {
    switch (severity) {
      case AppAlertSeverity.critical:
        return 'Critical';
      case AppAlertSeverity.warning:
        return 'Warning';
      case AppAlertSeverity.info:
        return 'Info';
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final visibleAlerts = _filteredAlerts(appState.alerts);
        final sensors = appState.sensors;

        return Scaffold(
          backgroundColor: _bgColor,
          drawer: const CustomDrawer(activeSection: DrawerSection.alerts),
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
              'Monitoring & Alerts',
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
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
                _buildStatusCard(appState),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const _MonitoringSectionLabel(title: 'RECENT ALERTS'),
                    const Spacer(),
                    if (appState.activeAlertCount > 0)
                      TextButton(
                        onPressed: appState.resolveAllAlerts,
                        child: const Text(
                          'Resolve All',
                          style: TextStyle(color: _primaryGreen),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Critical', 'Warning', 'Info']
                        .map((filter) {
                      final selected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: selected,
                          selectedColor: _primaryGreen,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setState(() => _selectedFilter = filter);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                if (visibleAlerts.isEmpty)
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No alerts in this category',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: visibleAlerts.map((alert) {
                      final color = _severityColor(alert.severity);
                      final bg = _severityBg(alert.severity);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: alert.resolved ? _softBadge : bg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                alert.icon,
                                color: alert.resolved ? Colors.grey : color,
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    alert.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      decoration: alert.resolved
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: alert.resolved
                                          ? Colors.grey
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: alert.resolved ? _softBadge : bg,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    alert.resolved
                                        ? 'Resolved'
                                        : _severityLabel(alert.severity),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: alert.resolved ? Colors.grey : color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${alert.source} · ${alert.timeAgo}',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: alert.resolved
                                  ? 'Reopen alert'
                                  : 'Mark resolved',
                              icon: Icon(
                                alert.resolved
                                    ? Icons.check_circle
                                    : Icons.check_circle_outline,
                                color:
                                    alert.resolved ? _accentGreen : Colors.grey,
                              ),
                              onPressed: () =>
                                  appState.toggleAlertResolved(alert.id),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 18),
                const _MonitoringSectionLabel(title: 'LIVE SENSORS'),
                const SizedBox(height: 10),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: List.generate(sensors.length, (index) {
                      final sensor = sensors[index];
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
                              child: Icon(
                                sensor.icon,
                                color:
                                    sensor.active ? _primaryGreen : Colors.grey,
                              ),
                            ),
                            title: Text(
                              sensor.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              sensor.active
                                  ? sensor.detail
                                  : 'Offline · Monitoring paused',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            trailing: Switch(
                              value: sensor.active,
                              activeThumbColor: Colors.white,
                              activeTrackColor: _primaryGreen,
                              onChanged: (value) =>
                                  appState.setSensorActive(sensor.id, value),
                            ),
                          ),
                          if (index < sensors.length - 1)
                            const Divider(height: 1, indent: 70),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 22),
                _buildDeviceObserverSection(),
                const SizedBox(height: 22),
                const _MonitoringSectionLabel(title: 'ALERT PREFERENCES'),
                const SizedBox(height: 10),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ListTile(
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _softBadge,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_active_outlined,
                            color: _primaryGreen,
                          ),
                        ),
                        title: const Text(
                          'Push Notifications',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Instant security & hazard alerts',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        trailing: Switch(
                          value: appState.pushAlerts,
                          activeThumbColor: Colors.white,
                          activeTrackColor: _primaryGreen,
                          onChanged: appState.setPushAlerts,
                        ),
                      ),
                      const Divider(height: 1, indent: 70),
                      ListTile(
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _softBadge,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.campaign_outlined,
                            color: _primaryGreen,
                          ),
                        ),
                        title: const Text(
                          'Night Siren Mode',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Sound alarm on critical motion',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        trailing: Switch(
                          value: appState.nightSiren,
                          activeThumbColor: Colors.white,
                          activeTrackColor: _primaryGreen,
                          onChanged: appState.setNightSiren,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: const Appbarbottom(currentIndex: 3),
        );
      },
    );
  }

  Widget _buildDeviceObserverSection() {
    final subject = DeviceStateSubject.shared;
    final events = [
      ...subject.securityObserver.securityEvents,
      ...subject.notificationObserver.notifications,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _MonitoringSectionLabel(title: 'DEVICE STATE NOTIFICATIONS'),
            const Spacer(),
            if (events.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() {
                    subject.notificationObserver.clear();
                    subject.securityObserver.clear();
                  });
                },
                child: const Text(
                  'Clear',
                  style: TextStyle(color: _primaryGreen),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: events.isEmpty
              ? ListTile(
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _softBadge,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.sensors_outlined,
                      color: _primaryGreen,
                    ),
                  ),
                  title: const Text(
                    'No recent device transitions',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${subject.observerCount} observers active · Live load: ${subject.energyObserver.lastReportedWatts}W',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                )
              : Column(
                  children: List.generate(events.length, (index) {
                    final item = events[index];
                    return Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: item.isWarning
                                  ? const Color(0xFFFDECEC)
                                  : _softBadge,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              item.icon,
                              color: item.isWarning
                                  ? const Color(0xFFC62828)
                                  : _primaryGreen,
                            ),
                          ),
                          title: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            item.detail,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                        if (index < events.length - 1)
                          const Divider(height: 1, indent: 70),
                      ],
                    );
                  }),
                ),
        ),
      ],
    );
  }

  Widget _buildStatusCard(AppState appState) {
    final allClear = appState.activeAlertCount == 0;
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
                child: Icon(
                  allClear
                      ? Icons.verified_user_outlined
                      : Icons.notifications_active_outlined,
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
                      allClear ? 'All Systems Clear' : 'Live Monitoring Active',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      allClear
                          ? 'No unresolved alerts detected'
                          : '${appState.activeAlertCount} active alerts need attention',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatusPill(
                icon: Icons.warning_amber_rounded,
                label: '${appState.activeAlertCount} Active Alerts',
              ),
              _StatusPill(
                icon: Icons.sensors,
                label:
                    '${appState.onlineSensorCount}/${appState.sensors.length} Sensors Online',
              ),
              _StatusPill(
                icon: Icons.shield_outlined,
                label: appState.securityArmed ? 'System Armed' : 'Disarmed',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatusPill({required this.icon, required this.label});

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

class _MonitoringSectionLabel extends StatelessWidget {
  final String title;

  const _MonitoringSectionLabel({required this.title});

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
