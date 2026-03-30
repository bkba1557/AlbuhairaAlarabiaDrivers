// ignore_for_file: unused_field

import 'dart:async';
import 'dart:ui';
import 'package:delivery_app/core/services/auth_service.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/domain/providers/auth_provider.dart';
import 'package:delivery_app/domain/providers/driver_provider.dart';
import 'package:delivery_app/domain/providers/order_provider.dart';
import 'package:delivery_app/domain/providers/location_provider.dart';
import 'package:delivery_app/domain/providers/notification_provider.dart';
import 'package:delivery_app/domain/providers/language_provider.dart';
import 'package:delivery_app/presentation/screens/earnings_screen.dart';
import 'package:delivery_app/presentation/screens/main/orders_screen.dart';
import 'package:delivery_app/presentation/widgets/orders/order_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({Key? key}) : super(key: key);

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  int _currentIndex = 0;
  late Timer _pollingTimer;

  final List<Widget> _screens = [
    const HomeContent(),
    const OrdersScreen(),
    const EarningsScreen(),
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final driverProvider = context.read<DriverProvider>();

      print('🟡 DriverHome initState started');

      // ❗ Auth خلاص تم قبل الدخول للصفحة

      if (!driverProvider.isInitialized) {
        print('🟡 Calling initializeDriver...');
        await driverProvider.initializeDriver();
      } else {
        print('ℹ️ Driver already initialized');
      }

      // ✅🔥 أهم سطر في الحل كله
      if (!driverProvider.isOnline) {
        print('🟢 Setting driver ONLINE...');
        await driverProvider.updateOnlineStatus(true);
      }

      // 🧪 DEBUG للتأكد
      print(
        '🧪 DRIVER STATE => '
        'online=${driverProvider.isOnline}, '
        'verified=${driverProvider.driver?.isVerified}, '
        'active=${driverProvider.driver?.isActive}, '
        'canAccept=${driverProvider.canAcceptOrders}',
      );
    });
  }

  @override
  void dispose() {
    _pollingTimer.cancel();
    super.dispose();
  }

  void _initializeData() {
    Future.microtask(() {
      final driverProvider = context.read<DriverProvider>();
      final orderProvider = context.read<OrderProvider>();
      final authProvider = context.read<AuthProvider>();

      if (authProvider.isAuthenticated) {
        // تهيئة السائق والطلبات معاً
        Future.wait([
          driverProvider.initializeDriver(),
          orderProvider.initializeOrders(),
        ]).then((_) {
          if (mounted) {
            // بدء polling لتحديث الطلبات كل 30 ثانية
            _startPolling(driverProvider, orderProvider);

            _initializeOtherProviders();
          }
        });
      }
    });
  }

  void _startPolling(
      DriverProvider driverProvider, OrderProvider orderProvider) {
    print('🔄 بدء Polling لتحديث الطلبات كل 30 ثانية...');

    _pollingTimer = Timer.periodic(Duration(seconds: 30), (_) {
      if (driverProvider.isOnline && driverProvider.isInitialized) {
        orderProvider.refreshOrders();
        driverProvider.refreshAllData();
      }
    });
  }

  void _initializeOtherProviders() async {
    final locationProvider = context.read<LocationProvider>();
    final notificationProvider = context.read<NotificationProvider>();
    final authProvider = context.read<AuthProvider>();

    // ✅ 1) جهّز المصادقة (يرجع token ويحطه داخل ApiService)
    final authService = AuthService();
    final ready = await authService.initializeDriverAuth();

    if (!ready) {
      // لو مش جاهز، متكملش تهيئة Location/Notifications
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('جلسة الدخول غير صالحة، سجل دخول مرة أخرى')),
        );
        Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      }
      return;
    }

    // ✅ 2) كمل تهيئة الخدمات بعد جاهزية التوكن
    locationProvider.initializeLocation();

    if (authProvider.isAuthenticated) {
      notificationProvider.setupDriverNotifications(
        authProvider.user!.id,
        authProvider.token!,
      );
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
              languageProvider.translate('home'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            );
          },
        ),
        actions: [
          // أيقونة تحديث البيانات
          Consumer2<DriverProvider, OrderProvider>(
            builder: (context, driverProvider, orderProvider, child) {
              return IconButton(
                onPressed: () {
                  orderProvider.refreshOrders();
                  driverProvider.refreshAllData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Consumer<LanguageProvider>(
                        builder: (context, languageProvider, child) =>
                            Text(languageProvider.translate('refreshing_data')),
                      ),
                      backgroundColor: const Color(0xFF00D4FF),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.refresh,
                  color: Colors.white,
                ),
              );
            },
          ),
          const SizedBox(width: 8),

          // أيقونة تغيير اللغة
          Consumer<LanguageProvider>(
            builder: (context, languageProvider, child) {
              return GlassLanguageButton(
                currentFlag: languageProvider.getCurrentLanguageFlag(),
                onTap: () => _showLanguageDialog(context, languageProvider),
              );
            },
          ),
          const SizedBox(width: 8),

          // أيقونة الإشعارات
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              return GlassNotificationBadge(
                count: notificationProvider.unreadCount,
                onTap: () {
                  Navigator.pushNamed(context, '/notifications');
                },
              );
            },
          ),
          const SizedBox(width: 16),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return GlassBottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            languageProvider: languageProvider,
          );
        },
      ),
    );
  }

  void _showLanguageDialog(
      BuildContext context, LanguageProvider languageProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return LanguageSelectionDialog(
          languageProvider: languageProvider,
        );
      },
    );
  }
}

