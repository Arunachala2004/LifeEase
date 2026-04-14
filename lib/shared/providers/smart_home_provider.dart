import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';
import '../models/automation_rule.dart';
import '../models/camera_feed.dart';
import '../models/device.dart';
import '../models/energy_snapshot.dart';
import '../models/room.dart';
import '../services/backend_api_service.dart';
import '../services/smart_home_service.dart';
import '../services/websocket_relay_service.dart';

class RelayAssignment {
  const RelayAssignment({
    required this.relayId,
    required this.roomId,
    required this.roomName,
    required this.deviceId,
    required this.deviceName,
    required this.visibleToCurrentUser,
  });

  final int relayId;
  final String roomId;
  final String roomName;
  final String deviceId;
  final String deviceName;
  final bool visibleToCurrentUser;
}

class SmartHomeProvider extends ChangeNotifier {
  SmartHomeProvider._();

  static final SmartHomeProvider instance = SmartHomeProvider._();

  static const String _webSocketAddressKey = 'websocket_address';
  static const String _relayNodeCountKey = 'relay_node_count';
  static const String _magicWordKey = 'voice_magic_word';
  static const String _backendBaseUrlKey = 'backend_base_url';
  static const String _currentUserIdKey = 'current_user_id';
  static const String _userDeviceScopeKey = 'user_device_scope';
  static const String _defaultBackendBaseUrl = 'http://10.142.242.90:8000';
  static const List<String> _legacyBackendBaseUrls = <String>[
    'http://10.0.2.2:8000',
    'http://10.252.125.90:8000',
  ];

  final SmartHomeService _fallbackService = const SmartHomeService();
  final RelayWebSocketService _socketService = RelayWebSocketService();

  final Map<String, List<double>> _roomHistory = <String, List<double>>{};
  final Map<String, List<double>> _deviceHistory = <String, List<double>>{};

  late BackendApiService _api;
  SharedPreferences? _preferences;
  StreamSubscription<Map<String, dynamic>>? _socketSubscription;

  List<Room> _rooms = const [];
  List<Room> _allRooms = const [];
  List<CameraFeed> _cameras = const [];
  List<AutomationRule> _rules = const [];
  List<AppNotification> _notifications = const [];
  EnergySnapshot _energy = const EnergySnapshot(
    voltage: '-',
    current: '-',
    power: '-',
    totalToday: '-',
    totalMonth: '-',
  );

  Map<String, double> _roomUsage = const {};
  Map<String, double> _deviceUsage = const {};
  List<double> _dailyUsageKwh = const [0, 0, 0, 0, 0, 0, 0];
  List<String> _suggestions = const [];

  String _webSocketAddress = '';
  int _relayNodeCount = 0;
  bool _socketConnected = false;
  String _magicWord = 'liftease';
  String _backendBaseUrl = _defaultBackendBaseUrl;
  String _currentUserId = 'guest';
  final Map<String, Set<String>> _userDeviceScope = <String, Set<String>>{};
  String? _lastError;
  bool _initialized = false;

  List<Room> get rooms => _rooms;
  List<CameraFeed> get cameras => _cameras;
  List<AutomationRule> get rules => _rules;
  List<AppNotification> get notifications => _notifications;
  EnergySnapshot get energy => _energy;
  List<double> get dailyUsageKwh => _dailyUsageKwh;
  String get webSocketAddress => _webSocketAddress;
  int get relayNodeCount => _relayNodeCount;
  bool get isSocketConnected => _socketConnected;
  String get magicWord => _magicWord;
  String get backendBaseUrl => _backendBaseUrl;
  String get currentUserId => _currentUserId;
  String? get lastError => _lastError;
  Set<int> get usedRelayIds => <int>{
        for (final room in _allRooms)
          for (final device in room.devices) device.relayId,
      };

  bool isRelayIdAvailable(int relayId, {String? excludeDeviceId}) {
    if (relayId <= 0) {
      return false;
    }
    for (final room in _allRooms) {
      for (final device in room.devices) {
        if (device.relayId != relayId) {
          continue;
        }
        if (excludeDeviceId != null && device.id == excludeDeviceId) {
          continue;
        }
        return false;
      }
    }
    return true;
  }

