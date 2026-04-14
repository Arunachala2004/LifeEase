import 'dart:convert';

import 'package:http/http.dart' as http;

class BackendApiService {
  BackendApiService({String? baseUrl}) : _baseUrl = baseUrl ?? 'http://10.142.242.90:8000';

  String _baseUrl;

  String get baseUrl => _baseUrl;

  set baseUrl(String value) {
    _baseUrl = value.trim().isEmpty ? _baseUrl : value.trim();
  }

  String get liveWsUrl {
    final uri = Uri.parse(_baseUrl);
    final scheme = uri.scheme == 'https' ? 'wss' : 'ws';
    return uri.replace(scheme: scheme, path: '/ws/live').toString();
  }

  Future<Map<String, dynamic>> health() async {
    return _get('/api/health');
  }

  Future<void> setWsSettings({
    required String wsUrl,
    required int relayNodes,
  }) async {
    await _post('/api/settings/ws', {
      'ws_url': wsUrl,
      'relay_nodes': relayNodes,
    });
  }

  Future<List<Map<String, dynamic>>> getRooms() async {
    final data = await _get('/api/rooms');
    return _asList(data['rooms'] ?? data['data'] ?? data);
  }

  Future<Map<String, dynamic>> createRoom(String name) {
    return _post('/api/rooms', {'name': name});
  }

  Future<Map<String, dynamic>> updateRoom(String roomId, String name) {
    return _put('/api/rooms/$roomId', {'name': name});
  }

  Future<void> deleteRoom(String roomId) async {
    await _delete('/api/rooms/$roomId');
  }

  Future<List<Map<String, dynamic>>> getDevices() async {
    final data = await _get('/api/devices');
    return _asList(data['devices'] ?? data['data'] ?? data);
  }

  Future<Map<String, dynamic>> createDevice(Map<String, dynamic> payload) {
    return _post('/api/devices', payload);
  }

  Future<Map<String, dynamic>> updateDevice(String deviceId, Map<String, dynamic> payload) {
    return _put('/api/devices/$deviceId', payload);
  }

  Future<void> deleteDevice(String deviceId) async {
    await _delete('/api/devices/$deviceId');
  }

  Future<void> relayControl({required int relayId, required bool isOn}) async {
    // Many relay boards are active-low. UI ON maps to relay LOW (false).
    await _post('/api/relay', {
      'relay_id': relayId,
      'state': !isOn,
    });
  }

  Future<Map<String, dynamic>> getDashboard() {
    return _get('/api/dashboard');
  }

  Future<Map<String, dynamic>> getPowerDetail({
    required String group,
    required String key,
  }) {
    return _get('/api/power/detail?group=$group&key=$key');
  }

  Future<List<String>> getPowerSuggestions() async {
    final data = await _get('/api/power/suggestions');
    final raw = data['suggestions'] ?? data['data'] ?? [];
    if (raw is List) {
      return raw.map((e) {
        if (e is String) {
          return e;
        }
        if (e is Map<String, dynamic>) {
          return (e['message'] ?? e['title'] ?? '').toString();
        }
        return '';
      }).where((e) => e.isNotEmpty).toList();
    }
    return const [];
  }

  Future<List<Map<String, dynamic>>> getSchedules() async {
    final data = await _get('/api/schedules');
    return _asList(data['schedules'] ?? data['data'] ?? data);
  }

  Future<Map<String, dynamic>> createSchedule(Map<String, dynamic> payload) {
    return _post('/api/schedules', payload);
  }

  Future<Map<String, dynamic>> updateSchedule(String id, Map<String, dynamic> payload) {
    return _put('/api/schedules/$id', payload);
  }

  Future<void> deleteSchedule(String id) async {
    await _delete('/api/schedules/$id');
  }

  Future<void> setMagicWord(String magicWord) async {
    await _post('/api/voice/magic-word', {'magic_word': magicWord});
  }

  Future<Map<String, dynamic>> sendVoiceCommand(String command) {
    return _post('/api/voice/command', {'command': command});
  }

  Future<Map<String, dynamic>> getProfile() {
    return _get('/api/profile');
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> payload) {
    return _put('/api/profile', payload);
  }

  Future<Map<String, dynamic>> getPreferences() {
    return _get('/api/preferences');
  }

  Future<Map<String, dynamic>> updatePreferences(Map<String, dynamic> payload) {
    return _put('/api/preferences', payload);
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await http.get(Uri.parse('$_baseUrl$path'));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('$_baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> _put(String path, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse('$_baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> _delete(String path) async {
    final response = await http.delete(Uri.parse('$_baseUrl$path'));
    return _decode(response, allowEmpty: true);
  }

  Map<String, dynamic> _decode(http.Response response, {bool allowEmpty = false}) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.trim().isEmpty) {
        return const {};
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return {'data': decoded};
    }
    throw Exception('API ${response.statusCode}: ${response.body}');
  }

  List<Map<String, dynamic>> _asList(dynamic value) {
    if (value is List) {
      return value.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }
}
