// lib/domain/providers/auth_provider.dart

import 'dart:convert';

import 'package:delivery_app/core/services/notification_service.dart';
import 'package:delivery_app/data/local/storage_service.dart';
import 'package:delivery_app/core/services/api_service.dart';
import 'package:delivery_app/data/models/user_model.dart';
import 'package:delivery_app/data/repositories/auth_repository.dart';
import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _error;
  bool _phoneVerified = false;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get error => _error;
  bool get phoneVerified => _phoneVerified;

  // ✅ إزالة الدوال المتعلقة بإكمال الملف الشخصي
  bool get canAccessHome => _isAuthenticated;

  final AuthRepository _authRepository = AuthRepository();
  final StorageService _storageService = StorageService();

  AuthProvider() {
    _loadStoredAuth();
  }

  Future<void> _loadStoredAuth() async {
    try {
      _token = await _storageService.getToken();
      final userData = await _storageService.getUserData();

      if (_token != null && userData != null) {
        _user = UserModel.fromJson(userData);
        _isAuthenticated = true;

        // تحميل الحالات الإضافية
        _phoneVerified = _user?.isVerified ?? false;

        notifyListeners();
      }
    } catch (e) {
      print('Error loading stored auth: $e');
    }
  }

  Future<bool> login(String phone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authRepository.login(phone, password);

      print('📥 [AuthProvider] استجابة تسجيل الدخول: ${response['success']}');

      if (response['success'] == true) {
        try {
          // ✅ تحويل بيانات المستخدم
          _user = _parseUserData(response['user'] ?? response);
          _token = response['token'];
          _isAuthenticated = true;
          _phoneVerified = _user?.isVerified ?? false;

          if (_token == null || _token!.isEmpty) {
            throw Exception('لا يوجد توكن في الاستجابة');
          }

          // ✅ حفظ التوكن وبيانات المستخدم
          await _storageService.saveToken(_token!);
          await _storageService.saveUserData(response['user'] ?? response);

          // ✅ أهم سطر: خلي ApiService يمسك التوكن فورًا (قبل أي طلبات)
          ApiService().setToken(_token!);

          print('✅ [AuthProvider] تم تسجيل الدخول بنجاح: ${_user?.name}');
          print('👤 [AuthProvider] نوع المستخدم: ${_user?.userType}');
          print('🔐 [AuthProvider] حالة المصادقة: $_isAuthenticated');

          // 🔔 ✅ تسجيل FCM Token بعد تسجيل الدخول فقط + بعد ضبط ApiService token
          try {
            await NotificationService.registerFCMAfterLogin();
            print('✅ [AuthProvider] تم تسجيل FCM Token بعد تسجيل الدخول');
          } catch (e) {
            print('⚠️ [AuthProvider] فشل تسجيل FCM بعد login: $e');
          }

          _error = null;
          _isLoading = false;
          notifyListeners();
          return true;
        } catch (parseError) {
          print('❌ [AuthProvider] خطأ في تحويل بيانات المستخدم: $parseError');
          _error = 'خطأ في بيانات المستخدم';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        _error =
            response['error'] ?? response['message'] ?? 'فشل في تسجيل الدخول';
        print('❌ [AuthProvider] فشل تسجيل الدخول: $_error');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'فشل في تسجيل الدخول: $e';
      print('❌ [AuthProvider] استثناء في تسجيل الدخول: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> userData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authRepository.register(userData);

      if (response['success'] == true) {
        _user = UserModel.fromJson(response['user'] ?? response);
        _token = response['token'];
        _isAuthenticated = true;
        _phoneVerified = false; // يحتاج التحقق بعد التسجيل

        await _storageService.saveToken(_token!);
        await _storageService.saveUserData(response['user'] ?? response);

        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ?? 'فشل في التسجيل';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'فشل في التسجيل: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ إزالة دالة completeProfile بالكامل

  // ✅ رفع المستندات
  Future<bool> uploadDocuments(Map<String, dynamic> documents) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authRepository.uploadDocuments(documents);

      if (response['success'] == true) {
        _user = UserModel.fromJson(response['user'] ?? response);

        await _storageService.saveUserData(response['user'] ?? response);
        _error = null;

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ?? 'فشل في رفع المستندات';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'فشل في رفع المستندات: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ التحقق من رقم الهاتف
  Future<bool> verifyPhone(String phone, String code) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authRepository.verifyPhone(phone, code);

      if (response['success'] == true) {
        _phoneVerified = true;
        _user = UserModel.fromJson(response['user'] ?? response);

        await _storageService.saveUserData(response['user'] ?? response);
        _error = null;

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ?? 'فشل في التحقق من رقم الهاتف';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'فشل في التحقق من رقم الهاتف: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ إعادة إرسال رمز التحقق
  Future<bool> resendVerification(String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authRepository.resendVerification(phone);

      if (response['success'] == true) {
        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ?? 'فشل في إرسال رمز التحقق';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'فشل في إرسال رمز التحقق: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ نسيان كلمة المرور
  Future<bool> forgotPassword(String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authRepository.forgotPassword(phone);

      if (response['success'] == true) {
        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ?? 'فشل في إرسال رمز الاستعادة';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'فشل في إرسال رمز الاستعادة: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ إعادة تعيين كلمة المرور
  Future<bool> resetPassword({
    required String phone,
    required String newPassword,
    required String resetCode,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authRepository.resetPassword(
        phone: phone,
        newPassword: newPassword,
        resetCode: resetCode,
      );

      if (response['success'] == true) {
        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ?? 'فشل في إعادة تعيين كلمة المرور';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'فشل في إعادة تعيين كلمة المرور: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> getProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 [AuthProvider] جلب الملف الشخصي...');
      final response = await _authRepository.getProfile();

      print('📥 [AuthProvider] استجابة الملف الشخصي: ${response['success']}');

      if (response['success'] == true) {
        _user = _parseUserData(response['user'] ?? response);
        _phoneVerified = _user?.isVerified ?? false;

        await _storageService.saveUserData(response['user'] ?? response);

        print('✅ [AuthProvider] تم تحميل الملف الشخصي بنجاح: ${_user?.name}');
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ??
            response['message'] ??
            'فشل في تحميل الملف الشخصي';
        print('❌ [AuthProvider] خطأ من السيرفر: $_error');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('❌ [AuthProvider] استثناء في جلب الملف الشخصي: $e');
      _error = 'فشل في تحميل الملف الشخصي: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  UserModel _parseUserData(dynamic userData) {
    try {
      if (userData is Map<String, dynamic>) {
        // ✅ إصلاح تحويل التواريخ
        DateTime? parseDateTime(dynamic date) {
          if (date == null) return null;
          try {
            return DateTime.parse(date.toString());
          } catch (e) {
            return null;
          }
        }

        return UserModel(
          id: userData['_id'] ?? userData['id'] ?? '',
          userType: userData['userType'] ?? 'customer',
          identityNumber: userData['identityNumber'],
          phone: userData['phone'] ?? '',
          isVerified:
              userData['isVerified'] ?? userData['phoneVerification'] ?? false,
          email: userData['email'],
          name: userData['name'] ?? 'مستخدم',
          profile:
              userData['profile'] ?? 'https://a.top4top.io/p_356432nv81.png',
          isActive: userData['isActive'] ?? true,
          bannedReason: userData['bannedReason'],
          lastLogin: parseDateTime(userData['lastLogin']),
          createdAt: parseDateTime(userData['createdAt']) ?? DateTime.now(),
          updatedAt: parseDateTime(userData['updatedAt']) ?? DateTime.now(),
        );
      }

      throw Exception('بيانات المستخدم غير صالحة');
    } catch (e) {
      print('❌ خطأ في تحويل user data: $e');
      print('📦 البيانات الخام: $userData');

      // ✅ إنشاء مستخدم افتراضي في حالة الخطأ
      return UserModel(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        userType: 'driver',
        phone: 'unknown',
        name: 'مستخدم',
        isVerified: false,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        profile: '',
      );
    }
  }

  Future<bool> checkAuthValidity() async {
    try {
      if (!_isAuthenticated || _token == null) {
        return false;
      }

      // التحقق من التخزين المحلي
      final storedToken = await _storageService.getToken();
      final storedUser = await _storageService.getUserData();

      if (storedToken == null || storedUser == null) {
        await logout();
        return false;
      }

      return true;
    } catch (e) {
      print('❌ خطأ في التحقق من صحة المصادقة: $e');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } catch (e) {
      print('Error during logout: $e');
    } finally {
      _user = null;
      _token = null;
      _isAuthenticated = false;
      _error = null;
      _phoneVerified = false;

      await _storageService.removeToken();
      await _storageService.removeUserData();

      notifyListeners();
    }
  }

  Future<void> updateProfile(Map<String, dynamic> profileData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _authRepository.updateProfile(profileData);

      if (response['success'] == true) {
        _user = UserModel.fromJson(response['user'] ?? response);
        await _storageService.saveUserData(response['user'] ?? response);
        _error = null;
      } else {
        _error = response['error'] ?? 'فشل في تحديث الملف الشخصي';
      }
    } catch (e) {
      _error = 'فشل في تحديث الملف الشخصي: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ✅ تحديث بيانات المستخدم من السيرفر
  Future<void> refreshUserData() async {
    try {
      await getProfile();
    } catch (e) {
      print('Error refreshing user data: $e');
    }
  }

  // ✅ دالة مساعدة للحصول على حالة المستخدم
  String get userStatus {
    if (!_isAuthenticated) return 'غير مسجل';
    if (!_phoneVerified) return 'يحتاج التحقق';
    return 'نشط';
  }

  // ✅ دالة مساعدة للتحقق من صلاحية نوع المستخدم
  bool isUserType(String userType) {
    return _user?.userType == userType;
  }
}
