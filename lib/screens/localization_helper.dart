// localization_helper.dart
import 'package:flutter/material.dart';

class T {
  // قاموس الكلمات
  static final Map<String, Map<String, String>> _localizedValues = {
    'dashboard_date': {'ar': 'EEEE, d MMMM', 'en': 'EEEE, d MMMM'}, // تنسيق التاريخ
    'hello': {'ar': 'مرحباً، ', 'en': 'Hello, '},
    'doctor': {'ar': 'دكتور', 'en': 'Doctor'},
    'general_status': {'ar': 'الحالة العامة', 'en': 'General Status'},
    'patients_count': {'ar': 'مريض', 'en': 'Patients'},
    'bed_occupancy': {'ar': 'إشغال الأسرة', 'en': 'Bed Occupancy'},
    'quick_services': {'ar': 'الخدمات السريعة', 'en': 'Quick Services'},
    // أضف هذه الأسطر داخل Map _localizedValues

'settings_title': {'ar': 'الإعدادات', 'en': 'Settings'},
'dark_mode': {'ar': 'الوضع الليلي', 'en': 'Dark Mode'},
'language': {'ar': 'اللغة', 'en': 'Language'},
'logout': {'ar': 'تسجيل الخروج', 'en': 'Logout'},
'choose_language': {'ar': 'اختر اللغة', 'en': 'Choose Language'},
'cancel': {'ar': 'إلغاء', 'en': 'Cancel'},
'current_lang': {'ar': 'العربية', 'en': 'English'}, // لعرض اسم اللغة الحالية
    // أسماء الخدمات
    'patients': {'ar': 'المرضى', 'en': 'Patients'},
    'doctors': {'ar': 'الأطباء', 'en': 'Doctors'},
    'appointments': {'ar': 'المواعيد', 'en': 'Appointments'},
    'pharmacy': {'ar': 'الصيدلية', 'en': 'Pharmacy'},
    'emergency': {'ar': 'الطوارئ', 'en': 'Emergency'},
    'hr': {'ar': 'الموارد البشرية', 'en': 'HR & Staff'},
    'hr_subtitle': {'ar': 'إدارة الرواتب والموظفين', 'en': 'Payroll & Management'},
    'lab': {'ar': 'المختبر', 'en': 'Laboratory'},
    'surgery': {'ar': 'الجراحة', 'en': 'Surgery'},
    'settings': {'ar': 'الإعدادات', 'en': 'Settings'},
  
  };

  // دالة لجلب الكلمة حسب اللغة الحالية
  static String t(BuildContext context, String key) {
    Locale locale = Localizations.localeOf(context);
    return _localizedValues[key]?[locale.languageCode] ?? key;
  }
}