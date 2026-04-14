import 'package:flutter/material.dart';

import '../../core/widgets/glass_container.dart';
import '../../core/widgets/home_style_background.dart';
import '../../shared/providers/smart_home_provider.dart';

class EnergyScreen extends StatefulWidget {
  const EnergyScreen({super.key});

  @override
  State<EnergyScreen> createState() => _EnergyScreenState();
}

class _EnergyScreenState extends State<EnergyScreen> {
  final SmartHomeProvider _provider = SmartHomeProvider.instance;
  bool _byRooms = true;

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
        final suggestions = _provider.generateEnergySuggestions();
        final distribution = _provider.getUsageDistribution(byRooms: _byRooms);

        return HomeStyleBackground(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const Text(
                  'Power Usage',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                GlassContainer(
                  borderRadius: 20,
                  tintOpacity: 0.3,
                  child: SizedBox(
                    height: 210,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _DistributedBarChart(values: _provider.dailyUsageKwh),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('Breakdown by:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('Rooms'),
                      selected: _byRooms,
                      onSelected: (_) => setState(() => _byRooms = true),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Devices'),
                      selected: !_byRooms,
                      onSelected: (_) => setState(() => _byRooms = false),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...distribution.take(8).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _metricRow(item.key, item.value),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'AI Suggestions',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...suggestions.map(
                  (suggestion) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassContainer(
                      borderRadius: 14,
                      tintOpacity: 0.3,
                      child: ListTile(
                        leading: const Icon(Icons.auto_awesome_rounded),
                        title: Text(suggestion, style: const TextStyle(fontSize: 13)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _metricRow(String title, double value) {
    return GlassContainer(
      borderRadius: 14,
      tintOpacity: 0.3,
      child: SizedBox(
        height: 58,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              Text(
                '${value.toStringAsFixed(2)} kWh',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DistributedBarChart extends StatelessWidget {
  const _DistributedBarChart({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxVal = values.reduce((a, b) => a > b ? a : b);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(values.length, (index) {
        final value = values[index];
        final h = maxVal == 0 ? 0 : (value / maxVal) * 140;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(value.toStringAsFixed(1), style: const TextStyle(fontSize: 10)),
                const SizedBox(height: 4),
                Container(
                  height: h.toDouble(),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10202C), Color(0xFF7FA0B2)],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text('D${index + 1}', style: const TextStyle(fontSize: 10)),
              ],
            ),
          ),
        );
      }),
    );
  }
}
