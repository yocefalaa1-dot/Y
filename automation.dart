import 'dart:convert';

enum TriggerType {
  charging,
  wifiConnected,
  batteryLow,
  timeScheduled,
  buttonPress,
}

enum ActionType {
  showNotification,
  openApp,
  enableWifi,
  disableWifi,
  playSound,
}

class TriggerConfig {
  final TriggerType type;
  final Map<String, dynamic> params;

  TriggerConfig({required this.type, this.params = const {}});

  String get displayName {
    switch (type) {
      case TriggerType.charging:
        return 'جهاز يشحن';
      case TriggerType.wifiConnected:
        return 'WiFi اتوصل';
      case TriggerType.batteryLow:
        return 'بطارية منخفضة (${params['level'] ?? 20}%)';
      case TriggerType.timeScheduled:
        return 'وقت محدد (${params['time'] ?? '08:00'})';
      case TriggerType.buttonPress:
        return 'ضغطة زر';
    }
  }

  String get icon {
    switch (type) {
      case TriggerType.charging:
        return '🔌';
      case TriggerType.wifiConnected:
        return '📶';
      case TriggerType.batteryLow:
        return '🪫';
      case TriggerType.timeScheduled:
        return '⏰';
      case TriggerType.buttonPress:
        return '🔘';
    }
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'params': params,
      };

  factory TriggerConfig.fromJson(Map<String, dynamic> json) => TriggerConfig(
        type: TriggerType.values.firstWhere((e) => e.name == json['type']),
        params: Map<String, dynamic>.from(json['params'] ?? {}),
      );
}

class ActionConfig {
  final ActionType type;
  final Map<String, dynamic> params;

  ActionConfig({required this.type, this.params = const {}});

  String get displayName {
    switch (type) {
      case ActionType.showNotification:
        return 'إشعار: ${params['title'] ?? 'إشعار'}';
      case ActionType.openApp:
        return 'فتح: ${params['appName'] ?? 'تطبيق'}';
      case ActionType.enableWifi:
        return 'تشغيل WiFi';
      case ActionType.disableWifi:
        return 'إيقاف WiFi';
      case ActionType.playSound:
        return 'تشغيل صوت';
    }
  }

  String get icon {
    switch (type) {
      case ActionType.showNotification:
        return '🔔';
      case ActionType.openApp:
        return '📱';
      case ActionType.enableWifi:
        return '✅';
      case ActionType.disableWifi:
        return '❌';
      case ActionType.playSound:
        return '🔊';
    }
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'params': params,
      };

  factory ActionConfig.fromJson(Map<String, dynamic> json) => ActionConfig(
        type: ActionType.values.firstWhere((e) => e.name == json['type']),
        params: Map<String, dynamic>.from(json['params'] ?? {}),
      );
}

class Automation {
  final String id;
  String name;
  TriggerConfig trigger;
  ActionConfig action;
  bool isEnabled;
  DateTime createdAt;

  Automation({
    required this.id,
    required this.name,
    required this.trigger,
    required this.action,
    this.isEnabled = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'trigger': trigger.toJson(),
        'action': action.toJson(),
        'isEnabled': isEnabled,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Automation.fromJson(Map<String, dynamic> json) => Automation(
        id: json['id'],
        name: json['name'],
        trigger: TriggerConfig.fromJson(json['trigger']),
        action: ActionConfig.fromJson(json['action']),
        isEnabled: json['isEnabled'] ?? true,
        createdAt: DateTime.parse(json['createdAt']),
      );

  static List<Automation> listFromJson(String jsonStr) {
    final List<dynamic> list = jsonDecode(jsonStr);
    return list.map((e) => Automation.fromJson(e)).toList();
  }

  static String listToJson(List<Automation> list) {
    return jsonEncode(list.map((e) => e.toJson()).toList());
  }
}
