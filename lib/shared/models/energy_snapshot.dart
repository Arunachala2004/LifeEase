class EnergySnapshot {
  final String voltage;
  final String current;
  final String power;
  final String totalToday;
  final String totalMonth;

  const EnergySnapshot({
    required this.voltage,
    required this.current,
    required this.power,
    required this.totalToday,
    this.totalMonth = '-',
  });

  EnergySnapshot copyWith({
    String? voltage,
    String? current,
    String? power,
    String? totalToday,
    String? totalMonth,
  }) {
    return EnergySnapshot(
      voltage: voltage ?? this.voltage,
      current: current ?? this.current,
      power: power ?? this.power,
      totalToday: totalToday ?? this.totalToday,
      totalMonth: totalMonth ?? this.totalMonth,
    );
  }

  factory EnergySnapshot.fromJson(Map<String, dynamic> json) {
    return EnergySnapshot(
      voltage: (json['voltage'] ?? json['voltageV'] ?? '-').toString(),
      current: (json['current'] ?? json['currentA'] ?? '-').toString(),
      power: (json['power'] ?? json['powerW'] ?? '-').toString(),
      totalToday: (json['total_today'] ?? json['totalToday'] ?? json['units_today'] ?? '-').toString(),
      totalMonth: (json['total_month'] ?? json['totalMonth'] ?? json['units_month'] ?? '-').toString(),
    );
  }
}
