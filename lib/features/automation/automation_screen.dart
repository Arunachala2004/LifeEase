import 'package:flutter/material.dart';

import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/glass_container.dart';
import '../../shared/providers/smart_home_provider.dart';

class AutomationScreen extends StatefulWidget {
  const AutomationScreen({super.key});

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen> {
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
          title: 'Automation',
          subtitle: 'Schedule room or device actions.',
          trailing: IconButton(
            onPressed: _showAddRuleDialog,
            icon: const Icon(Icons.add_task_rounded),
          ),
          children: [
            ..._provider.rules.map(
              (rule) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassContainer(
                  borderRadius: 20,
                  tintOpacity: 0.24,
                  child: ListTile(
                    title: Text(rule.title),
                    subtitle: Text(
                      '${rule.schedule}\n${rule.targetType.toUpperCase()} � ${rule.action.toUpperCase()}',
                    ),
                    isThreeLine: true,
                    leading: Switch(
                      value: rule.enabled,
                      onChanged: (value) => _provider.toggleRule(rule.id, value),
                    ),
                    trailing: IconButton(
                      onPressed: () => _provider.deleteAutomationRule(rule.id),
                      icon: const Icon(Icons.delete_outline_rounded),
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

  Future<void> _showAddRuleDialog() async {
    final titleController = TextEditingController();
    final scheduleController = TextEditingController(text: 'Daily 21:00');

    var targetType = 'device';
    var action = 'on';

    final roomChoices = _provider.rooms;
    String targetId = roomChoices.isNotEmpty ? roomChoices.first.id : '';

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final deviceChoices = _provider.rooms
              .expand((room) => room.devices)
              .toList();

          if (targetType == 'device' && deviceChoices.isNotEmpty) {
            if (!deviceChoices.any((d) => d.id == targetId)) {
              targetId = deviceChoices.first.id;
            }
          } else if (targetType == 'room' && roomChoices.isNotEmpty) {
            if (!roomChoices.any((r) => r.id == targetId)) {
              targetId = roomChoices.first.id;
            }
          }

          return AlertDialog(
            title: const Text('Add Schedule'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: scheduleController,
                    decoration: const InputDecoration(
                      labelText: 'Schedule',
                      hintText: 'Daily 21:00',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: targetType,
                    decoration: const InputDecoration(labelText: 'Target Type'),
                    items: const [
                      DropdownMenuItem(value: 'device', child: Text('Device')),
                      DropdownMenuItem(value: 'room', child: Text('Room')),
                    ],
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setDialogState(() {
                        targetType = value;
                        if (value == 'device' && deviceChoices.isNotEmpty) {
                          targetId = deviceChoices.first.id;
                        }
                        if (value == 'room' && roomChoices.isNotEmpty) {
                          targetId = roomChoices.first.id;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: targetId.isEmpty ? null : targetId,
                    decoration: const InputDecoration(labelText: 'Target'),
                    items: (
                      targetType == 'room'
                          ? roomChoices
                              .map(
                                (room) => DropdownMenuItem(
                                  value: room.id,
                                  child: Text(room.name),
                                ),
                              )
                              .toList()
                          : deviceChoices
                              .map(
                                (device) => DropdownMenuItem(
                                  value: device.id,
                                  child: Text(device.name),
                                ),
                              )
                              .toList()
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => targetId = value);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: action,
                    decoration: const InputDecoration(labelText: 'Action'),
                    items: const [
                      DropdownMenuItem(value: 'on', child: Text('Turn ON')),
                      DropdownMenuItem(value: 'off', child: Text('Turn OFF')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => action = value);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  _provider.addAutomationRule(
                    title: titleController.text,
                    schedule: scheduleController.text,
                    targetType: targetType,
                    targetId: targetId,
                    action: action,
                  );
                  Navigator.of(context).pop();
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}
