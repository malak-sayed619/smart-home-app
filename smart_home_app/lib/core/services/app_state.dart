import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'app_models.dart';
import 'app_state_data.dart';
import 'automation_rule_builder.dart';

export 'app_models.dart';
export 'automation_rule_builder.dart';

/// Shared application state backed by Firebase Auth and Cloud Firestore when configured,
/// with an automatic local fallback when Firebase project credentials are not yet attached.
class AppState extends ChangeNotifier {
  AppState._();

  static final AppState instance = AppState._();

  bool _firebaseAvailable = false;
  bool get isFirebaseConnected => _firebaseAvailable;

  bool _isSignedIn = false;
  bool get isSignedIn => _isSignedIn;

  // User profile
  String _userName = AppStateData.defaultUserName;
  String _userEmail = AppStateData.defaultUserEmail;
  String _userRole = AppStateData.defaultUserRole;

  // Basic home profile
  String _homeName = AppStateData.defaultHomeName;
  String _address = AppStateData.defaultAddress;
  String _wifiNetwork = AppStateData.defaultWifiNetwork;
  String _energyBudget = AppStateData.defaultEnergyBudget;
  String _emergencyContact = AppStateData.defaultEmergencyContact;
  String _activeMode = AppStateData.defaultActiveMode;

  // Controls & preferences
  bool _securityArmed = AppStateData.defaultSecurityArmed;
  bool _energySaver = AppStateData.defaultEnergySaver;
  bool _guestWifi = AppStateData.defaultGuestWifi;
  bool _pushAlerts = AppStateData.defaultPushAlerts;
  bool _nightSiren = AppStateData.defaultNightSiren;
  bool _darkMode = AppStateData.defaultDarkMode;
  bool _soundEffects = AppStateData.defaultSoundEffects;
  bool _locationEnabled = AppStateData.defaultLocationEnabled;

  // Quick home devices
  final Map<String, bool> _quickDevices =
      AppStateData.createDefaultQuickDevices();

  // Rooms, alerts, sensors, and automation rules
  final List<AppRoomState> _rooms = AppStateData.createDefaultRooms();
  final List<AppAlertItem> _alerts = AppStateData.createDefaultAlerts();
  final List<AppSensorItem> _sensors = AppStateData.createDefaultSensors();
  final List<AutomationRule> _automationRules =
      AppStateData.createDefaultAutomationRules();
  String? _lastTriggeredRuleName;

  // Getters
  String get userName => _userName;
  String get firstName {
    final parts = _userName.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'User';
  }

