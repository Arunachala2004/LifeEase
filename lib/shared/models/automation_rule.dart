class AutomationRule {
  final String id;
  final String title;
  final String schedule;
  final bool enabled;
  final String targetType;
  final String targetId;
  final String action;

  const AutomationRule({
    required this.id,
    required this.title,
    required this.schedule,
    required this.enabled,
    this.targetType = 'device',
    this.targetId = '',
    this.action = 'on',
  });

  AutomationRule copyWith({
    String? title,
    String? schedule,
    bool? enabled,
    String? targetType,
    String? targetId,
    String? action,
  }) {
    return AutomationRule(
      id: id,
      title: title ?? this.title,
      schedule: schedule ?? this.schedule,
      enabled: enabled ?? this.enabled,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      action: action ?? this.action,
    );
  }

  factory AutomationRule.fromJson(Map<String, dynamic> json) {
    return AutomationRule(
      id: (json['id'] ?? json['schedule_id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
      schedule: (json['schedule'] ?? json['cron'] ?? '').toString(),
      enabled: json['enabled'] == true,
      targetType: (json['target_type'] ?? json['targetType'] ?? 'device').toString(),
      targetId: (json['target_id'] ?? json['targetId'] ?? '').toString(),
      action: (json['action'] ?? 'on').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'schedule': schedule,
      'enabled': enabled,
      'target_type': targetType,
      'target_id': targetId,
      'action': action,
    };
  }
}
