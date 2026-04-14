enum DeviceType { light, climate, lock, sensor, plug }

DeviceType deviceTypeFromString(String value) {
  switch (value.toLowerCase()) {
    case 'light':
      return DeviceType.light;
    case 'climate':
      return DeviceType.climate;
    case 'lock':
      return DeviceType.lock;
    case 'sensor':
      return DeviceType.sensor;
    case 'plug':
      return DeviceType.plug;
    default:
      return DeviceType.light;
  }
}

class Device {
  final String id;
  final String name;
  final DeviceType type;
  final bool isOn;
  final int relayId;
  final double ratedAmps;
  final double ratedVoltage;
  final double dailyKwh;
  final double monthlyKwh;
  final int activeMinutesToday;
  final DateTime? lastChangedAt;
  final double baseWatts;
  final double calibrationAmp;
  final double liveWatts;
  final double liveAmpDelta;
  final String? roomId;
  final bool enabled;

  const Device({
    required this.id,
    required this.name,
    required this.type,
    required this.isOn,
    this.relayId = 0,
    this.ratedAmps = 0.5,
    this.ratedVoltage = 230,
    this.dailyKwh = 0,
    this.monthlyKwh = 0,
    this.activeMinutesToday = 0,
    this.lastChangedAt,
    this.baseWatts = 0,
    this.calibrationAmp = 0,
    this.liveWatts = 0,
    this.liveAmpDelta = 0,
    this.roomId,
    this.enabled = true,
  });

  double get ratedPowerW => ratedAmps * ratedVoltage;

  Device copyWith({
    String? id,
    String? name,
    DeviceType? type,
    bool? isOn,
    int? relayId,
    double? ratedAmps,
    double? ratedVoltage,
    double? dailyKwh,
    double? monthlyKwh,
    int? activeMinutesToday,
    DateTime? lastChangedAt,
    double? baseWatts,
    double? calibrationAmp,
    double? liveWatts,
    double? liveAmpDelta,
    String? roomId,
    bool? enabled,
  }) {
    return Device(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      isOn: isOn ?? this.isOn,
      relayId: relayId ?? this.relayId,
      ratedAmps: ratedAmps ?? this.ratedAmps,
      ratedVoltage: ratedVoltage ?? this.ratedVoltage,
      dailyKwh: dailyKwh ?? this.dailyKwh,
      monthlyKwh: monthlyKwh ?? this.monthlyKwh,
      activeMinutesToday: activeMinutesToday ?? this.activeMinutesToday,
      lastChangedAt: lastChangedAt ?? this.lastChangedAt,
      baseWatts: baseWatts ?? this.baseWatts,
      calibrationAmp: calibrationAmp ?? this.calibrationAmp,
      liveWatts: liveWatts ?? this.liveWatts,
      liveAmpDelta: liveAmpDelta ?? this.liveAmpDelta,
      roomId: roomId ?? this.roomId,
      enabled: enabled ?? this.enabled,
    );
  }

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: (json['id'] ?? json['device_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      type: deviceTypeFromString((json['type'] ?? 'light').toString()),
      isOn: json['is_on'] == true || json['isOn'] == true,
      relayId: (json['relay_id'] ?? json['relayId'] ?? 0) as int,
        ratedAmps: ((json['rated_amps'] ?? json['ratedAmps'] ?? json['calibration_amp'] ?? 0.5) as num)
          .toDouble(),
      ratedVoltage: ((json['rated_voltage'] ?? json['ratedVoltage'] ?? 230) as num).toDouble(),
      dailyKwh: ((json['daily_kwh'] ?? json['dailyKwh'] ?? 0) as num).toDouble(),
      monthlyKwh: ((json['monthly_kwh'] ?? json['monthlyKwh'] ?? 0) as num).toDouble(),
      activeMinutesToday:
          (json['active_minutes_today'] ?? json['activeMinutesToday'] ?? 0) as int,
      lastChangedAt: (json['last_changed_at'] ?? json['lastChangedAt']) != null
          ? DateTime.tryParse(
              (json['last_changed_at'] ?? json['lastChangedAt']).toString(),
            )
          : null,
      baseWatts: ((json['base_watts'] ?? json['baseWatts'] ?? 0) as num).toDouble(),
      calibrationAmp: ((json['calibration_amp'] ?? json['calibrationAmp'] ?? 0) as num).toDouble(),
      liveWatts: ((json['live_watts'] ?? json['liveWatts'] ?? 0) as num).toDouble(),
      liveAmpDelta: ((json['live_amp_delta'] ?? json['liveAmpDelta'] ?? 0) as num).toDouble(),
      roomId: (json['room_id'] ?? json['roomId']).toString(),
      enabled: json['enabled'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'is_on': isOn,
      'relay_id': relayId,
      'rated_amps': ratedAmps,
      'rated_voltage': ratedVoltage,
      'daily_kwh': dailyKwh,
      'monthly_kwh': monthlyKwh,
      'active_minutes_today': activeMinutesToday,
      'last_changed_at': lastChangedAt?.toIso8601String(),
      'base_watts': baseWatts,
      'calibration_amp': calibrationAmp,
      'live_watts': liveWatts,
      'live_amp_delta': liveAmpDelta,
      'room_id': roomId,
      'enabled': enabled,
    };
  }
}
