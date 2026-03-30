// // lib/presentation/screens/profile/profile_screen.dart
// import 'package:delivery_app/core/theme/colors.dart';
// import 'package:delivery_app/data/models/driver_model.dart';
// import 'package:delivery_app/domain/providers/auth_provider.dart';
// import 'package:delivery_app/domain/providers/driver_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class ProfileScreen extends StatelessWidget {
//   const ProfileScreen({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('الملف الشخصي'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.settings),
//             onPressed: () {
//               Navigator.pushNamed(context, '/settings');
//             },
//           ),
//         ],
//       ),
//       body: Consumer<DriverProvider>(
//         builder: (context, driverProvider, child) {
//           final driver = driverProvider.driver;
          
//           if (driver == null) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 // بطاقة المعلومات الشخصية
//                 _buildProfileCard(driver),
//                 const SizedBox(height: 20),
                
//                 // معلومات المركبة
//                 _buildVehicleInfo(driver.vehicleInfo),
//                 const SizedBox(height: 20),
                
//                 // الإحصائيات
//                 _buildStatsSection(driver.stats),
//                 const SizedBox(height: 20),
                
//                 // الإجراءات
//                 _buildActionsSection(context),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildProfileCard(DriverModel driver) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Stack(
//               alignment: Alignment.bottomRight,
//               children: [
//                 CircleAvatar(
//                   radius: 50,
//                   backgroundImage: NetworkImage(driver.profile),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: const BoxDecoration(
//                     color: Colors.white,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.camera_alt,
//                     size: 20,
//                     color: Colors.grey,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Text(
//               driver.name,
//               style: const TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               driver.phone,
//               style: const TextStyle(color: Colors.grey),
//             ),
//             const SizedBox(height: 8),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(Icons.star, color: Colors.amber, size: 16),
//                 const SizedBox(width: 4),
//                 Text(
//                   driver.stats.rating.toStringAsFixed(1),
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 Text(' (${driver.stats.ratingCount} تقييم)'),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildVehicleInfo(VehicleInfo vehicle) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'معلومات المركبة',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 12),
//             _buildInfoItem('نوع المركبة', vehicle.type),
//             _buildInfoItem('الموديل', vehicle.model),
//             _buildInfoItem('سنة الصنع', vehicle.year.toString()),
//             _buildInfoItem('رقم اللوحة', vehicle.licensePlate),
//             _buildInfoItem('اللون', vehicle.color),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatsSection(DriverStats stats) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'الإحصائيات',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 12),
//             GridView.count(
//               crossAxisCount: 2,
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               childAspectRatio: 2.5,
//               children: [
//                 _buildStatItem('إجمالي الطلبات', stats.totalOrders.toString()),
//                 _buildStatItem('مكتمل', stats.completedOrders.toString()),
//                 _buildStatItem('ملغي', stats.cancelledOrders.toString()),
//                 _buildStatItem('نسبة الإنجاز', '${stats.completionRate.toStringAsFixed(1)}%'),
//                 _buildStatItem('إجمالي الأرباح', '${stats.totalEarnings.toStringAsFixed(0)} ر.س'),
//                 _buildStatItem('المسافة', '${stats.totalDistance.toStringAsFixed(1)} كم'),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildActionsSection(BuildContext context) {
//     return Card(
//       child: Column(
//         children: [
//           _buildActionItem(
//             'تعديل الملف الشخصي',
//             Icons.edit,
//             () {
//               // TODO: نافذة تعديل الملف
//             },
//           ),
//           _buildActionItem(
//             'مستنداتي',
//             Icons.description,
//             () {
//               // TODO: نافذة المستندات
//             },
//           ),
//           _buildActionItem(
//             'الشكاوى والاقتراحات',
//             Icons.feedback,
//             () {
//               // TODO: نافذة الشكاوى
//             },
//           ),
//           _buildActionItem(
//             'تسجيل الخروج',
//             Icons.logout,
//             () => _logout(context),
//             color: Colors.red,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoItem(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(title, style: const TextStyle(color: Colors.grey)),
//           Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatItem(String title, String value) {
//     return Container(
//       margin: const EdgeInsets.all(4),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text(
//             value,
//             style: const TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: AppColors.primary,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             title,
//             style: const TextStyle(fontSize: 12, color: Colors.grey),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildActionItem(String title, IconData icon, VoidCallback onTap, {Color? color}) {
//     return ListTile(
//       leading: Icon(icon, color: color),
//       title: Text(title, style: TextStyle(color: color)),
//       trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//       onTap: onTap,
//     );
//   }

//   void _logout(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('تسجيل الخروج'),
//         content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('إلغاء'),
//           ),
//           TextButton(
//             onPressed: () {
//               final authProvider = context.read<AuthProvider>();
//               authProvider.logout();
//               Navigator.pushReplacementNamed(context, '/login');
//             },
//             child: const Text('تسجيل الخروج', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }
// }