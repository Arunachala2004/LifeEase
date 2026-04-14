import 'package:flutter/material.dart';
import '../features/home/home_screen.dart';
import '../features/devices/devices_screen.dart';
import '../features/energy/energy_screen.dart';
import '../features/rooms/rooms_screen.dart';
import '../features/voice/voice_assistant_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int index = 0;

  final screens = [
    const HomeScreen(),
    const RoomsScreen(),
    const DevicesScreen(),
    const EnergyScreen(),
    const VoiceAssistantScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey(index),
          child: screens[index],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(5, (i) {
              final isSelected = index == i;
              final color = isSelected
                  ? const Color(0xFF2E2E2E)
                  : const Color(0xFFA0A0A0);

              return IconButton(
                onPressed: () => setState(() => index = i),
                icon: Icon(_icons[i], size: 24, color: color),
                splashRadius: 22,
                tooltip: _labels[i],
              );
            }),
          ),
        ),
      ),
    );
  }

  final _icons = [
    Icons.home,
    Icons.meeting_room,
    Icons.devices,
    Icons.bolt,
    Icons.mic,
  ];

  final _labels = [
    'Home',
    'Rooms',
    'Devices',
    'Energy',
    'Voice',
  ];
}
