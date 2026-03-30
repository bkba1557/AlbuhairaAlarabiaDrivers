// lib/presentation/screens/earnings/earnings_screen.dart
// ignore_for_file: unused_local_variable

import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/domain/providers/driver_provider.dart';
import 'package:delivery_app/presentation/widgets/common/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({Key? key}) : super(key: key);

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  String _selectedPeriod = 'today';
  Map<String, dynamic>? _earningsData;
  bool _isLoading = false;

  final Map<String, String> _periods = {
    'today': 'اليوم',
    'week': 'هذا الأسبوع',
    'month': 'هذا الشهر',
    'all': 'الكل',
  };

  @override
  void initState() {
    super.initState();
    _loadEarnings();
  }

  Future<void> _loadEarnings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final driverProvider = context.read<DriverProvider>();
      final now = DateTime.now();
      DateTime startDate;
      
      switch (_selectedPeriod) {
        case 'today':
          startDate = DateTime(now.year, now.month, now.day);
          break;
        case 'week':
          startDate = now.subtract(const Duration(days: 7));
          break;
        case 'month':
          startDate = DateTime(now.year, now.month, 1);
          break;
        default:
          startDate = DateTime(2020); // كل الوقت
      }

      // محاكاة بيانات الأرباح (سيتم استبدالها بالبيانات الحقيقية)
      _earningsData = {
        'totalEarnings': 1250.0,
        'completedOrders': 15,
        'averageEarning': 83.33,
        'chartData': [
          {'day': 'السبت', 'earnings': 180.0},
          {'day': 'الأحد', 'earnings': 220.0},
          {'day': 'الإثنين', 'earnings': 150.0},
          {'day': 'الثلاثاء', 'earnings': 190.0},
          {'day': 'الأربعاء', 'earnings': 210.0},
          {'day': 'الخميس', 'earnings': 170.0},
          {'day': 'الجمعة', 'earnings': 130.0},
        ],
      };
    } catch (e) {
      // معالجة الخطأ
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأرباح'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEarnings,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _earningsData == null
              ? const Center(child: Text('لا توجد بيانات'))
              : _buildEarningsContent(),
    );
  }

  Widget _buildEarningsContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // فلترة الفترة
          _buildPeriodFilter(),
          const SizedBox(height: 20),
          
          // إحصائيات سريعة
          _buildQuickStats(),
          const SizedBox(height: 20),
          
          // الرسم البياني
          _buildEarningsChart(),
          const SizedBox(height: 20),
          
          // تفاصيل الأرباح
          _buildEarningsDetails(),
        ],
      ),
    );
  }

  Widget _buildPeriodFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: _periods.entries.map((entry) {
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedPeriod = entry.key;
              });
              _loadEarnings();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedPeriod == entry.key ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                entry.value,
                style: TextStyle(
                  color: _selectedPeriod == entry.key ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'إجمالي الأرباح',
            '${_earningsData!['totalEarnings'].toStringAsFixed(2)} ر.س',
            Icons.attach_money,
            AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'الطلبات المكتملة',
            _earningsData!['completedOrders'].toString(),
            Icons.check_circle,
            AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsChart() {
    final chartData = _earningsData!['chartData'] as List;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الأرباح خلال الأسبوع',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: chartData.map((data) {
                  final earnings = data['earnings'] as double;
                  final maxEarnings = 250.0; // أقصى قيمة للرسم البياني
                  final height = (earnings / maxEarnings) * 150;
                  
                  return Column(
                    children: [
                      Text(
                        earnings.toStringAsFixed(0),
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 20,
                        height: height,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data['day'],
                        style: const TextStyle(fontSize: 10),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'تفاصيل الأرباح',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildEarningDetailItem('متوسط الربح للطلب', '${_earningsData!['averageEarning'].toStringAsFixed(2)} ر.س'),
            _buildEarningDetailItem('عمولة التطبيق', '30%'),
            _buildEarningDetailItem('صافي الربح', '${(_earningsData!['totalEarnings'] * 0.7).toStringAsFixed(2)} ر.س'),
            const SizedBox(height: 16),
            CustomButton(
              text: 'سحب الأرباح',
              onPressed: () => _withdrawEarnings(),
              backgroundColor: AppColors.success,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningDetailItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _withdrawEarnings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('سحب الأرباح'),
        content: const Text('هل تريد سحب الأرباح إلى حسابك البنكي؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              // TODO: تنفيذ سحب الأرباح
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم طلب سحب الأرباح بنجاح')),
              );
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }
}