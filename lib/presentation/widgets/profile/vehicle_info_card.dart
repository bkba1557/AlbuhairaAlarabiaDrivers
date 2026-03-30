// // lib/presentation/widgets/profile/vehicle_info_card.dart
// import 'package:delivery_app/core/theme/colors.dart';
// import 'package:delivery_app/core/theme/text_styles.dart';
// import 'package:delivery_app/core/utils/extensions.dart';
// import 'package:delivery_app/data/models/driver_model.dart';
// import 'package:flutter/material.dart';

// class VehicleInfoCard extends StatelessWidget {
//   final VehicleInfo vehicleInfo;
//   final VoidCallback? onEdit;

//   const VehicleInfoCard({
//     Key? key,
//     required this.vehicleInfo,
//     this.onEdit,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // العنوان مع زر التعديل
//             _buildHeader(),
//             const SizedBox(height: 16),
            
//             // معلومات المركبة
//             _buildVehicleInfo(),
//             const SizedBox(height: 12),
            
//             // لوحة الأرقام
//             _buildLicensePlate(),
//             const SizedBox(height: 12),
            
//             // التأمين
//             _buildInsuranceInfo(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Row(
//           children: [
//             const Icon(
//               Icons.directions_car,
//               color: AppColors.primary,
//               size: 24,
//             ),
//             const SizedBox(width: 8),
//             Text(
//               'معلومات المركبة',
//               style: TextStyles.heading3.copyWith(
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ],
//         ),
//         if (onEdit != null)
//           IconButton(
//             onPressed: onEdit,
//             icon: const Icon(
//               Icons.edit_outlined,
//               color: AppColors.primary,
//               size: 20,
//             ),
//             tooltip: 'تعديل معلومات المركبة',
//           ),
//       ],
//     );
//   }

//   Widget _buildVehicleInfo() {
//     return Row(
//       children: [
//         _buildInfoItem(
//           label: 'النوع',
//           value: _getVehicleType(),
//           icon: Icons.category_outlined,
//         ),
//         const SizedBox(width: 16),
//         _buildInfoItem(
//           label: 'الموديل',
//           value: _getVehicleModel(),
//           icon: Icons.model_training_outlined,
//         ),
//         const SizedBox(width: 16),
//         _buildInfoItem(
//           label: 'السنة',
//           value: _getVehicleYear(),
//           icon: Icons.calendar_today_outlined,
//         ),
//       ],
//     );
//   }

//   Widget _buildLicensePlate() {
//     final hasLicensePlate = vehicleInfo.licensePlate != null && 
//                            vehicleInfo.licensePlate!.isNotEmpty;

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: AppColors.primary.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: AppColors.primary.withOpacity(0.3)),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             'لوحة المركبة',
//             style: TextStyles.bodyMedium.copyWith(
//               color: AppColors.textSecondary,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           Text(
//             hasLicensePlate ? vehicleInfo.licensePlate! : 'غير مسجل',
//             style: TextStyles.heading3.copyWith(
//               color: hasLicensePlate ? AppColors.primary : AppColors.textSecondary,
//               fontFamily: 'Arial',
//               letterSpacing: 1.5,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInsuranceInfo() {
//     final insurance = vehicleInfo.insurance;
//     final hasInsurance = insurance != null;
//     final isExpired = hasInsurance && 
//                      insurance.expiryDate != null && 
//                      insurance.expiryDate!.isBefore(DateTime.now());
//     final isVerified = hasInsurance && (insurance.verified ?? false);
//     final hasExpiryDate = hasInsurance && insurance.expiryDate != null;

//     Color statusColor;
//     IconData statusIcon;
//     String statusText;

//     if (!hasInsurance) {
//       statusColor = AppColors.warning;
//       statusIcon = Icons.warning_amber_outlined;
//       statusText = 'لا يوجد تأمين';
//     } else if (isExpired) {
//       statusColor = AppColors.error;
//       statusIcon = Icons.error_outline;
//       statusText = 'منتهي الصلاحية';
//     } else if (isVerified) {
//       statusColor = AppColors.success;
//       statusIcon = Icons.verified_outlined;
//       statusText = 'ساري ومُوثق';
//     } else {
//       statusColor = AppColors.warning;
//       statusIcon = Icons.pending_outlined;
//       statusText = 'قيد المراجعة';
//     }

//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: statusColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: statusColor.withOpacity(0.3)),
//       ),
//       child: Row(
//         children: [
//           Icon(
//             statusIcon,
//             color: statusColor,
//             size: 20,
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'التأمين',
//                   style: TextStyles.bodyMedium.copyWith(
//                     color: AppColors.textPrimary,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   hasExpiryDate 
//                       ? '$statusText - حتى ${insurance!.expiryDate!.formattedDate}'
//                       : statusText,
//                   style: TextStyles.bodySmall.copyWith(
//                     color: statusColor,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (isVerified)
//             const Icon(
//               Icons.verified_user_outlined,
//               color: AppColors.success,
//               size: 16,
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoItem({
//     required String label,
//     required String value,
//     required IconData icon,
//   }) {
//     return Expanded(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 icon,
//                 color: AppColors.textSecondary,
//                 size: 16,
//               ),
//               const SizedBox(width: 4),
//               Text(
//                 label,
//                 style: TextStyles.caption.copyWith(
//                   color: AppColors.textSecondary,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: TextStyles.bodyMedium.copyWith(
//               color: AppColors.textPrimary,
//               fontWeight: FontWeight.w500,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }

//   // ✅ دوال مساعدة لمعالجة القيم
//   String _getVehicleType() {
//     if (vehicleInfo.type == null || vehicleInfo.type!.isEmpty) {
//       return 'غير محدد';
//     }
//     return vehicleInfo.type!;
//   }

//   String _getVehicleModel() {
//     if (vehicleInfo.model == null || vehicleInfo.model!.isEmpty) {
//       return 'غير محدد';
//     }
//     return vehicleInfo.model!;
//   }

//   String _getVehicleYear() {
//     if (vehicleInfo.year == null || vehicleInfo.year == 0) {
//       return 'غير محدد';
//     }
//     return vehicleInfo.year.toString();
//   }

//   String _getVehicleColor() {
//     if (vehicleInfo.color == null || vehicleInfo.color!.isEmpty) {
//       return 'غير محدد';
//     }
//     return vehicleInfo.color!;
//   }
// }