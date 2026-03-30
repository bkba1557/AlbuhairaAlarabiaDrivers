
// // lib/presentation/screens/main/earnings_screen.dart
// import 'package:delivery_app/core/theme/colors.dart';
// import 'package:delivery_app/core/theme/text_styles.dart';
// import 'package:delivery_app/core/utils/extensions.dart';
// import 'package:delivery_app/data/models/driver_model.dart';
// import 'package:delivery_app/data/models/order_model.dart';
// import 'package:delivery_app/domain/providers/driver_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:syncfusion_flutter_charts/charts.dart';

// class EarningsScreen extends StatefulWidget {
//   const EarningsScreen({Key? key}) : super(key: key);

//   @override
//   State<EarningsScreen> createState() => _EarningsScreenState();
// }

// class _EarningsScreenState extends State<EarningsScreen> {
//   String _selectedPeriod = 'week'; // week, month, year
//   DateTime _selectedDate = DateTime.now();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('الأرباح'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.calendar_today),
//             onPressed: _showDatePicker,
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
//                 // ملخص الأرباح
//                 _buildEarningsSummary(driver.stats),
//                 const SizedBox(height: 20),
                
//                 // محدد الفترة
//                 _buildPeriodSelector(),
//                 const SizedBox(height: 20),
                
//                 // الرسم البياني
//                 _buildEarningsChart(),
//                 const SizedBox(height: 20),
                
//                 // تفاصيل الأرباح
//                 _buildEarningsDetails(),
//                 const SizedBox(height: 20),
                
//                 // طلبات هذا الشهر
//                 _buildRecentOrders(driverProvider.completedOrders),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildEarningsSummary(DriverStats stats) {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'إجمالي الأرباح',
//                   style: TextStyles.bodyLarge.copyWith(
//                     color: AppColors.textSecondary,
//                   ),
//                 ),
//                 Text(
//                   _getPeriodText(_selectedPeriod),
//                   style: TextStyles.bodyMedium.copyWith(
//                     color: AppColors.primary,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               stats.totalEarnings.toCurrency,
//               style: const TextStyle(
//                 fontSize: 32,
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.accent,
//               ),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildSummaryItem(
//                   'الطلبات',
//                   stats.completedOrders.toString(),
//                   Icons.shopping_bag,
//                 ),
//                 // _buildSummaryItem(
//                 //   'متوسط الطلب',
//                 //   (stats.totalEarnings / stats.completedOrders).toStringAsFixed(1).toCurrency,
//                 //   Icons.attach_money,
//                 // ),
//                 _buildSummaryItem(
//                   'التقييم',
//                   stats.rating.toStringAsFixed(1),
//                   Icons.star,
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPeriodSelector() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'الفترة الزمنية',
//               style: TextStyles.heading3,
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 _buildPeriodOption('أسبوع', 'week'),
//                 const SizedBox(width: 8),
//                 _buildPeriodOption('شهر', 'month'),
//                 const SizedBox(width: 8),
//                 _buildPeriodOption('سنة', 'year'),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPeriodOption(String text, String value) {
//     final isSelected = _selectedPeriod == value;
    
