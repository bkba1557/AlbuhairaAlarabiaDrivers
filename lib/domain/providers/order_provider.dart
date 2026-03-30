import 'package:delivery_app/data/models/location_model.dart';
import 'package:flutter/material.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/data/repositories/driver_repository.dart';
import 'package:delivery_app/data/repositories/order_repository.dart';

class OrderProvider with ChangeNotifier {
  final List<AssignedOrderModel> _availableOrders = [];
  final List<AssignedOrderModel> _activeOrders = [];
  final List<AssignedOrderModel> _completedOrders = [];

  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;

  final DriverRepository _driverRepository;
  final OrderRepository _orderRepository;

  OrderProvider({
    required DriverRepository driverRepository,
    required OrderRepository orderRepository,
  })  : _driverRepository = driverRepository,
        _orderRepository = orderRepository;

  // ✅ Getters
  List<AssignedOrderModel> get availableOrders => _availableOrders;
  List<AssignedOrderModel> get activeOrders => _activeOrders;
  List<AssignedOrderModel> get completedOrders => _completedOrders;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get error => _error;

  List<AssignedOrderModel> get allOrders => [
        ..._availableOrders,
        ..._activeOrders,
        ..._completedOrders,
      ];

  // ✅ تحميل الطلبات المتاحة
  Future<void> loadAvailableOrders() async {
    try {
      _setLoading(true);
      final orders = await _driverRepository.getAvailableOrders();
      _availableOrders.clear();
      _availableOrders.addAll(orders);
      _error = null;
    } catch (e) {
      _error = 'فشل في تحميل الطلبات المتاحة: $e';
      _availableOrders.clear();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadActiveOrders() async {
    try {
      _setLoading(true);

      final orders = await _driverRepository.getActiveOrders();

      _activeOrders.clear();
      _activeOrders.addAll(orders);

      _error = null;
    } catch (e) {
      _error = 'فشل في تحميل الطلبات النشطة: $e';
      _activeOrders.clear();
    } finally {
      _setLoading(false);
    }
  }

  // ✅ تحميل الطلبات المكتملة
  Future<void> loadCompletedOrders() async {
    try {
      _setLoading(true);
      // جلب جميع الطلبات المخصصة ثم تصفية المكتملة
      final allAssigned = await _driverRepository.getAssignedOrders();
      _completedOrders.clear();
      _completedOrders.addAll(allAssigned
          .where((order) =>
              order.status == 'completed' || order.status == 'delivered')
          .toList());
      _error = null;
    } catch (e) {
      _error = 'فشل في تحميل الطلبات المكتملة: $e';
      _completedOrders.clear();
    } finally {
      _setLoading(false);
    }
  }

  // ✅ تهيئة جميع الطلبات
  Future<void> initializeOrders() async {
    if (_isLoading || _isInitialized) return;

    try {
      _setLoading(true);
      await Future.wait([
        loadAvailableOrders(),
        loadActiveOrders(),
        loadCompletedOrders(),
      ]);

      _isInitialized = true;
      _error = null;
    } catch (e) {
      _error = 'فشل في تحميل الطلبات: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<AssignedOrderModel?> acceptOrder(AssignedOrderModel order) async {
    try {
      _setLoading(true);

      final acceptedOrder = await _driverRepository.acceptAvailableOrder(order);

      // 🟢 نقل الطلب من المتاح للنشط
      _availableOrders.removeWhere((o) => o.id == order.id);
      _activeOrders.insert(0, acceptedOrder);

      _error = null;
      notifyListeners();
      return acceptedOrder;
    } catch (e) {
      _error = 'لا يمكن القبول في الوقت الحالي';
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // ✅ تحديث حالة الطلب
  Future<bool> updateOrderStatus({
    required String orderId,
    required String status,
    String? note,
    double? lat,
    double? lng,
    LocationModel? location,
  }) async {
    try {
      _setLoading(true);

      // استدعاء API لتحديث الحالة
      await _driverRepository.updateOrderStatus(
        orderId: orderId,
        status: status,
        note: note,
        lat: lat,
        lng: lng,
      );

      // تحديث الطلب محلياً
      _updateOrderInAllLists(orderId, (order) {
        return order.copyWith(status: status);
      });

      _error = null;
      return true;
    } catch (e) {
      _error = 'فشل في تحديث حالة الطلب: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ✅ جلب تفاصيل طلب معين
  Future<AssignedOrderModel> getOrderDetails(String orderId) async {
    try {
      return await _orderRepository.getAssignedOrderDetails(orderId);
    } catch (e) {
      throw Exception('فشل في تحميل تفاصيل الطلب: $e');
    }
  }

  // ✅ استلام الطلب (pick up)
  Future<bool> pickUpOrder(String orderId, {double? lat, double? lng}) async {
    try {
      _setLoading(true);

      // تحديث الحالة إلى picked_up
      final success = await updateOrderStatus(
        orderId: orderId,
        status: 'picked_up',
        note: 'تم استلام الطلب',
        lat: lat,
        lng: lng,
      );

      return success;
    } catch (e) {
      _error = 'فشل في استلام الطلب: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ✅ تسليم الطلب (deliver)
  Future<bool> deliverOrder(String orderId, String deliveryCode) async {
    try {
      _setLoading(true);

      // تحديث الحالة إلى delivered
      final success = await updateOrderStatus(
        orderId: orderId,
        status: 'delivered',
        note: 'تم التسليم - رمز التحقق: $deliveryCode',
      );

      if (success) {
        // نقل الطلب من النشطة للمكتملة
        final order = _activeOrders.firstWhere((o) => o.id == orderId);
        _activeOrders.removeWhere((o) => o.id == orderId);

        final deliveredOrder = order.copyWith(
          status: 'delivered',
          deliveryCode: deliveryCode,
        );

        _completedOrders.insert(0, deliveredOrder);
      }

      return success;
    } catch (e) {
      _error = 'فشل في تسليم الطلب: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ✅ إضافة طلب جديد (عند استقبال إشعار)
  void addNewOrder(AssignedOrderModel newOrder) {
    if (_allOrders.any((o) => o.id == newOrder.id)) return;

    if (newOrder.status == 'ready_for_delivery') {
      _availableOrders.insert(0, newOrder);
    } else if (newOrder.status == 'assigned_to_driver') {
      _activeOrders.insert(0, newOrder);
    } else if (newOrder.status == 'delivered' ||
        newOrder.status == 'completed') {
      _completedOrders.insert(0, newOrder);
    }

    _notifyListeners();
  }

  // ✅ تحديث طلب موجود
  void updateExistingOrder(AssignedOrderModel updatedOrder) {
    _updateOrderInAllLists(updatedOrder.id, (order) => updatedOrder);
    _notifyListeners();
  }

  // ✅ الحصول على طلب بواسطة ID
  AssignedOrderModel? getOrderById(String orderId) {
    try {
      return _allOrders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  // ✅ البحث في الطلبات
  List<AssignedOrderModel> searchOrders(String query) {
    if (query.isEmpty) return _allOrders;

    return _allOrders.where((order) {
      return order.orderNumber.contains(query) ||
          order.customerName.contains(query) ||
          order.customerPhone.contains(query) ||
          order.deliveryLocation.address.contains(query);
    }).toList();
  }

  // ✅ تجديد جميع الطلبات
  Future<void> refreshOrders() async {
    try {
      _setLoading(true);
      await Future.wait([
        loadAvailableOrders(),
        loadActiveOrders(),
        loadCompletedOrders(),
      ]);
      _error = null;
    } catch (e) {
      _error = 'فشل في تجديد الطلبات: $e';
    } finally {
      _setLoading(false);
    }
  }

  // ✅ مسح الخطأ
  void clearError() {
    _error = null;
    _notifyListeners();
  }

  // ✅ إعادة تعيين Provider
  void reset() {
    _availableOrders.clear();
    _activeOrders.clear();
    _completedOrders.clear();
    _isLoading = false;
    _isInitialized = false;
    _error = null;
    _notifyListeners();
  }

  // ✅ دوال مساعدة
  List<AssignedOrderModel> get _allOrders =>
      [..._availableOrders, ..._activeOrders, ..._completedOrders];

  void _setLoading(bool loading) {
    _isLoading = loading;
    _notifyListeners();
  }

  void _updateOrderInAllLists(String orderId,
      AssignedOrderModel Function(AssignedOrderModel) updateFn) {
    // تحديث في availableOrders
    for (int i = 0; i < _availableOrders.length; i++) {
      if (_availableOrders[i].id == orderId) {
        _availableOrders[i] = updateFn(_availableOrders[i]);
        break;
      }
    }

    // تحديث في activeOrders
    for (int i = 0; i < _activeOrders.length; i++) {
      if (_activeOrders[i].id == orderId) {
        _activeOrders[i] = updateFn(_activeOrders[i]);
        break;
      }
    }

    // تحديث في completedOrders
    for (int i = 0; i < _completedOrders.length; i++) {
      if (_completedOrders[i].id == orderId) {
        _completedOrders[i] = updateFn(_completedOrders[i]);
        break;
      }
    }
  }

  void _notifyListeners() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (hasListeners) notifyListeners();
    });
  }

  // ✅ دوال مساعدة للتحقق
  bool canAcceptOrder(AssignedOrderModel order) {
    return order.status == 'ready_for_delivery' && order.driverId!.isEmpty;
  }

  bool canPickUpOrder(AssignedOrderModel order) {
    return order.status == 'assigned_to_driver' ||
        order.status == 'ready_for_delivery';
  }

  bool canDeliverOrder(AssignedOrderModel order) {
    return order.status == 'picked_up' || order.status == 'in_transit';
  }

  // ✅ إحصائيات الطلبات
  Map<String, int> get ordersStats {
    return {
      'available': _availableOrders.length,
      'active': _activeOrders.length,
      'completed': _completedOrders.length,
      'total': _allOrders.length,
    };
  }

  // ✅ إحصائيات الوقود
  Map<String, dynamic> get fuelOrdersStats {
    final fuelOrders = _allOrders.where((o) => o.isFuelOrder).toList();
    final completedFuel = fuelOrders
        .where((o) => o.status == 'completed' || o.status == 'delivered')
        .length;

    final totalLiters = fuelOrders.fold<double>(0, (sum, order) {
      return sum + (order.fuelDetails?.fuelLiters ?? 0);
    });

    return {
      'totalFuelOrders': fuelOrders.length,
      'completedFuelOrders': completedFuel,
      'totalLiters': totalLiters,
    };
  }
}