  RelayAssignment? relayAssignment(int relayId, {String? excludeDeviceId}) {
    if (relayId <= 0) {
      return null;
    }

    for (final room in _allRooms) {
      for (final device in room.devices) {
        if (device.relayId != relayId) {
          continue;
        }
        if (excludeDeviceId != null && device.id == excludeDeviceId) {
          continue;
        }

        final isVisible = _rooms.any(
          (visibleRoom) =>
              visibleRoom.id == room.id &&
              visibleRoom.devices.any((visibleDevice) => visibleDevice.id == device.id),
        );

        return RelayAssignment(
          relayId: relayId,
          roomId: room.id,
          roomName: room.name,
          deviceId: device.id,
          deviceName: device.name,
          visibleToCurrentUser: isVisible,
        );
      }
    }

    return null;
  }

  void clearLastError() {
    if (_lastError == null) {
      return;
    }
    _lastError = null;
    notifyListeners();
  }

  double get totalTodayKwh {
    final sum = _rooms
        .expand((room) => room.devices)
        .fold<double>(0, (acc, device) => acc + device.dailyKwh);
    if (sum > 0) {
      return sum;
    }
    return _parseEnergy(_energy.totalToday);
  }

  double get totalMonthKwh {
    final sum = _rooms
        .expand((room) => room.devices)
        .fold<double>(0, (acc, device) => acc + device.monthlyKwh);
    if (sum > 0) {
      return sum;
    }
    return _parseEnergy(_energy.totalMonth);
  }

  double get estimatedBill {
    final fallback = totalMonthKwh * 8.5;
    return fallback;
  }

  Map<String, double> get roomUsageKwh {
    if (_roomUsage.isNotEmpty) {
      return _roomUsage;
    }
    return {
      for (final room in _rooms)
        room.id: room.devices.fold<double>(0, (sum, d) => sum + d.monthlyKwh),
    };
  }

  Map<String, double> get deviceUsageKwh {
    if (_deviceUsage.isNotEmpty) {
      return _deviceUsage;
    }
    final map = <String, double>{};
    for (final room in _rooms) {
      for (final device in room.devices) {
        map[device.id] = device.monthlyKwh;
      }
    }
    return map;
  }

  List<Device> get topPowerDevices {
    final devices = _rooms.expand((r) => r.devices).toList();
    devices.sort((a, b) => b.monthlyKwh.compareTo(a.monthlyKwh));
    return devices.take(5).toList();
  }

  List<Device> get topActiveDevices {
    final devices = _rooms.expand((r) => r.devices).toList();
    devices.sort((a, b) => b.activeMinutesToday.compareTo(a.activeMinutesToday));
    return devices.take(5).toList();
  }

  Room? roomById(String id) {
    for (final room in _rooms) {
      if (room.id == id) {
        return room;
      }
    }
    return null;
  }

  Device? deviceById(String id) {
    for (final room in _rooms) {
      for (final device in room.devices) {
        if (device.id == id) {
          return device;
        }
      }
    }
    return null;
  }

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    _preferences ??= await SharedPreferences.getInstance();
    _webSocketAddress = _preferences?.getString(_webSocketAddressKey) ?? '';
    _relayNodeCount = _preferences?.getInt(_relayNodeCountKey) ?? 0;
    _magicWord = _preferences?.getString(_magicWordKey) ?? 'liftease';
    _backendBaseUrl = _preferences?.getString(_backendBaseUrlKey) ?? _defaultBackendBaseUrl;
    if (_legacyBackendBaseUrls.contains(_backendBaseUrl)) {
      _backendBaseUrl = _defaultBackendBaseUrl;
      await _preferences!.setString(_backendBaseUrlKey, _backendBaseUrl);
    }
    _currentUserId = _normalizeUserId(_preferences?.getString(_currentUserIdKey));
    _loadUserDeviceScope(_preferences?.getString(_userDeviceScopeKey));
    _ensureScopeForCurrentUser(createIfMissing: true);
    _api = BackendApiService(baseUrl: _backendBaseUrl);

    _cameras = _fallbackService.getCameraFeeds();
    _notifications = _fallbackService.getNotifications();

    await _refreshFromBackend();

    _initialized = true;
    notifyListeners();

