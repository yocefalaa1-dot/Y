import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/automation.dart';

class AutomationService extends ChangeNotifier {
  static const platform = MethodChannel('com.automation.app/channel');
  static const eventChannel = EventChannel('com.automation.app/events');

  List<Automation> _automations = [];
  final _uuid = const Uuid();

  List<Automation> get automations => _automations;
  List<Automation> get enabledAutomations =>
      _automations.where((a) => a.isEnabled).toList();

  AutomationService() {
    _loadAutomations();
    _listenToEvents();
  }

  void _listenToEvents() {
    try {
      eventChannel.receiveBroadcastStream().listen((event) {
        _handleTriggerEvent(event.toString());
      });
    } catch (e) {
      debugPrint('Event channel not available: $e');
    }
  }

  void _handleTriggerEvent(String triggerType) {
    TriggerType? type;
    switch (triggerType) {
      case 'CHARGING':
        type = TriggerType.charging;
        break;
      case 'WIFI_CONNECTED':
        type = TriggerType.wifiConnected;
        break;
      case 'BATTERY_LOW':
        type = TriggerType.batteryLow;
        break;
    }
    if (type != null) {
      _executeMatchingAutomations(type);
    }
  }

  void _executeMatchingAutomations(TriggerType triggerType) {
    for (final automation in enabledAutomations) {
      if (automation.trigger.type == triggerType) {
        executeAction(automation.action);
      }
    }
  }

  Future<void> executeAction(ActionConfig action) async {
    try {
      await platform.invokeMethod('executeAction', {
        'type': action.type.name,
        'params': action.params,
      });
    } catch (e) {
      debugPrint('Action execution error: $e');
    }
  }

  Future<void> executeAutomationManually(Automation automation) async {
    await executeAction(automation.action);
  }

  Future<void> _loadAutomations() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('automations');
    if (jsonStr != null && jsonStr.isNotEmpty) {
      _automations = Automation.listFromJson(jsonStr);
      notifyListeners();
    }
  }

  Future<void> _saveAutomations() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('automations', Automation.listToJson(_automations));
  }

  Future<void> addAutomation({
    required String name,
    required TriggerConfig trigger,
    required ActionConfig action,
  }) async {
    final automation = Automation(
      id: _uuid.v4(),
      name: name,
      trigger: trigger,
      action: action,
    );
    _automations.add(automation);
    await _saveAutomations();
    notifyListeners();

    // Register trigger with native side
    try {
      await platform.invokeMethod('registerTrigger', {
        'id': automation.id,
        'triggerType': trigger.type.name,
        'params': trigger.params,
      });
    } catch (e) {
      debugPrint('Register trigger error: $e');
    }
  }

  Future<void> toggleAutomation(String id) async {
    final index = _automations.indexWhere((a) => a.id == id);
    if (index != -1) {
      _automations[index].isEnabled = !_automations[index].isEnabled;
      await _saveAutomations();
      notifyListeners();
    }
  }

  Future<void> deleteAutomation(String id) async {
    _automations.removeWhere((a) => a.id == id);
    await _saveAutomations();
    notifyListeners();
    try {
      await platform.invokeMethod('unregisterTrigger', {'id': id});
    } catch (e) {
      debugPrint('Unregister trigger error: $e');
    }
  }
}
