// // lib/presentation/widgets/profile/earnings_card.dart
// import 'package:delivery_app/core/theme/colors.dart';
// import 'package:delivery_app/core/theme/text_styles.dart';
// import 'package:delivery_app/core/utils/extensions.dart';
// import 'package:delivery_app/data/models/driver_model.dart';
// import 'package:delivery_app/domain/providers/driver_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class EarningsCard extends StatelessWidget {
//   final VoidCallback? onViewDetails;

//   const EarningsCard({
//     Key? key,
//     this.onViewDetails,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<DriverProvider>(
//       builder: (context, driverProvider, child) {
//         final driver = driverProvider.driver;
//         if (driver == null) {
//           return const _LoadingEarningsCard();
//         }

//         return Card(
//           elevation: 4,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // العنوان
//                 _buildHeader(),
//                 const SizedBox(height: 16),
                
//                 // إجمالي الأرباح
//                 _buildTotalEarnings(driver.stats.totalEarnings),
//                 const SizedBox(height: 16),
                
//                 // تفاصيل الأرباح
//                 _buildEarningsBreakdown(driver.stats),
//                 const SizedBox(height: 16),
                
//                 // زر التفاصيل
//                 if (onViewDetails != null) _buildDetailsButton(),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildHeader() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Row(
//           children: [
//             const Icon(
//               Icons.attach_money,
//               color: AppColors.accent,
//               size: 24,
//             ),
//             const SizedBox(width: 8),
//             Text(
//               'الأرباح',
//               style: TextStyles.heading3.copyWith(
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ],
//         ),
//         Text(
//           'هذا الشهر',
//           style: TextStyles.bodyMedium.copyWith(
//             color: AppColors.textSecondary,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTotalEarnings(double totalEarnings) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'الإجمالي',
//           style: TextStyles.bodyMedium.copyWith(
//             color: AppColors.textSecondary,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Row(
//           children: [
//             Text(
//               totalEarnings.toCurrency,
//               style: const TextStyle(
//                 fontSize: 28,
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.accent,
//               ),
//             ),
//             const SizedBox(width: 8),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//               decoration: BoxDecoration(
//                 color: AppColors.success.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Row(
//                 children: [
//                   const Icon(
//                     Icons.trending_up,
//                     color: AppColors.success,
//                     size: 14,
//                   ),
//                   const SizedBox(width: 2),
//                   Text(
//                     '+15%',
//                     style: TextStyles.caption.copyWith(
//                       color: AppColors.success,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildEarningsBreakdown(DriverStats stats) {
//     final completedEarnings = stats.completedOrders * 15.0; // مثال: 15 ريال لكل طلب
//     final bonusEarnings = stats.totalEarnings - completedEarnings;

//     return Row(
//       children: [
//         Expanded(
//           child: _buildEarningItem(
//             label: 'من الطلبات',
//             value: completedEarnings,
//             color: AppColors.primary,
//             percentage: (completedEarnings / stats.totalEarnings * 100).toStringAsFixed(1),
//           ),
//         ),
//         const SizedBox(width: 16),
//         Expanded(
//           child: _buildEarningItem(
//             label: 'مكافآت وإضافات',
//             value: bonusEarnings,
//             color: AppColors.secondary,
//             percentage: (bonusEarnings / stats.totalEarnings * 100).toStringAsFixed(1),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildEarningItem({
//     required String label,
//     required double value,
//     required Color color,
//     required String percentage,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: TextStyles.caption.copyWith(
//               color: AppColors.textSecondary,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value.toCurrency,
//             style: TextStyles.bodyLarge.copyWith(
//               color: color,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             '$percentage%',
//             style: TextStyles.caption.copyWith(
//               color: color,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDetailsButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: onViewDetails,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.primary,
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           padding: const EdgeInsets.symmetric(vertical: 12),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               'عرض التفاصيل',
//               style: TextStyles.button,
//             ),
//             const SizedBox(width: 8),
//             const Icon(Icons.arrow_left, size: 20),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _LoadingEarningsCard extends StatelessWidget {
//   const _LoadingEarningsCard({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     const CircleAvatar(backgroundColor: Colors.grey, radius: 12),
//                     const SizedBox(width: 8),
//                     Container(
//                       width: 80,
//                       height: 16,
//                       color: Colors.grey,
//                     ),
//                   ],
//                 ),
//                  Container(
//                   width: 60,
//                   height: 16,
//                   color: Colors.grey,
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//              Container(
//               width: 120,
//               height: 20,
//               color: Colors.grey,
//             ),
//             const SizedBox(height: 4),
//             Row(
//               children: [
//                 Container(
//                   width: 100,
//                   height: 32,
//                   color: Colors.grey,
//                 ),
//                 const SizedBox(width: 8),
//                  Container(
//                   width: 50,
//                   height: 24,
//                   color: Colors.grey,
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             const Row(
//               children: [
//                 Expanded(child: _ShimmerEarningItem()),
//                 SizedBox(width: 16),
//                 Expanded(child: _ShimmerEarningItem()),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _ShimmerEarningItem extends StatelessWidget {
//   const _ShimmerEarningItem({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.grey.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 60,
//             height: 12,
//             color: Colors.grey,
//           ),
//           const SizedBox(height: 4),
//           Container(
//             width: 80,
//             height: 16,
//             color: Colors.grey,
//           ),
//           const SizedBox(height: 4),
//           Container(
//             width: 30,
//             height: 12,
//             color: Colors.grey,
//           ),
//         ],
//       ),
//     );
//   }
// }