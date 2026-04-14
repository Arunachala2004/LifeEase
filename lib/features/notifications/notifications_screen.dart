import 'package:flutter/material.dart';

import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/glass_container.dart';
import '../../shared/providers/smart_home_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final SmartHomeProvider _provider = SmartHomeProvider.instance;

  @override
  void initState() {
    super.initState();
    _provider.initialize();
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final delta = now.difference(date);
    if (delta.inMinutes < 60) {
      return '${delta.inMinutes}m ago';
    }
    if (delta.inHours < 24) {
      return '${delta.inHours}h ago';
    }
    return '${delta.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        return AppScaffold(
          title: 'Notifications',
          subtitle: 'Security and system activity updates.',
          children: [
            ..._provider.notifications.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassContainer(
                  borderRadius: 20,
                  tintOpacity: 0.24,
                  child: ListTile(
                    leading: Icon(
                      item.isCritical
                          ? Icons.warning_amber_rounded
                          : Icons.info_outline,
                      color: item.isCritical
                          ? Colors.orange.shade700
                          : Colors.blueGrey,
                    ),
                    title: Text(item.title),
                    subtitle: Text(item.body),
                    trailing: Text(_formatTime(item.createdAt)),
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
