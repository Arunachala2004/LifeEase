import 'package:flutter/material.dart';

import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/glass_container.dart';
import '../../shared/providers/smart_home_provider.dart';

class CamerasScreen extends StatefulWidget {
  const CamerasScreen({super.key});

  @override
  State<CamerasScreen> createState() => _CamerasScreenState();
}

class _CamerasScreenState extends State<CamerasScreen> {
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
        return AppScaffold(
          title: 'Cameras',
          subtitle: 'Live feed status and surveillance zones.',
          children: [
            ..._provider.cameras.map(
              (camera) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassContainer(
                  borderRadius: 20,
                  tintOpacity: 0.24,
                  child: Container(
                    height: 130,
                    padding: const EdgeInsets.all(16),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF1E8D74)
                                      .withValues(alpha: 0.18),
                                  const Color(0xFF2367A8)
                                      .withValues(alpha: 0.12),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                camera.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(camera.location),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: GlassContainer(
                            borderRadius: 12,
                            blur: 14,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Text(
                                camera.isLive ? 'LIVE' : 'OFFLINE',
                                style: TextStyle(
                                  color: camera.isLive
                                      ? Colors.green.shade800
                                      : Colors.grey.shade700,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
