// // lib/presentation/screens/main/profile_screen.dart
// import 'package:delivery_app/core/theme/colors.dart';
// import 'package:delivery_app/core/theme/text_styles.dart';
// import 'package:delivery_app/data/models/driver_model.dart';
// import 'package:delivery_app/data/models/user_model.dart';
// import 'package:delivery_app/domain/providers/auth_provider.dart';
// import 'package:delivery_app/domain/providers/driver_provider.dart';
// import 'package:delivery_app/presentation/widgets/common/custom_button.dart';
// import 'package:delivery_app/presentation/widgets/profile/driver_stats_card.dart';
// import 'package:delivery_app/presentation/widgets/profile/vehicle_info_card.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({Key? key}) : super(key: key);

//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }

// class _ProfileScreenState extends State<ProfileScreen> {
//   final TextEditingController _companyNameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _contactPersonController = TextEditingController();
//   final TextEditingController _contactPhoneController = TextEditingController();
//   final TextEditingController _contactPositionController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();

//     // تهيئة البيانات بعد تحميل الشاشة
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final driverProvider = context.read<DriverProvider>();
//       final authProvider = context.read<AuthProvider>();
//       final driver = driverProvider.driver;

//       if (driver?.completeProfile != null) {
//         final completeProfile = driver!.completeProfile!;
//         _companyNameController.text = completeProfile.companyName;
//         _emailController.text = authProvider.user?.email ?? '';
//         _contactPersonController.text = completeProfile.contactPerson;
//         _contactPhoneController.text = completeProfile.contactPhone;
//         _contactPositionController.text = completeProfile.contactPosition;
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _companyNameController.dispose();
//     _emailController.dispose();
//     _contactPersonController.dispose();
//     _contactPhoneController.dispose();
//     _contactPositionController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.tealAccent,
//         title: const Text('الملف الشخصي'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.settings),
//             onPressed: () => Navigator.pushNamed(context, '/settings'),
//           ),
//         ],
//       ),
//       body: Consumer2<AuthProvider, DriverProvider>(
//         builder: (context, authProvider, driverProvider, child) {
//           final driver = driverProvider.driver;
//           final stats = driverProvider.stats;

//           if (driver == null) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           return RefreshIndicator(
//             onRefresh: () async => driverProvider.refreshData(),
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(16),
//               physics: const AlwaysScrollableScrollPhysics(),
//               child: Column(
//                 children: [
//                   _buildProfileCard(driver, authProvider.user),
//                   const SizedBox(height: 20),

//                   if (stats != null) ...[
//                     DriverStatsCard(stats: stats),
//                     const SizedBox(height: 20),
//                   ],

//                   if (driver.completeProfile?.vehicleInfo != null &&
//                       _hasVehicleInfo(driver.completeProfile!.vehicleInfo!)) ...[
//                     VehicleInfoCard(vehicleInfo: driver.completeProfile!.vehicleInfo!),
//                     const SizedBox(height: 20),
//                   ],

//                   _buildActionButtons(context, authProvider, driverProvider, driver),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildProfileCard(DriverModel driver, UserModel? user) {
//     final completeProfile = driver.completeProfile;

//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 CircleAvatar(
//                   radius: 40,
//                   backgroundImage: NetworkImage(driver.profile),
//                   backgroundColor: Colors.teal,
//                   onBackgroundImageError: (_, __) {},
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         driver.name.isNotEmpty ? driver.name : 'سائق',
//                         style: TextStyles.heading3,
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         driver.phone,
//                         style: TextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
//                       ),
//                       const SizedBox(height: 4),
//                       if (user?.email?.isNotEmpty ?? false)
//                           Text(user!.email!, style: TextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),

//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           _buildStatusBadge(
//                               driver.isActive ? 'نشط' : 'غير نشط',
//                               driver.isActive ? AppColors.success : AppColors.error),
//                           const SizedBox(width: 8),
//                           _buildStatusBadge(
//                               driver.isVerified ? 'موثق' : 'غير موثق',
//                               driver.isVerified ? AppColors.primary : AppColors.warning),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),

