import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/widgets/glass_container.dart';
import '../../core/widgets/home_style_background.dart';
import '../../shared/models/device.dart';
import '../../shared/models/room.dart';
import '../../shared/providers/smart_home_provider.dart';

const double cardRadius = 16;
const Color primaryGreen = Color(0xFF8FAE9A);
const Color bgColor = Color(0xFFF6F7F5);
const Color iosAccent = Color.fromARGB(255, 14, 15, 14);
const Color glassTint = Color(0xFFB8CBD9);

enum _RoomsSection { rooms, devices }

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  final SmartHomeProvider _provider = SmartHomeProvider.instance;
  _RoomsSection _section = _RoomsSection.rooms;
  String? _lastShownError;

  void _showError(String message) {
    if (!mounted || message.trim().isEmpty) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool _validateRelayId({
    required int relayId,
    String? excludeDeviceId,
  }) {
    final upper = _provider.relayNodeCount > 0 ? _provider.relayNodeCount : 255;
    if (relayId < 1 || relayId > upper) {
      _showError('Relay ID must be between 1 and $upper.');
      return false;
    }
    final assignment = _provider.relayAssignment(
      relayId,
      excludeDeviceId: excludeDeviceId,
    );
    if (assignment != null) {
      final roomName = assignment.roomName.trim().isEmpty
          ? assignment.roomId
          : assignment.roomName;
      final deviceName = assignment.deviceName.trim().isEmpty
          ? assignment.deviceId
          : assignment.deviceName;
      final hiddenNote = assignment.visibleToCurrentUser
          ? ''
          : ' It is hidden for this user scope. Switch user profile or choose another relay.';
      _showError(
        'Relay $relayId is assigned to "$deviceName" in "$roomName".$hiddenNote',
      );
      return false;
    }
    return true;
  }

  List<Room> _sortedRooms() {
    final sorted = List<Room>.from(_provider.rooms);
    sorted.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return sorted;
  }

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
        final providerError = _provider.lastError;
        if (providerError != null && providerError != _lastShownError) {
          _lastShownError = providerError;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showError(providerError);
            _provider.clearLastError();
          });
        }

        final sortedRooms = _sortedRooms();

        return Scaffold(
          backgroundColor: bgColor,
          body: HomeStyleBackground(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Room',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.search_rounded, size: 24),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _sectionToggle(),
                const SizedBox(height: 10),
                _actionButtons(),
                const SizedBox(height: 12),
                Expanded(
                  child: _section == _RoomsSection.rooms
                      ? GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.78,
                          children: sortedRooms
                              .map((room) => _roomCard(context, room))
                              .toList(),
                        )
                      : _deviceHierarchyView(sortedRooms),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionToggle() {
    return GlassContainer(
      borderRadius: 18,
      blur: 18,
      tintColor: const Color(0xFF9FB2C0),
      tintOpacity: 0.26,
      borderOpacity: 0.26,
      shadowOpacity: 0.12,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0x66D5DCE1),
        ),
        child: SizedBox(
          height: 34,
          child: CupertinoSlidingSegmentedControl<_RoomsSection>(
            groupValue: _section,
            backgroundColor: Colors.transparent,
            thumbColor: Colors.white,
            padding: EdgeInsets.zero,
            children: const {
              _RoomsSection.rooms: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Room',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10202C),
                  ),
                ),
              ),
              _RoomsSection.devices: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Devices',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10202C),
                  ),
                ),
              ),
            },
            onValueChanged: (value) {
              if (value != null) {
                setState(() => _section = value);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _roomCard(BuildContext context, Room room) {
    final hasDevices = room.devices.isNotEmpty;
    final roomOn = room.activeDevices > 0;
    final imagePath = _getRoomImagePath(room.name);

    return GlassContainer(
      borderRadius: 22,
      blur: 22,
      tintColor: glassTint,
      tintOpacity: 0.36,
      borderOpacity: 0.3,
      shadowOpacity: 0.18,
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
            Container(
              height: 62,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x66E6F0F7)),
                color: const Color(0x2BCEE0EC),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(Icons.home_rounded,
                          color: Colors.blueGrey[300], size: 30),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      room.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF10202C),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${room.devices.length} devices',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xAA1E2D38)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  roomOn ? 'ON' : 'OFF',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF10202C),
                  ),
                ),
                Switch.adaptive(
                  value: roomOn,
                  activeTrackColor: iosAccent,
                  activeThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0x66D6DEE6),
                  onChanged: hasDevices
                      ? (value) {
                          _provider.setRoomDevices(room.id, value);
                          if (mounted) {
                            setState(() {});
                          }
                        }
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _showAddRoomDialog,
            icon: const Icon(Icons.add_home_rounded, size: 18),
            label: const Text('Add Room'),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0x5588A0B2)),
              foregroundColor: const Color(0xFF10202C),
              backgroundColor: const Color(0x22FFFFFF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _provider.rooms.isEmpty ? null : _showAddDeviceDialog,
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: const Text('Add Device'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10202C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddRoomDialog() async {
    final controller = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Room'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Room Name',
              hintText: 'e.g., Study Room',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                    final trimmed = controller.text.trim();
                    if (trimmed.isEmpty) {
                      _showError('Room name is required.');
                      return;
                    }
                _provider.addRoom(controller.text);
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddDeviceDialog() async {
    final deviceNameController = TextEditingController();
    final relayIdController = TextEditingController();
    final ratedAmpsController = TextEditingController(text: '0.5');
    final sortedRooms = _sortedRooms();
    if (sortedRooms.isEmpty) {
      return;
    }

    var selectedRoomId = sortedRooms.first.id;
    var selectedType = DeviceType.light;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Device'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: deviceNameController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Device Name',
                      hintText: 'e.g., Desk Lamp',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRoomId,
                    decoration: const InputDecoration(labelText: 'Room (root node)'),
                    items: sortedRooms
                        .map(
                          (room) => DropdownMenuItem<String>(
                            value: room.id,
                            child: Text(room.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedRoomId = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: relayIdController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Relay ID',
                      hintText: '1 - ${_provider.relayNodeCount > 0 ? _provider.relayNodeCount : 255}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ratedAmpsController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Current (A)',
                      hintText: '0.5',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<DeviceType>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Device Type'),
                    items: DeviceType.values
                        .map(
                          (type) => DropdownMenuItem<DeviceType>(
                            value: type,
                            child: Text(type.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedType = value);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final trimmedName = deviceNameController.text.trim();
                    if (trimmedName.isEmpty) {
                      _showError('Device name is required.');
                      return;
                    }
                    final relayId = int.tryParse(relayIdController.text.trim());
                    if (relayId == null) {
                      _showError('Relay ID is required.');
                      return;
                    }
                    if (!_validateRelayId(relayId: relayId)) {
                      return;
                    }
                    final amps = double.tryParse(ratedAmpsController.text.trim()) ?? 0.5;
                    _provider.addDeviceToRoom(
                      selectedRoomId,
                      deviceNameController.text,
                      selectedType,
                      relayId: relayId,
                      ratedAmps: amps,
                    );
                    Navigator.of(context).pop();
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _deviceHierarchyView(List<Room> sortedRooms) {
    return ListView.separated(
      itemCount: sortedRooms.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final room = sortedRooms[index];
        return _roomRootNode(room);
      },
    );
  }

  Widget _roomRootNode(Room room) {
    final roomOn = room.activeDevices > 0;

    return GlassContainer(
      borderRadius: 20,
      blur: 20,
      tintColor: glassTint,
      tintOpacity: 0.34,
      borderOpacity: 0.3,
      shadowOpacity: 0.14,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0x408EA8BA), Color(0x33839AAD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: true,
            maintainState: true,
            tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                _getRoomImagePath(room.name),
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0x2BCEE0EC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.home_rounded, color: Color(0xFF10202C), size: 20),
                  );
                },
              ),
            ),
            title: Text(
              room.name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF10202C),
              ),
            ),
            subtitle: Text(
              '${room.devices.length} devices',
              style: const TextStyle(fontSize: 12, color: Color(0xAA1E2D38)),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded, size: 18),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditRoomDialog(room);
                    }
                    if (value == 'delete') {
                      _provider.clearLastError();
                      _provider.deleteRoom(room.id);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit Room')),
                    PopupMenuItem(value: 'delete', child: Text('Delete Room')),
                  ],
                ),
                Text(
                  roomOn ? 'ON' : 'OFF',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF10202C),
                  ),
                ),
                const SizedBox(width: 8),
                Switch.adaptive(
                  value: roomOn,
                  activeTrackColor: iosAccent,
                  activeThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0x66D6DEE6),
                  onChanged: (value) {
                    _provider.setRoomDevices(room.id, value);
                    if (mounted) {
                      setState(() {});
                    }
                  },
                ),
              ],
            ),
            children: [
              for (final device in room.devices)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _deviceLeafNode(room, device),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _deviceLeafNode(Room room, Device device) {
    final imagePath = _getDeviceImagePath(device.name);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x55E6F0F7)),
        color: const Color(0x2BCEE0EC),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              imagePath,
              width: 34,
              height: 34,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0x30FFFFFF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.devices_rounded, size: 18, color: Color(0xFF10202C)),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  device.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10202C),
                  ),
                ),
                Text(
                  'Relay ${device.relayId} • ${device.ratedAmps.toStringAsFixed(2)}A',
                  style: const TextStyle(fontSize: 11, color: Color(0xAA1E2D38)),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz_rounded, size: 18),
            onSelected: (value) {
              if (value == 'edit') {
                _showEditDeviceDialog(room, device);
              }
              if (value == 'delete') {
                _provider.clearLastError();
                _provider.deleteDevice(room.id, device.id);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit Device')),
              PopupMenuItem(value: 'delete', child: Text('Delete Device')),
            ],
          ),
          Text(
            device.isOn ? 'ON' : 'OFF',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF10202C),
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: device.isOn,
            activeTrackColor: iosAccent,
            activeThumbColor: Colors.white,
            inactiveTrackColor: const Color(0x66D6DEE6),
            onChanged: (value) {
              _provider.toggleDevice(room.id, device.id, value);
              if (mounted) {
                setState(() {});
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showEditRoomDialog(Room room) async {
    final controller = TextEditingController(text: room.name);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Room'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Room Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              _provider.editRoom(room.id, controller.text);
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditDeviceDialog(Room room, Device device) async {
    final nameController = TextEditingController(text: device.name);
    final relayController = TextEditingController(text: device.relayId.toString());
    final ampsController = TextEditingController(text: device.ratedAmps.toStringAsFixed(2));

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Device'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Device Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: relayController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Relay ID'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ampsController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Current (A)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final trimmedName = nameController.text.trim();
              if (trimmedName.isEmpty) {
                _showError('Device name is required.');
                return;
              }
              final relay = int.tryParse(relayController.text.trim()) ?? device.relayId;
              if (!_validateRelayId(relayId: relay, excludeDeviceId: device.id)) {
                return;
              }
              final amps = double.tryParse(ampsController.text.trim()) ?? device.ratedAmps;
              _provider.editDevice(
                roomId: room.id,
                deviceId: device.id,
                name: nameController.text,
                relayId: relay,
                ratedAmps: amps,
              );
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _getRoomImagePath(String roomName) {
    switch (roomName.toLowerCase()) {
      case 'living room':
        return AssetPaths.roomLiving;
      case 'bedroom':
        return AssetPaths.roomBedroom;
      case 'kitchen':
        return AssetPaths.roomKitchen;
      case 'bathroom':
        return AssetPaths.roomBathroom;
      case 'dining room':
        return AssetPaths.roomDining;
      default:
        return AssetPaths.roomLiving;
    }
  }

  String _getDeviceImagePath(String deviceName) {
    final lower = deviceName.toLowerCase();

    if (lower.contains('lamp') || lower.contains('light')) {
      return AssetPaths.devLamp;
    }
    if (lower.contains('ac') || lower.contains('air conditioner')) {
      return AssetPaths.devAc;
    }
    if (lower.contains('tv')) {
      return AssetPaths.devTv;
    }
    if (lower.contains('speaker')) {
      return AssetPaths.devSpeaker;
    }
    if (lower.contains('fan')) {
      return AssetPaths.devFan;
    }
    if (lower.contains('plug')) {
      return AssetPaths.devTv;
    }

    return AssetPaths.devLamp;
  }
}
