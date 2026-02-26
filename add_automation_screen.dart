import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/automation.dart';
import '../services/automation_service.dart';

class AddAutomationScreen extends StatefulWidget {
  const AddAutomationScreen({super.key});

  @override
  State<AddAutomationScreen> createState() => _AddAutomationScreenState();
}

class _AddAutomationScreenState extends State<AddAutomationScreen> {
  int _step = 0; // 0: name, 1: trigger, 2: action, 3: confirm
  final _nameController = TextEditingController();
  TriggerConfig? _selectedTrigger;
  ActionConfig? _selectedAction;

  final List<TriggerConfig> _triggers = [
    TriggerConfig(type: TriggerType.charging),
    TriggerConfig(type: TriggerType.wifiConnected),
    TriggerConfig(type: TriggerType.batteryLow, params: {'level': 20}),
    TriggerConfig(type: TriggerType.timeScheduled, params: {'time': '08:00'}),
    TriggerConfig(type: TriggerType.buttonPress),
  ];

  final List<ActionConfig> _actions = [
    ActionConfig(
        type: ActionType.showNotification,
        params: {'title': 'تنبيه', 'body': 'تم تشغيل الأتمتة!'}),
    ActionConfig(type: ActionType.enableWifi),
    ActionConfig(type: ActionType.disableWifi),
    ActionConfig(type: ActionType.playSound),
    ActionConfig(
        type: ActionType.openApp,
        params: {'packageName': 'com.android.settings', 'appName': 'الإعدادات'}),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            if (_step > 0) {
              setState(() => _step--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          _stepTitle(),
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          _buildProgressBar(),
          const SizedBox(height: 24),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildStep(),
            ),
          ),
        ],
      ),
    );
  }

  String _stepTitle() {
    switch (_step) {
      case 0:
        return 'اسم الأتمتة';
      case 1:
        return 'اختر المشغّل (Trigger)';
      case 2:
        return 'اختر الإجراء (Action)';
      case 3:
        return 'مراجعة وحفظ';
      default:
        return '';
    }
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: List.generate(4, (i) {
          final isActive = i <= _step;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 4,
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFF6C63FF)
                    : const Color(0xFF2A2A40),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _buildNameStep();
      case 1:
        return _buildTriggerStep();
      case 2:
        return _buildActionStep();
      case 3:
        return _buildConfirmStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildNameStep() {
    return Padding(
      key: const ValueKey('name'),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ادي اسم لأتمتتك',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 18),
            decoration: InputDecoration(
              hintText: 'مثال: شحن WiFi',
              hintStyle: const TextStyle(color: Color(0xFF5555770)),
              filled: true,
              fillColor: const Color(0xFF1A1A2E),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF6C63FF)),
              ),
              prefixIcon: const Icon(Icons.drive_file_rename_outline,
                  color: Color(0xFF6C63FF)),
            ),
          ),
          const Spacer(),
          _nextButton(
            onTap: () {
              if (_nameController.text.isNotEmpty) setState(() => _step = 1);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTriggerStep() {
    return Padding(
      key: const ValueKey('trigger'),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const Text(
            'إمتى تشتغل الأتمتة؟',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _triggers.length,
              itemBuilder: (context, i) {
                final trigger = _triggers[i];
                final isSelected = _selectedTrigger?.type == trigger.type;
                return _selectionCard(
                  icon: trigger.icon,
                  label: trigger.displayName,
                  isSelected: isSelected,
                  onTap: () => setState(() {
                    _selectedTrigger = trigger;
                    Future.delayed(
                        const Duration(milliseconds: 200),
                        () => setState(() => _step = 2));
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionStep() {
    return Padding(
      key: const ValueKey('action'),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const Text(
            'إيه اللي يحصل؟',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _actions.length,
              itemBuilder: (context, i) {
                final action = _actions[i];
                final isSelected = _selectedAction?.type == action.type;
                return _selectionCard(
                  icon: action.icon,
                  label: action.displayName,
                  isSelected: isSelected,
                  onTap: () => setState(() {
                    _selectedAction = action;
                    Future.delayed(
                        const Duration(milliseconds: 200),
                        () => setState(() => _step = 3));
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmStep() {
    return Padding(
      key: const ValueKey('confirm'),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.4)),
            ),
            child: Column(
              children: [
                const Icon(Icons.auto_awesome,
                    color: Color(0xFF6C63FF), size: 48),
                const SizedBox(height: 16),
                Text(
                  _nameController.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                _summaryRow('المشغّل', _selectedTrigger!.icon,
                    _selectedTrigger!.displayName),
                const SizedBox(height: 2),
                const Icon(Icons.arrow_downward, color: Color(0xFF6C63FF)),
                const SizedBox(height: 2),
                _summaryRow(
                    'الإجراء', _selectedAction!.icon, _selectedAction!.displayName),
              ],
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: _saveAutomation,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('حفظ الأتمتة',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String emoji, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF6C63FF).withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(label,
              style: const TextStyle(
                  color: Color(0xFF6C63FF), fontSize: 11)),
        ),
        const SizedBox(width: 10),
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(value,
              style:
                  const TextStyle(color: Colors.white70, fontSize: 14)),
        ),
      ],
    );
  }

  Widget _selectionCard({
    required String icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF6C63FF).withOpacity(0.2)
              : const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF6C63FF)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 15,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle,
                  color: Color(0xFF6C63FF)),
          ],
        ),
      ),
    );
  }

  Widget _nextButton({required VoidCallback onTap}) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF6C63FF),
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('التالي',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          SizedBox(width: 8),
          Icon(Icons.arrow_forward, color: Colors.white),
        ],
      ),
    );
  }

  Future<void> _saveAutomation() async {
    final service =
        Provider.of<AutomationService>(context, listen: false);
    await service.addAutomation(
      name: _nameController.text,
      trigger: _selectedTrigger!,
      action: _selectedAction!,
    );
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('تم حفظ الأتمتة!'),
            ],
          ),
          backgroundColor: const Color(0xFF00D2AA),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}
