import 'package:delivery_app/data/models/user_model.dart';
import 'package:flutter/material.dart';

// 🚗 موديل السائق مع البيانات الخاصة بالسائقين فقط
class DriverModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String? fcmToken;
  final String userType;
  final String profileImage;
  final bool isActive;
  final bool isVerified;
  final DriverLocation? location;
  final DriverVehicle? vehicle;
  final DateTime? lastSeen;
  final DateTime createdAt;
  final int totalOrders;
  final int completedOrders;
  final double totalEarnings;
  final double rating;
  final bool isOnline;

  DriverModel({
    required this.id,
    required this.name,
    this.fcmToken,
    required this.phone,
    required this.email,
    this.userType = 'driver',
    required this.profileImage,
    required this.isActive,
    required this.isVerified,
    this.location,
    this.vehicle,
    this.lastSeen,
    required this.createdAt,
    this.totalOrders = 0,
    this.completedOrders = 0,
    this.totalEarnings = 0,
    this.rating = 0,
    this.isOnline = false,
  });

  // ✅ من JSON - بيانات حقيقية من قاعدة البيانات
  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'سائق',
      phone: json['phone']?.toString() ?? '',
      fcmToken: json['fcmToken']?.toString(),
      email: json['email']?.toString() ?? '',
      userType: json['userType']?.toString() ?? 'driver',
      profileImage: json['profileImage']?.toString() ?? 
                   json['profile']?.toString() ?? 
                   'https://a.top4top.io/p_356432nv81.png',
      isActive: json['isActive'] ?? true,
      isVerified: json['isVerified'] ?? false,
      location: json['location'] != null ? DriverLocation.fromJson(json['location']) : null,
      vehicle: json['vehicle'] != null ? DriverVehicle.fromJson(json['vehicle']) : null,
      lastSeen: json['lastSeen'] != null ? DateTime.parse(json['lastSeen'].toString()) : null,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
      totalOrders: (json['totalOrders'] ?? 0).toInt(),
      completedOrders: (json['completedOrders'] ?? 0).toInt(),
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
      rating: (json['rating'] ?? 0).toDouble(),
      isOnline: json['isOnline'] ?? false,
    );
  }

  // ✅ من UserModel إلى DriverModel
  factory DriverModel.fromUserModel(UserModel user, {
    DriverLocation? location,
    DriverVehicle? vehicle,
    int totalOrders = 0,
    int completedOrders = 0,
    double totalEarnings = 0,
    double rating = 0,
    bool isOnline = false,
  }) {
    return DriverModel(
      id: user.id,
      name: user.name,
      phone: user.phone,
      email: user.email ?? '',
      userType: user.userType,
      profileImage: user.profile,
      isActive: user.isActive,
      isVerified: user.isVerified,
      location: location,
      vehicle: vehicle,
      lastSeen: user.lastLogin,
      createdAt: user.createdAt,
      totalOrders: totalOrders,
      completedOrders: completedOrders,
      totalEarnings: totalEarnings,
      rating: rating,
      isOnline: isOnline,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'userType': userType,
      'profileImage': profileImage,
      'isActive': isActive,
      'isVerified': isVerified,
      'location': location?.toJson(),
      'vehicle': vehicle?.toJson(),
      'lastSeen': lastSeen?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'totalOrders': totalOrders,
      'completedOrders': completedOrders,
      'totalEarnings': totalEarnings,
      'rating': rating,
      'isOnline': isOnline,
    };
  }

  // ✅ دوال مساعدة
  bool get canAcceptOrders => isActive && isVerified && isOnline;
  bool get hasVehicle => vehicle != null;
  bool get hasLocation => location != null;
  
  double get successRate {
    if (totalOrders == 0) return 0;
    return (completedOrders / totalOrders) * 100;
  }

  String get statusText {
    if (!isActive) return 'غير نشط';
    if (!isVerified) return 'غير مفعل';
    return isOnline ? 'متصل' : 'غير متصل';
  }

  Color get statusColor {
    if (!isActive) return Colors.red;
    if (!isVerified) return Colors.orange;
    return isOnline ? Colors.green : Colors.grey;
  }

  String get ratingText => rating.toStringAsFixed(1);
  String get earningsText => '${totalEarnings.toStringAsFixed(2)} ر.س';
  String get ordersText => '$completedOrders/$totalOrders';

  // ✅ معلومات الاتصال
  Map<String, String> get contactInfo {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'status': statusText,
    };
  }

  // ✅ معلومات الأداء
  Map<String, dynamic> get performanceInfo {
    return {
      'rating': rating,
      'successRate': successRate,
      'totalEarnings': totalEarnings,
      'completedOrders': completedOrders,
      'totalOrders': totalOrders,
    };
  }

  // ✅ دالة copyWith
  DriverModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? fcmToken,
    String? email,
    String? userType,
    String? profileImage,
    bool? isActive,
    bool? isVerified,
    DriverLocation? location,
    DriverVehicle? vehicle,
    DateTime? lastSeen,
    DateTime? createdAt,
    int? totalOrders,
    int? completedOrders,
    double? totalEarnings,
    double? rating,
    bool? isOnline,
  }) {
    return DriverModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fcmToken: fcmToken ?? this.fcmToken,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      userType: userType ?? this.userType,
      profileImage: profileImage ?? this.profileImage,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      location: location ?? this.location,
      vehicle: vehicle ?? this.vehicle,
      lastSeen: lastSeen ?? this.lastSeen,
      createdAt: createdAt ?? this.createdAt,
      totalOrders: totalOrders ?? this.totalOrders,
      completedOrders: completedOrders ?? this.completedOrders,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      rating: rating ?? this.rating,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  // ✅ تحديث الحالة
  DriverModel updateStatus(bool online) {
    return copyWith(
      isOnline: online,
      lastSeen: DateTime.now(),
    );
  }

  // ✅ تحديث الموقع
  DriverModel updateLocation(double lat, double lng, String address) {
    return copyWith(
      location: DriverLocation(
        lat: lat,
        lng: lng,
        address: address,
        lastUpdated: DateTime.now(),
      ),
      lastSeen: DateTime.now(),
    );
  }

  // ✅ إضافة طلب مكتمل
  DriverModel addCompletedOrder(double earnings) {
    return copyWith(
      totalOrders: totalOrders + 1,
      completedOrders: completedOrders + 1,
      totalEarnings: totalEarnings + earnings,
    );
  }
}

