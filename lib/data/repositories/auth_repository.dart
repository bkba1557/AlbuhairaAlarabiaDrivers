// lib/data/repositories/auth_repository.dart

import 'package:delivery_app/core/services/api_service.dart';
import 'package:delivery_app/data/local/storage_service.dart';

class AuthRepository {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  // ✅ تسجيل الدخول
  Future<Map<String, dynamic>> login(String phone, String password) async {
    try {
      final response = await _apiService.post('/auth/login', body: {
        'phone': phone,
        'password': password,
      });

      if (response['success'] == true) {
        final token = response['token'] ?? response['data']?['token'];
        if (token != null) {
          _apiService.setToken(token);
          await _storageService.saveToken(token);
          
          // حفظ بيانات المستخدم إذا كانت متوفرة
          final userData = response['user'] ?? response['data']?['user'];
          if (userData != null) {
            await _storageService.saveUserData(Map<String, dynamic>.from(userData));
          }
        }
      }

      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ✅ التسجيل
  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await _apiService.post('/auth/register', body: userData);

      if (response['success'] == true) {
        final token = response['token'] ?? response['data']?['token'];
        if (token != null) {
          _apiService.setToken(token);
          await _storageService.saveToken(token);
        }
      }

      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ✅ التحقق من رقم الهاتف
  Future<Map<String, dynamic>> verifyPhone(String phone, String code) async {
    try {
      final response = await _apiService.post('/auth/verify-phone', body: {
        'phone': phone,
        'verificationCode': code,
      });

      if (response['success'] == true) {
        await _storageService.setBool('phone_verified', true);
      }

      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ✅ إعادة إرسال رمز التحقق
  Future<Map<String, dynamic>> resendVerification(String phone) async {
    try {
      return await _apiService.post('/auth/resend-verification', body: {
        'phone': phone,
      });
    } catch (e) {
      rethrow;
    }
  }

  // ✅ الحصول على الملف الشخصي
  Future<Map<String, dynamic>> getProfile() async {
    try {
      return await _apiService.get('/auth/profile');
    } catch (e) {
      rethrow;
    }
  }

  // ✅ تحديث الملف الشخصي
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await _apiService.put('/auth/update-profile', body: profileData);
      
      if (response['success'] == true) {
        // تحديث البيانات المحفوظة
        final updatedUser = response['user'] ?? response['data']?['user'];
        if (updatedUser != null) {
          await _storageService.saveUserData(Map<String, dynamic>.from(updatedUser));
        }
      }
      
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ✅ تسجيل الخروج
  Future<Map<String, dynamic>> logout() async {
    try {
      final response = await _apiService.post('/auth/logout', body: {});
      
      // مسح بيانات المصادقة بغض النظر عن استجابة السيرفر
      await _clearAuthData();
      
      return response;
    } catch (e) {
      // في حالة خطأ، نمسح البيانات محلياً على أي حال
      await _clearAuthData();
      rethrow;
    }
  }

  // ✅ إكمال الملف الشخصي
  Future<Map<String, dynamic>> completeProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await _apiService.post('/auth/complete-profile', body: profileData);
      
      if (response['success'] == true) {
        await _storageService.setBool('profile_completed', true);
        
        // تحديث بيانات المستخدم
        final updatedUser = response['user'] ?? response['data']?['user'];
        if (updatedUser != null) {
          await _storageService.saveUserData(Map<String, dynamic>.from(updatedUser));
        }
      }
      
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ✅ رفع المستندات
  Future<Map<String, dynamic>> uploadDocuments(Map<String, dynamic> documents) async {
    try {
      final response = await _apiService.post('/auth/upload-documents', body: documents);
      
      if (response['success'] == true) {
        await _storageService.setBool('documents_uploaded', true);
      }
      
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // ✅ نسيان كلمة المرور
  Future<Map<String, dynamic>> forgotPassword(String phone) async {
    try {
      return await _apiService.post('/auth/forgot-password', body: {
        'phone': phone,
      });
    } catch (e) {
      rethrow;
    }
  }

  // ✅ إعادة تعيين كلمة المرور
  Future<Map<String, dynamic>> resetPassword({
    required String phone,
    required String newPassword,
    required String resetCode,
  }) async {
    try {
      return await _apiService.post('/auth/reset-password', body: {
        'phone': phone,
        'newPassword': newPassword,
        'resetCode': resetCode,
      });
    } catch (e) {
      rethrow;
    }
  }

  // ✅ التحقق من التوكن
  Future<Map<String, dynamic>> verifyToken() async {
    try {
      return await _apiService.get('/auth/verify-token');
    } catch (e) {
      rethrow;
    }
  }

  // ✅ استعادة الجلسة
  Future<void> restoreSession() async {
    try {
      final token = await _storageService.getToken();
      if (token != null && token.isNotEmpty) {
        _apiService.setToken(token);
      }
    } catch (e) {
      print('فشل في استعادة الجلسة: $e');
    }
  }

  // ✅ الحصول على التوكن المحفوظ
  Future<String?> getStoredToken() async {
    return _storageService.getToken();
  }

  // ✅ التحقق من حالة المصادقة
  Future<bool> checkAuthStatus() async {
    try {
      final token = await getStoredToken();
      if (token == null || token.isEmpty) {
        return false;
      }
      
      // التحقق من صلاحية التوكن
      _apiService.setToken(token);
      final response = await verifyToken();
      return response['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // ✅ مسح بيانات المصادقة
  Future<void> _clearAuthData() async {
    _apiService.clearToken();
    await _storageService.clearAuthData();
  }

  // ✅ الحصول على بيانات المستخدم المحفوظة
  Future<Map<String, dynamic>?> getStoredUserData() async {
    return await _storageService.getUserData();
  }

  // ✅ التحقق من اكتمال الملف الشخصي
  Future<bool> isProfileCompleted() async {
    return await _storageService.getBool('profile_completed', defaultValue: false);
  }

  // ✅ التحقق من رفع المستندات
  Future<bool> areDocumentsUploaded() async {
    return await _storageService.getBool('documents_uploaded', defaultValue: false);
  }

  // ✅ التحقق من التحقق من الهاتف
  Future<bool> isPhoneVerified() async {
    return await _storageService.getBool('phone_verified', defaultValue: false);
  }
}