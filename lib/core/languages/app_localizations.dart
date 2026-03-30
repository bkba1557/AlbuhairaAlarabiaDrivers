import 'package:flutter/material.dart';

class AppLocalizations {
  // اللغات المدعومة
  static const Locale arabic = Locale('ar', 'SA');
  static const Locale english = Locale('en', 'US');
  static const Locale bengali = Locale('bn', 'BD');
  static const Locale hindi = Locale('hi', 'IN');
  static const Locale urdu = Locale('ur', 'PK');
  static const Locale nepali = Locale('ne', 'NP');
  static const Locale filipino = Locale('tl', 'PH');

  static const List<Locale> supportedLocales = [
    arabic,
    english,
    bengali,
    hindi,
    urdu,
    nepali,
    filipino,
  ];

  // أسماء اللغات
  static const Map<String, String> languageNames = {
    'ar': 'العربية',
    'en': 'English',
    'bn': 'বাংলা',
    'hi': 'हिन्दी',
    'ur': 'اردو',
    'ne': 'नेपाली',
    'tl': 'Filipino',
  };

  // أعلام الدول
  static const Map<String, String> countryFlags = {
    'ar': '🇸🇦',
    'en': '🇺🇸',
    'bn': '🇧🇩',
    'hi': '🇮🇳',
    'ur': '🇵🇰',
    'ne': '🇳🇵',
    'tl': '🇵🇭',
  };

  // توجيه النص (RTL أو LTR)
  static const Map<String, TextDirection> textDirections = {
    'ar': TextDirection.rtl,
    'ur': TextDirection.rtl,
    'en': TextDirection.ltr,
    'bn': TextDirection.ltr,
    'hi': TextDirection.ltr,
    'ne': TextDirection.ltr,
    'tl': TextDirection.ltr,
  };

