// lib/core/services/auth_service.dart

import 'package:delivery_app/core/services/api_service.dart';
import 'package:delivery_app/data/local/storage_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  static const String _tokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';
  static const String _loginTimeKey = 'login_time';
  static const String _phoneVerifiedKey = 'phone_verified';

  // ✅ تسجيل الدخول - متوافق مع الباك إند
  Future<Map<String, dynamic>> login(String phone, String password) async {
    try {
      print('🔐 محاولة تسجيل الدخول للرقم: $phone');
      
      final response = await _apiService.post('/auth/login', body: {
        'phone': phone,
        'password': password,
      });

      print('📥 استجابة تسجيل الدخول: ${response['success']}');

      if (response['success'] == true) {
        final token = response['token'] ?? response['data']?['token'];
        
        if (token != null) {
          await _saveAuthData(token, response);
          print('✅ تم تسجيل الدخول بنجاح وحفظ التوكن');
        } else {
          print('⚠️ تم تسجيل الدخول ولكن لا يوجد توكن في الاستجابة');
        }
      } else {
        print('❌ فشل تسجيل الدخول: ${response['message']}');
      }

      return response;
    } catch (e) {
      print('❌ خطأ في تسجيل الدخول: $e');
      rethrow;
    }
  }

  // ✅ التسجيل - متوافق مع الباك إند
  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      print('👤 محاولة تسجيل مستخدم جديد');
      
      final response = await _apiService.post('/auth/register', body: userData);

      print('📥 استجابة التسجيل: ${response['success']}');

      if (response['success'] == true) {
        final token = response['token'] ?? response['data']?['token'];
        
        if (token != null) {
          await _saveAuthData(token, response);
          print('✅ تم التسجيل بنجاح وحفظ التوكن');
        }
      }

      return response;
    } catch (e) {
      print('❌ خطأ في التسجيل: $e');
      rethrow;
    }
  }

  // ✅ التحقق من حالة المصادقة - مبسط ومتوافق
  Future<bool> checkAuthStatus() async {
    try {
      final token = await getStoredToken();
      if (token == null || token.isEmpty) {
        print('❌ لا يوجد توكن محفوظ');
        return false;
      }
      
      // التحقق من صلاحية التوكن
      _apiService.setToken(token);
      
      try {
        final response = await _apiService.get('/auth/verify-token', timeout: 10);
        final isValid = response['success'] == true;
        print('✅ التحقق من حالة المصادقة: $isValid');
        return isValid;
      } catch (e) {
        print('⚠️ خطأ في الاتصال بالسيرفر للتحقق: $e');
        // في حالة فشل الاتصال، نعتبر الجلسة صالحة مؤقتاً
        return true;
      }
    } catch (e) {
      print('❌ خطأ في التحقق من حالة المصادقة: $e');
      return false;
    }
  }

  // ✅ التحقق من تسجيل الدخول - الإصدار المحسن
  Future<bool> isLoggedIn() async {
    try {
      final token = await getStoredToken();
      if (token == null || token.isEmpty) {
        print('❌ لا يوجد توكن محفوظ');
        return false;
      }

      _apiService.setToken(token);
      
      // ✅ التحقق من السيرفر مع معالجة الأخطاء
      try {
        final response = await _apiService.get('/auth/verify-token', timeout: 10);
        
        if (response['success'] == true) {
          print('✅ التوكن صالح - تم التحقق من السيرفر');
          await _updateLoginTime();
          return true;
        } else {
          print('❌ التوكن غير صالح حسب السيرفر');
          return false;
        }
      } catch (e) {
        print('⚠️ خطأ في الاتصال بالسيرفر: $e');
        
        // ✅ fallback: استخدام التحقق المحلي فقط
        print('✅ استخدام التحقق المحلي كبديل');
        return await _isSessionLocallyValid(maxHours: 720);
      }
    } catch (e) {
      print('❌ خطأ في التحقق من تسجيل الدخول: $e');
      return false;
    }
  }

  // ✅ التحقق السريع (لتهيئة السائق) - بدون اتصال بالسيرفر
  Future<bool> quickAuthCheck() async {
    try {
      final token = await getStoredToken();
      if (token == null || token.isEmpty) {
        print('❌ لا يوجد توكن للتحقق السريع');
        return false;
      }

      // ✅ استخدام التحقق المحلي السريع فقط
      final isLocallyValid = await _isSessionLocallyValid(maxHours: 720);
      
      if (isLocallyValid) {
        _apiService.setToken(token);
        print('✅ التحقق السريع ناجح - متابعة تهيئة السائق');
        return true;
      } else {
        print('❌ التحقق السريع فشل - الجلسة منتهية محلياً');
        return false;
      }
    } catch (e) {
      print('❌ خطأ في التحقق السريع: $e');
      return false;
    }
  }

  // ✅ التحقق المحلي فقط (بدون السيرفر)
  Future<bool> _isSessionLocallyValid({int maxHours = 720}) async {
    try {
      final loginTime = await getLoginTime();
      if (loginTime == null) {
        print('⚠️ لا يوجد وقت تسجيل - افتراضي صالح');
        return true;
      }
      
      final now = DateTime.now();
      final difference = now.difference(loginTime);
      
      final isValid = difference.inHours <= maxHours;
      print('⏰ مدة الجلسة المحلية: ${difference.inHours} ساعة - صالحة: $isValid');
      
      return isValid;
    } catch (e) {
      print('❌ خطأ في التحقق المحلي: $e');
      return true;
    }
  }

  // ✅ تحديث وقت التسجيل
  Future<void> _updateLoginTime() async {
    try {
      await _storageService.setString(_loginTimeKey, DateTime.now().toIso8601String());
    } catch (e) {
      print('⚠️ خطأ في تحديث وقت التسجيل: $e');
    }
  }

  // ✅ التحقق من رقم الهاتف
  Future<Map<String, dynamic>> verifyPhone(String phone, String code) async {
    try {
      print('📞 التحقق من رقم الهاتف: $phone');
      
      final response = await _apiService.post('/auth/verify-phone', body: {
        'phone': phone,
        'verificationCode': code,
      });

      if (response['success'] == true) {
        await _storageService.setBool(_phoneVerifiedKey, true);
        print('✅ تم التحقق من رقم الهاتف بنجاح');
      }

      return response;
    } catch (e) {
      print('❌ خطأ في التحقق من رقم الهاتف: $e');
      rethrow;
    }
  }

  // ✅ إعادة إرسال رمز التحقق
  Future<Map<String, dynamic>> resendVerification(String phone) async {
    try {
      print('🔄 إعادة إرسال رمز التحقق للرقم: $phone');
      
      return await _apiService.post('/auth/resend-verification', body: {
        'phone': phone,
      });
    } catch (e) {
      print('❌ خطأ في إعادة إرسال الرمز: $e');
      rethrow;
    }
  }

  // ✅ الحصول على الملف الشخصي
  Future<Map<String, dynamic>> getProfile() async {
    try {
      print('👤 جاري تحميل الملف الشخصي...');
      
      final response = await _apiService.get('/auth/profile');
      
      print('✅ تم تحميل الملف الشخصي: ${response['success']}');
      return response;
    } catch (e) {
      print('❌ خطأ في تحميل الملف الشخصي: $e');
      rethrow;
    }
  }

  // ✅ تحديث الملف الشخصي
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> profileData) async {
    try {
      print('🔄 جاري تحديث الملف الشخصي...');
      
      final response = await _apiService.put('/auth/update-profile', body: profileData);
      
      if (response['success'] == true) {
        await _updateStoredUserData(response);
        print('✅ تم تحديث الملف الشخصي بنجاح');
      }
      
      return response;
    } catch (e) {
      print('❌ خطأ في تحديث الملف الشخصي: $e');
      rethrow;
    }
  }

  // ✅ تسجيل الخروج
  Future<Map<String, dynamic>> logout() async {
    try {
      print('🚪 جاري تسجيل الخروج...');
      
      final response = await _apiService.post('/auth/logout', body: {});
      
      // مسح بيانات المصادقة بغض النظر عن استجابة السيرفر
      await clearAuthData();
      
      print('✅ تم تسجيل الخروج بنجاح');
      return response;
    } catch (e) {
      // في حالة خطأ، نمسح البيانات محلياً على أي حال
      await clearAuthData();
      print('✅ تم مسح البيانات المحلية رغم خطأ السيرفر');
      rethrow;
    }
  }

  // ✅ نسيان كلمة المرور
  Future<Map<String, dynamic>> forgotPassword(String phone) async {
    try {
      print('🔑 طلب استعادة كلمة المرور للرقم: $phone');
      
      return await _apiService.post('/auth/forgot-password', body: {
        'phone': phone,
      });
    } catch (e) {
      print('❌ خطأ في طلب استعادة كلمة المرور: $e');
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
      print('🔄 جاري إعادة تعيين كلمة المرور...');
      
      return await _apiService.post('/auth/reset-password', body: {
        'phone': phone,
        'newPassword': newPassword,
        'resetCode': resetCode,
      });
    } catch (e) {
      print('❌ خطأ في إعادة تعيين كلمة المرور: $e');
      rethrow;
    }
  }

  // ✅ الحصول على التوكن المحفوظ
  Future<String?> getStoredToken() async {
    try {
      final token = await _storageService.getString(_tokenKey);
      print('🔐 التوكن المحفوظ: ${token != null ? 'موجود (${token.length} حرف)' : 'غير موجود'}');
      return token;
    } catch (e) {
      print('❌ خطأ في الحصول على التوكن المحفوظ: $e');
      return null;
    }
  }

  // ✅ معالجة انتهاء الجلسة
  Future<void> handleSessionExpiry() async {
    print('⏰ معالجة انتهاء الجلسة...');
    await clearAuthData();
  }

  // ✅ حفظ بيانات المصادقة - متوافق مع الباك إند
  Future<void> _saveAuthData(String token, Map<String, dynamic> response) async {
    try {
      // حفظ التوكن في ApiService للطلبات القادمة
      _apiService.setToken(token);
      
      // حفظ التوكن في التخزين المحلي
      await _storageService.setString(_tokenKey, token);
      
      // حفظ بيانات المستخدم إذا كانت متوفرة
      final userData = response['user'] ?? response['data']?['user'];
      if (userData != null) {
        await _storageService.saveUserData(Map<String, dynamic>.from(userData));
      }
      
      // حفظ وقت التسجيل
      await _updateLoginTime();
      
      print('✅ تم حفظ بيانات المصادقة بنجاح');
      print('   - التوكن: ${token.length} حرف');
      print('   - بيانات المستخدم: ${userData != null ? 'محفوظة' : 'غير متوفرة'}');
    } catch (e) {
      print('❌ خطأ في حفظ بيانات المصادقة: $e');
      rethrow;
    }
  }

  // ✅ مسح بيانات المصادقة
  Future<void> clearAuthData() async {
    try {
      print('🧹 جاري مسح بيانات المصادقة...');
      
      // مسح التوكن من ApiService
      _apiService.clearToken();
      
      // مسح البيانات من التخزين المحلي
      await _storageService.remove(_tokenKey);
      await _storageService.remove(_userDataKey);
      await _storageService.remove(_loginTimeKey);
      await _storageService.remove(_phoneVerifiedKey);
      
      print('✅ تم مسح جميع بيانات المصادقة المحلية');
    } catch (e) {
      print('❌ خطأ في مسح بيانات المصادقة: $e');
      rethrow;
    }
  }

  // ✅ استعادة جلسة المستخدم
  Future<void> restoreSession() async {
    try {
      final token = await getStoredToken();
      if (token != null && token.isNotEmpty) {
        _apiService.setToken(token);
        print('✅ تم استعادة جلسة المستخدم');
      } else {
        print('⚠️ لا يوجد token محفوظ لاستعادة الجلسة');
      }
    } catch (e) {
      print('❌ فشل في استعادة الجلسة: $e');
    }
  }

  // ✅ الحصول على بيانات المستخدم المحفوظة
  Future<Map<String, dynamic>?> getStoredUserData() async {
    try {
      final userData = await _storageService.getUserData();
      print('👤 بيانات المستخدم المحفوظة: ${userData != null ? 'موجودة' : 'غير موجودة'}');
      return userData;
    } catch (e) {
      print('❌ خطأ في الحصول على بيانات المستخدم: $e');
      return null;
    }
  }

  // ✅ التحقق من تحقق رقم الهاتف
  Future<bool> isPhoneVerified() async {
    try {
      final verified = await _storageService.getBool(_phoneVerifiedKey) ?? false;
      print('📞 حالة التحقق من الهاتف: $verified');
      return verified;
    } catch (e) {
      print('❌ خطأ في التحقق من حالة الهاتف: $e');
      return false;
    }
  }

  // ✅ الحصول على وقت تسجيل الدخول
  Future<DateTime?> getLoginTime() async {
    try {
      final loginTimeString = await _storageService.getString(_loginTimeKey);
      if (loginTimeString != null) {
        final loginTime = DateTime.parse(loginTimeString);
        print('⏰ وقت تسجيل الدخول: $loginTime');
        return loginTime;
      }
      print('⚠️ لا يوجد وقت تسجيل دخول محفوظ');
      return null;
    } catch (e) {
      print('❌ خطأ في الحصول على وقت التسجيل: $e');
      return null;
    }
  }

  // ✅ تحديث بيانات المستخدم المحفوظة
  Future<void> _updateStoredUserData(Map<String, dynamic> response) async {
    try {
      final userData = response['user'] ?? response['data']?['user'];
      if (userData != null) {
        await _storageService.saveUserData(Map<String, dynamic>.from(userData));
        print('✅ تم تحديث بيانات المستخدم المحفوظة');
      }
    } catch (e) {
      print('❌ فشل في تحديث بيانات المستخدم المحفوظة: $e');
    }
  }

  // ✅ إعادة تعيين حالة التحقق
  Future<void> resetVerificationStatus() async {
    try {
      await _storageService.setBool(_phoneVerifiedKey, false);
      print('✅ تم إعادة تعيين حالة التحقق');
    } catch (e) {
      print('❌ فشل في إعادة تعيين حالة التحقق: $e');
    }
  }

  // ✅ التحقق من جاهزية المصادقة للاستخدام
  Future<Map<String, dynamic>> prepareForRequest() async {
    try {
      print('🔍 التحقق من جاهزية المصادقة للطلب...');
      
      final isAuthenticated = await quickAuthCheck();
      
      if (isAuthenticated) {
        print('✅ المصادقة جاهزة للاستخدام');
        return {'success': true, 'message': 'المصادقة جاهزة'};
      } else {
        print('❌ المصادقة غير جاهزة');
        return {'success': false, 'message': 'يجب تسجيل الدخول'};
      }
    } catch (e) {
      print('❌ خطأ في التحقق من الجاهزية: $e');
      return {'success': false, 'message': 'خطأ في التحضير: $e'};
    }
  }

  // ✅ دالة بديلة بدون تجديد التوكن (للحالات البسيطة)
  Future<bool> isSimplyLoggedIn() async {
    try {
      final token = await getStoredToken();
      final hasToken = token != null && token.isNotEmpty;
      print('🔍 التحقق البسيط: $hasToken');
      return hasToken;
    } catch (e) {
      print('❌ خطأ في التحقق البسيط: $e');
      return false;
    }
  }

  // ✅ تشخيص حالة المصادقة
  Future<Map<String, dynamic>> diagnoseAuthProblem() async {
    try {
      final token = await getStoredToken();
      final loginTime = await getLoginTime();
      final userData = await getStoredUserData();
      
      final diagnosis = {
        'hasToken': token != null && token.isNotEmpty,
        'tokenLength': token?.length ?? 0,
        'loginTime': loginTime?.toIso8601String(),
        'hasUserData': userData != null,
        'localSessionValid': await _isSessionLocallyValid(maxHours: 720),
      };
      
      print('🔍 تشخيص حالة المصادقة:');
      print('   - التوكن موجود: ${diagnosis['hasToken']}');
      print('   - طول التوكن: ${diagnosis['tokenLength']}');
      print('   - وقت التسجيل: ${diagnosis['loginTime']}');
      print('   - بيانات المستخدم: ${diagnosis['hasUserData']}');
      print('   - الجلسة المحلية صالحة: ${diagnosis['localSessionValid']}');
      
      return diagnosis;
    } catch (e) {
      print('❌ خطأ في تشخيص المشكلة: $e');
      return {'error': e.toString()};
    }
  }

  // ✅ إصلاح مشكلة المصادقة
  Future<bool> fixAuthProblem() async {
    try {
      print('🛠️ محاولة إصلاح مشكلة المصادقة...');
      
      final token = await getStoredToken();
      if (token == null || token.isEmpty) {
        print('❌ لا يوجد توكن أساسي - لا يمكن الإصلاح');
        return false;
      }

      // إصلاح وقت التسجيل المفقود
      if (await getLoginTime() == null) {
        await _updateLoginTime();
        print('✅ تم إصلاح وقت التسجيل المفقود');
      }

      // إعادة تعيين التوكن في ApiService
      _apiService.setToken(token);
      print('✅ تم إعادة تعيين التوكن في ApiService');
      
      return true;
    } catch (e) {
      print('❌ فشل في إصلاح مشكلة المصادقة: $e');
      return false;
    }
  }

  // ✅ التحقق من المصادقة مع الإصلاح التلقائي
  Future<bool> checkAuthWithAutoFix() async {
    try {
      print('🔄 بدء التحقق مع الإصلاح التلقائي...');
      
      // المحاولة الأولى: التحقق العادي
      if (await isLoggedIn()) {
        print('✅ التحقق العادي ناجح');
        return true;
      }
      
      // المحاولة الثانية: التشخيص والإصلاح
      print('🔄 فشل التحقق الأولي، جاري التشخيص...');
      final diagnosis = await diagnoseAuthProblem();
      
      if (diagnosis['hasToken'] == true) {
        print('🛠️ المحاولة مع الإصلاح...');
        final fixed = await fixAuthProblem();
        if (fixed) {
          final finalCheck = await quickAuthCheck();
          print('✅ الإصلاح التلقائي: $finalCheck');
          return finalCheck;
        }
      }
      
      print('❌ فشل الإصلاح التلقائي');
      return false;
    } catch (e) {
      print('❌ خطأ في التحقق مع الإصلاح: $e');
      return false;
    }
  }

  // ✅ دالة مساعدة لتهيئة السائق - الإصدار المحسن
  Future<bool> initializeDriverAuth() async {
    try {
      print('🚗 ===== بدء تهيئة مصادقة السائق =====');
      
      // 1. استعادة الجلسة أولاً
      await restoreSession();
      
      // 2. التحقق السريع للمصادقة (بدون تحقق من السيرفر)
      final quickAuth = await quickAuthCheck();
      
      if (quickAuth) {
        print('✅ ✅ ✅ التحقق السريع ناجح - متابعة تهيئة السائق');
        return true;
      }
      
      // 3. إذا فشل التحقق السريع، حاول التحقق الكامل
      print('🔄 فشل التحقق السريع، جاري التحقق الكامل...');
      final fullAuth = await isLoggedIn();
      
      if (fullAuth) {
        print('✅ ✅ ✅ التحقق الكامل ناجح - متابعة تهيئة السائق');
        return true;
      }
      
      // 4. إذا فشل التحقق الكامل، حاول الإصلاح التلقائي
      print('🔄 فشل التحقق الكامل، جاري الإصلاح التلقائي...');
      final autoFixAuth = await checkAuthWithAutoFix();
      
      if (autoFixAuth) {
        print('✅ ✅ ✅ الإصلاح التلقائي ناجح - متابعة تهيئة السائق');
        return true;
      }
      
      print('❌ ❌ ❌ فشل جميع محاولات المصادقة');
      return false;
      
    } catch (e) {
      print('❌ ❌ ❌ خطأ في تهيئة مصادقة السائق: $e');
      return false;
    }
  }

  // ✅ التحقق من صحة التوكن مع السيرفر
  Future<bool> validateToken() async {
    try {
      final token = await getStoredToken();
      if (token == null || token.isEmpty) return false;
      
      _apiService.setToken(token);
      final response = await _apiService.get('/auth/verify-token', timeout: 10);
      
      return response['success'] == true;
    } catch (e) {
      print('❌ خطأ في التحقق من صحة التوكن: $e');
      return false;
    }
  }

  // ✅ تجديد التوكن
  Future<void> refreshToken() async {
    try {
      print('🔄 محاولة تجديد التوكن...');
      
      final response = await _apiService.post('/auth/refresh-token', body: {});
      
      if (response['success'] == true) {
        final newToken = response['token'] ?? response['data']?['token'];
        if (newToken != null) {
          await _storageService.setString(_tokenKey, newToken);
          _apiService.setToken(newToken);
          print('✅ تم تجديد التوكن بنجاح');
        }
      } else {
        print('❌ فشل في تجديد التوكن');
      }
    } catch (e) {
      print('❌ خطأ في تجديد التوكن: $e');
      rethrow;
    }
  }

  // ✅ الحصول على معلومات الجلسة
  Future<Map<String, dynamic>> getSessionInfo() async {
    try {
      final token = await getStoredToken();
      final loginTime = await getLoginTime();
      final userData = await getStoredUserData();
      
      return {
        'hasToken': token != null,
        'tokenLength': token?.length ?? 0,
        'loginTime': loginTime?.toIso8601String(),
        'userDataExists': userData != null,
        'sessionAge': loginTime != null ? DateTime.now().difference(loginTime).inHours : null,
        'localValidation': await _isSessionLocallyValid(maxHours: 720),
      };
    } catch (e) {
      print('❌ خطأ في الحصول على معلومات الجلسة: $e');
      return {'error': e.toString()};
    }
  }
}