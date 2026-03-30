// lib/presentation/layout/drawer.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/providers/auth_provider.dart';
import '../../domain/providers/driver_provider.dart';
import '../../data/models/driver_model.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Consumer2<AuthProvider, DriverProvider>(
        builder: (context, authProvider, driverProvider, child) {
          final driver = driverProvider.driver;
          
          return Column(
            children: [
              // رأس الدراور
              _buildDrawerHeader(driver, context),
              
              // محتوى الدراور
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // القسم الرئيسي
                    _buildDrawerSection(
                      title: 'الحساب',
                      children: [
                        _buildDrawerItem(
                          icon: Icons.person,
                          title: 'الملف الشخصي',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/profile');
                          },
                        ),
                        _buildDrawerItem(
                          icon: Icons.directions_car,
                          title: 'مركبتي',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/vehicle-settings');
                          },
                        ),
                        _buildDrawerItem(
                          icon: Icons.attach_money,
                          title: 'الأرباح',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/earnings');
                          },
                        ),
                      ],
                    ),
                    
                    // قسم الطلبات
                    _buildDrawerSection(
                      title: 'الطلبات',
                      children: [
                        _buildDrawerItem(
                          icon: Icons.list_alt,
                          title: 'جميع الطلبات',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/orders');
                          },
                        ),
                        _buildDrawerItem(
                          icon: Icons.access_time,
                          title: 'الطلبات النشطة',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/active-orders');
                          },
                        ),
                        _buildDrawerItem(
                          icon: Icons.check_circle,
                          title: 'الطلبات المكتملة',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/completed-orders');
                          },
                        ),
                      ],
                    ),
                    
                    // قسم التواصل
                    _buildDrawerSection(
                      title: 'التواصل',
                      children: [
                        _buildDrawerItem(
                          icon: Icons.chat,
                          title: 'المحادثات',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/chat-list');
                          },
                        ),
                        _buildDrawerItem(
                          icon: Icons.help,
                          title: 'المساعدة',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/help');
                          },
                        ),
                        _buildDrawerItem(
                          icon: Icons.contact_support,
                          title: 'اتصل بنا',
                          onTap: () {
                            Navigator.pop(context);
                            // فتح جهة الاتصال
                            _showContactDialog(context);
                          },
                        ),
                      ],
                    ),
                    
                    // قسم الإعدادات
                    _buildDrawerSection(
                      title: 'الإعدادات',
                      children: [
                        _buildDrawerItem(
                          icon: Icons.notifications,
                          title: 'الإشعارات',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/notification-settings');
                          },
                        ),
                        _buildDrawerItem(
                          icon: Icons.document_scanner,
                          title: 'المستندات',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/documents');
                          },
                        ),
                        _buildDrawerItem(
                          icon: Icons.settings,
                          title: 'الإعدادات',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, '/settings');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // قسم تسجيل الخروج
              Container(
                padding: const EdgeInsets.all(16),
                child: _buildDrawerItem(
                  icon: Icons.logout,
                  title: 'تسجيل الخروج',
                  color: Colors.red,
                  onTap: () => _showLogoutDialog(context, authProvider),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDrawerHeader(DriverModel? driver, BuildContext context) {
    return UserAccountsDrawerHeader(
      accountName: Text(
        driver?.name ?? 'سائق',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      accountEmail: Text(
        driver?.phone ?? '',
        style: const TextStyle(fontSize: 14),
      ),
      currentAccountPicture: CircleAvatar(
        backgroundColor: Colors.white,
        
            
      ),
      decoration: const BoxDecoration(
        color: Colors.blue,
      ),
      otherAccountsPictures: [
        CircleAvatar(
          backgroundColor: Colors.white.withOpacity(0.8),
          child: const Icon(Icons.directions_car, color: Colors.blue, size: 20),
        ),
      ],
    );
  }

  Widget _buildDrawerSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ),
        ...children,
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(color: color),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  void _showContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اتصل بنا'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📞 خدمة العملاء: 920000000'),
            SizedBox(height: 8),
            Text('📧 البريد الإلكتروني: support@delivery.com'),
            SizedBox(height: 8),
            Text('🕒 ساعات العمل: 24/7'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              Navigator.pop(context); // إغلاق الدراور
              await authProvider.logout();
              Navigator.pushNamedAndRemoveUntil(
                context, 
                '/login', 
                (route) => false
              );
            },
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}