//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => _selectedPeriod = value),
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           decoration: BoxDecoration(
//             color: isSelected ? AppColors.primary : Colors.transparent,
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(
//               color: isSelected ? AppColors.primary : Colors.grey[300]!,
//             ),
//           ),
//           child: Text(
//             text,
//             style: TextStyle(
//               color: isSelected ? Colors.white : AppColors.textPrimary,
//               fontWeight: FontWeight.bold,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildEarningsChart() {
//     final chartData = _getChartData();
    
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'تطور الأرباح',
//               style: TextStyles.heading3,
//             ),
//              SizedBox(height: 16),
//             SizedBox(
//               height: 200,
//               child: SfCartesianChart(
//                 primaryXAxis: CategoryAxis(),
//                 // series: <ChartSeries>[
//                 //   LineSeries<ChartData, String>(
//                 //     dataSource: chartData,
//                 //     xValueMapper: (ChartData data, _) => data.label,
//                 //     yValueMapper: (ChartData data, _) => data.value,
//                 //     color: AppColors.primary,
//                 //     width: 3,
//                 //     markerSettings:  const MarkerSettings(isVisible: true),
//                 //   ),
//                 // ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildEarningsDetails() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'تفاصيل الأرباح',
//               style: TextStyles.heading3,
//             ),
//             const SizedBox(height: 12),
//             _buildEarningDetailItem('أرباح الطلبات', 1250.0, true),
//             _buildEarningDetailItem('الإكراميات', 150.0, true),
//             _buildEarningDetailItem('الخصومات', -50.0, false),
//             const Divider(),
//             _buildEarningDetailItem('صافي الأرباح', 1350.0, true, isTotal: true),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildEarningDetailItem(String label, double amount, bool isPositive, {bool isTotal = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             label,
//             style: isTotal
//                 ? TextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)
//                 : TextStyles.bodyMedium,
//           ),
//           Text(
//             amount.toCurrency,
//             style: TextStyle(
//               color: isPositive ? AppColors.success : AppColors.error,
//               fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//               fontSize: isTotal ? 16 : 14,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildRecentOrders(List<OrderModel> orders) {
//     final recentOrders = orders.take(5).toList();
    
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'آخر الطلبات',
//                   style: TextStyles.heading3,
//                 ),
//                 TextButton(
//                   onPressed: () {
//                     // TODO: الانتقال لشاشة كل الطلبات
//                   },
//                   child: const Text('عرض الكل'),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             if (recentOrders.isEmpty)
//               const Padding(
//                 padding: EdgeInsets.all(16),
//                 child: Text('لا توجد طلبات مكتملة'),
//               )
//             else
//               ...recentOrders.map((order) => _buildOrderListItem(order)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildOrderListItem(OrderModel order) {
//     return ListTile(
//       leading: CircleAvatar(
//         backgroundColor: AppColors.primary.withOpacity(0.1),
//         child: const Icon(Icons.shopping_bag, color: AppColors.primary),
//       ),
//       title: Text('طلب #${order.orderNumber}'),
//       subtitle: Text(order.deliveredAt?.formattedDate ?? ''),
//       trailing: Text(
//         order.pricing.finalPrice.toCurrency,
//         style: TextStyles.bodyLarge.copyWith(
//           color: AppColors.success,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }

//   Widget _buildSummaryItem(String label, String value, IconData icon) {
//     return Column(
//       children: [
//         Icon(icon, color: AppColors.primary, size: 24),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: TextStyles.bodyMedium.copyWith(
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         Text(
//           label,
//           style: TextStyles.caption,
//         ),
//       ],
//     );
//   }

//   List<ChartData> _getChartData() {
//     switch (_selectedPeriod) {
//       case 'week':
//         return [
//           ChartData('السبت', 180),
//           ChartData('الأحد', 220),
//           ChartData('الإثنين', 190),
//           ChartData('الثلاثاء', 250),
//           ChartData('الأربعاء', 210),
//           ChartData('الخميس', 280),
//           ChartData('الجمعة', 300),
//         ];
//       case 'month':
//         return [
//           ChartData('الأسبوع 1', 1200),
//           ChartData('الأسبوع 2', 1500),
//           ChartData('الأسبوع 3', 1800),
//           ChartData('الأسبوع 4', 2100),
//         ];
//       case 'year':
//         return [
//           ChartData('يناير', 8000),
//           ChartData('فبراير', 8500),
//           ChartData('مارس', 9200),
//           ChartData('أبريل', 8800),
//           ChartData('مايو', 9500),
//           ChartData('يونيو', 10000),
//         ];
//       default:
//         return [];
//     }
//   }

//   String _getPeriodText(String period) {
//     switch (period) {
//       case 'week':
//         return 'هذا الأسبوع';
//       case 'month':
//         return 'هذا الشهر';
//       case 'year':
//         return 'هذه السنة';
//       default:
//         return '';
//     }
//   }

//   void _showDatePicker() async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: _selectedDate,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now(),
//     );
//     if (picked != null && picked != _selectedDate) {
//       setState(() {
//         _selectedDate = picked;
//       });
//     }
//   }
// }



// class ChartData {
//   final String label;
//   final double value;

//   ChartData(this.label, this.value);
// }