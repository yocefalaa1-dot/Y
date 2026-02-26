import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/automation_service.dart';
import '../models/automation.dart';
import 'add_automation_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AutoFlow',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'أتمتة ذكية لموبايلك',
              style: TextStyle(
                color: Color(0xFF8888AA),
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.settings_outlined, color: Colors.white70),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: Consumer<AutomationService>(
        builder: (context, service, _) {
          if (service.automations.isEmpty) {
            return _buildEmptyState(context);
          }
          return _buildAutomationList(context, service);
        },
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E30),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.auto_awesome,
              size: 60,
              color: Color(0xFF6C63FF),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'لا يوجد أتمتة بعد',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'اضغط + عشان تضيف أتمتة جديدة',
            style: TextStyle(
              color: Color(0xFF8888AA),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => _openAddAutomation(context),
            icon: const Icon(Icons.add),
            label: const Text('أضف أول أتمتة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutomationList(
      BuildContext context, AutomationService service) {
    return Column(
      children: [
        // Stats bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _statCard(
                '${service.automations.length}',
                'إجمالي',
                Icons.list_alt,
                const Color(0xFF6C63FF),
              ),
              const SizedBox(width: 12),
              _statCard(
                '${service.enabledAutomations.length}',
                'مفعّل',
                Icons.check_circle,
                const Color(0xFF00D2AA),
              ),
              const SizedBox(width: 12),
              _statCard(
                '${service.automations.length - service.enabledAutomations.length}',
                'متوقف',
                Icons.pause_circle,
                const Color(0xFFFF6B6B),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: service.automations.length,
            itemBuilder: (context, index) {
              final automation = service.automations[index];
              return _buildAutomationCard(context, automation, service);
            },
          ),
        ),
      ],
    );
  }

  Widget _statCard(
      String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: color.withOpacity(0.7),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutomationCard(
    BuildContext context,
    Automation automation,
    AutomationService service,
  ) {
    final color = automation.isEnabled
        ? const Color(0xFF6C63FF)
        : const Color(0xFF3A3A5C);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: automation.isEnabled
              ? const Color(0xFF6C63FF).withOpacity(0.4)
              : Colors.transparent,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      automation.trigger.icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        automation.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            automation.trigger.displayName,
                            style: const TextStyle(
                              color: Color(0xFF8888AA),
                              fontSize: 12,
                            ),
                          ),
                          const Text(
                            ' → ',
                            style: TextStyle(
                              color: Color(0xFF6C63FF),
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            automation.action.displayName,
                            style: const TextStyle(
                              color: Color(0xFF8888AA),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: automation.isEnabled,
                  onChanged: (_) => service.toggleAutomation(automation.id),
                  activeColor: const Color(0xFF6C63FF),
                ),
              ],
            ),
          ),
          // Action buttons
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                _cardButton(
                  icon: Icons.play_arrow_rounded,
                  label: 'تشغيل الآن',
                  color: const Color(0xFF00D2AA),
                  onTap: () => service.executeAutomationManually(automation),
                ),
                Container(width: 1, height: 30, color: Colors.white10),
                _cardButton(
                  icon: Icons.delete_outline,
                  label: 'حذف',
                  color: const Color(0xFFFF6B6B),
                  onTap: () => _confirmDelete(context, automation, service),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(color: color, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    Automation automation,
    AutomationService service,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('حذف الأتمتة', style: TextStyle(color: Colors.white)),
        content: Text(
          'هل تريد حذف "${automation.name}"؟',
          style: const TextStyle(color: Color(0xFF8888AA)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              service.deleteAutomation(automation.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B6B)),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _openAddAutomation(context),
      backgroundColor: const Color(0xFF6C63FF),
      elevation: 8,
      icon: const Icon(Icons.add, color: Colors.white),
      label: const Text(
        'أتمتة جديدة',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _openAddAutomation(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddAutomationScreen()),
    );
  }
}
