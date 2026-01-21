import 'package:get/get.dart';

class MyTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    // العربية
    'ar_SA': {
      'notes': 'الملاحظات',
      'search_notes': 'ابحث في الملاحظات',
      'no_notes': 'لا توجد ملاحظات',
      'login': 'تسجيل الدخول',
      'signup': 'إنشاء حساب',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'create_pin': 'إنشاء رمز PIN',
      'pin_saved': 'تم حفظ رمز PIN بنجاح',
      // أضف كل المفاتيح التي تستخدمها في الواجهات
    },

    // الإنجليزية
    'en_US': {
      'notes': 'Notes',
      'search_notes': 'Search notes',
      'no_notes': 'No notes',
      'login': 'Login',
      'signup': 'Sign up',
      'email': 'Email',
      'password': 'Password',
      'create_pin': 'Create PIN',
      'pin_saved': 'PIN saved successfully',
      // نفس المفاتيح مترجمة للإنجليزية
    },
  };
}
