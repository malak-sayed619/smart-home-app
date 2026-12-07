import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/features/dashboardscreen.dart';

void main() {
  setUp(() {
    AppState.instance.reset();
  });

  test('AutomationRuleBuilder constructs custom rules step by step', () {
    final rule = AutomationRuleBuilder()
        .setId('custom_night_lock')
        .setName('Night Lock Routine')
        .whenTrigger(AutomationTrigger.modeChanged)
        .whenModeIs('Sleep')
        .setPriority(5)
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setNightSiren,
            description: 'Enable night siren',
            targetValue: true,
          ),
        )
        .build();

    expect(rule.id, 'custom_night_lock');
    expect(rule.name, 'Night Lock Routine');
    expect(rule.trigger, AutomationTrigger.modeChanged);
    expect(rule.condition, 'Home mode is Sleep');
    expect(rule.priority, 5);
    expect(rule.isEnabled, isTrue);
    expect(rule.actions.length, 1);
    expect(
      () => rule.actions.add(
        const AutomationAction(
          type: AutomationActionType.setEnergySaver,
          description: 'Invalid mutation',
          targetValue: false,
        ),
      ),
      throwsUnsupportedError,
    );
  });

  test('AutomationRuleBuilder validates required id and name', () {
    expect(
      () => AutomationRuleBuilder().setName('Missing ID').build(),
      throwsStateError,
    );
    expect(
      () => AutomationRuleBuilder().setId('missing_name').build(),
      throwsStateError,
    );
  });

  test('AppState evaluates Builder-created rules on mode changes', () {
    final appState = AppState.instance;
    expect(appState.automationRules.length, 4);
    expect(appState.enabledAutomationRulesCount, 4);

    // Initially Living Room TV and Chandelier are ON.
    final livingRoom = appState.roomById('living_room');
    expect(livingRoom.devices.firstWhere((d) => d.id == 'living_tv').isOn, isTrue);
    expect(
      livingRoom.devices.firstWhere((d) => d.id == 'living_chandelier').isOn,
      isTrue,
    );

    // Switching to Sleep runs the Sleep Mode rule built by AutomationRuleDirector.
    appState.setActiveMode('Sleep');

    expect(appState.lastTriggeredRuleName, 'Night Sleep Routine');
    expect(livingRoom.devices.firstWhere((d) => d.id == 'living_tv').isOn, isFalse);
    expect(
      livingRoom.devices.firstWhere((d) => d.id == 'living_chandelier').isOn,
      isFalse,
    );
    expect(appState.securityArmed, isTrue);
  });

  test('Custom rule added via AutomationRuleBuilder integrates with AppState', () {
    final appState = AppState.instance;
    final customRule = AutomationRuleBuilder()
        .setId('custom_eco_siren')
        .setName('Eco Quiet Mode')
        .whenTrigger(AutomationTrigger.energySaverToggled)
        .whenEnergySaver(true)
        .addAction(
          const AutomationAction(
            type: AutomationActionType.setDevicePower,
            description: 'Turn off Bedroom Fan',
            deviceId: 'bedroom_fan',
            targetValue: false,
          ),
        )
        .build();

    appState.addAutomationRule(customRule);
    appState.setEnergySaver(true);

    expect(appState.lastTriggeredRuleName, 'Eco Quiet Mode');
    final bedroom = appState.roomById('bedroom');
    expect(bedroom.devices.firstWhere((d) => d.id == 'bedroom_fan').isOn, isFalse);

    appState.toggleAutomationRule('custom_eco_siren');
    expect(customRule.isEnabled, isFalse);
  });

  testWidgets('Tapping Sleep mode on DashboardScreen executes automation rule',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pump();

    expect(find.text('8/12 Devices On'), findsOneWidget);

    await tester.tap(find.text('Sleep'));
    await tester.pump();

    expect(find.text('Mode: Sleep'), findsOneWidget);
    expect(find.text('6/12 Devices On'), findsOneWidget);
  });
}
