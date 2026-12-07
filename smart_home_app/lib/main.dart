import 'package:flutter/material.dart';
import 'package:smart_home_app/core/auth/login.dart';
import 'package:smart_home_app/core/services/app_state.dart';
import 'package:smart_home_app/features/dashboardscreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Smart Home App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: appState.darkMode ? Brightness.dark : Brightness.light,
            colorSchemeSeed: const Color(0xff214D3D),
          ),
          home: appState.isSignedIn
              ? const DashboardScreen()
              : const Login(),
        );
      },
    );
  }
}
