import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/widgets/glass_container.dart';
import '../../core/widgets/home_style_background.dart';
import '../../shared/providers/smart_home_provider.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final SmartHomeProvider _provider = SmartHomeProvider.instance;

  @override
  void initState() {
    super.initState();
    _provider.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        return HomeStyleBackground(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
                children: [
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 20),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Your Rooms',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: GridView.builder(
                      itemCount: _provider.rooms.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      itemBuilder: (context, index) {
                        final room = _provider.rooms[index];
                        return Material(
                          color: Colors.transparent,
                          child: GlassContainer(
                            borderRadius: 22,
                            blur: 22,
                            tintColor: const Color(0xFFB8CBD9),
                            tintOpacity: 0.36,
                            borderOpacity: 0.3,
                            shadowOpacity: 0.18,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(22),
                              onTap: () => Navigator.of(context).pushNamed(
                                '/room-mode',
                                arguments: room.id,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(22),
                                  gradient: const LinearGradient(
                                    colors: [Color(0x408EA8BA), Color(0x33839AAD)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.asset(
                                          _roomAsset(room.name),
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.home_rounded),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      room.name,
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    Text('${room.devices.length} devices', style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
        );
      },
    );
  }

  String _roomAsset(String roomName) {
    if (roomName.contains('Living')) {
      return AssetPaths.roomLiving;
    }
    if (roomName.contains('Bed')) {
      return AssetPaths.roomBedroom;
    }
    if (roomName.contains('Kitchen')) {
      return AssetPaths.roomKitchen;
    }
    return AssetPaths.roomDining;
  }
}
