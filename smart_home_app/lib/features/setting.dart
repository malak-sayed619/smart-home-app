import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:smart_home_app/core/auth/login.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/widgets/appbarbottom.dart';
import 'package:smart_home_app/widgets/widgetdrawer.dart';

class AppColors {
  static const Color bg = Color(0xFFF5F3ED);
  static const Color cardGreen = Color(0xFF3D5A4C);
  static const Color iconBg = Color(0xFFEFEDE5);
  static const Color dangerBg = Color(0xFFFBE3E1);
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _openEditProfileSheet(BuildContext context, AppState appState) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _EditProfileSheet(
        initialName: appState.userName,
        initialEmail: appState.userEmail,
        onSave: (name, email) async {
          await appState.updateProfile(name: name, email: email);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated')),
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
        return Scaffold(
          drawer: const CustomDrawer(activeSection: DrawerSection.settings),
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            leading: Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu, color: Colors.black),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
            ),
            title: const Text(
              'Settings',
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  backgroundColor: AppColors.cardGreen,
                  child: Text(
                    appState.userInitials,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileHeaderCard(
                  name: appState.userName,
                  email: appState.userEmail,
                  initials: appState.userInitials,
                  onTap: () => _openEditProfileSheet(context, appState),
                ),
                const SizedBox(height: 24),
                const SettingsSectionTitle(title: 'ACCOUNT'),
                SettingsCard(
                  children: [
                    SettingsTile(
                      icon: Icons.person_outline,
                      title: 'Edit Profile',
                      subtitle: appState.userName,
                      onTap: () => _openEditProfileSheet(context, appState),
                    ),
                    const Divider(height: 1, indent: 70),
                    const SettingsTile(
                      icon: Icons.visibility_outlined,
                      title: 'Privacy',
                      subtitle: 'Manage your data',
                    ),
                    const Divider(height: 1, indent: 70),
                    const SettingsTile(
                      icon: Icons.shield_outlined,
                      title: 'Security',
                      subtitle: 'Password · 2FA enabled',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SettingsSectionTitle(title: 'PREFERENCES'),
                SettingsCard(
                  children: [
                    const SettingsTile(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      subtitle: 'Alerts & reminders',
                    ),
                    const Divider(height: 1, indent: 70),
                    SettingsSwitchTile(
                      icon: Icons.dark_mode_outlined,
                      title: 'Dark Mode',
                      subtitle: 'Switch appearance',
                      value: appState.darkMode,
                      onChanged: appState.setDarkMode,
                    ),
                    const Divider(height: 1, indent: 70),
                    SettingsSwitchTile(
                      icon: Icons.volume_up_outlined,
                      title: 'Sound Effects',
                      subtitle: 'Device feedback tones',
                      value: appState.soundEffects,
                      onChanged: appState.setSoundEffects,
                    ),
                    const Divider(height: 1, indent: 70),
                    SettingsSwitchTile(
                      icon: Icons.public_outlined,
                      title: 'Location',
                      subtitle: 'Used for automations',
                      value: appState.locationEnabled,
                      onChanged: appState.setLocationEnabled,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SettingsSectionTitle(title: 'SYSTEM'),
                SettingsCard(
                  children: [
                    SettingsTile(
                      icon: Icons.smartphone_outlined,
                      title: 'Connected Devices',
                      subtitle:
                          '${appState.totalDevices} devices paired · ${appState.totalOnDevices} on',
                    ),
                    const Divider(height: 1, indent: 70),
                    SettingsTile(
                      icon: Icons.wifi,
                      title: 'Wi-Fi & Network',
                      subtitle: appState.wifiNetwork,
                    ),
                    const Divider(height: 1, indent: 70),
                    const SettingsTile(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      subtitle: 'FAQs and contact',
                    ),
                    const Divider(height: 1, indent: 70),
                    const SettingsTile(
                      icon: Icons.info_outline,
                      title: 'About',
                      subtitle: 'Version 2.4.1',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SignOutTile(
                  name: appState.userName,
                  onTap: () async {
                    final navigator = Navigator.of(context);
                    await appState.signOut();
                    navigator.pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const Login()),
                      (route) => false,
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          bottomNavigationBar: const Appbarbottom(currentIndex: 4),
        );
      },
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final Future<void> Function(String name, String email) onSave;

  const _EditProfileSheet({
    required this.initialName,
    required this.initialEmail,
    required this.onSave,
  });

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _emailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Edit Profile',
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
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'Full Name',
                prefixIcon: const Icon(Icons.person_outline),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Please enter name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email Address',
                prefixIcon: const Icon(Icons.email_outlined),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Please enter email';
                }
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim())) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.cardGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final navigator = Navigator.of(context);
                  await widget.onSave(
                    _nameCtrl.text.trim(),
                    _emailCtrl.text.trim(),
                  );
                  navigator.pop();
                },
                child: const Text(
                  'Save Profile',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =======================================================
// Custom Widget — ProfileHeaderCard
// =======================================================
class ProfileHeaderCard extends StatelessWidget {
  final String name;
  final String email;
  final String initials;
  final VoidCallback? onTap;

  const ProfileHeaderCard({
    super.key,
    required this.name,
    required this.email,
    this.initials = 'MS',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardGreen,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xff4E8B72),
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        color: CupertinoColors.activeGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

// =======================================================
// Custom Widget — SettingsSectionTitle
// =======================================================
class SettingsSectionTitle extends StatelessWidget {
  final String title;

  const SettingsSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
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

// =======================================================
// Custom Widget — SettingsCard
// =======================================================
class SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const SettingsCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

// =======================================================
// Custom Widget — SettingsTile (navigation row with chevron)
// =======================================================
class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.black87),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap ?? () {},
    );
  }
}

// =======================================================
// Custom Widget — SettingsSwitchTile (row with a Switch)
// =======================================================
class SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchTile({
    super.key,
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
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.black87),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.white,
        activeTrackColor: AppColors.cardGreen,
      ),
    );
  }
}

// =======================================================
// Custom Widget — SignOutTile
// =======================================================
class SignOutTile extends StatelessWidget {
  final String name;
  final VoidCallback? onTap;

  const SignOutTile({super.key, required this.name, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.dangerBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.logout, color: Colors.red),
        ),
        title: const Text(
          'Sign Out',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(name, style: TextStyle(color: Colors.grey[600])),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap ?? () {},
      ),
    );
  }
}