// ============ HomeContent ============
class HomeContent extends StatelessWidget {
  const HomeContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer2<OrderProvider, LanguageProvider>(
      builder: (context, orderProvider, languageProvider, child) {
        // التحقق من أخطاء المصادقة
        if (orderProvider.error != null &&
            orderProvider.error!.contains('جلسة العمل')) {
          return _buildSessionExpiredError(orderProvider, languageProvider);
        }

        // التحقق من حالة التحميل
        if (orderProvider.isLoading && !orderProvider.isInitialized) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  color: Color(0xFF00D4FF),
                ),
                const SizedBox(height: 16),
                Text(
                  languageProvider.translate('loading'),
                  style: TextStyle(
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // بطاقة حالة السائق
              _buildDriverStatusCard(context, languageProvider),
              const SizedBox(height: 20),

              // الطلبات المتاحة
              _buildAvailableOrdersSection(context, languageProvider),
              const SizedBox(height: 20),

              // الطلبات النشطة
              _buildActiveOrdersSection(context, languageProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSessionExpiredError(
      OrderProvider orderProvider, LanguageProvider languageProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.orange,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              languageProvider.translate('session_expired'),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              languageProvider.translate('please_login_again'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                orderProvider.initializeOrders();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00D4FF),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                languageProvider.translate('retry'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverStatusCard(
      BuildContext context, LanguageProvider languageProvider) {
    return Consumer<DriverProvider>(
      builder: (context, driverProvider, child) {
        // 1️⃣ لسه لم يتم التهيئة
        if (!driverProvider.isInitialized) {
          return const GlassCard(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF00D4FF),
                ),
              ),
            ),
          );
        }

        // 2️⃣ في خطأ
        if (driverProvider.error != null) {
          return GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    driverProvider.error!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        // 3️⃣ التهيئة تمت لكن لا يوجد بيانات
        final driver = driverProvider.driver;
        if (driver == null) {
          return const GlassCard(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'لا توجد بيانات سائق',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          );
        }

        // 4️⃣ الحالة الطبيعية (عرض كارت السائق)
        return GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    // صورة السائق
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF00D4FF).withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: driver.profileImage.isNotEmpty
                            ? Image.network(
                                driver.profileImage,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _buildDefaultAvatar(),
                              )
                            : _buildDefaultAvatar(),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // بيانات السائق
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            driver.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            driver.phone,
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                driver.ratingText,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // حالة الاتصال
                    Column(
                      children: [
                        Switch(
                          value: driverProvider.isOnline,
                          onChanged: (value) async {
                            try {
                              await driverProvider.updateOnlineStatus(value);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    value
                                        ? '📡 ${languageProvider.translate('online')}'
                                        : '🚫 ${languageProvider.translate('offline')}',
                                  ),
                                  backgroundColor: value
                                      ? const Color(0xFF00FFA3)
                                      : Colors.redAccent,
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      '${languageProvider.translate('error')}: $e'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                          activeColor: const Color(0xFF00FFA3),
                          inactiveThumbColor: Colors.grey,
                        ),
                        Text(
                          driverProvider.isOnline
                              ? languageProvider.translate('online')
                              : languageProvider.translate('offline'),
                          style: TextStyle(
                            color: driverProvider.isOnline
                                ? const Color(0xFF00FFA3)
                                : Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  height: 1,
                  color: Colors.white.withOpacity(0.1),
                ),
                const SizedBox(height: 16),

                // الإحصائيات
                Consumer<OrderProvider>(
                  builder: (context, orderProvider, _) {
                    final stats = orderProvider.ordersStats;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          languageProvider.translate('active'),
                          stats['active'].toString(),
                          Icons.local_shipping,
                          languageProvider,
                        ),
                        _buildStatItem(
                          languageProvider.translate('available'),
                          stats['available'].toString(),
                          Icons.list_alt,
                          languageProvider,
                        ),
                        _buildStatItem(
                          languageProvider.translate('earnings'),
                          driver.earningsText,
                          Icons.attach_money,
                          languageProvider,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvailableOrdersSection(
      BuildContext context, LanguageProvider languageProvider) {
    return Consumer2<DriverProvider, OrderProvider>(
      builder: (context, driverProvider, orderProvider, child) {
        if (!driverProvider.isOnline) {
          return GlassEmptyState(
            icon: Icons.wifi_off,
            message: languageProvider.translate('must_be_online'),
            languageProvider: languageProvider,
          );
        }

        final orders = orderProvider.availableOrders;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  languageProvider.translate('available_orders'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    orderProvider.refreshOrders();
                  },
                  icon: const Icon(Icons.refresh, color: Colors.white),
                ),
                if (orders.isNotEmpty)
                  GlassButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/orders');
                    },
                    child: Text(
                      languageProvider.translate('view_all'),
                      style: const TextStyle(
                        color: Color(0xFF00D4FF),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (orderProvider.isLoading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFF00D4FF)),
              )
            else if (orders.isEmpty)
              GlassEmptyState(
                icon: Icons.local_shipping_outlined,
                message: languageProvider.translate('no_available_orders'),
                languageProvider: languageProvider,
              )
            else
              ...orders.take(2).map((order) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OrderCard(
                      order: order,
                      showActions: true,

                      // زر قبول فقط لو الطلب جاهز للتوصيل
                      onAccept: order.status == 'ready_for_delivery'
                          ? () => _acceptOrder(
                              context, order, orderProvider, languageProvider)
                          : null,

                      // زر start delivery لو السائق تم إسناد الطلب له
                      onStartDelivery: (order.status == 'assigned_to_driver' &&
                              order.driverId != null &&
                              order.driverId!.isNotEmpty)
                          ? () {
                              orderProvider.pickUpOrder(order.id).then((ok) {
                                if (ok) orderProvider.refreshOrders();
                              });
                            }
                          : null,

                      // كمل التوصيل يظهر بعد pick up
                      onCompleteDelivery: (order.status == 'picked_up')
                          ? () {
                              _showDeliveryDialog(
                                context,
                                orderProvider,
                                order.id,
                                languageProvider,
                              );
                            }
                          : null,

                      onViewDetails: () => _viewOrderDetails(context, order.id),
                      onTap: () {},
                      languageProvider: languageProvider,
                    ),
                  ))
          ],
        );
      },
    );
  }

  Widget _buildActiveOrdersSection(
      BuildContext context, LanguageProvider languageProvider) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final orders = orderProvider.activeOrders;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  languageProvider.translate('active_orders'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    orderProvider.refreshOrders();
                  },
                  icon: const Icon(Icons.refresh, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (orderProvider.isLoading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFF00D4FF)),
              )
            else if (orders.isEmpty)
              GlassEmptyState(
                icon: Icons.directions_car_outlined,
                message: languageProvider.translate('no_active_orders'),
                languageProvider: languageProvider,
              )
            else
              ...orders.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OrderCard(
                    order: order,
                    showActions: true,
                    onViewDetails: () => _viewOrderDetails(context, order.id),
                    onTap: () {},

                    // زر استلام الطلب (PICK UP)
                    onStartDelivery: (order.status == 'assigned_to_driver')
                        ? () {
                            orderProvider.pickUpOrder(order.id).then((ok) {
                              if (ok) orderProvider.refreshOrders();
                            });
                          }
                        : null,

                    // زر تسليم الطلب (DELIVER)
                    onCompleteDelivery: (order.status == 'picked_up' ||
                            order.status == 'in_transit')
                        ? () {
                            _showDeliveryDialog(context, orderProvider,
                                order.id, languageProvider);
                          }
                        : null,

                    languageProvider: languageProvider,
                    onAccept: null,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon,
      LanguageProvider languageProvider) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF00D4FF).withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF00D4FF).withOpacity(0.3),
            ),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF00D4FF),
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[400],
          ),
        ),
      ],
    );
  }

  void _acceptOrder(
    BuildContext context,
    AssignedOrderModel order,
    OrderProvider orderProvider,
    LanguageProvider languageProvider,
  ) async {
    final driverProvider = context.read<DriverProvider>();

    debugPrint('🧪 DRIVER STATE => '
        'isOnline=${driverProvider.isOnline}, '
        'isVerified=${driverProvider.driver?.isVerified}, '
        'isActive=${driverProvider.driver?.isActive}, '
        'canAcceptOrders=${driverProvider.canAcceptOrders}');

    // 🚫 التحقق من صلاحية السائق
    if (!driverProvider.canAcceptOrders) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(languageProvider.translate('cannot_accept_orders')),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );
      return;
    }

    try {
      final acceptedOrder = await orderProvider.acceptOrder(order);

      if (acceptedOrder != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(languageProvider.translate('order_accepted')),
            backgroundColor: const Color(0xFF00D4FF),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        );

        // 🔄 تحديث القوائم
        orderProvider.refreshOrders();
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              orderProvider.error ?? languageProvider.translate('failed'),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${languageProvider.translate('failed')}: $e',
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        );
      }
    }
  }

  void _viewOrderDetails(BuildContext context, String orderId) {
    Navigator.pushNamed(
      context,
      '/order_details',
      arguments: orderId,
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey,
      ),
      child: const Icon(
        Icons.person,
        color: Colors.white,
        size: 30,
      ),
    );
  }

  void _showDeliveryDialog(
    BuildContext context,
    OrderProvider orderProvider,
    String orderId,
    LanguageProvider languageProvider,
  ) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: Text(languageProvider.translate('enter_delivery_code')),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: languageProvider.translate('delivery_code'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(languageProvider.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                orderProvider
                    .deliverOrder(orderId, controller.text)
                    .then((_) => orderProvider.refreshOrders());
              },
              child: Text(languageProvider.translate('confirm')),
            ),
          ],
        );
      },
    );
  }
}

