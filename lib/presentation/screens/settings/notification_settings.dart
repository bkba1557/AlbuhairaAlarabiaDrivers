// lib/presentation/screens/settings/notification_settings.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/notification_provider.dart';
import '../../widgets/common/custom_button.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  late Map<String, bool> _notificationSettings;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  void _loadNotificationSettings() {
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    _notificationSettings = Map<String, bool>.from(notificationProvider.settings);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات الإشعارات'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // إشعارات الطلبات
            _buildNotificationCategory(
              title: 'إشعارات الطلبات',
              icon: Icons.list_alt,
              settings: [
                _buildNotificationSetting(
                  title: 'طلبات جديدة',
                  description: 'إشعار عند وجود طلبات متاحة جديدة',
                  key: 'new_orders',
                  value: _notificationSettings['new_orders'] ?? true,
                ),
                _buildNotificationSetting(
                  title: 'تحديث حالة الطلب',
                  description: 'إشعارات بتغيير حالة الطلبات',
                  key: 'order_updates',
                  value: _notificationSettings['order_updates'] ?? true,
                ),
                _buildNotificationSetting(
                  title: 'إلغاء الطلبات',
                  description: 'إشعار عند إلغاء الطلبات',
                  key: 'order_cancellations',
                  value: _notificationSettings['order_cancellations'] ?? true,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // إشعارات الدفع
            _buildNotificationCategory(
              title: 'إشعارات الدفع',
              icon: Icons.payment,
              settings: [
                _buildNotificationSetting(
                  title: 'المدفوعات',
                  description: 'إشعارات بتأكيد المدفوعات',
                  key: 'payment_notifications',
                  value: _notificationSettings['payment_notifications'] ?? true,
                ),
                _buildNotificationSetting(
                  title: 'الأرباح',
                  description: 'إشعارات بالأرباح والمكاسب',
                  key: 'earnings_notifications',
                  value: _notificationSettings['earnings_notifications'] ?? true,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // إشعارات المحادثات
            _buildNotificationCategory(
              title: 'إشعارات التواصل',
              icon: Icons.chat,
              settings: [
                _buildNotificationSetting(
                  title: 'رسائل جديدة',
                  description: 'إشعار عند استلام رسائل جديدة',
                  key: 'new_messages',
                  value: _notificationSettings['new_messages'] ?? true,
                ),
                _buildNotificationSetting(
                  title: 'مكالمات واردة',
                  description: 'إشعارات المكالمات الهاتفية',
                  key: 'incoming_calls',
                  value: _notificationSettings['incoming_calls'] ?? true,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // إشعارات النظام
            _buildNotificationCategory(
              title: 'إشعارات النظام',
              icon: Icons.notifications,
              settings: [
                _buildNotificationSetting(
                  title: 'تحديثات التطبيق',
                  description: 'إشعارات بالتحديثات الجديدة',
                  key: 'app_updates',
                  value: _notificationSettings['app_updates'] ?? true,
                ),
                _buildNotificationSetting(
                  title: 'العروض والتخفيضات',
                  description: 'إشعارات بالعروض الخاصة',
                  key: 'promotions',
                  value: _notificationSettings['promotions'] ?? true,
                ),
                _buildNotificationSetting(
                  title: 'الأخبار والإعلانات',
                  description: 'إشعارات بالإعلانات الهامة',
                  key: 'announcements',
                  value: _notificationSettings['announcements'] ?? true,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // أزرار التحكم
            _buildControlButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCategory({
    required String title,
    required IconData icon,
    required List<Widget> settings,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...settings,
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSetting({
    required String title,
    required String description,
    required String key,
    required bool value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (newValue) {
              setState(() {
                _notificationSettings[key] = newValue;
              });
            },
            activeColor: Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButtons() {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            text: 'تفعيل الكل',
            onPressed: _enableAllNotifications,
            backgroundColor: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: CustomButton(
            text: 'تعطيل الكل',
            onPressed: _disableAllNotifications,
            backgroundColor: Colors.red,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: CustomButton(
            text: 'حفظ',
            onPressed: _saveNotificationSettings,
            backgroundColor: Colors.blue,
          ),
        ),
      ],
    );
  }

  void _enableAllNotifications() {
    setState(() {
      for (var key in _notificationSettings.keys) {
        _notificationSettings[key] = true;
      }
    });
    _showSnackBar('تم تفعيل جميع الإشعارات');
  }

  void _disableAllNotifications() {
    setState(() {
      for (var key in _notificationSettings.keys) {
        _notificationSettings[key] = false;
      }
    });
    _showSnackBar('تم تعطيل جميع الإشعارات');
  }

  Future<void> _saveNotificationSettings() async {
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    
    try {
      await notificationProvider.updateNotificationSettings(_notificationSettings);
      _showSnackBar('تم حفظ الإعدادات بنجاح', isError: false);
    } catch (e) {
      _showSnackBar('فشل في حفظ الإعدادات: $e', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }
}