import 'package:flutter/material.dart';

import '../../core/widgets/glass_container.dart';
import '../../core/widgets/home_style_background.dart';
import '../../shared/providers/smart_home_provider.dart';

class RoomSmartModeScreen extends StatefulWidget {
  const RoomSmartModeScreen({super.key});

  @override
  State<RoomSmartModeScreen> createState() => _RoomSmartModeScreenState();
}

class _RoomSmartModeScreenState extends State<RoomSmartModeScreen> {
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
        if (_provider.rooms.isEmpty) {
          return HomeStyleBackground(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                'No rooms available.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          );
        }

        final roomIdArg = ModalRoute.of(context)?.settings.arguments;
        final selectedRoomId = roomIdArg is String ? roomIdArg : null;
        final room = (selectedRoomId != null
                ? _provider.roomById(selectedRoomId)
                : null) ??
            _provider.rooms.first;

        return HomeStyleBackground(
          padding: const EdgeInsets.only(top: 0),
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          room.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    for (final device in room.devices)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: Colors.transparent,
                          child: GlassContainer(
                            borderRadius: 16,
                            tintOpacity: 0.28,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: const Color(0x2BCEE0EC),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF8FAE9A)
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.lightbulb_rounded,
                                      size: 18,
                                      color: Color(0xFF5E7665),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          device.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Smart Mode',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.black.withValues(
                                              alpha: 0.55,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch.adaptive(
                                    value: device.isOn,
                                    activeTrackColor:
                                        const Color(0xFF8FAE9A),
                                    activeThumbColor: Colors.white,
                                    onChanged: (value) {
                                      _provider.toggleDevice(
                                        room.id,
                                        device.id,
                                        value,
                                      );
                                      if (mounted) {
                                        setState(() {});
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => _provider.setRoomDevices(room.id, false),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('TURN OFF ALL'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
