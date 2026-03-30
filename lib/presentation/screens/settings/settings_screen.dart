// lib/presentation/screens/settings/settings_screen.dart
import 'package:delivery_app/core/theme/colors.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _darkMode = false;
  String _language = 'ar';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // إعدادات الإشعارات
          _buildSectionHeader('الإشعارات'),
          _buildSwitchSetting(
            'تفعيل الإشعارات',
            _notificationsEnabled,
            (value) => setState(() => _notificationsEnabled = value),
          ),
          _buildSwitchSetting(
            'الصوت',
            _soundEnabled,
            (value) => setState(() => _soundEnabled = value),
          ),
          _buildSwitchSetting(
            'الاهتزاز',
            _vibrationEnabled,
            (value) => setState(() => _vibrationEnabled = value),
          ),
          
          const SizedBox(height: 20),
          
          // إعدادات التطبيق
          _buildSectionHeader('إعدادات التطبيق'),
          _buildLanguageSetting(),
          _buildSwitchSetting(
            'الوضع الليلي',
            _darkMode,
            (value) => setState(() => _darkMode = value),
          ),
          
          const SizedBox(height: 20),
          
          // معلومات التطبيق
          _buildSectionHeader('عن التطبيق'),
          _buildAppInfoItem('الإصدار', '1.0.0'),
          _buildAppInfoItem('رقم البناء', '2024.01.001'),
          _buildAppInfoItem('آخر تحديث', '2024-01-01'),
          
          const SizedBox(height: 30),
          
          // أزرار إضافية
          _buildActionButton('سياسة الخصوصية', Icons.privacy_tip),
          _buildActionButton('الشروط والأحكام', Icons.description),
          _buildActionButton('الدعم الفني', Icons.support_agent),
          _buildActionButton('تقييم التطبيق', Icons.star_border),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildSwitchSetting(String title, bool value, Function(bool) onChanged) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildLanguageSetting() {
    return Card(
      child: ListTile(
        title: const Text('اللغة'),
        subtitle: Text(_language == 'ar' ? 'العربية' : 'English'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('اختر اللغة'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('العربية'),
                    leading: const Icon(Icons.language),
                    onTap: () {
                      setState(() => _language = 'ar');
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    title: const Text('English'),
                    leading: const Icon(Icons.language),
                    onTap: () {
                      setState(() => _language = 'en');
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppInfoItem(String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(value),
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // TODO: تنفيذ الإجراءات
        },
      ),
    );
  }
}