    if (_webSocketAddress.isNotEmpty) {
      unawaited(connectWebSocket());
    }
  }

  Future<void> setCurrentUserId(String userId) async {
    final normalized = _normalizeUserId(userId);
    if (normalized == _currentUserId) {
      return;
    }

    _currentUserId = normalized;
    _ensureScopeForCurrentUser(createIfMissing: true);

    _preferences ??= await SharedPreferences.getInstance();
    await _preferences!.setString(_currentUserIdKey, _currentUserId);
    await _saveUserDeviceScope();

    _applyUserScope();
    notifyListeners();
  }

  Future<void> setBackendBaseUrl(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _backendBaseUrl = trimmed;
    _api.baseUrl = trimmed;
    _preferences ??= await SharedPreferences.getInstance();
    await _preferences!.setString(_backendBaseUrlKey, _backendBaseUrl);
    notifyListeners();
    unawaited(_refreshFromBackend());
  }

  Future<void> setConnectionConfig({
    required String address,
    required int relayNodeCount,
  }) async {
    final normalizedAddress = address.trim();
    if (normalizedAddress.isEmpty || relayNodeCount <= 0) {
      return;
    }

    _webSocketAddress = normalizedAddress;
    _relayNodeCount = relayNodeCount;

    _preferences ??= await SharedPreferences.getInstance();
    await _preferences!.setString(_webSocketAddressKey, _webSocketAddress);
    await _preferences!.setInt(_relayNodeCountKey, _relayNodeCount);

    try {
      await _api.setWsSettings(
        wsUrl: _normalizeWsAddress(_webSocketAddress),
        relayNodes: _relayNodeCount,
      );
    } catch (_) {
      // Keep local config even when backend is offline.
    }

    notifyListeners();
  }

  Future<void> setWebSocketAddress(String address) async {
    await setConnectionConfig(
      address: address,
      relayNodeCount: _relayNodeCount == 0 ? 1 : _relayNodeCount,
    );
  }

  Future<void> setMagicWord(String value) async {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) {
      return;
    }
    _magicWord = normalized;
    _preferences ??= await SharedPreferences.getInstance();
    await _preferences!.setString(_magicWordKey, _magicWord);
    try {
      await _api.setMagicWord(_magicWord);
    } catch (_) {
      // keep local value
    }
    notifyListeners();
  }

  Future<void> connectWebSocket() async {
    try {
      await _socketService.connect(_api.liveWsUrl);
      _socketSubscription?.cancel();
      _socketSubscription = _socketService.messages.listen(
        _handleLiveMessage,
        onError: (_, __) {
          _socketConnected = false;
          notifyListeners();
        },
      );
      _socketConnected = _socketService.isConnected;
    } catch (_) {
      _socketConnected = false;
    }
    notifyListeners();
  }

  Future<void> disconnectWebSocket() async {
    await _socketSubscription?.cancel();
    _socketSubscription = null;
    await _socketService.disconnect();
    _socketConnected = false;
    notifyListeners();
  }

  void toggleRule(String id, bool enabled) {
    _rules = _rules.map((rule) => rule.id == id ? rule.copyWith(enabled: enabled) : rule).toList();
    notifyListeners();
    unawaited(_api.updateSchedule(id, {'enabled': enabled}));
  }

  void addAutomationRule({
    required String title,
    required String schedule,
    required String targetType,
    required String targetId,
    required String action,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty || targetId.trim().isEmpty) {
      return;
    }

    unawaited(_createRule(
      title: trimmedTitle,
      schedule: schedule,
      targetType: targetType,
      targetId: targetId,
      action: action,
    ));
  }

  void deleteAutomationRule(String id) {
    _rules = _rules.where((rule) => rule.id != id).toList();
    notifyListeners();
    unawaited(_api.deleteSchedule(id));
  }

  void toggleDevice(String roomId, String deviceId, bool isOn) {
    _allRooms = _allRooms.map((room) {
      if (room.id != roomId) {
        return room;
      }
      return room.copyWith(
        devices: room.devices
            .map((device) => device.id == deviceId ? device.copyWith(isOn: isOn) : device)
            .toList(),
      );
    }).toList();
    _applyUserScope();
    notifyListeners();

    final device = deviceById(deviceId);
    if (device != null) {
      unawaited(_toggleDeviceRemote(relayId: device.relayId, isOn: isOn));
    }
    unawaited(_refreshDashboardOnly());
  }

  void setRoomDevices(String roomId, bool isOn) {
    final room = roomById(roomId);
    if (room == null) {
      return;
    }
    for (final device in room.devices) {
      toggleDevice(roomId, device.id, isOn);
    }
  }

  void addRoom(String roomName) {
    final trimmed = roomName.trim();
    if (trimmed.isEmpty) {
      return;
    }
    unawaited(_addRoom(trimmed));
  }

  void editRoom(String roomId, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _allRooms = _allRooms.map((room) => room.id == roomId ? room.copyWith(name: trimmed) : room).toList();
    _applyUserScope();
    notifyListeners();
    unawaited(_updateRoomRemote(roomId: roomId, name: trimmed));
  }

  void deleteRoom(String roomId) {
    _allRooms = _allRooms.where((room) => room.id != roomId).toList();
    _applyUserScope();
    notifyListeners();
    unawaited(_deleteRoomRemote(roomId));
  }

  void addDeviceToRoom(
    String roomId,
    String deviceName,
    DeviceType type, {
    bool isOn = false,
    int? relayId,
    double ratedAmps = 0.5,
    double ratedVoltage = 230,
  }) {
    final name = deviceName.trim();
    if (name.isEmpty) {
      return;
    }

    final resolvedRelay = relayId ?? _nextAvailableRelayId();
    if (resolvedRelay <= 0) {
      return;
    }

    unawaited(_addDevice(
      roomId: roomId,
      name: name,
      type: type,
      isOn: isOn,
      relayId: resolvedRelay,
      ratedAmps: ratedAmps,
      ratedVoltage: ratedVoltage,
    ));
  }

  void editDevice({
    required String roomId,
    required String deviceId,
    required String name,
    required int relayId,
    required double ratedAmps,
  }) {
    final existing = _allRooms
        .expand((room) => room.devices)
        .cast<Device?>()
        .firstWhere((device) => device?.id == deviceId, orElse: () => null);
    final resolvedBaseWatts = (existing?.baseWatts ?? 0) > 0
        ? existing!.baseWatts
        : ratedAmps * (existing?.ratedVoltage ?? 230);

    _allRooms = _allRooms.map((room) {
      if (room.id != roomId) {
        return room;
      }
      return room.copyWith(
        devices: room.devices.map((device) {
          if (device.id != deviceId) {
            return device;
          }
          return device.copyWith(
            name: name.trim(),
            relayId: relayId,
            ratedAmps: ratedAmps,
            calibrationAmp: ratedAmps,
            baseWatts: resolvedBaseWatts,
          );
        }).toList(),
      );
    }).toList();
    _applyUserScope();
    notifyListeners();

    unawaited(_updateDeviceRemote(
      roomId: roomId,
      deviceId: deviceId,
      name: name.trim(),
      relayId: relayId,
      ratedAmps: ratedAmps,
      baseWatts: resolvedBaseWatts,
      enabled: existing?.enabled ?? true,
    ));
  }

  void deleteDevice(String roomId, String deviceId) {
    _allRooms = _allRooms.map((room) {
      if (room.id != roomId) {
        return room;
      }
      return room.copyWith(devices: room.devices.where((d) => d.id != deviceId).toList());
    }).toList();
    for (final entry in _userDeviceScope.entries) {
      entry.value.remove(deviceId);
    }
    _applyUserScope();
    notifyListeners();
    unawaited(_deleteDeviceRemote(deviceId));
  }

  Future<bool> executeVoiceCommand(String transcript) async {
    final command = transcript.trim();
    if (command.isEmpty) {
      return false;
    }

    try {
      final response = await _api.sendVoiceCommand(command);
      final ok = response['success'] == true || response['status'] == 'ok';
      if (ok) {
        unawaited(_refreshFromBackend());
      }
      return ok;
    } catch (_) {
      return false;
    }
  }

  List<MapEntry<String, double>> getUsageDistribution({required bool byRooms}) {
    final map = byRooms ? roomUsageKwh : deviceUsageKwh;
    final entries = map.entries.where((e) => e.value > 0).toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  List<double> usageHistoryForRoom(String roomId) {
    if (_roomHistory.containsKey(roomId)) {
      return _roomHistory[roomId]!;
    }
    unawaited(_fetchPowerDetail(group: 'room', key: roomId));
    return _dailyUsageKwh;
  }

  List<double> usageHistoryForDevice(String deviceId) {
    if (_deviceHistory.containsKey(deviceId)) {
      return _deviceHistory[deviceId]!;
    }
    unawaited(_fetchPowerDetail(group: 'device', key: deviceId));
    return _dailyUsageKwh;
  }

  List<String> generateEnergySuggestions() {
    if (_suggestions.isNotEmpty) {
      return _suggestions;
    }
    return const ['No optimization tips yet. Connect backend suggestions endpoint.'];
  }

  Future<void> _refreshFromBackend() async {
    try {
      await _fetchAndGroupDevices();

      final schedulesRaw = await _api.getSchedules();
      _rules = schedulesRaw.map(AutomationRule.fromJson).toList();

      await _refreshDashboardOnly();

      _suggestions = await _api.getPowerSuggestions();
    } catch (_) {
      if (_allRooms.isEmpty) {
        _allRooms = _fallbackService.getRooms();
        _rules = _fallbackService.getAutomationRules();
        _energy = _fallbackService.getEnergySnapshot();
        _dailyUsageKwh = const [2.1, 2.5, 2.4, 2.8, 2.6, 3.0, 2.9];
        _applyUserScope();
      }
    }

    notifyListeners();
  }

  Future<void> _refreshDashboardOnly() async {
    try {
      final dashboard = await _api.getDashboard();

      final summary = dashboard['summary'] as Map<String, dynamic>?;
      final unitsToday = summary != null
          ? _num(summary['units_today'] ?? summary['unitsToday'])
          : _num(dashboard['units_today'] ?? dashboard['unitsToday']);
      final unitsMonth = summary != null
          ? _num(summary['units_month'] ?? summary['unitsMonth'])
          : _num(dashboard['units_month'] ?? dashboard['unitsMonth']);
      final powerNow = _num(dashboard['power_w'] ?? dashboard['powerW']);
      final currentNow = _num(dashboard['current_a'] ?? dashboard['currentA']);
      final voltageNow = _num(dashboard['voltage_v'] ?? dashboard['voltageV']);

      _energy = EnergySnapshot(
        voltage: voltageNow > 0 ? '${voltageNow.toStringAsFixed(1)}V' : _energy.voltage,
        current: currentNow > 0 ? '${currentNow.toStringAsFixed(2)}A' : _energy.current,
        power: powerNow > 0 ? '${powerNow.toStringAsFixed(0)}W' : _energy.power,
        totalToday: unitsToday > 0 ? '${unitsToday.toStringAsFixed(2)} kWh' : _energy.totalToday,
        totalMonth: unitsMonth > 0 ? '${unitsMonth.toStringAsFixed(2)} kWh' : _energy.totalMonth,
      );

      // Parse by_room and by_device from API structure
      _roomUsage = _toRoomDeviceMap(dashboard['by_room'] ?? dashboard['usage_by_room'] ?? dashboard['room_usage']);
      _deviceUsage = _toRoomDeviceMap(dashboard['by_device'] ?? dashboard['usage_by_device'] ?? dashboard['device_usage']);

      // Parse daily usage array
      final dailyRaw = dashboard['daily'] ?? dashboard['daily_usage'] ?? dashboard['dailyUsage'];
      if (dailyRaw is List) {
        final values = <double>[];
        for (final entry in dailyRaw) {
          if (entry is Map<String, dynamic>) {
            values.add(_num(entry['units_kwh'] ?? entry['value']));
          } else if (entry is num) {
            values.add(entry.toDouble());
          }
        }
        if (values.isNotEmpty) {
          _dailyUsageKwh = values;
        }
      } else {
        _dailyUsageKwh = _toDoubleSeries(dailyRaw, fallback: _dailyUsageKwh);
      }
    } catch (_) {
      // keep previous state
    }

    notifyListeners();
  }

  Future<void> _fetchAndGroupDevices() async {
    try {
      final roomsRaw = await _api.getRooms();
      final devicesRaw = await _api.getDevices();

      final devicesByRoom = <String, List<Device>>{};
      for (final deviceJson in devicesRaw) {
        final device = Device.fromJson(deviceJson);
        final roomId = device.roomId?.trim() ?? '';
        if (roomId.isNotEmpty) {
          devicesByRoom.putIfAbsent(roomId, () => []);
          devicesByRoom[roomId]!.add(device);
        } else if (device.enabled) {
          devicesByRoom.putIfAbsent('unassigned', () => []);
          devicesByRoom['unassigned']!.add(device);
        }
      }

      _allRooms = roomsRaw.map((roomJson) {
        final room = Room.fromJson(roomJson);
        return room.copyWith(devices: devicesByRoom[room.id] ?? const []);
      }).toList();

      final unassigned = devicesByRoom['unassigned'];
      if (unassigned != null && unassigned.isNotEmpty) {
        _allRooms = [
          ..._allRooms,
          Room(id: 'unassigned', name: 'Unassigned', devices: unassigned),
        ];
      }

      _applyUserScope();
    } catch (_) {
      // Keep the last known state if the backend is offline.
    }
  }

  Future<void> _fetchPowerDetail({required String group, required String key}) async {
    try {
      final response = await _api.getPowerDetail(group: group, key: key);
      final values = _toDoubleSeries(response['daily_usage'] ?? response['points'], fallback: _dailyUsageKwh);
      if (group == 'room') {
        _roomHistory[key] = values;
      } else {
        _deviceHistory[key] = values;
      }
      notifyListeners();
    } catch (_) {
      // ignore
    }
  }

  Future<void> _addRoom(String name) async {
    try {
      final created = await _api.createRoom(name);
      if (created.isNotEmpty) {
        _allRooms = [..._allRooms, Room.fromJson(created)];
        _applyUserScope();
        notifyListeners();
      }
      await _refreshDashboardOnly();
    } catch (error) {
      await _refreshFromBackend();
      _setError('Failed to add room: ${_errorMessage(error)}');
    }
  }

  Future<void> _addDevice({
    required String roomId,
    required String name,
    required DeviceType type,
    required bool isOn,
    required int relayId,
    required double ratedAmps,
    required double ratedVoltage,
  }) async {
    try {
      final created = await _api.createDevice({
        'name': name,
        'room_id': _coerceId(roomId),
        'relay_id': relayId,
        'base_watts': ratedAmps * ratedVoltage,
        'calibration_amp': ratedAmps,
        'enabled': true,
      });

      if (created.isNotEmpty) {
        final roomIndex = _allRooms.indexWhere((room) => room.id == roomId);
        if (roomIndex != -1) {
          final room = _allRooms[roomIndex];
          final parsed = Device.fromJson(created);
          final updated = room.copyWith(
            devices: [...room.devices, parsed],
          );
          _allRooms = [
            ..._allRooms.sublist(0, roomIndex),
            updated,
            ..._allRooms.sublist(roomIndex + 1),
          ];

          _ensureScopeForCurrentUser(createIfMissing: true);
          _userDeviceScope[_currentUserId]!.add(parsed.id);
          _applyUserScope();
          notifyListeners();
          await _saveUserDeviceScope();
        }
      }

      await _refreshDashboardOnly();
    } catch (error) {
      await _refreshFromBackend();
      _setError('Failed to add device: ${_errorMessage(error)}');
    }
  }

  Future<void> _createRule({
    required String title,
    required String schedule,
    required String targetType,
    required String targetId,
    required String action,
  }) async {
    try {
      final created = await _api.createSchedule({
        'title': title,
        'schedule': schedule,
        'target_type': targetType,
        'target_id': targetId,
        'action': action,
        'enabled': true,
      });
      if (created.isNotEmpty) {
        _rules = [..._rules, AutomationRule.fromJson(created)];
        notifyListeners();
      }
    } catch (_) {
      // ignore
    }
  }

  Future<void> _toggleDeviceRemote({required int relayId, required bool isOn}) async {
    try {
      await _api.relayControl(relayId: relayId, isOn: isOn);
    } catch (error) {
      _setError('Failed to toggle device: ${_errorMessage(error)}');
      await _refreshFromBackend();
    }
  }

  Future<void> _updateRoomRemote({required String roomId, required String name}) async {
    try {
      await _api.updateRoom(roomId, name);
    } catch (error) {
      await _refreshFromBackend();
      _setError('Failed to update room: ${_errorMessage(error)}');
    }
  }

  Future<void> _deleteRoomRemote(String roomId) async {
    try {
      await _api.deleteRoom(roomId);
    } catch (error) {
      await _refreshFromBackend();
      _setError('Failed to delete room: ${_errorMessage(error)}');
    }
  }

  Future<void> _updateDeviceRemote({
    required String roomId,
    required String deviceId,
    required String name,
    required int relayId,
    required double ratedAmps,
    required double baseWatts,
    required bool enabled,
  }) async {
    try {
      await _api.updateDevice(deviceId, {
        'name': name,
        'room_id': _coerceId(roomId),
        'relay_id': relayId,
        'base_watts': baseWatts,
        'calibration_amp': ratedAmps,
        'enabled': enabled,
      });
    } catch (error) {
      await _refreshFromBackend();
      _setError('Failed to update device: ${_errorMessage(error)}');
    }
  }

  Future<void> _deleteDeviceRemote(String deviceId) async {
    try {
      await _api.deleteDevice(deviceId);
      await _saveUserDeviceScope();
    } catch (error) {
      await _refreshFromBackend();
      _setError('Failed to delete device: ${_errorMessage(error)}');
    }
  }

  void _handleLiveMessage(Map<String, dynamic> message) {
    final type = (message['type'] ?? '').toString();
    final payload = (message['payload'] is Map<String, dynamic>)
        ? message['payload'] as Map<String, dynamic>
        : message;

    if (message.containsKey('sensors') || message.containsKey('rooms') || message.containsKey('dashboard')) {
      _handleLiveSnapshot(message);
      return;
    }

    if (type == 'billing.snapshot') {
      final today = _num(payload['unitsTodayKwh']);
      final month = _num(payload['unitsMonthKwh']);
      _energy = EnergySnapshot(
        voltage: _energy.voltage,
        current: _energy.current,
        power: _energy.power,
        totalToday: '${today.toStringAsFixed(2)} kWh',
        totalMonth: '${month.toStringAsFixed(2)} kWh',
      );
      notifyListeners();
      return;
    }

    if (type == 'usage.rollup.room') {
      final roomId = (payload['roomId'] ?? payload['room_id'] ?? '').toString();
      final kwh = _num(payload['monthKwh'] ?? payload['month_kwh']);
      if (roomId.isNotEmpty) {
        _roomUsage = {..._roomUsage, roomId: kwh};
        notifyListeners();
      }
      return;
    }

    if (type == 'usage.rollup.device') {
      final deviceId = (payload['deviceId'] ?? payload['device_id'] ?? '').toString();
      final kwh = _num(payload['monthKwh'] ?? payload['month_kwh']);
      if (deviceId.isNotEmpty) {
        _deviceUsage = {..._deviceUsage, deviceId: kwh};
        notifyListeners();
      }
    }
  }

  void _handleLiveSnapshot(Map<String, dynamic> snapshot) {
    final sensors = snapshot['sensors'] as Map<String, dynamic>?;
    final relayStateMap = _extractRelayStateMap(sensors);
    if (sensors != null) {
      final voltage = _num(sensors['voltage']);
      final current = _num(sensors['current']);
      final power = _num(sensors['power']);

      _energy = _energy.copyWith(
        voltage: voltage > 0 ? '${voltage.toStringAsFixed(1)}V' : _energy.voltage,
        current: current > 0 ? '${current.toStringAsFixed(2)}A' : _energy.current,
        power: power > 0 ? '${power.toStringAsFixed(0)}W' : _energy.power,
      );
    }

    final roomsData = snapshot['rooms'] as List<dynamic>?;
    if (roomsData != null && roomsData.isNotEmpty) {
      final parsedRooms = roomsData.whereType<Map<String, dynamic>>().map((roomJson) {
        final devices = (roomJson['devices'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((raw) {
              final parsed = Device.fromJson(raw);
              final mappedState = _relayStateForId(parsed.relayId, relayStateMap, sensors);
              return mappedState == null ? parsed : parsed.copyWith(isOn: mappedState);
            })
            .toList();
        return Room(
          id: (roomJson['id'] ?? '').toString(),
          name: (roomJson['name'] ?? '').toString(),
          devices: devices,
        );
      }).toList();
      if (parsedRooms.isNotEmpty) {
        _allRooms = parsedRooms;
        _applyUserScope();
      }
    }

    final dashboard = snapshot['dashboard'] as Map<String, dynamic>?;
    final summary = dashboard?['summary'] as Map<String, dynamic>?;
    if (summary != null) {
      final today = _num(summary['units_today']);
      final month = _num(summary['units_month']);
      _energy = _energy.copyWith(
        totalToday: today > 0 ? '${today.toStringAsFixed(2)} kWh' : _energy.totalToday,
        totalMonth: month > 0 ? '${month.toStringAsFixed(2)} kWh' : _energy.totalMonth,
      );
    }

    notifyListeners();
  }

  int _nextAvailableRelayId() {
    final used = <int>{
      for (final room in _allRooms)
        for (final device in room.devices) device.relayId,
    };

    final upper = _relayNodeCount > 0 ? _relayNodeCount : 255;
    for (var relay = 1; relay <= upper; relay++) {
      if (!used.contains(relay)) {
        return relay;
      }
    }
    return -1;
  }

  String _normalizeWsAddress(String value) {
    final trimmed = value.trim();
    if (trimmed.startsWith('ws://') || trimmed.startsWith('wss://')) {
      return trimmed;
    }
    return 'ws://$trimmed';
  }

  double _parseEnergy(String raw) {
    final match = RegExp(r'([0-9]+\.?[0-9]*)').firstMatch(raw);
    if (match == null) {
      return 0;
    }
    return double.tryParse(match.group(1) ?? '') ?? 0;
  }

  double _num(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value) ?? 0;
    }
    return 0;
  }

  Map<String, double> _toRoomDeviceMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw.map((key, value) => MapEntry(key, _num(value)));
    }

    if (raw is List) {
      final map = <String, double>{};
      for (final item in raw) {
        if (item is Map<String, dynamic>) {
          final key = (item['key'] ?? item['id'] ?? item['name'] ?? '').toString();
          final value = _num(item['units_kwh'] ?? item['kwh'] ?? item['value']);
          if (key.isNotEmpty) {
            map[key] = value;
          }
        }
      }
      return map;
    }

    return const {};
  }

  List<double> _toDoubleSeries(dynamic raw, {required List<double> fallback}) {
    if (raw is List) {
      final values = <double>[];
      for (final entry in raw) {
        if (entry is num) {
          values.add(entry.toDouble());
        } else if (entry is Map<String, dynamic>) {
          values.add(_num(entry['kwh'] ?? entry['value']));
        }
      }
      if (values.isNotEmpty) {
        return values;
      }
    }
    return fallback;
  }

  Map<int, bool> _extractRelayStateMap(Map<String, dynamic>? sensors) {
    final map = <int, bool>{};
    if (sensors == null) {
      return map;
    }

    final relayMapRaw = sensors['relay_map'] ?? sensors['relays'];
    if (relayMapRaw is Map) {
      relayMapRaw.forEach((key, value) {
        final relayId = _relayIdFromKey(key.toString());
        final state = _toBool(value);
        if (relayId != null && state != null) {
          map[relayId] = state;
        }
      });
    }

    final relayStatesRaw = sensors['relay_states'];
    if (relayStatesRaw is List) {
      for (var i = 0; i < relayStatesRaw.length; i++) {
        final state = _toBool(relayStatesRaw[i]);
        if (state != null) {
          map.putIfAbsent(i + 1, () => state);
        }
      }
    }

    return map;
  }

  bool? _relayStateForId(int relayId, Map<int, bool> relayMap, Map<String, dynamic>? sensors) {
    if (relayId <= 0) {
      return null;
    }

    if (relayMap.containsKey(relayId)) {
      return relayMap[relayId];
    }

    final relayStatesRaw = sensors?['relay_states'];
    if (relayStatesRaw is List) {
      final index = relayId - 1;
      if (index >= 0 && index < relayStatesRaw.length) {
        return _toBool(relayStatesRaw[index]);
      }
    }

    final directKey = sensors?['relay$relayId'];
    return _toBool(directKey);
  }

  int? _relayIdFromKey(String key) {
    final match = RegExp(r'relay\s*(\d+)', caseSensitive: false).firstMatch(key);
    if (match == null) {
      return null;
    }
    return int.tryParse(match.group(1) ?? '');
  }

  bool? _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == 'on' || normalized == '1') {
        return true;
      }
      if (normalized == 'false' || normalized == 'off' || normalized == '0') {
        return false;
      }
    }
    return null;
  }

  void _applyUserScope() {
    final allowed = _userDeviceScope[_currentUserId];
    if (allowed == null || allowed.isEmpty) {
      _rooms = _allRooms
          .map((room) => room.copyWith(devices: const []))
          .toList();
      return;
    }

    _rooms = _allRooms.map((room) {
      final filtered = room.devices.where((d) => allowed.contains(d.id)).toList();
      return room.copyWith(devices: filtered);
    }).toList();
  }

  void _loadUserDeviceScope(String? raw) {
    _userDeviceScope.clear();
    if (raw == null || raw.trim().isEmpty) {
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return;
      }
      decoded.forEach((key, value) {
        if (value is List) {
          _userDeviceScope[key] = value.map((e) => e.toString()).toSet();
        }
      });
    } catch (_) {
      // Ignore malformed local preference payloads.
    }
  }

  void _ensureScopeForCurrentUser({required bool createIfMissing}) {
    if (_userDeviceScope.containsKey(_currentUserId)) {
      return;
    }
    if (createIfMissing) {
      _userDeviceScope[_currentUserId] = <String>{};
    }
  }

  Future<void> _saveUserDeviceScope() async {
    _preferences ??= await SharedPreferences.getInstance();
    final serialized = <String, List<String>>{};
    for (final entry in _userDeviceScope.entries) {
      serialized[entry.key] = entry.value.toList();
    }
    await _preferences!.setString(_userDeviceScopeKey, jsonEncode(serialized));
  }

  String _normalizeUserId(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    if (normalized.isEmpty) {
      return 'guest';
    }
    return normalized;
  }

  dynamic _coerceId(String raw) {
    final parsed = int.tryParse(raw);
    return parsed ?? raw;
  }

  void _setError(String message) {
    _lastError = message;
    notifyListeners();
  }

  String _errorMessage(Object error) {
    final raw = error.toString();
    return raw.replaceFirst('Exception: ', '').trim();
  }
}
