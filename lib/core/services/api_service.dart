// lib/core/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://back-end-2222222222222222222.onrender.com/api';
  static const int timeoutSeconds = 30;

  String? _token;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // ✅ حفظ التوكن للمصادقة
  void setToken(String token) {
    _token = token;
  }

  // ✅ مسح التوكن (للتسجيل الخروج)
  void clearToken() {
    _token = null;
  }

  // ✅ الدالة الرئيسية للطلبات
  Future<Map<String, dynamic>> request(
    String endpoint, {
    String method = 'GET',
    Map<String, dynamic>? body,
    Map<String, String>? extraHeaders,
  }) async {
    final url = Uri.parse('$baseUrl$endpoint');

    // ✅ إعداد الهيدرات
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
      ...?extraHeaders,
    };

    try {
      // ✅ إعداد الطلب
      final request = http.Request(method, url);
      request.headers.addAll(headers);

      if (body != null) {
        request.body = jsonEncode(body);
      }

      // ✅ إرسال الطلب مع timeout
      final streamedResponse =
          await request.send().timeout(Duration(seconds: timeoutSeconds));

      // ✅ قراءة الرد
      final response = await http.Response.fromStream(streamedResponse);
      final responseString = utf8.decode(response.bodyBytes);

      dynamic responseData;
      try {
        responseData = responseString.isNotEmpty
            ? jsonDecode(responseString)
            : <String, dynamic>{};
      } catch (e) {
        throw ApiException(
          message: 'خطأ في تحليل بيانات الاستجابة',
          statusCode: response.statusCode,
        );
      }

      // ✅ التحقق من حالة الاستجابة
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData is Map<String, dynamic>
            ? responseData
            : {'data': responseData};
      } else {
        // ✅ معالجة الأخطاء من السيرفر
        final errorMessage = _parseError(responseData, response.statusCode);
        throw ApiException(
          message: errorMessage,
          statusCode: response.statusCode,
          responseData: responseData,
        );
      }
    } on http.ClientException catch (e) {
      throw ApiException(message: 'خطأ في الاتصال بالخادم: ${e.message}');
    } on FormatException catch (e) {
      throw ApiException(message: 'خطأ في تنسيق البيانات: ${e.message}');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'خطأ غير متوقع: $e');
    }
  }

  // ✅ دوال مساعدة للطلبات الشائعة
  Future<Map<String, dynamic>> get(String endpoint,
          {Map<String, String>? headers, int? timeout}) =>
      request(endpoint, method: 'GET', extraHeaders: headers);

 Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) {
    return request(
      endpoint,
      method: 'POST',
      body: body,
      extraHeaders: headers,
    );
  }


  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) =>
      request(endpoint, method: 'PUT', body: body, extraHeaders: headers);

  Future<Map<String, dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) =>
      request(endpoint, method: 'PATCH', body: body, extraHeaders: headers);

  Future<Map<String, dynamic>> delete(String endpoint,
          {Map<String, String>? headers}) =>
      request(endpoint, method: 'DELETE', extraHeaders: headers);

  // ✅ دالة لتحليل الأخطاء من السيرفر
  String _parseError(dynamic responseData, int statusCode) {
    if (responseData is Map<String, dynamic>) {
      return responseData['error'] ??
          responseData['message'] ??
          responseData['detail'] ??
          _getDefaultErrorMessage(statusCode);
    } else if (responseData is String) {
      return responseData;
    }

    return _getDefaultErrorMessage(statusCode);
  }

  // ✅ رسائل الخطأ الافتراضية
  String _getDefaultErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'طلب غير صحيح';
      case 401:
        return 'غير مصرح بالوصول. يرجى تسجيل الدخول مرة أخرى';
      case 403:
        return 'غير مسموح بالوصول لهذا المسار';
      case 404:
        return 'البيانات المطلوبة غير موجودة';
      case 409:
        return 'هناك تعارض في البيانات';
      case 422:
        return 'بيانات غير صالحة';
      case 500:
        return 'خطأ داخلي في الخادم';
      case 502:
        return 'الخادم غير متاح حالياً';
      case 503:
        return 'الخدمة غير متاحة';
      default:
        return 'حدث خطأ غير متوقع (رمز: $statusCode)';
    }
  }

  // ✅ دالة للتحقق من الاتصال
  Future<bool> checkConnection() async {
    try {
      await get('/health');
      return true;
    } catch (e) {
      return false;
    }
  }

  // ✅ دالة لرفع الملفات (إذا احتجتيها لاحقاً)
  Future<Map<String, dynamic>> uploadFile(
    String endpoint,
    List<int> fileBytes,
    String fileName, {
    Map<String, String>? fields,
    Map<String, String>? headers,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final request = http.MultipartRequest('POST', url);

      // إضافة الهيدرات
      request.headers.addAll({
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
        ...?headers,
      });

      // إضافة الملف
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: fileName,
      ));

      // إضافة الحقول الإضافية
      if (fields != null) {
        request.fields.addAll(fields);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        throw ApiException(
          message: _parseError(responseData, response.statusCode),
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      throw ApiException(message: 'فشل في رفع الملف: $e');
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic responseData;

  ApiException({
    required this.message,
    this.statusCode,
    this.responseData,
  });

  @override
  String toString() => message;

  // ✅ دوال مساعدة للتحقق من نوع الخطأ
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode != null && statusCode! >= 500;
  bool get isClientError =>
      statusCode != null && statusCode! >= 400 && statusCode! < 500;

  // ✅ الحصول على بيانات الخطأ التفصيلية
  Map<String, dynamic>? get errorDetails {
    if (responseData is Map<String, dynamic>) {
      return responseData;
    }
    return null;
  }
}
