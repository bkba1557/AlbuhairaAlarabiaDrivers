import 'dart:convert';
import 'package:delivery_app/core/services/notification_service.dart';
import 'package:delivery_app/data/models/assigned_order_model.dart';
import 'package:delivery_app/domain/providers/driver_provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  String? _driverId;
  final List<Function(Map<String, dynamic>)> _listeners = [];

  bool get isConnected => _isConnected;
  String? get driverId => _driverId;

  void connect(String driverId, String token) {
    try {
      _driverId = driverId;
      
      // استخدام عنوان السيرفر الحقيقي
      final serverUrl = 'http://localhost:6016'; // أو 'https://your-api.com'
      
      print('🌐 محاولة الاتصال بـ WebSocket: $serverUrl');
      
      _socket = IO.io(
        serverUrl,
        IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .setQuery({'driverId': driverId})
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(5000)
          .setTimeout(20000)
          .setExtraHeaders({
            'Authorization': 'Bearer $token',
            'driver-id': driverId,
            'user-type': 'driver'
          })
          .build(),
      );

      _socket!.onConnect((_) {
        _isConnected = true;
        print('✅ تم الاتصال بـ WebSocket بنجاح');
        
        // الانضمام إلى غرفة السائق
        _socket!.emit('join_driver_room', {'driverId': driverId});
        print('🚗 انضممت إلى غرفة السائق: $driverId');
      });

      _socket!.onDisconnect((_) {
        _isConnected = false;
        print('❌ تم قطع الاتصال من WebSocket');
      });

      _socket!.onConnectError((error) {
        print('❌ خطأ في الاتصال بـ WebSocket: $error');
      });

      _socket!.onError((error) {
        print('⚠️ خطأ في WebSocket: $error');
      });

      _socket!.onReconnect((data) {
        print('🔄 إعادة الاتصال بـ WebSocket: $data');
        _isConnected = true;
      });

      _socket!.onReconnectAttempt((attempt) {
        print('🔄 محاولة إعادة الاتصال: $attempt');
      });

      _socket!.onReconnectError((error) {
        print('❌ خطأ في إعادة الاتصال: $error');
      });

      _socket!.onReconnectFailed((_) {
        print('❌ فشل إعادة الاتصال');
      });

      // إعداد مستمعي الأحداث
      _setupEventListeners();
      
    } catch (e) {
      print('❌ خطأ في الاتصال بـ WebSocket: $e');
    }
  }

  void _setupEventListeners() {
    print('🎧 جاري إعداد مستمعي الأحداث...');

    // 📦 طلب جديد متاح
    _socket!.on('new_order_available', (data) {
      print('📦 طلب جديد متاح: $data');
      try {
        final order = AssignedOrderModel.fromJson(data);
        _handleNewAvailableOrder(order);
      } catch (e) {
        print('❌ خطأ في معالجة الطلب المتاح: $e');
      }
    });

    // 🚚 طلب مخصص من الإدارة
    _socket!.on('assigned_order', (data) {
      print('🚚 طلب مخصص من الإدارة: $data');
      try {
        final order = AssignedOrderModel.fromJson(data);
        _handleAssignedOrder(order);
      } catch (e) {
        print('❌ خطأ في معالجة الطلب المخصص: $e');
      }
    });

    // 🔄 تحديث حالة الطلب
    _socket!.on('order_status_updated', (data) {
      print('🔄 تحديث حالة الطلب: $data');
      try {
        _handleOrderStatusUpdate(data);
      } catch (e) {
        print('❌ خطأ في معالجة تحديث حالة الطلب: $e');
      }
    });

    // 💬 رسالة جديدة
    _socket!.on('new_message', (data) {
      print('💬 رسالة جديدة: $data');
      try {
        _handleNewMessage(data);
      } catch (e) {
        print('❌ خطأ في معالجة الرسالة: $e');
      }
    });

    // 📞 مكالمة واردة
    _socket!.on('incoming_call', (data) {
      print('📞 مكالمة واردة: $data');
      try {
        _handleIncomingCall(data);
      } catch (e) {
        print('❌ خطأ في معالجة المكالمة: $e');
      }
    });

    // 💰 تحديث الأرباح
    _socket!.on('earnings_updated', (data) {
      print('💰 تحديث الأرباح: $data');
      try {
        _handleEarningsUpdate(data);
      } catch (e) {
        print('❌ خطأ في معالجة تحديث الأرباح: $e');
      }
    });

    // 🔔 إشعار عام
    _socket!.on('notification', (data) {
      print('🔔 إشعار عام: $data');
      try {
        _handleGeneralNotification(data);
      } catch (e) {
        print('❌ خطأ في معالجة الإشعار: $e');
      }
    });

    // 📊 تحديث الإحصائيات
    _socket!.on('stats_updated', (data) {
      print('📊 تحديث الإحصائيات: $data');
      try {
        _handleStatsUpdate(data);
      } catch (e) {
        print('❌ خطأ في معالجة تحديث الإحصائيات: $e');
      }
    });

    // 🎯 تحديث الموقع (للمراقبة)
    _socket!.on('location_update_request', (data) {
      print('🎯 طلب تحديث الموقع: $data');
      try {
        _handleLocationUpdateRequest(data);
      } catch (e) {
        print('❌ خطأ في معالجة طلب تحديث الموقع: $e');
      }
    });

    print('✅ تم إعداد مستمعي الأحداث');
  }

  void _handleNewAvailableOrder(AssignedOrderModel order) {
    // إشعار السائق بطلب جديد متاح
    NotificationService().showNewOrderNotification(order);
    
    // إعلام المستمعين
    _notifyListeners({
      'type': 'new_available_order',
      'order': order.toJson(),
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    // تحديث Provider إذا كان متاحاً
    _updateDriverProvider('newAvailableOrder', order);
  }

  void _handleAssignedOrder(AssignedOrderModel order) {
    // التحقق من أن الطلب مخصص للسائق الحالي
    if (order.driverId != _driverId) {
      print('⚠️ هذا الطلب مخصص لسائق آخر (driverId: ${order.driverId})');
      return;
    }
    
    // إشعار قوي للطلب المخصص
    NotificationService().showAssignedOrderNotification(order);
    
    // إعلام المستمعين
    _notifyListeners({
      'type': 'new_assigned_order',
      'order': order.toJson(),
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    // تحديث Provider
    _updateDriverProvider('newAssignedOrder', order);
  }

  void _handleOrderStatusUpdate(Map<String, dynamic> data) {
    final orderId = data['orderId'] as String? ?? '';
    final status = data['status'] as String? ?? '';
    final orderNumber = data['orderNumber'] as String? ?? '';
    final note = data['note'] as String?;
    
    // إشعار تحديث حالة الطلب
    NotificationService().showOrderUpdateNotification(
      orderId: orderId,
      orderNumber: orderNumber,
      status: status,
      note: note,
    );
    
    // إعلام المستمعين
    _notifyListeners({
      'type': 'order_status_update',
      'orderId': orderId,
      'orderNumber': orderNumber,
      'status': status,
      'note': note,
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    // تحديث Provider
    _updateDriverProvider('orderStatusUpdate', {
      'orderId': orderId,
      'status': status,
      'note': note,
    });
  }

  void _handleNewMessage(Map<String, dynamic> data) {
    final chatId = data['chatId'] as String? ?? '';
    final senderName = data['senderName'] as String? ?? '';
    final message = data['message'] as String? ?? '';
    final orderId = data['orderId'] as String? ?? '';
    final orderNumber = data['orderNumber'] as String? ?? '';
    
    // إشعار الرسالة الجديدة
    NotificationService().showChatNotification(
      chatId: chatId,
      senderName: senderName,
      message: message,
      orderId: orderId,
      orderNumber: orderNumber,
    );
    
    // إعلام المستمعين
    _notifyListeners({
      'type': 'new_message',
      'chatId': chatId,
      'senderName': senderName,
      'message': message,
      'orderId': orderId,
      'orderNumber': orderNumber,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _handleIncomingCall(Map<String, dynamic> data) {
    final callerName = data['callerName'] as String? ?? '';
    final callerId = data['callerId'] as String? ?? '';
    final orderId = data['orderId'] as String? ?? '';
    
    // إعلام المستمعين بالمكالمة الواردة
    _notifyListeners({
      'type': 'incoming_call',
      'callerName': callerName,
      'callerId': callerId,
      'orderId': orderId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _handleEarningsUpdate(Map<String, dynamic> data) {
    final amount = (data['amount'] ?? 0).toDouble();
    final period = data['period'] as String? ?? 'اليوم';
    final description = data['description'] as String?;
    
    // إشعار تحديث الأرباح
    NotificationService().showEarningsNotification(
      amount: amount,
      period: period,
    );
    
    // إعلام المستمعين
    _notifyListeners({
      'type': 'earnings_update',
      'amount': amount,
      'period': period,
      'description': description,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _handleGeneralNotification(Map<String, dynamic> data) {
    final title = data['title'] as String? ?? 'إشعار';
    final body = data['body'] as String? ?? 'هناك إشعار جديد';
    final type = data['notificationType'] as String? ?? 'info';
    
    // إشعار عام
    NotificationService().showBasicNotification(
      title: title,
      body: body,
      payload: data,
    );
    
    // إعلام المستمعين
    _notifyListeners({
      'type': 'general_notification',
      'title': title,
      'body': body,
      'notificationType': type,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _handleStatsUpdate(Map<String, dynamic> data) {
    // إعلام المستمعين بتحديث الإحصائيات
    _notifyListeners({
      'type': 'stats_update',
      'stats': data,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _handleLocationUpdateRequest(Map<String, dynamic> data) {
    final reason = data['reason'] as String? ?? 'طلب تحديث الموقع';
    
    // إعلام المستمعين بطلب تحديث الموقع
    _notifyListeners({
      'type': 'location_update_request',
      'reason': reason,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _updateDriverProvider(String eventType, dynamic data) {
    // يمكن إضافة منطق لتحديث Provider هنا
    _notifyListeners({
      'type': 'provider_update',
      'event': eventType,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ✅ إرسال أحداث للسيرفر
  void emit(String event, dynamic data) {
    if (_socket != null && _isConnected) {
      _socket!.emit(event, data);
    } else {
      print('⚠️ لا يمكن إرسال حدث، الاتصال غير نشط');
    }
  }

  // ✅ إرسال تحديث حالة الطلب
  void emitOrderStatusUpdate({
    required String orderId,
    required String status,
    String? note,
    Map<String, dynamic>? location,
  }) {
    emit('driver_order_update', {
      'orderId': orderId,
      'driverId': _driverId,
      'status': status,
      'note': note,
      'location': location,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ✅ إرسال تحديث الموقع
  void emitLocationUpdate({
    required double lat,
    required double lng,
    String? address,
  }) {
    emit('driver_location_update', {
      'driverId': _driverId,
      'location': {'lat': lat, 'lng': lng},
      'address': address,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ✅ إرسال حالة الاتصال
  void emitOnlineStatus(bool isOnline) {
    emit('driver_online_status', {
      'driverId': _driverId,
      'isOnline': isOnline,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ✅ إرسال رسالة
  void emitNewMessage({
    required String orderId,
    required String message,
    required String receiverId,
  }) {
    emit('send_message', {
      'senderId': _driverId,
      'receiverId': receiverId,
      'orderId': orderId,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ✅ إرسال قراءة الإشعار
  void emitNotificationRead(String notificationId) {
    emit('notification_read', {
      'driverId': _driverId,
      'notificationId': notificationId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void addListener(Function(Map<String, dynamic>) listener) {
    _listeners.add(listener);
  }

  void removeListener(Function(Map<String, dynamic>) listener) {
    _listeners.remove(listener);
  }

  void _notifyListeners(Map<String, dynamic> data) {
    for (var listener in _listeners) {
      listener(data);
    }
  }

  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.destroy();
      _socket = null;
    }
    _isConnected = false;
    _listeners.clear();
    _driverId = null;
    print('🔌 تم قطع الاتصال بـ WebSocket');
  }

  // ✅ إعادة الاتصال
  void reconnect() {
    if (_socket != null && !_isConnected) {
      _socket!.connect();
    }
  }

  // ✅ التحقق من حالة الاتصال
  bool checkConnection() {
    return _socket != null && _socket!.connected && _isConnected;
  }
}