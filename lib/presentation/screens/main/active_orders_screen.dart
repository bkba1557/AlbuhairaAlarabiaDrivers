import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/domain/providers/location_provider.dart';
import 'package:delivery_app/domain/providers/order_provider.dart';
import 'package:delivery_app/domain/providers/language_provider.dart';

class ActiveOrdersScreen extends StatefulWidget {
  const ActiveOrdersScreen({Key? key}) : super(key: key);

  @override
  State<ActiveOrdersScreen> createState() => _ActiveOrdersScreenState();
}

class _ActiveOrdersScreenState extends State<ActiveOrdersScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadActiveOrders();
    });
  }

  Future<void> _loadActiveOrders() async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);
    final orderProvider = context.read<OrderProvider>();
    
    try {
      await orderProvider.loadActiveOrders();
    } catch (e) {
      print('❌ خطأ في تحميل الطلبات النشطة: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _refreshOrders() async {
    final orderProvider = context.read<OrderProvider>();
    
    try {
      await orderProvider.refreshOrders();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Consumer<LanguageProvider>(
              builder: (context, languageProvider, child) => 
                Text(languageProvider.translate('refreshed')),
            ),
            backgroundColor: const Color(0xFF00D4FF),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في التحديث: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Consumer<LanguageProvider>(
          builder: (context, languageProvider, child) {
            return Text(
              languageProvider.translate('active_orders'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshOrders,
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          if (_isLoading && orderProvider.activeOrders.isEmpty) {
            return const _LoadingIndicator();
          }

          if (orderProvider.error != null) {
            return _ErrorState(
              error: orderProvider.error!,
              onRetry: _loadActiveOrders,
            );
          }

          if (orderProvider.activeOrders.isEmpty) {
            return const _EmptyActiveOrders();
          }

          return RefreshIndicator(
            onRefresh: _loadActiveOrders,
            backgroundColor: const Color(0xFF00D4FF),
            color: Colors.white,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orderProvider.activeOrders.length,
              itemBuilder: (context, index) {
                final order = orderProvider.activeOrders[index];
                return _buildOrderCard(context, order);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, AssignedOrderModel order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رأس البطاقة
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${order.orderNumber}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (order.isFuelOrder && order.fuelDetails != null)
                        Text(
                          order.fuelDetails!.displayText,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: order.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.statusText,
                    style: TextStyle(
                      color: order.statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // معلومات العميل
            _buildCustomerInfo(order),
            const SizedBox(height: 12),

            // معلومات العنوان
            _buildAddressInfo(order),
            const SizedBox(height: 12),

            // معلومات المبلغ
            _buildAmountInfo(order),
            const SizedBox(height: 12),

            // شريط التقدم
            _buildOrderProgress(order),
            const SizedBox(height: 16),

            // أزرار التحكم
            _buildOrderActions(context, order),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerInfo(AssignedOrderModel order) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF00D4FF).withOpacity(0.1),
          ),
          child: const Icon(
            Icons.person,
            color: Color(0xFF00D4FF),
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.customerName,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: () => _callCustomer(order.customerPhone),
                child: Row(
                  children: [
                    const Icon(
                      Icons.phone,
                      size: 14,
                      color: Color(0xFF00D4FF),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      order.customerPhone,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF00D4FF),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddressInfo(AssignedOrderModel order) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.location_on, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'موقع التسليم',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                order.deliveryLocation.address,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAmountInfo(AssignedOrderModel order) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'المبلغ الإجمالي',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        Text(
          '${order.totalAmount.toStringAsFixed(2)} ر.س',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderProgress(AssignedOrderModel order) {
    final progress = _getProgressValue(order.status);
    final percentage = (progress * 100).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'تقدم الطلب',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            Text(
              '$percentage%',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey.withOpacity(0.2),
          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _buildProgressSteps(order.status),
        ),
      ],
    );
  }

  double _getProgressValue(String status) {
    switch (status) {
      case 'assigned_to_driver':
        return 0.25;
      case 'picked_up':
        return 0.5;
      case 'on_the_way':
      case 'in_transit':
        return 0.75;
      case 'delivered':
      case 'completed':
        return 1.0;
      default:
        return 0.0;
    }
  }

  List<Widget> _buildProgressSteps(String status) {
    final steps = [
      _buildStep('مخصص لك', status == 'assigned_to_driver'),
      _buildStep('تم الاستلام', status == 'picked_up'),
      _buildStep('في الطريق', status == 'on_the_way' || status == 'in_transit'),
      _buildStep('تم التسليم', status == 'delivered' || status == 'completed'),
    ];
    
    return steps;
  }

  Widget _buildStep(String text, bool isActive) {
    return Column(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? const Color(0xFF00D4FF) : Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 10,
            color: isActive ? const Color(0xFF00D4FF) : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderActions(BuildContext context, AssignedOrderModel order) {
    final orderProvider = context.read<OrderProvider>();
    
    return Row(
      children: [
        // زر التفاصيل
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _viewOrderDetails(context, order),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: const BorderSide(color: Colors.grey),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            icon: const Icon(Icons.info_outline, size: 18, color: Colors.grey),
            label: const Text(
              'التفاصيل',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // زر الإجراء الرئيسي
        Expanded(
          child: _buildPrimaryActionButton(context, order, orderProvider),
        ),
      ],
    );
  }

  Widget _buildPrimaryActionButton(BuildContext context, AssignedOrderModel order, OrderProvider orderProvider) {
    // ✅ استخدام الخصائص من الموديل
    if (order.canBePickedUp && order.driverId!.isNotEmpty) {
      return ElevatedButton.icon(
        onPressed: () => _pickUpOrder(context, order, orderProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00D4FF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        icon: const Icon(Icons.local_shipping, size: 18),
        label: const Text('استلام'),
      );
    } 
    else if (order.status == 'picked_up' && order.canBeDelivered) {
      return ElevatedButton.icon(
        onPressed: () => _startDelivery(context, order, orderProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF9800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        icon: const Icon(Icons.directions_car, size: 18),
        label: const Text('بدء التوصيل'),
      );
    } 
    else if (order.status == 'on_the_way' || order.status == 'in_transit') {
      return ElevatedButton.icon(
        onPressed: () => _showDeliveryDialog(context, order, orderProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4CAF50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        icon: const Icon(Icons.check_circle, size: 18),
        label: const Text('تسليم'),
      );
    } 
    else {
      return ElevatedButton.icon(
        onPressed: () => _viewOrderDetails(context, order),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[600],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        icon: const Icon(Icons.visibility, size: 18),
        label: const Text('متابعة'),
      );
    }
  }

  void _callCustomer(String phoneNumber) {
    // TODO: تفعيل الاتصال الهاتفي
    print('الاتصال بالعميل: $phoneNumber');
    // يمكن استخدام: launch('tel:$phoneNumber');
  }

  void _viewOrderDetails(BuildContext context, AssignedOrderModel order) {
    Navigator.pushNamed(
      context,
      '/order_details',
      arguments: {
        'orderId': order.id,
        'order': order,
      },
    );
  }

  Future<void> _pickUpOrder(BuildContext context, AssignedOrderModel order, OrderProvider orderProvider) async {
    final locationProvider = context.read<LocationProvider>();
    
    try {
      final success = await orderProvider.pickUpOrder(
        order.id,
        lat: locationProvider.currentLocation?.lat,
        lng: locationProvider.currentLocation?.lng,
      );
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ تم استلام الطلب #${order.orderNumber}'),
            backgroundColor: const Color(0xFF00D4FF),
            duration: const Duration(seconds: 2),
          ),
        );
        await _refreshOrders();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _startDelivery(BuildContext context, AssignedOrderModel order, OrderProvider orderProvider) async {
    final locationProvider = context.read<LocationProvider>();
    
    try {
      final success = await orderProvider.updateOrderStatus(
        orderId: order.id,
        status: 'on_the_way',
        note: 'بدأ التوصيل',
        lat: locationProvider.currentLocation?.lat,
        lng: locationProvider.currentLocation?.lng,
      );
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🚚 بدأ توصيل الطلب #${order.orderNumber}'),
            backgroundColor: const Color(0xFFFF9800),
            duration: const Duration(seconds: 2),
          ),
        );
        await _refreshOrders();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showDeliveryDialog(BuildContext context, AssignedOrderModel order, OrderProvider orderProvider) {
    showDialog(
      context: context,
      builder: (context) => DeliveryConfirmationDialog(
        orderNumber: order.orderNumber,
        onConfirm: (deliveryCode) async {
          await _deliverOrder(context, order, orderProvider, deliveryCode);
        },
      ),
    );
  }

  Future<void> _deliverOrder(BuildContext context, AssignedOrderModel order, OrderProvider orderProvider, String deliveryCode) async {
    try {
      final success = await orderProvider.deliverOrder(order.id, deliveryCode);
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ تم تسليم الطلب #${order.orderNumber}'),
            backgroundColor: const Color(0xFF4CAF50),
            duration: const Duration(seconds: 2),
          ),
        );
        await _refreshOrders();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}

// ============ حالة التحميل ============
class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: Color(0xFF00D4FF),
            strokeWidth: 3,
          ),
          const SizedBox(height: 16),
          Consumer<LanguageProvider>(
            builder: (context, languageProvider, child) {
              return Text(
                languageProvider.translate('loading_orders'),
                style: const TextStyle(color: Colors.grey),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ============ حالة الخطأ ============
class _ErrorState extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorState({
    Key? key,
    required this.error,
    required this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'خطأ في التحميل',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: const BorderSide(color: Colors.grey),
                  ),
                  child: const Text(
                    'رجوع',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00D4FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text(
                    'إعادة المحاولة',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============ حالة عدم وجود طلبات ============
class _EmptyActiveOrders extends StatelessWidget {
  const _EmptyActiveOrders({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_car_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد طلبات نشطة',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Consumer<LanguageProvider>(
              builder: (context, languageProvider, child) {
                return Text(
                  languageProvider.translate('no_active_orders_message'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: const BorderSide(color: Colors.grey),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text(
                    'العودة',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/available_orders');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00D4FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text(
                    'عرض الطلبات المتاحة',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============ نافذة تأكيد التسليم ============
class DeliveryConfirmationDialog extends StatefulWidget {
  final String orderNumber;
  final Function(String) onConfirm;

  const DeliveryConfirmationDialog({
    Key? key,
    required this.orderNumber,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<DeliveryConfirmationDialog> createState() => _DeliveryConfirmationDialogState();
}

class _DeliveryConfirmationDialogState extends State<DeliveryConfirmationDialog> {
  final TextEditingController _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        'تأكيد التسليم - #${widget.orderNumber}',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'يجب الحصول على رمز التسليم من العميل',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 8),
            const Text(
              'أدخل رمز التسليم المكون من 6 أحرف',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _codeController,
              decoration: InputDecoration(
                hintText: 'مثال: ABC123',
                hintStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF00D4FF)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF00D4FF)),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
              maxLength: 6,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال رمز التسليم';
                }
                if (value.length != 6) {
                  return 'الرمز يجب أن يكون 6 أحرف';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'تأكد من مطابقة الرمز مع العميل',
              style: TextStyle(color: Colors.amber, fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'إلغاء',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onConfirm(_codeController.text.toUpperCase());
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00D4FF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text(
            'تأكيد التسليم',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}