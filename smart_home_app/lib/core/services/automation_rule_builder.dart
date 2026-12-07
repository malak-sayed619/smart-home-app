/// Triggers that can fire a smart-home automation rule.
enum AutomationTrigger {
  modeChanged,
  energySaverToggled,
  securityArmedChanged,
  manual,
}

/// Target types for an action executed by an [AutomationRule].
enum AutomationActionType {
  setDevicePower,
  setEnergySaver,
  setSecurityArmed,
  setNightSiren,
}

/// A single action performed when an [AutomationRule] is triggered.
class AutomationAction {
  final AutomationActionType type;
  final String description;
  final String? deviceId;
  final bool targetValue;

  const AutomationAction({
    required this.type,
    required this.description,
    this.deviceId,
    required this.targetValue,
  });
}

/// Immutable-config automation rule constructed via [AutomationRuleBuilder].
class AutomationRule {
  final String id;
  final String name;
  final AutomationTrigger trigger;
  final String condition;
  final String? expectedMode;
  final bool? expectedSecurityArmed;
  final bool? expectedEnergySaver;
  final List<AutomationAction> actions;
  final int priority;
  bool isEnabled;
  int executionCount;

  AutomationRule({
    required this.id,
    required this.name,
    required this.trigger,
    required this.condition,
    this.expectedMode,
    this.expectedSecurityArmed,
    this.expectedEnergySaver,
    required List<AutomationAction> actions,
    this.priority = 1,
    this.isEnabled = true,
    this.executionCount = 0,
  }) : actions = List.unmodifiable(actions);

  /// Returns true when the rule is enabled and matches the current state.
  bool matches({
    required AutomationTrigger eventTrigger,
    required String activeMode,
    required bool securityArmed,
    required bool energySaver,
  }) {
    if (!isEnabled || trigger != eventTrigger) return false;
    if (expectedMode != null && expectedMode != activeMode) return false;
    if (expectedSecurityArmed != null &&
        expectedSecurityArmed != securityArmed) {
      return false;
    }
    if (expectedEnergySaver != null && expectedEnergySaver != energySaver) {
      return false;
    }
    return true;
  }
}

/// Builder Pattern: constructs [AutomationRule] instances step by step.
class AutomationRuleBuilder {
  String _id = '';
  String _name = '';
  AutomationTrigger _trigger = AutomationTrigger.modeChanged;
  String _condition = 'Always';
  String? _expectedMode;
  bool? _expectedSecurityArmed;
  bool? _expectedEnergySaver;
  final List<AutomationAction> _actions = [];
  int _priority = 1;
  bool _isEnabled = true;

  AutomationRuleBuilder setId(String id) {
    _id = id.trim();
    return this;
  }

  AutomationRuleBuilder setName(String name) {
    _name = name.trim();
    return this;
  }

  AutomationRuleBuilder whenTrigger(AutomationTrigger trigger) {
    _trigger = trigger;
    return this;
  }

  AutomationRuleBuilder withCondition(String condition) {
    _condition = condition.trim();
    return this;
  }

  AutomationRuleBuilder whenModeIs(String mode) {
    _expectedMode = mode;
    _condition = 'Home mode is $mode';
    return this;
  }

  AutomationRuleBuilder whenSecurityArmed(bool armed) {
    _expectedSecurityArmed = armed;
    _condition = armed ? 'Security is Armed' : 'Security is Disarmed';
    return this;
  }

  AutomationRuleBuilder whenEnergySaver(bool enabled) {
    _expectedEnergySaver = enabled;
    _condition = enabled ? 'Energy Saver is On' : 'Energy Saver is Off';
    return this;
  }

  AutomationRuleBuilder addAction(AutomationAction action) {
    _actions.add(action);
    return this;
  }

  AutomationRuleBuilder setPriority(int priority) {
    _priority = priority;
    return this;
  }

  AutomationRuleBuilder setEnabled(bool enabled) {
    _isEnabled = enabled;
    return this;
  }

  /// Validates required fields and returns the built [AutomationRule].
  AutomationRule build() {
    if (_id.isEmpty) {
      throw StateError('AutomationRuleBuilder requires a non-empty id.');
    }
    if (_name.isEmpty) {
      throw StateError('AutomationRuleBuilder requires a non-empty name.');
    }
    return AutomationRule(
      id: _id,
      name: _name,
      trigger: _trigger,
      condition: _condition,
      expectedMode: _expectedMode,
      expectedSecurityArmed: _expectedSecurityArmed,
      expectedEnergySaver: _expectedEnergySaver,
      actions: List<AutomationAction>.from(_actions),
      priority: _priority,
      isEnabled: _isEnabled,
    );
  }
}

/// Director that builds standard smart-home automation rules using [AutomationRuleBuilder].
abstract final class AutomationRuleDirector {
  static AutomationRule buildEcoModeRule() {
    return AutomationRuleBuilder()
        .setId('rule_eco_mode')
        .setName('Eco Energy Optimization')
        .whenTrigger(AutomationTrigger.modeChanged)
        .whenModeIs('Eco')
        .setPriority(2)
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setEnergySaver,
            description: 'Enable Auto Energy Saver',
            targetValue: true,
          ),
        )
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setDevicePower,
            description: 'Turn off Bedside Lamp',
            deviceId: 'bedroom_lamp',
            targetValue: false,
          ),
        )
        .build();
  }

  static AutomationRule buildSleepModeRule() {
    return AutomationRuleBuilder()
        .setId('rule_sleep_mode')
        .setName('Night Sleep Routine')
        .whenTrigger(AutomationTrigger.modeChanged)
        .whenModeIs('Sleep')
        .setPriority(2)
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setDevicePower,
            description: 'Turn off Smart TV',
            deviceId: 'living_tv',
            targetValue: false,
          ),
        )
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setDevicePower,
            description: 'Turn off Main Chandelier',
            deviceId: 'living_chandelier',
            targetValue: false,
          ),
        )
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setSecurityArmed,
            description: 'Arm Smart Security',
            targetValue: true,
          ),
        )
        .build();
  }

  static AutomationRule buildAwayModeRule() {
    return AutomationRuleBuilder()
        .setId('rule_away_mode')
        .setName('Away Lockdown & Power Off')
        .whenTrigger(AutomationTrigger.modeChanged)
        .whenModeIs('Away')
        .setPriority(3)
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setSecurityArmed,
            description: 'Arm Smart Security',
            targetValue: true,
          ),
        )
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setDevicePower,
            description: 'Turn off Ceiling Light',
            deviceId: 'bedroom_light',
            targetValue: false,
          ),
        )
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setDevicePower,
            description: 'Turn off Main Chandelier',
            deviceId: 'living_chandelier',
            targetValue: false,
          ),
        )
        .build();
  }

  static AutomationRule buildSecurityNightSirenRule() {
    return AutomationRuleBuilder()
        .setId('rule_security_siren')
        .setName('Armed Security Standby')
        .whenTrigger(AutomationTrigger.securityArmedChanged)
        .whenSecurityArmed(true)
        .setPriority(1)
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setDevicePower,
            description: 'Turn off Coffee Maker when armed',
            deviceId: 'kitchen_coffee',
            targetValue: false,
          ),
        )
        .build();
  }
}
