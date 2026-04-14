import 'device.dart';

class Room {
  final String id;
  final String name;
  final List<Device> devices;

  const Room({
    required this.id,
    required this.name,
    required this.devices,
  });

  Room copyWith({
    String? id,
    String? name,
    List<Device>? devices,
  }) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      devices: devices ?? this.devices,
    );
  }

  int get activeDevices => devices.where((device) => device.isOn).length;

  factory Room.fromJson(Map<String, dynamic> json) {
    final rawDevices = (json['devices'] as List<dynamic>? ?? const []);
    return Room(
      id: (json['id'] ?? json['room_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      devices: rawDevices
          .whereType<Map<String, dynamic>>()
          .map(Device.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'devices': devices.map((e) => e.toJson()).toList(),
    };
  }
}
