import 'package:flutter/material.dart';
import 'onboarding_screen.dart';
import 'dashboard_screen.dart';
import 'preferences_service.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();


  bool isFirstTime = await PreferencesService.isFirstTime();

  runApp(FitnessApp(isFirstTime: isFirstTime));
}

class FitnessApp extends StatelessWidget {
  final bool isFirstTime;

  const FitnessApp({super.key, required this.isFirstTime});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'T-RACK',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),

      home: isFirstTime ? const OnboardingScreen() : const DashboardScreen(),
      routes: {
        '/home': (context) => const DashboardScreen(),
      },
    );
  }
}