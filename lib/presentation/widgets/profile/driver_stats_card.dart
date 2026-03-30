// // lib/presentation/widgets/profile/driver_stats_card.dart
// import 'package:delivery_app/core/theme/colors.dart';
// import 'package:delivery_app/core/theme/text_styles.dart';
// import 'package:delivery_app/core/utils/extensions.dart';
// import 'package:delivery_app/data/models/driver_model.dart';
// import 'package:delivery_app/domain/providers/driver_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class DriverStatsCard extends StatelessWidget {
//   const DriverStatsCard({Key? key, required stats}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<DriverProvider>(
//       builder: (context, driverProvider, child) {
//         final driver = driverProvider.driver;
//         if (driver == null) {
//           return const _LoadingStatsCard();
//         }

//         return Card(
//           elevation: 4,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               children: [
//                 // العنوان
//                 _buildHeader(),
//                 const SizedBox(height: 20),
                
//                 // الإحصائيات الرئيسية
//                 _buildMainStats(driver.stats),
//                 const SizedBox(height: 16),
                
//                 // النسب المئوية
//                 _buildPercentageStats(driver.stats),
//                 const SizedBox(height: 16),
                
//                 // التقييم
//                 _buildRatingSection(driver.stats),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildHeader() {
//     return Row(
//       children: [
//         const Icon(
//           Icons.analytics,
//           color: AppColors.primary,
//           size: 24,
//         ),
//         const SizedBox(width: 8),
//         Text(
//           'إحصائيات الأداء',
//           style: TextStyles.heading3.copyWith(
//             color: AppColors.textPrimary,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildMainStats(DriverStats stats) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceAround,
//       children: [
//         _buildStatItem(
//           value: stats.totalOrders.toString(),
//           label: 'إجمالي الطلبات',
//           icon: Icons.shopping_bag,
//           color: AppColors.primary,
//         ),
//         _buildStatItem(
//           value: stats.completedOrders.toString(),
//           label: 'مكتملة',
//           icon: Icons.check_circle,
//           color: AppColors.success,
//         ),
//         _buildStatItem(
//           value: '${stats.totalEarnings.toCurrency}',
//           label: 'الأرباح',
//           icon: Icons.attach_money,
//           color: AppColors.accent,
//         ),
//       ],
//     );
//   }

//   Widget _buildPercentageStats(DriverStats stats) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceAround,
//       children: [
//         _buildPercentageItem(
//           value: stats.completionRate,
//           label: 'نسبة الإنجاز',
//           color: AppColors.success,
//         ),
//         _buildPercentageItem(
//           value: stats.cancellationRate,
//           label: 'نسبة الإلغاء',
//           color: AppColors.error,
//         ),
//         _buildDistanceItem(stats.totalDistance),
//       ],
//     );
//   }

//   Widget _buildRatingSection(DriverStats stats) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.primary.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'التقييم',
//                 style: TextStyles.bodyMedium.copyWith(
//                   color: AppColors.textSecondary,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Row(
//                 children: [
//                   Text(
//                     stats.rating.toStringAsFixed(1),
//                     style: TextStyles.heading3.copyWith(
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   const SizedBox(width: 4),
//                   const Icon(
//                     Icons.star,
//                     color: Colors.amber,
//                     size: 16,
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           Text(
//             '${stats.ratingCount} تقييم',
//             style: TextStyles.bodyMedium.copyWith(
//               color: AppColors.textSecondary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatItem({
//     required String value,
//     required String label,
//     required IconData icon,
//     required Color color,
//   }) {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.1),
//             shape: BoxShape.circle,
//           ),
//           child: Icon(icon, color: color, size: 20),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           value,
//           style: TextStyles.heading3.copyWith(
//             color: AppColors.textPrimary,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: TextStyles.caption.copyWith(
//             color: AppColors.textSecondary,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }

//   Widget _buildPercentageItem({
//     required double value,
//     required String label,
//     required Color color,
//   }) {
//     return Column(
//       children: [
//         Stack(
//           alignment: Alignment.center,
//           children: [
//             SizedBox(
//               width: 60,
//               height: 60,
//               child: CircularProgressIndicator(
//                 value: value / 100,
//                 strokeWidth: 6,
//                 backgroundColor: color.withOpacity(0.2),
//                 valueColor: AlwaysStoppedAnimation<Color>(color),
//               ),
//             ),
//             Text(
//               '${value.toStringAsFixed(1)}%',
//               style: TextStyles.bodySmall.copyWith(
//                 color: color,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 8),
//         Text(
//           label,
//           style: TextStyles.caption.copyWith(
//             color: AppColors.textSecondary,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDistanceItem(double distance) {
//     return Column(
//       children: [
//         const Icon(
//           Icons.directions_car,
//           color: AppColors.secondary,
//           size: 30,
//         ),
//         const SizedBox(height: 8),
//         Text(
//           '${distance.toStringAsFixed(1)} كم',
//           style: TextStyles.bodyMedium.copyWith(
//             color: AppColors.textPrimary,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           'المسافة',
//           style: TextStyles.caption.copyWith(
//             color: AppColors.textSecondary,
//           ),
//         ),
//       ],
//     );
//   }
// }


// class _LoadingStatsCard extends StatelessWidget {
//   const _LoadingStatsCard({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: const Padding(
//         padding: EdgeInsets.all(20),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 CircleAvatar(backgroundColor: Colors.grey, radius: 12),
//                 SizedBox(width: 8),
//                 Expanded(
//                   child: LinearProgressIndicator(),
//                 ),
//               ],
//             ),
//             SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _ShimmerStatItem(),
//                 _ShimmerStatItem(),
//                 _ShimmerStatItem(),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _ShimmerStatItem extends StatelessWidget {
//   const _ShimmerStatItem({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         const CircleAvatar(backgroundColor: Colors.grey, radius: 20),
//         const SizedBox(height: 8),
//         Container(
//           width: 40,
//           height: 16,
//           color: Colors.grey,
//         ),
//         const SizedBox(height: 4),
//         Container(
//           width: 30,
//           height: 12,
//           color: Colors.grey,
//         ),
//       ],
//     );
//   }
// }