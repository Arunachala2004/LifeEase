   import 'dart:async';

import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/automation/automation_screen.dart';
import 'features/cameras/cameras_screen.dart';
import 'features/device_detail/lamp_detail_screen.dart';
import 'features/devices/devices_screen.dart';
import 'features/energy/energy_screen.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/splash_screens.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/room_mode/room_smart_mode_screen.dart';
import 'features/rooms/rooms_screen.dart';
import 'features/voice/voice_assistant_screen.dart';
import 'navigation/main_navigation.dart';
import 'shared/providers/smart_home_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize provider in background to avoid blocking UI startup
  unawaited(SmartHomeProvider.instance.initialize());
  runApp(const SmartHomeApp());
}

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Home',
      theme: AppTheme.lightTheme,
      home: const SplashScreenOne(),
      routes: {
        '/splash2': (context) => const SplashScreenTwo(),
        '/login': (context) => const LoginScreen(),
        '/app': (context) => const MainNavigation(),
        '/home': (context) => const HomeScreen(),
        '/automation': (context) => const AutomationScreen(),
        '/energy': (context) => const EnergyScreen(),
        '/rooms': (context) => const RoomsScreen(),
        '/devices': (context) => const DevicesScreen(),
        '/room-mode': (context) => const RoomSmartModeScreen(),
        '/device/lamp': (context) => const LampDetailScreen(),
        '/voice': (context) => const VoiceAssistantScreen(),
        '/cameras': (context) => const CamerasScreen(),
        '/alerts': (context) => const NotificationsScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
