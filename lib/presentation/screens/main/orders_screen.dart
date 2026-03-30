import 'package:delivery_app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/domain/providers/order_provider.dart';
import 'package:delivery_app/domain/providers/language_provider.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({Key? key}) : super(key: key);

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _orderTypes = ['all', 'available', 'active', 'completed'];
  bool _isUpdatingStatus = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _orderTypes.length, vsync: this);
    _tabController.addListener(_handleTabChange);
    _loadInitialData();
  }

  void _handleTabChange() {
    if (mounted) setState(() {});
  }

  Future<void> _loadInitialData() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    // ✅ تحميل البيانات حسب التبويب الحالي
    switch (_orderTypes[_tabController.index]) {
      case 'available':
        await orderProvider.loadAvailableOrders();
        break;
      case 'active':
        await orderProvider.loadActiveOrders();
        break;
      case 'completed':
        await orderProvider.loadCompletedOrders();
        break;
      default:
        await orderProvider.initializeOrders();
        break;
    }
  }

  Future<void> _refreshOrders() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    await orderProvider.refreshOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<OrderProvider, LanguageProvider>(
      builder: (context, orderProvider, languageProvider, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 1,
            title: Text(
              languageProvider.translate('orders'),
              style: TextStyle(
                color: Colors.grey[800],
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: _buildTabBar(languageProvider),
            ),
            actions: [
              IconButton(
                onPressed: _refreshOrders,
                icon: Icon(
                  Icons.refresh,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          body: _buildContent(orderProvider, languageProvider),
        );
      },
    );
  }

  Widget _buildTabBar(LanguageProvider languageProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(25),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey[600],
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13,
          ),
          tabs: _orderTypes.map((type) {
            String tabText;
            switch (type) {
              case 'all':
                tabText = languageProvider.translate('all');
                break;
              case 'available':
                tabText = languageProvider.translate('available');
                break;
              case 'active':
                tabText = languageProvider.translate('active');
                break;
              case 'completed':
                tabText = languageProvider.translate('completed');
                break;
              default:
                tabText = languageProvider.translate(type);
            }
            return Tab(text: tabText);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildContent(
      OrderProvider orderProvider, LanguageProvider languageProvider) {
    if (orderProvider.isLoading && orderProvider.allOrders.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        // ✅ جميع الطلبات
        _buildOrdersListView(
          orders: orderProvider.allOrders,
          emptyMessage: languageProvider.translate('no_orders'),
          showActions: false,
          orderProvider: orderProvider,
        ),

        // ✅ الطلبات المتاحة
        _buildOrdersListView(
          orders: orderProvider.availableOrders,
          emptyMessage: languageProvider.translate('no_available_orders'),
          showActions: true,
          orderProvider: orderProvider,
        ),

        // ✅ الطلبات النشطة
        _buildOrdersListView(
          orders: orderProvider.activeOrders,
          emptyMessage: languageProvider.translate('no_active_orders'),
          showActions: false,
          orderProvider: orderProvider,
        ),

        // ✅ الطلبات المكتملة
        _buildOrdersListView(
          orders: orderProvider.completedOrders,
          emptyMessage: languageProvider.translate('no_completed_orders'),
          showActions: false,
          orderProvider: orderProvider,
        ),
      ],
    );
  }

  Widget _buildOrdersListView({
    required List<AssignedOrderModel> orders,
    required String emptyMessage,
    required bool showActions,
    required OrderProvider orderProvider,
  }) {
    if (orderProvider.isLoading && orders.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (orders.isEmpty) {
      return _buildEmptyState(emptyMessage, orderProvider);
    }

    return RefreshIndicator(
      onRefresh: _refreshOrders,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = orders[index];
          return _buildOrderCard(
            order,
            showActions,
            orderProvider: orderProvider,
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String message, OrderProvider orderProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.list_alt_outlined,
            color: Colors.grey[400],
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _refreshOrders,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'تحديث',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(AssignedOrderModel order, bool showActions,
      {required OrderProvider orderProvider}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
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
                Text(
                  'طلب #${order.orderNumber}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
            Row(
              children: [
                const Icon(
                  Icons.person,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.customerName,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // العنوان
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.deliveryLocation.address,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // نوع الطلب والسعر
            Row(
              children: [
                Icon(
                  order.isFuelOrder
                      ? Icons.local_gas_station
                      : Icons.shape_line,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.isFuelOrder && order.fuelDetails != null
                        ? '${order.fuelDetails!.fuelTypeName} - ${order.fuelDetails!.fuelLiters.toStringAsFixed(0)} لتر'
                        : order.description,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                Text(
                  '${order.totalAmount.toStringAsFixed(2)} ر.س',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // أزرار الإجراءات
            if (showActions)
              _buildActionButtons(order, orderProvider)
            else
              _buildViewDetailsButton(order),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(
      AssignedOrderModel order, OrderProvider orderProvider) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => _viewOrderDetails(order),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('التفاصيل'),
          ),
        ),
        const SizedBox(width: 8),
        // Expanded(
        //   child: ElevatedButton(
        //     onPressed: () => _acceptOrder(order, orderProvider),
        //     style: ElevatedButton.styleFrom(
        //       backgroundColor: Theme.of(context).primaryColor,
        //       shape: RoundedRectangleBorder(
        //         borderRadius: BorderRadius.circular(8),
        //       ),
        //     ),
        //     child: const Text(
        //       'قبول',
        //       style: TextStyle(color: Colors.white),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildViewDetailsButton(AssignedOrderModel order) {
    return ElevatedButton(
      onPressed: () => _viewOrderDetails(order),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Theme.of(context).primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Theme.of(context).primaryColor),
        ),
        minimumSize: const Size(double.infinity, 48),
      ),
      child: const Text('عرض التفاصيل'),
    );
  }

  Future<void> _acceptOrder(
    AssignedOrderModel order,
    OrderProvider orderProvider,
    LanguageProvider languageProvider,
  ) async {
    if (!mounted) return;

    setState(() => _isUpdatingStatus = true);

    try {
      final acceptedOrder = await orderProvider.acceptOrder(order);

      if (acceptedOrder != null && mounted) {
        await orderProvider.refreshOrders();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.translate('order_accepted_success'),
            ),
            backgroundColor: Colors.green,
          ),
        );

        if (acceptedOrder.isFuelOrder) {
          Navigator.pushReplacementNamed(
            context,
            "/fuel-filling",
            arguments: acceptedOrder,
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    }
  }

  void _viewOrderDetails(AssignedOrderModel order) {
    Navigator.pushNamed(
      context,
      '/order_details',
      arguments: order.id,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
