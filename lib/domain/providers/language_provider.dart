import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:delivery_app/core/languages/app_localizations.dart';

class LanguageProvider with ChangeNotifier {
  Locale _locale = const Locale('ar', 'SA');
  Locale get locale => _locale;
  
  Map<String, Map<String, String>> _translations = {};

  LanguageProvider() {
    _loadTranslations();
    _loadSavedLocale();
  }

  void _loadTranslations() {
    _translations = AppLocalizations.translations;
  }

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString('language_code') ?? 'ar';
      final countryCode = prefs.getString('country_code') ?? 'SA';
      
      // التحقق من أن اللغة مدعومة
      if (AppLocalizations.supportedLocales
          .any((locale) => locale.languageCode == languageCode)) {
        _locale = Locale(languageCode, countryCode);
        notifyListeners();
      }
    } catch (e) {
      print('Error loading saved locale: $e');
    }
  }

  String translate(String key) {
    return _translations[_locale.languageCode]?[key] ?? 
           _translations['en']?[key] ?? 
           key;
  }

  Future<void> changeLanguage(Locale newLocale) async {
    if (!AppLocalizations.supportedLocales.contains(newLocale)) {
      return;
    }

    _locale = newLocale;
    
    // حفظ التفضيلات
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language_code', newLocale.languageCode);
      await prefs.setString('country_code', newLocale.countryCode ?? '');
    } catch (e) {
      print('Error saving locale: $e');
    }

    // تغيير اتجاه النص بناءً على اللغة
    final textDirection = newLocale.textDirection;
    
    // تغيير اتجاه التطبيق
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    
    // إعادة بناء الواجهة
    notifyListeners();
  }

  String getCurrentLanguageName() {
    return _locale.displayName;
  }

  String getCurrentLanguageFlag() {
    return _locale.flag;
  }

  List<Map<String, dynamic>> getAvailableLanguages() {
    return AppLocalizations.supportedLocales.map((locale) {
      return {
        'locale': locale,
        'name': locale.displayName,
        'flag': locale.flag,
        'code': locale.languageCode,
        'isRTL': locale.isRTL,
      };
    }).toList();
  }

  bool isRTL() {
    return _locale.isRTL;
  }

  TextDirection get textDirection {
    return _locale.textDirection;
  }

  // دالة مساعدة للحصول على الترجمات بشكل مباشر
  static String staticTranslate(BuildContext context, String key) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    return languageProvider.translate(key);
  }
}