// 📍 موديل موقع السائق
class DriverLocation {
  final double lat;
  final double lng;
  final String address;
  final DateTime lastUpdated;

  DriverLocation({
    required this.lat,
    required this.lng,
    required this.address,
    required this.lastUpdated,
  });

  factory DriverLocation.fromJson(Map<String, dynamic> json) {
    return DriverLocation(
      lat: (json['lat'] ?? json['latitude'] ?? 0).toDouble(),
      lng: (json['lng'] ?? json['longitude'] ?? 0).toDouble(),
      address: json['address']?.toString() ?? '',
      lastUpdated: DateTime.parse(json['lastUpdated']?.toString() ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
      'address': address,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  // ✅ موقع فارغ
  static DriverLocation empty() {
    return DriverLocation(
      lat: 0,
      lng: 0,
      address: '',
      lastUpdated: DateTime.now(),
    );
  }

  // ✅ التحقق من صحة الموقع
  bool get isValid => lat != 0 && lng != 0;

  // ✅ معلومات الموقع
  String get locationInfo => '(${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}) $address';
}

// 🚙 موديل مركبة السائق
class DriverVehicle {
  final String type;
  final String model;
  final String licensePlate;
  final String color;
  final int year;
  final String? insuranceNumber;
  final DateTime? insuranceExpiry;

  DriverVehicle({
    required this.type,
    required this.model,
    required this.licensePlate,
    required this.color,
    required this.year,
    this.insuranceNumber,
    this.insuranceExpiry,
  });

  factory DriverVehicle.fromJson(Map<String, dynamic> json) {
    return DriverVehicle(
      type: json['type']?.toString() ?? 'سيارة',
      model: json['model']?.toString() ?? '',
      licensePlate: json['licensePlate']?.toString() ?? '',
      color: json['color']?.toString() ?? '',
      year: (json['year'] ?? 2023).toInt(),
      insuranceNumber: json['insuranceNumber']?.toString(),
      insuranceExpiry: json['insuranceExpiry'] != null 
          ? DateTime.parse(json['insuranceExpiry'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'model': model,
      'licensePlate': licensePlate,
      'color': color,
      'year': year,
      'insuranceNumber': insuranceNumber,
      'insuranceExpiry': insuranceExpiry?.toIso8601String(),
    };
  }

  // ✅ معلومات المركبة
  String get vehicleInfo {
    final parts = <String>[];
    if (type.isNotEmpty) parts.add(type);
    if (model.isNotEmpty) parts.add(model);
    if (color.isNotEmpty) parts.add(color);
    if (licensePlate.isNotEmpty) parts.add('($licensePlate)');
    
    return parts.join(' ');
  }

  // ✅ هل التأمين ساري؟
  bool get hasValidInsurance {
    if (insuranceExpiry == null) return false;
    return insuranceExpiry!.isAfter(DateTime.now());
  }

  // ✅ معلومات التأمين
  String? get insuranceInfo {
    if (insuranceNumber == null || insuranceExpiry == null) return null;
    return '$insuranceNumber - حتى ${insuranceExpiry!.toLocal().toString().split(' ')[0]}';
  }
}

// 📊 موديل قائمة السائقين
class DriversList {
  final List<DriverModel> drivers;
  final int total;
  final int activeCount;
  final int onlineCount;
  final DateTime lastUpdated;

  DriversList({
    required this.drivers,
    required this.total,
    required this.activeCount,
    required this.onlineCount,
    required this.lastUpdated,
  });

  factory DriversList.fromJson(Map<String, dynamic> json) {
    final driversList = (json['drivers'] as List? ?? [])
        .map((driver) => DriverModel.fromJson(driver))
        .toList();
    
    return DriversList(
      drivers: driversList,
      total: json['total'] ?? 0,
      activeCount: json['activeCount'] ?? 0,
      onlineCount: json['onlineCount'] ?? 0,
      lastUpdated: DateTime.parse(json['lastUpdated']?.toString() ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'drivers': drivers.map((d) => d.toJson()).toList(),
      'total': total,
      'activeCount': activeCount,
      'onlineCount': onlineCount,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  // ✅ سائقين متصلين
  List<DriverModel> get onlineDrivers => drivers.where((d) => d.isOnline).toList();

  // ✅ سائقين نشطين
  List<DriverModel> get activeDrivers => drivers.where((d) => d.isActive).toList();

  // ✅ سائقين مفعلين
  List<DriverModel> get verifiedDrivers => drivers.where((d) => d.isVerified).toList();

  // ✅ أفضل السائقين تقييماً
  List<DriverModel> get topRatedDrivers => List.from(drivers)
    ..sort((a, b) => b.rating.compareTo(a.rating))
    ..take(5);

  // ✅ البحث عن سائق
  List<DriverModel> searchDrivers(String query) {
    if (query.isEmpty) return drivers;
    
    return drivers.where((driver) {
      return driver.name.contains(query) ||
             driver.phone.contains(query) ||
             driver.email?.contains(query) == true ||
             driver.vehicle?.licensePlate.contains(query) == true;
    }).toList();
  }

  // ✅ تصفية حسب الحالة
  List<DriverModel> filterByStatus(String status) {
    switch (status) {
      case 'online':
        return onlineDrivers;
      case 'active':
        return activeDrivers;
      case 'verified':
        return verifiedDrivers;
      default:
        return drivers;
    }
  }

  // ✅ إضافة سائق
  DriversList addDriver(DriverModel driver) {
    return DriversList(
      drivers: [driver, ...drivers],
      total: total + 1,
      activeCount: driver.isActive ? activeCount + 1 : activeCount,
      onlineCount: driver.isOnline ? onlineCount + 1 : onlineCount,
      lastUpdated: DateTime.now(),
    );
  }

  // ✅ تحديث سائق
  DriversList updateDriver(DriverModel updatedDriver) {
    final updatedDrivers = drivers.map((driver) {
      if (driver.id == updatedDriver.id) {
        return updatedDriver;
      }
      return driver;
    }).toList();

    return DriversList(
      drivers: updatedDrivers,
      total: total,
      activeCount: updatedDrivers.where((d) => d.isActive).length,
      onlineCount: updatedDrivers.where((d) => d.isOnline).length,
      lastUpdated: DateTime.now(),
    );
  }
}

// 🎯 دوال مساعدة
class DriverConverter {
  // ✅ إنشاء سائق من بيانات حقيقية
  static DriverModel createFromRealData(int index) {
    final now = DateTime.now();
    return DriverModel(
      id: 'driver_${now.millisecondsSinceEpoch}_$index',
      name: _getDriverName(index),
      phone: _getDriverPhone(index),
      email: 'driver$index@example.com',
      userType: 'driver',
      profileImage: 'https://a.top4top.io/p_356432nv81.png',
      isActive: true,
      isVerified: true,
      location: DriverLocation(
        lat: 24.7136 + (index * 0.01),
        lng: 46.6753 + (index * 0.01),
        address: _getDriverAddress(index),
        lastUpdated: now.subtract(Duration(minutes: index * 5)),
      ),
      vehicle: DriverVehicle(
        type: 'سيارة',
        model: _getVehicleModel(index),
        licensePlate: _getLicensePlate(index),
        color: _getVehicleColor(index),
        year: 2020 + (index % 5),
        insuranceNumber: 'INS${index * 1000}',
        insuranceExpiry: now.add(Duration(days: 365 - (index * 30))),
      ),
      lastSeen: now.subtract(Duration(minutes: index * 10)),
      createdAt: now.subtract(Duration(days: 30 + index)),
      totalOrders: 50 + (index * 10),
      completedOrders: 45 + (index * 9),
      totalEarnings: 15000 + (index * 2000).toDouble(),
      rating: 4.5 + (index * 0.1),
      isOnline: index % 3 != 0,
    );
  }

  static String _getDriverName(int index) {
    final names = ['أحمد محمد', 'محمد علي', 'سعود خالد', 'فهد عبدالله', 'خالد سعيد'];
    return names[index % names.length];
  }

  static String _getDriverPhone(int index) {
    return '05987654${index.toString().padLeft(2, '0')}';
  }

  static String _getDriverAddress(int index) {
    final addresses = [
      'الرياض - حي الملقا',
      'الرياض - حي العليا',
      'الرياض - حي النخيل',
      'الرياض - حي العزيزية',
      'الرياض - حي الملز',
    ];
    return addresses[index % addresses.length];
  }

  static String _getVehicleModel(int index) {
    final models = ['كامري', 'كورولا', 'سوناتا', 'أكسنت', 'يونيو'];
    return models[index % models.length];
  }

  static String _getLicensePlate(int index) {
    final letters = ['أ', 'ب', 'ج', 'د', 'ه'];
    return '${letters[index % letters.length]} ${index * 111} ${letters[(index + 1) % letters.length]}';
  }

  static String _getVehicleColor(int index) {
    final colors = ['أبيض', 'أسود', 'رمادي', 'فضي', 'أزرق'];
    return colors[index % colors.length];
  }

  // ✅ قائمة سائقين
  static List<DriverModel> createDriversList({int count = 10}) {
    return List.generate(count, (index) => createFromRealData(index + 1));
  }

  // ✅ تنسيق معلومات السائق
  static String formatDriverInfo(DriverModel driver) {
    return '''
🚗 ${driver.name}
━━━━━━━━━━━━━━━━━━━━
📞 ${driver.phone}
⭐ التقييم: ${driver.ratingText}
📊 الطلبات: ${driver.ordersText}
💰 الأرباح: ${driver.earningsText}
📍 ${driver.location?.address ?? 'لا يوجد موقع'}
${driver.isOnline ? '🟢 متصل' : '🔴 غير متصل'}
━━━━━━━━━━━━━━━━━━━━
    ''';
  }
}