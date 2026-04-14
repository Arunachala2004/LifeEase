import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/widgets/glass_container.dart';
import '../../core/widgets/home_style_background.dart';
import '../../shared/models/device.dart';
import '../../shared/providers/smart_home_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SmartHomeProvider _provider = SmartHomeProvider.instance;

  bool _byRooms = true;
  String? _selectedKey;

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
        final distribution = _provider.getUsageDistribution(byRooms: _byRooms);
        final selectedKey = _selectedKey ?? (distribution.isNotEmpty ? distribution.first.key : null);
        final selectedHistory = selectedKey == null
            ? _provider.dailyUsageKwh
            : (_byRooms
                ? _provider.usageHistoryForRoom(selectedKey)
                : _provider.usageHistoryForDevice(selectedKey));

        return Scaffold(
          body: HomeStyleBackground(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Energy Dashboard',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 2),
                          Text('WebSocket-driven smart relay control'),
                        ],
                      ),
                      _SocketBadge(connected: _provider.isSocketConnected),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _metricCard('Units Today', '${_provider.totalTodayKwh.toStringAsFixed(2)} kWh'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _metricCard('Units This Month', '${_provider.totalMonthKwh.toStringAsFixed(2)} kWh'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _metricCard('Estimated Bill', 'Rs ${_provider.estimatedBill.toStringAsFixed(0)}'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Room Usage'),
                        selected: _byRooms,
                        onSelected: (_) => setState(() {
                          _byRooms = true;
                          _selectedKey = null;
                        }),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Device Usage'),
                        selected: !_byRooms,
                        onSelected: (_) => setState(() {
                          _byRooms = false;
                          _selectedKey = null;
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GlassContainer(
                    borderRadius: 24,
                    tintOpacity: 0.32,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Usage Distribution',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 210,
                            child: _InteractivePie(
                              entries: distribution,
                              selectedKey: selectedKey,
                              onTapEntry: (key) => setState(() => _selectedKey = key),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...distribution.take(6).map(
                            (e) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: _segmentColor(distribution.indexOf(e)),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _resolveLabel(e.key),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text('${e.value.toStringAsFixed(2)} kWh'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassContainer(
                    borderRadius: 20,
                    tintOpacity: 0.3,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedKey == null
                                ? 'Daily Usage (House)'
                                : 'Daily Usage (${_resolveLabel(selectedKey)})',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 180,
                            child: _DailyBarChart(values: selectedHistory),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _topDevicesList(
                    title: 'Most Active Devices',
                    devices: _provider.topActiveDevices,
                    metric: (device) => '${(device.activeMinutesToday / 60).toStringAsFixed(1)} h',
                  ),
                  const SizedBox(height: 12),
                  _topDevicesList(
                    title: 'Most Power Consuming Devices',
                    devices: _provider.topPowerDevices,
                    metric: (device) => '${device.monthlyKwh.toStringAsFixed(2)} kWh',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _metricCard(String title, String value) {
    return GlassContainer(
      borderRadius: 16,
      tintOpacity: 0.28,
      child: SizedBox(
        height: 88,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(fontSize: 11, color: Color(0xAA1A2731))),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topDevicesList({
    required String title,
    required List<Device> devices,
    required String Function(Device) metric,
  }) {
    return GlassContainer(
      borderRadius: 18,
      tintOpacity: 0.28,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...devices.take(5).map(
              (device) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(device.name, overflow: TextOverflow.ellipsis)),
                    Text(metric(device), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _resolveLabel(String key) {
    if (_byRooms) {
      return _provider.roomById(key)?.name ?? key;
    }
    return _provider.deviceById(key)?.name ?? key;
  }

  Color _segmentColor(int index) {
    const palette = [
      Color(0xFF10202C),
      Color(0xFF2F5C72),
      Color(0xFF6C9DB5),
      Color(0xFF95C3D6),
      Color(0xFF6E8090),
      Color(0xFF38526A),
    ];
    return palette[index % palette.length];
  }
}

class _SocketBadge extends StatelessWidget {
  const _SocketBadge({required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: connected ? const Color(0x2232B56F) : const Color(0x22D35D5D),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        connected ? 'WS Connected' : 'WS Offline',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: connected ? const Color(0xFF1D7546) : const Color(0xFF8A2D2D),
        ),
      ),
    );
  }
}

class _InteractivePie extends StatelessWidget {
  const _InteractivePie({
    required this.entries,
    required this.selectedKey,
    required this.onTapEntry,
  });

  final List<MapEntry<String, double>> entries;
  final String? selectedKey;
  final ValueChanged<String> onTapEntry;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(child: Text('No usage data yet'));
    }

    final total = entries.fold<double>(0, (sum, e) => sum + e.value);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = min(constraints.maxWidth, constraints.maxHeight);
        final center = Offset(size / 2, size / 2);

        return Center(
          child: GestureDetector(
            onTapUp: (details) {
              final local = details.localPosition;
              final vector = local - center;
              final radius = vector.distance;
              if (radius > size / 2) {
                return;
              }

              var angle = atan2(vector.dy, vector.dx) - (-pi / 2);
              while (angle < 0) {
                angle += 2 * pi;
              }

              var cumulative = 0.0;
              for (final entry in entries) {
                final sweep = (entry.value / total) * 2 * pi;
                if (angle >= cumulative && angle <= cumulative + sweep) {
                  onTapEntry(entry.key);
                  break;
                }
                cumulative += sweep;
              }
            },
            child: CustomPaint(
              size: Size.square(size),
              painter: _PiePainter(entries: entries, selectedKey: selectedKey),
            ),
          ),
        );
      },
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter({required this.entries, required this.selectedKey});

  final List<MapEntry<String, double>> entries;
  final String? selectedKey;

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.isEmpty) {
      return;
    }

    final total = entries.fold<double>(0, (sum, e) => sum + e.value);
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    var start = -pi / 2;

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final sweep = (entry.value / total) * 2 * pi;
      final selected = entry.key == selectedKey;
      final paint = Paint()
        ..color = _segmentColor(i)
        ..style = PaintingStyle.fill;

      if (selected) {
        final mid = start + (sweep / 2);
        final dx = cos(mid) * 6;
        final dy = sin(mid) * 6;
        final shifted = rect.shift(Offset(dx, dy));
        canvas.drawArc(shifted, start, sweep, true, paint);
      } else {
        canvas.drawArc(rect, start, sweep, true, paint);
      }

      start += sweep;
    }

    final holePaint = Paint()..color = const Color(0xFFEAF0F4);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width * 0.22, holePaint);
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) {
    return oldDelegate.entries != entries || oldDelegate.selectedKey != selectedKey;
  }

  Color _segmentColor(int index) {
    const palette = [
      Color(0xFF10202C),
      Color(0xFF2F5C72),
      Color(0xFF6C9DB5),
      Color(0xFF95C3D6),
      Color(0xFF6E8090),
      Color(0xFF38526A),
    ];
    return palette[index % palette.length];
  }
}

class _DailyBarChart extends StatelessWidget {
  const _DailyBarChart({required this.values});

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
        final h = maxVal == 0 ? 0 : (value / maxVal) * 130;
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
