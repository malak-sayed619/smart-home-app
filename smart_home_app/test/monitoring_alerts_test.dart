import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/features/dashboardscreen.dart';
import 'package:smart_home_app/features/monitoring_alerts_screen.dart';

void main() {
  setUp(() {
    AppState.instance.reset();
  });
  testWidgets('Bottom bar replaces calendar with Monitoring & Alerts navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pump();

    expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);
    expect(find.byIcon(Icons.notifications_active_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_active_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(MonitoringAlertsScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Monitoring & Alerts'),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.notifications_active), findsOneWidget);
  });

  testWidgets('MonitoringAlertsScreen filters and resolves alerts',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MonitoringAlertsScreen()));
    await tester.pump();

    expect(find.text('Live Monitoring Active'), findsOneWidget);
    expect(find.text('3 Active Alerts'), findsOneWidget);
    expect(find.text('3/4 Sensors Online'), findsOneWidget);
    expect(find.text('Front Door Motion Detected'), findsOneWidget);
    expect(find.text('High Kitchen Humidity (72%)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Critical'));
    await tester.pumpAndSettle();

    expect(find.text('Front Door Motion Detected'), findsOneWidget);
    expect(find.text('High Kitchen Humidity (72%)'), findsNothing);

    await tester.tap(find.text('Resolve All'));
    await tester.pumpAndSettle();

    expect(find.text('All Systems Clear'), findsOneWidget);
    expect(find.text('0 Active Alerts'), findsOneWidget);
  });
}