  // ⭐⭐ إضافة الترجمات الأساسية هنا (بدون ملفات منفصلة) ⭐⭐
  static Map<String, Map<String, String>> get translations {
    return {
      'ar': {
        'home': 'الرئيسية',
        'orders': 'الطلبات',
        'earnings': 'الأرباح',
        'profile': 'الملف',
        'language': 'اللغة',
        'online': 'متصل',
        'offline': 'غير متصل',
        'total_orders': 'إجمالي الطلبات',
        'completed': 'مكتمل',
        'currency': 'ر.س',
        'available_orders': 'الطلبات المتاحة',
        'active_orders': 'طلباتك النشطة',
        'view_all': 'عرض الكل',
        'no_available_orders': 'لا توجد طلبات متاحة حالياً',
        'no_active_orders': 'لا توجد طلبات نشطة',
        'must_be_online': 'يجب أن تكون متصلاً لرؤية الطلبات المتاحة',
        'loading': 'جاري التحميل...',
        'error': 'خطأ',
        'order_accepted': 'تم قبول الطلب بنجاح',
        'cannot_accept_orders': 'لا يمكن قبول الطلبات في الوقت الحالي',
        'session_expired': 'انتهت الجلسة',
        'please_login_again': 'يرجى تسجيل الدخول مرة أخرى',
        'retry': 'إعادة المحاولة',
        'cancel': 'إلغاء',
        'confirm': 'تأكيد',
        'save': 'حفظ',
        'search': 'بحث',
      },
      'en': {
        'home': 'Home',
        'orders': 'Orders',
        'earnings': 'Earnings',
        'profile': 'Profile',
        'language': 'Language',
        'online': 'Online',
        'offline': 'Offline',
        'total_orders': 'Total Orders',
        'completed': 'Completed',
        'currency': 'SAR',
        'available_orders': 'Available Orders',
        'active_orders': 'Active Orders',
        'view_all': 'View All',
        'no_available_orders': 'No available orders at the moment',
        'no_active_orders': 'No active orders',
        'must_be_online': 'You must be online to see available orders',
        'loading': 'Loading...',
        'error': 'Error',
        'order_accepted': 'Order accepted successfully',
        'cannot_accept_orders': 'Cannot accept orders at this time',
        'session_expired': 'Session Expired',
        'please_login_again': 'Please login again',
        'retry': 'Retry',
        'cancel': 'Cancel',
        'confirm': 'Confirm',
        'save': 'Save',
        'search': 'Search',
      },
      'bn': {
        'home': 'হোম',
        'orders': 'অর্ডার',
        'earnings': 'আয়',
        'profile': 'প্রোফাইল',
        'language': 'ভাষা',
        'online': 'অনলাইন',
        'offline': 'অফলাইন',
        'total_orders': 'মোট অর্ডার',
        'completed': 'সম্পন্ন',
        'currency': 'SAR',
        'available_orders': 'উপলব্ধ অর্ডার',
        'active_orders': 'সক্রিয় অর্ডার',
        'view_all': 'সব দেখুন',
        'no_available_orders': 'এখন কোন উপলব্ধ অর্ডার নেই',
        'no_active_orders': 'কোন সক্রিয় অর্ডার নেই',
        'must_be_online': 'উপলব্ধ অর্ডার দেখতে আপনাকে অনলাইনে থাকতে হবে',
        'loading': 'লোড হচ্ছে...',
        'error': 'ত্রুটি',
        'order_accepted': 'অর্ডার সফলভাবে গৃহীত হয়েছে',
        'cannot_accept_orders': 'এখন অর্ডার গ্রহণ করা যাবে না',
        'session_expired': 'সেশন মেয়াদ শেষ',
        'please_login_again': 'অনুগ্রহ করে আবার লগইন করুন',
        'retry': 'পুনরায় চেষ্টা করুন',
      },
      'hi': {
        'home': 'होम',
        'orders': 'आर्डर',
        'earnings': 'कमाई',
        'profile': 'प्रोफाइल',
        'language': 'भाषा',
        'online': 'ऑनलाइन',
        'offline': 'ऑफलाइन',
        'total_orders': 'कुल आर्डर',
        'completed': 'पूर्ण',
        'currency': 'SAR',
        'available_orders': 'उपलब्ध आर्डर',
        'active_orders': 'सक्रिय आर्डर',
        'view_all': 'सभी देखें',
        'no_available_orders': 'फिलहाल कोई उपलब्ध आर्डर नहीं है',
        'no_active_orders': 'कोई सक्रिय आर्डर नहीं है',
        'must_be_online': 'उपलब्ध आर्डर देखने के लिए आपको ऑनलाइन होना चाहिए',
        'loading': 'लोड हो रहा है...',
        'error': 'त्रुटि',
        'order_accepted': 'आर्डर सफलतापूर्वक स्वीकार किया गया',
        'cannot_accept_orders': 'इस समय आर्डर स्वीकार नहीं किए जा सकते',
        'session_expired': 'सत्र समाप्त',
        'please_login_again': 'कृपया फिर से लॉगिन करें',
        'retry': 'पुनः प्रयास करें',
      },
      'ur': {
        'home': 'ہوم',
        'orders': 'آرڈرز',
        'earnings': 'آمدنی',
        'profile': 'پروفائل',
        'language': 'زبان',
        'online': 'آن لائن',
        'offline': 'آف لائن',
        'total_orders': 'کل آرڈرز',
        'completed': 'مکمل',
        'currency': 'SAR',
        'available_orders': 'دستیاب آرڈرز',
        'active_orders': 'فعال آرڈرز',
        'view_all': 'سب دیکھیں',
        'no_available_orders': 'فی الحال کوئی دستیاب آرڈر نہیں ہے',
        'no_active_orders': 'کوئی فعال آرڈر نہیں ہے',
        'must_be_online': 'دستیاب آرڈرز دیکھنے کے لیے آپ کو آن لائن ہونا چاہیے',
        'loading': 'لوڈ ہو رہا ہے...',
        'error': 'غلطی',
        'order_accepted': 'آرڈر کامیابی سے قبول کر لیا گیا',
        'cannot_accept_orders': 'اس وقت آرڈر قبول نہیں کیے جا سکتے',
        'session_expired': 'سیشن ختم ہو گیا',
        'please_login_again': 'براہ کرم دوبارہ لاگ ان کریں',
        'retry': 'دوبارہ کوشش کریں',
      },
      'ne': {
        'home': 'गृहपृष्ठ',
        'orders': 'अर्डरहरू',
        'earnings': 'आम्दानी',
        'profile': 'प्रोफाइल',
        'language': 'भाषा',
        'online': 'अनलाइन',
        'offline': 'अफलाइन',
        'total_orders': 'कुल अर्डरहरू',
        'completed': 'पूरा भयो',
        'currency': 'SAR',
        'available_orders': 'उपलब्ध अर्डरहरू',
        'active_orders': 'सक्रिय अर्डरहरू',
        'view_all': 'सबै हेर्नुहोस्',
        'no_available_orders': 'हाल कुनै उपलब्ध अर्डर छैन',
        'no_active_orders': 'कुनै सक्रिय अर्डर छैन',
        'must_be_online': 'उपलब्ध अर्डरहरू हेर्नको लागि तपाईं अनलाइन हुनु पर्छ',
        'loading': 'लोड हुँदैछ...',
        'error': 'त्रुटि',
        'order_accepted': 'अर्डर सफलतापूर्वक स्वीकार गरियो',
        'cannot_accept_orders': 'यस समय अर्डर स्वीकार गर्न सकिँदैन',
        'session_expired': 'सेसन म्याद सकियो',
        'please_login_again': 'कृपया फेरि लग इन गर्नुहोस्',
        'retry': 'पुनः प्रयास गर्नुहोस्',
      },
      'tl': {
        'home': 'Tahanan',
        'orders': 'Mga Order',
        'earnings': 'Kita',
        'profile': 'Profile',
        'language': 'Wika',
        'online': 'Online',
        'offline': 'Offline',
        'total_orders': 'Kabuuang Order',
        'completed': 'Natapos',
        'currency': 'SAR',
        'available_orders': 'Available na mga Order',
        'active_orders': 'Aktibong mga Order',
        'view_all': 'Tingnan Lahat',
        'no_available_orders': 'Walang available na order sa ngayon',
        'no_active_orders': 'Walang aktibong order',
        'must_be_online': 'Dapat kang naka-online para makita ang available na mga order',
        'loading': 'Naglo-load...',
        'error': 'Error',
        'order_accepted': 'Matagumpay na tinanggap ang order',
        'cannot_accept_orders': 'Hindi maaaring tumanggap ng mga order sa oras na ito',
        'session_expired': 'Nag-expire ang Session',
        'please_login_again': 'Mangyaring mag-login muli',
        'retry': 'Subukan Muli',
      },
    };
  }
}

extension LocaleExtension on Locale {
  String get displayName {
    return AppLocalizations.languageNames[languageCode] ?? languageCode;
  }

  String get flag {
    return AppLocalizations.countryFlags[languageCode] ?? '🏳️';
  }

  TextDirection get textDirection {
    return AppLocalizations.textDirections[languageCode] ?? TextDirection.ltr;
  }

  bool get isRTL {
    return textDirection == TextDirection.rtl;
  }
}