// ============ LanguageSelectionDialog ============
class LanguageSelectionDialog extends StatelessWidget {
  final LanguageProvider languageProvider;

  const LanguageSelectionDialog({
    Key? key,
    required this.languageProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languages = languageProvider.getAvailableLanguages();

    return Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    languageProvider.translate('language'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Languages List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: languages.length,
              itemBuilder: (context, index) {
                final lang = languages[index];
                final isSelected =
                    languageProvider.locale.languageCode == lang['code'];

                return ListTile(
                  onTap: () {
                    languageProvider.changeLanguage(lang['locale']);
                    Navigator.pop(context);
                  },
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? const Color(0xFF00D4FF).withOpacity(0.2)
                          : Colors.grey.withOpacity(0.1),
                    ),
                    child: Center(
                      child: Text(
                        lang['flag'],
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  title: Text(
                    lang['name'],
                    style: TextStyle(
                      color:
                          isSelected ? const Color(0xFF00D4FF) : Colors.white,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle,
                          color: Color(0xFF00D4FF),
                        )
                      : null,
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ));
  }
}

// ============ GlassLanguageButton ============
class GlassLanguageButton extends StatelessWidget {
  final String currentFlag;
  final VoidCallback onTap;

  const GlassLanguageButton({
    Key? key,
    required this.currentFlag,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Center(
          child: Text(
            currentFlag,
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}

// ============ GlassBottomNavigationBar ============
class GlassBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final LanguageProvider languageProvider;

  const GlassBottomNavigationBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    required this.languageProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: const ColorFilter.mode(Colors.black, BlendMode.darken),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTap,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: const Color(0xFF00D4FF),
            unselectedItemColor: Colors.grey[400],
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            unselectedLabelStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 11,
            ),
            items: [
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: currentIndex == 0
                      ? BoxDecoration(
                          color: const Color(0xFF00D4FF).withOpacity(0.2),
                          shape: BoxShape.circle,
                        )
                      : null,
                  child: const Icon(Icons.home_outlined, size: 24),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D4FF).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.home_filled, size: 24),
                ),
                label: languageProvider.translate('home'),
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: currentIndex == 1
                      ? BoxDecoration(
                          color: const Color(0xFF00D4FF).withOpacity(0.2),
                          shape: BoxShape.circle,
                        )
                      : null,
                  child: const Icon(Icons.list_alt_outlined, size: 24),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D4FF).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.list_alt, size: 24),
                ),
                label: languageProvider.translate('orders'),
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: currentIndex == 2
                      ? BoxDecoration(
                          color: const Color(0xFF00D4FF).withOpacity(0.2),
                          shape: BoxShape.circle,
                        )
                      : null,
                  child: const Icon(Icons.attach_money_outlined, size: 24),
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D4FF).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.attach_money, size: 24),
                ),
                label: languageProvider.translate('earnings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============ GlassNotificationBadge ============
class GlassNotificationBadge extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const GlassNotificationBadge({
    Key? key,
    required this.count,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Stack(
          children: [
            const Center(
              child: Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: 24,
              ),
            ),
            if (count > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF4757),
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    count > 9 ? '9+' : count.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============ GlassCard ============
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const GlassCard({
    Key? key,
    required this.child,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: child,
        ),
      ),
    );
  }
}

// ============ GlassButton ============
class GlassButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;
  final EdgeInsets? padding;

  const GlassButton({
    Key? key,
    required this.onPressed,
    required this.child,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: child,
      ),
    );
  }
}

// ============ GlassEmptyState ============
class GlassEmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final LanguageProvider languageProvider;

  const GlassEmptyState({
    Key? key,
    required this.icon,
    required this.message,
    required this.languageProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              icon,
              color: Colors.grey[400],
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
