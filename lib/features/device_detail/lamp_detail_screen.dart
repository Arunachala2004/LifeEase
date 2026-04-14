import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/widgets/glass_container.dart';
import '../../core/widgets/home_style_background.dart';

class LampDetailScreen extends StatefulWidget {
  const LampDetailScreen({super.key});

  @override
  State<LampDetailScreen> createState() => _LampDetailScreenState();
}

class _LampDetailScreenState extends State<LampDetailScreen> {
  double _brightness = 0.85;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeStyleBackground(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
              children: [
                const Spacer(),
                Image.asset(
                  AssetPaths.devLamp,
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.lightbulb_rounded,
                        size: 120, color: Color(0xFF5E7665));
                  },
                ),
                const SizedBox(height: 16),
                const Text('Living Room', style: TextStyle(fontSize: 14)),
                const SizedBox(height: 8),
                Text('${(_brightness * 100).round()}%',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                SizedBox(
                  width: 280,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      value: _brightness,
                      onChanged: (value) => setState(() => _brightness = value),
                      activeColor: const Color(0xFF8FAE9A),
                      inactiveColor: const Color(0xFFD9E1D8),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                GlassContainer(
                  borderRadius: 16,
                  tintOpacity: 0.3,
                  child: SizedBox(
                    height: 80,
                    width: double.infinity,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Usage Card',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                          Text('2.4 kWh',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
        ),
      ),
    );
  }
}
