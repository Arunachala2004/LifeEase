import '../models/app_notification.dart';
import '../models/automation_rule.dart';
import '../models/camera_feed.dart';
import '../models/device.dart';
import '../models/energy_snapshot.dart';
import '../models/room.dart';

class SmartHomeService {
  const SmartHomeService();

  List<Room> getRooms() {
    return const [
      Room(
        id: 'living',
        name: 'Living Room',
        devices: [
          Device(
            id: 'light_living',
            name: 'Main Light',
            type: DeviceType.light,
            isOn: true,
            relayId: 1,
            ratedAmps: 0.35,
          ),
          Device(
            id: 'ac_living',
            name: 'Air Conditioner',
            type: DeviceType.climate,
            isOn: true,
            relayId: 2,
            ratedAmps: 4.2,
          ),
          Device(
            id: 'tv_living',
            name: 'TV Plug',
            type: DeviceType.plug,
            isOn: false,
            relayId: 3,
            ratedAmps: 1.1,
          ),
        ],
      ),
      Room(
        id: 'bedroom',
        name: 'Bedroom',
        devices: [
          Device(
            id: 'light_bed',
            name: 'Bed Lamp',
            type: DeviceType.light,
            isOn: true,
            relayId: 4,
            ratedAmps: 0.2,
          ),
          Device(
            id: 'lock_bed',
            name: 'Balcony Lock',
            type: DeviceType.lock,
            isOn: true,
            relayId: 5,
            ratedAmps: 0.12,
          ),
          Device(
            id: 'sensor_bed',
            name: 'Window Sensor',
            type: DeviceType.sensor,
            isOn: false,
            relayId: 6,
            ratedAmps: 0.05,
          ),
        ],
      ),
      Room(
        id: 'kitchen',
        name: 'Kitchen',
        devices: [
          Device(
            id: 'light_kit',
            name: 'Kitchen Light',
            type: DeviceType.light,
            isOn: false,
            relayId: 7,
            ratedAmps: 0.32,
          ),
          Device(
            id: 'plug_kit',
            name: 'Coffee Plug',
            type: DeviceType.plug,
            isOn: true,
            relayId: 8,
            ratedAmps: 0.95,
          ),
        ],
      ),
      Room(
        id: 'backyard',
        name: 'Backyard',
        devices: [
          Device(
            id: 'light_back',
            name: 'Path Lights',
            type: DeviceType.light,
            isOn: true,
            relayId: 9,
            ratedAmps: 0.42,
          ),
          Device(
            id: 'cam_back',
            name: 'Gate Sensor',
            type: DeviceType.sensor,
            isOn: true,
            relayId: 10,
            ratedAmps: 0.08,
          ),
        ],
      ),
    ];
  }

  List<CameraFeed> getCameraFeeds() {
    return const [
      CameraFeed(
        id: 'cam1',
        title: 'Front Door',
        location: 'Main Entrance',
        isLive: true,
      ),
      CameraFeed(id: 'cam2', title: 'Garage', location: 'West Side', isLive: true),
      CameraFeed(id: 'cam3', title: 'Backyard', location: 'Garden', isLive: false),
      CameraFeed(id: 'cam4', title: 'Living Room', location: 'Indoor', isLive: true),
    ];
  }

  EnergySnapshot getEnergySnapshot() {
    return const EnergySnapshot(
      voltage: '230V',
      current: '4.8A',
      power: '1104W',
      totalToday: '6.4 kWh',
      totalMonth: '145.7 kWh',
    );
  }

  List<AutomationRule> getAutomationRules() {
    return const [
      AutomationRule(
        id: 'rule_1',
        title: 'Sunset Lights',
        schedule: 'Daily at Sunset',
        enabled: true,
        targetType: 'room',
        targetId: 'living',
        action: 'on',
      ),
      AutomationRule(
        id: 'rule_2',
        title: 'Night Security Lock',
        schedule: 'Daily at 10:30 PM',
        enabled: true,
        targetType: 'device',
        targetId: 'lock_bed',
        action: 'on',
      ),
      AutomationRule(
        id: 'rule_3',
        title: 'Eco Climate',
        schedule: 'Weekdays at 8:00 AM',
        enabled: false,
        targetType: 'device',
        targetId: 'ac_living',
        action: 'off',
      ),
    ];
  }

  List<AppNotification> getNotifications() {
    return [
      AppNotification(
        id: 'n1',
        title: 'Motion detected',
        body: 'Backyard camera detected movement.',
        createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
        isCritical: true,
      ),
      AppNotification(
        id: 'n2',
        title: 'Energy tip',
        body: 'You can save 12% by reducing AC usage by 1 hour.',
        createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
        isCritical: false,
      ),
      AppNotification(
        id: 'n3',
        title: 'Door locked',
        body: 'Main door was locked automatically at 10:30 PM.',
        createdAt: DateTime.now().subtract(const Duration(hours: 10)),
        isCritical: false,
      ),
    ];
  }
}