//             if (completeProfile != null && _hasCompleteProfileInfo(completeProfile)) ...[
//               const Divider(),
//               const SizedBox(height: 8),
//               if (completeProfile.companyName.isNotEmpty)
//                 _buildProfileInfoItem('الشركة', completeProfile.companyName),
//               if (completeProfile.contactPerson.isNotEmpty)
//                 _buildProfileInfoItem('جهة الاتصال', completeProfile.contactPerson),
//               if (completeProfile.contactPhone.isNotEmpty)
//                 _buildProfileInfoItem('هاتف الاتصال', completeProfile.contactPhone),
//               if (completeProfile.contactPosition.isNotEmpty)
//                 _buildProfileInfoItem('المسمى الوظيفي', completeProfile.contactPosition),
//               if (completeProfile.nationalAddress?.address?.isNotEmpty == true)
//                 _buildProfileInfoItem('العنوان', completeProfile.nationalAddress!.address!),
//             ] else ...[
//               const Divider(),
//               const SizedBox(height: 8),
//               Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: Column(
//                   children: [
//                     Icon(Icons.person_add_disabled, size: 48,
//                         color: AppColors.textSecondary.withOpacity(0.5)),
//                     const SizedBox(height: 8),
//                     Text(
//                       'لم يتم إكمال الملف الشخصي بعد',
//                       style: TextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'أكمل ملفك الشخصي للاستفادة من جميع الميزات',
//                       style: TextStyles.caption.copyWith(color: AppColors.textSecondary),
//                       textAlign: TextAlign.center,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusBadge(String text, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: color),
//       ),
//       child: Text(text, style: TextStyles.caption.copyWith(color: color)),
//     );
//   }

//   Widget _buildProfileInfoItem(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 100,
//             child: Text('$title:',
//                 style: TextStyles.bodyMedium.copyWith(
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textSecondary,
//                 )),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(value.isNotEmpty ? value : 'غير محدد', style: TextStyles.bodyMedium),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildActionButtons(BuildContext context, AuthProvider authProvider,
//       DriverProvider driverProvider, DriverModel driver) {
//     final hasCompleteProfile = driver.completeProfile != null &&
//         _hasCompleteProfileInfo(driver.completeProfile!);
//     final hasVehicleInfo = driver.completeProfile?.vehicleInfo != null &&
//         _hasVehicleInfo(driver.completeProfile!.vehicleInfo!);

//     return Column(
//       children: [
//         CustomButton(
//           text: hasCompleteProfile ? 'تحديث الملف الشخصي' : 'إكمال الملف الشخصي',
//           onPressed: () => Navigator.pushNamed(context, '/complete_profile'),
//           backgroundColor: AppColors.primary,
//           textColor: Colors.white,
//         ),
//         const SizedBox(height: 12),
//         CustomButton(
//           text: 'المستندات والتراخيص',
//           onPressed: () => Navigator.pushNamed(context, '/documents'),
//           backgroundColor: AppColors.secondary,
//           textColor: Colors.white,
//         ),
//         const SizedBox(height: 12),
//         if (!hasVehicleInfo) ...[
//           CustomButton(
//             text: 'إضافة معلومات المركبة',
//             onPressed: () => Navigator.pushNamed(context, '/vehicle_info'),
//             backgroundColor: AppColors.accent,
//             textColor: Colors.white,
//           ),
//           const SizedBox(height: 12),
//         ],
//         Card(
//           elevation: 2,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('حالة الاتصال',
//                         style: TextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
//                     const SizedBox(height: 4),
//                     Text(
//                       driverProvider.isOnline ? 'متصل وجاهز للطلبات' : 'غير متصل',
//                       style: TextStyles.caption.copyWith(
//                           color: driverProvider.isOnline ? AppColors.success : AppColors.textSecondary),
//                     ),
//                   ],
//                 ),
//                 // Switch(
//                 //   value: driverProvider.isOnline,
//                 //   onChanged: (value) => driverProvider.toggleOnlineStatus(),
//                 //   activeColor: AppColors.success,
//                 //   inactiveTrackColor: Colors.grey[300],
//                 // ),
//               ],
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         CustomButton(
//           text: 'تسجيل الخروج',
//           onPressed: () => _showLogoutConfirmation(context, authProvider),
//           backgroundColor: Colors.transparent,
//           textColor: AppColors.error,
//           // borderColor: AppColors.error,
//         ),
//       ],
//     );
//   }

//   void _showLogoutConfirmation(BuildContext context, AuthProvider authProvider) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text('تسجيل الخروج'),
//         content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               authProvider.logout();
//               Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
//             },
//             child: const Text('تسجيل الخروج', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }

//   // دوال مساعدة
//   bool _hasCompleteProfileInfo(CompleteProfile profile) {
//     return profile.companyName.isNotEmpty ||
//         profile.contactPerson.isNotEmpty ||
//         profile.contactPhone.isNotEmpty ||
//         profile.contactPosition.isNotEmpty ||
//         (profile.nationalAddress?.address?.isNotEmpty == true);
//   }

//   bool _hasVehicleInfo(VehicleInfo vehicleInfo) {
//     return vehicleInfo.type.isNotEmpty ||
//         vehicleInfo.model.isNotEmpty ||
//         vehicleInfo.licensePlate.isNotEmpty;
//   }
// }