  String get lastName {
    final parts = _userName.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

  String get userInitials {
    final parts = _userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'SH';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get userEmail => _userEmail;
  String get userRole => _userRole;
  String get homeName => _homeName;
  String get address => _address;
  String get wifiNetwork => _wifiNetwork;
  String get energyBudget => _energyBudget;
  String get emergencyContact => _emergencyContact;
  String get activeMode => _activeMode;
  bool get securityArmed => _securityArmed;
  bool get energySaver => _energySaver;
  bool get guestWifi => _guestWifi;
  bool get pushAlerts => _pushAlerts;
  bool get nightSiren => _nightSiren;
  bool get darkMode => _darkMode;
  bool get soundEffects => _soundEffects;
  bool get locationEnabled => _locationEnabled;

  List<AppRoomState> get rooms => List.unmodifiable(_rooms);
  List<AppAlertItem> get alerts => List.unmodifiable(_alerts);
  List<AppSensorItem> get sensors => List.unmodifiable(_sensors);
  List<AutomationRule> get automationRules =>
      List.unmodifiable(_automationRules);
  String? get lastTriggeredRuleName => _lastTriggeredRuleName;
  int get enabledAutomationRulesCount =>
      _automationRules.where((rule) => rule.isEnabled).length;

  int get activeAlertCount => _alerts.where((a) => !a.resolved).length;
  int get onlineSensorCount => _sensors.where((s) => s.active).length;

  AppRoomState roomById(String id) =>
      _rooms.firstWhere((room) => room.id == id);

  int get totalDevices =>
      _rooms.fold(0, (total, room) => total + room.devices.length);

  int get totalOnDevices =>
      _rooms.fold(0, (total, room) => total + room.onCount);

  int get activeRoomsCount => _rooms.where((room) => room.onCount > 0).length;

  bool isQuickDeviceOn(String title) => _quickDevices[title] ?? false;

  /// Initializes Firebase if platform config is present, and restores any active user session.
  Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _firebaseAvailable = Firebase.apps.isNotEmpty;
    } catch (_) {
      _firebaseAvailable = false;
    }

    if (_firebaseAvailable) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        _isSignedIn = true;
        _applyAuthUser(currentUser);
        await _loadUserDocument(currentUser.uid);
      }
    }
    notifyListeners();
  }

  /// Signs in via Firebase Auth when configured, or updates local session state in fallback mode.
  Future<AuthActionResult> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    if (_firebaseAvailable) {
      try {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: normalizedEmail,
              password: password,
            );
        final user = credential.user;
        _isSignedIn = true;
        if (user != null) {
          _applyAuthUser(user);
          await _loadUserDocument(user.uid);
        }
        notifyListeners();
        return const AuthActionResult(success: true);
      } on FirebaseAuthException catch (e) {
        return AuthActionResult(
          success: false,
          errorMessage: _friendlyAuthError(e),
        );
      } catch (e) {
        return AuthActionResult(
          success: false,
          errorMessage: 'Sign in failed: $e',
        );
      }
    }

    // Fallback when Firebase config files are not yet added to the project.
    _isSignedIn = true;
    _userEmail = normalizedEmail;
    final derivedName = _nameFromEmail(normalizedEmail);
    if (derivedName.isNotEmpty && _userName == AppStateData.defaultUserName) {
      _userName = derivedName;
      _homeName = "$firstName's Smart Home";
    }
    notifyListeners();
    return const AuthActionResult(success: true);
  }

  /// Registers a new account via Firebase Auth + Firestore, or updates local state in fallback mode.
  Future<AuthActionResult> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();

    if (_firebaseAvailable) {
      try {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: trimmedEmail,
              password: password,
            );
        final user = credential.user;
        if (user != null) {
          await user.updateDisplayName(trimmedName);
        }
        _isSignedIn = true;
        _userName = trimmedName;
        _userEmail = trimmedEmail;
        _userRole = role;
        _homeName = "$firstName's Smart Home";
        await _saveUserDocument();
        notifyListeners();
        return const AuthActionResult(success: true);
      } on FirebaseAuthException catch (e) {
        return AuthActionResult(
          success: false,
          errorMessage: _friendlyAuthError(e),
        );
      } catch (e) {
        return AuthActionResult(
          success: false,
          errorMessage: 'Registration failed: $e',
        );
      }
    }

    _isSignedIn = true;
    _userName = trimmedName;
    _userEmail = trimmedEmail;
    _userRole = role;
    _homeName = "$firstName's Smart Home";
    notifyListeners();
    return const AuthActionResult(success: true);
  }

  /// Sends a password reset email when Firebase Auth is configured.
  Future<AuthActionResult> sendPasswordReset(String email) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      return const AuthActionResult(
        success: false,
        errorMessage: 'Please enter your email address first.',
      );
    }
    if (_firebaseAvailable) {
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: trimmedEmail);
        return const AuthActionResult(success: true);
      } on FirebaseAuthException catch (e) {
        return AuthActionResult(
          success: false,
          errorMessage: _friendlyAuthError(e),
        );
      }
    }
    return const AuthActionResult(
      success: false,
      errorMessage:
          'Add Firebase configuration (google-services.json) to send reset emails.',
    );
  }

  /// Signs out the current user across Firebase and local app state.
  Future<void> signOut() async {
    if (_firebaseAvailable) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    _isSignedIn = false;
    notifyListeners();
  }

  /// Updates user profile fields and syncs them to Firebase Auth and Firestore.
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    _userName = name.trim();
    _userEmail = email.trim();
    notifyListeners();
    await _syncProfileToFirebase();
  }

  /// Updates basic home details from Dashboard and syncs across the app and Firestore.
  Future<void> updateHomeInfo({
    required String homeName,
    required String address,
    required String ownerName,
    required String wifiNetwork,
    required String energyBudget,
    required String emergencyContact,
  }) async {
    _homeName = homeName.trim();
    _address = address.trim();
    _userName = ownerName.trim();
    _wifiNetwork = wifiNetwork.trim();
    _energyBudget = energyBudget.trim();
    _emergencyContact = emergencyContact.trim();
    notifyListeners();
    await _syncProfileToFirebase();
  }

  Future<void> _syncProfileToFirebase() async {
    if (!_firebaseAvailable) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        if (user.displayName != _userName) {
          await user.updateDisplayName(_userName);
        }
      } catch (_) {}
    }
    await _saveUserDocument();
  }

  void setActiveMode(String mode) {
    _activeMode = mode;
    _evaluateAutomationRules(AutomationTrigger.modeChanged);
    notifyListeners();
    _saveUserDocument();
  }

  void setSecurityArmed(bool value) {
    _securityArmed = value;
    _evaluateAutomationRules(AutomationTrigger.securityArmedChanged);
    notifyListeners();
    _saveUserDocument();
  }

  void setEnergySaver(bool value) {
    _energySaver = value;
    _evaluateAutomationRules(AutomationTrigger.energySaverToggled);
    notifyListeners();
    _saveUserDocument();
  }

  /// Adds a custom [AutomationRule] built via [AutomationRuleBuilder].
  void addAutomationRule(AutomationRule rule) {
    _automationRules.add(rule);
    notifyListeners();
  }

  /// Enables or disables an existing [AutomationRule] by id.
  void toggleAutomationRule(String ruleId) {
    final rule = _automationRules.firstWhere((r) => r.id == ruleId);
    rule.isEnabled = !rule.isEnabled;
    notifyListeners();
  }

  void _evaluateAutomationRules(AutomationTrigger trigger) {
    final matchingRules =
        _automationRules
            .where(
              (rule) => rule.matches(
                eventTrigger: trigger,
                activeMode: _activeMode,
                securityArmed: _securityArmed,
                energySaver: _energySaver,
              ),
            )
            .toList()
          ..sort((a, b) => b.priority.compareTo(a.priority));

    for (final rule in matchingRules) {
      for (final action in rule.actions) {
        switch (action.type) {
          case AutomationActionType.setDevicePower:
            if (action.deviceId != null) {
              _setDeviceById(action.deviceId!, action.targetValue);
            }
          case AutomationActionType.setEnergySaver:
            _energySaver = action.targetValue;
          case AutomationActionType.setSecurityArmed:
            _securityArmed = action.targetValue;
          case AutomationActionType.setNightSiren:
            _nightSiren = action.targetValue;
        }
      }
      rule.executionCount += 1;
      _lastTriggeredRuleName = rule.name;
    }
  }

  void _setDeviceById(String deviceId, bool isOn) {
    for (final room in _rooms) {
      for (final device in room.devices) {
        if (device.id == deviceId) {
          device.isOn = isOn;
          return;
        }
      }
    }
  }

  void setGuestWifi(bool value) {
    _guestWifi = value;
    notifyListeners();
    _saveUserDocument();
  }

  void toggleQuickDevice(String title) {
    _quickDevices[title] = !(_quickDevices[title] ?? false);
    notifyListeners();
    _saveUserDocument();
  }

  void setRoomDeviceState(String roomId, String deviceId, bool isOn) {
    final room = roomById(roomId);
    final device = room.devices.firstWhere((d) => d.id == deviceId);
    device.isOn = isOn;
    notifyListeners();
    _saveUserDocument();
  }

  void toggleAlertResolved(String alertId) {
    final alert = _alerts.firstWhere((a) => a.id == alertId);
    alert.resolved = !alert.resolved;
    notifyListeners();
    _saveUserDocument();
  }

  void resolveAllAlerts() {
    for (final alert in _alerts) {
      alert.resolved = true;
    }
    notifyListeners();
    _saveUserDocument();
  }

  void setSensorActive(String sensorId, bool active) {
    final sensor = _sensors.firstWhere((s) => s.id == sensorId);
    sensor.active = active;
    notifyListeners();
    _saveUserDocument();
  }

  void setPushAlerts(bool value) {
    _pushAlerts = value;
    notifyListeners();
    _saveUserDocument();
  }

  void setNightSiren(bool value) {
    _nightSiren = value;
    notifyListeners();
    _saveUserDocument();
  }

  void setDarkMode(bool value) {
    _darkMode = value;
    notifyListeners();
    _saveUserDocument();
  }

  void setSoundEffects(bool value) {
    _soundEffects = value;
    notifyListeners();
    _saveUserDocument();
  }

  void setLocationEnabled(bool value) {
    _locationEnabled = value;
    notifyListeners();
    _saveUserDocument();
  }

  void _applyAuthUser(User user) {
    if (user.email != null && user.email!.isNotEmpty) {
      _userEmail = user.email!;
    }
    if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      _userName = user.displayName!.trim();
    } else if (user.email != null) {
      final derived = _nameFromEmail(user.email!);
      if (derived.isNotEmpty) {
        _userName = derived;
      }
    }
  }

  Future<void> _loadUserDocument(String uid) async {
    if (!_firebaseAvailable) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final data = doc.data();
      if (data == null) {
        await _saveUserDocument();
        return;
      }

      _userName = (data['userName'] as String?) ?? _userName;
      _userEmail = (data['userEmail'] as String?) ?? _userEmail;
      _userRole = (data['userRole'] as String?) ?? _userRole;
      _homeName = (data['homeName'] as String?) ?? _homeName;
      _address = (data['address'] as String?) ?? _address;
      _wifiNetwork = (data['wifiNetwork'] as String?) ?? _wifiNetwork;
      _energyBudget = (data['energyBudget'] as String?) ?? _energyBudget;
      _emergencyContact =
          (data['emergencyContact'] as String?) ?? _emergencyContact;
      _activeMode = (data['activeMode'] as String?) ?? _activeMode;
      _securityArmed = (data['securityArmed'] as bool?) ?? _securityArmed;
      _energySaver = (data['energySaver'] as bool?) ?? _energySaver;
      _guestWifi = (data['guestWifi'] as bool?) ?? _guestWifi;
      _pushAlerts = (data['pushAlerts'] as bool?) ?? _pushAlerts;
      _nightSiren = (data['nightSiren'] as bool?) ?? _nightSiren;
      _darkMode = (data['darkMode'] as bool?) ?? _darkMode;
      _soundEffects = (data['soundEffects'] as bool?) ?? _soundEffects;
      _locationEnabled = (data['locationEnabled'] as bool?) ?? _locationEnabled;

      final deviceMap = data['deviceStates'];
      if (deviceMap is Map<String, dynamic>) {
        for (final room in _rooms) {
          for (final device in room.devices) {
            final value = deviceMap[device.id];
            if (value is bool) device.isOn = value;
          }
        }
      }
    } catch (_) {
      // Keep local defaults if Firestore is temporarily unreachable.
    }
  }

  Future<void> _saveUserDocument() async {
    if (!_firebaseAvailable) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final deviceStates = <String, bool>{
      for (final room in _rooms)
        for (final device in room.devices) device.id: device.isOn,
    };

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'userName': _userName,
        'userEmail': _userEmail,
        'userRole': _userRole,
        'homeName': _homeName,
        'address': _address,
        'wifiNetwork': _wifiNetwork,
        'energyBudget': _energyBudget,
        'emergencyContact': _emergencyContact,
        'activeMode': _activeMode,
        'securityArmed': _securityArmed,
        'energySaver': _energySaver,
        'guestWifi': _guestWifi,
        'pushAlerts': _pushAlerts,
        'nightSiren': _nightSiren,
        'darkMode': _darkMode,
        'soundEffects': _soundEffects,
        'locationEnabled': _locationEnabled,
        'deviceStates': deviceStates,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  String _nameFromEmail(String email) {
    final prefix = email.split('@').first;
    final words = prefix
        .split(RegExp(r'[._\-]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .toList();
    return words.join(' ');
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }

  /// Resets mutable state back to defaults (useful for isolated widget tests).
  void reset() {
    _isSignedIn = false;
    _userName = AppStateData.defaultUserName;
    _userEmail = AppStateData.defaultUserEmail;
    _userRole = AppStateData.defaultUserRole;
    _homeName = AppStateData.defaultHomeName;
    _address = AppStateData.defaultAddress;
    _wifiNetwork = AppStateData.defaultWifiNetwork;
    _energyBudget = AppStateData.defaultEnergyBudget;
    _emergencyContact = AppStateData.defaultEmergencyContact;
    _activeMode = AppStateData.defaultActiveMode;
    _securityArmed = AppStateData.defaultSecurityArmed;
    _energySaver = AppStateData.defaultEnergySaver;
    _guestWifi = AppStateData.defaultGuestWifi;
    _pushAlerts = AppStateData.defaultPushAlerts;
    _nightSiren = AppStateData.defaultNightSiren;
    _darkMode = AppStateData.defaultDarkMode;
    _soundEffects = AppStateData.defaultSoundEffects;
    _locationEnabled = AppStateData.defaultLocationEnabled;
    _quickDevices
      ..clear()
      ..addAll(AppStateData.createDefaultQuickDevices());
    _rooms
      ..clear()
      ..addAll(AppStateData.createDefaultRooms());
    _alerts
      ..clear()
      ..addAll(AppStateData.createDefaultAlerts());
    _sensors
      ..clear()
      ..addAll(AppStateData.createDefaultSensors());
    _automationRules
      ..clear()
      ..addAll(AppStateData.createDefaultAutomationRules());
    _lastTriggeredRuleName = null;
    notifyListeners();
  }
}
