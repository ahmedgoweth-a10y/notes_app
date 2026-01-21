import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart'; // ملف إعدادات Firebase
import 'utils/translations.dart'; // ملف الترجمة

import 'controller/theme_controller.dart'; // ThemeController
import 'controller/notes_controller.dart'; // NotesController
import 'view/login_page.dart';
import 'view/register_page.dart';
import 'view/notes_home_page.dart';
import 'view/notes_page.dart';
import 'view/note_editor_page.dart';
import 'view/calculator_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // سجل الكنترولرات قبل تشغيل التطبيق
  Get.put(ThemeController());
  Get.put(NotesController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // تحديد الصفحة الأولى حسب حالة تسجيل الدخول
    final initialRoute =
    FirebaseAuth.instance.currentUser == null ? '/login' : '/home';

    final ThemeController themeController = Get.find<ThemeController>();

    return Obx(() {
      return GetMaterialApp(
        title: 'Notes App',
        debugShowCheckedModeBanner: false,

        // ربط وضع الثيم مع الكنترولر
        themeMode: themeController.current,

        // ثيم النهاري
        theme: ThemeData(
          brightness: Brightness.light,
          primaryColor: const Color(0xFF1565C0),
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Colors.grey.shade100,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            titleTextStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            iconTheme: IconThemeData(color: Colors.white),
          ),
          cardColor: Colors.white,
        ),

        // ثيم الليلي
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: const Color(0xFF263238),
          scaffoldBackgroundColor: const Color(0xFF121212),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            titleTextStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            iconTheme: IconThemeData(color: Colors.white),
          ),
          cardColor: const Color(0xFF1E1E1E),
        ),

        // إعدادات اللغة
        locale: const Locale('ar', 'SA'),
        fallbackLocale: const Locale('en', 'US'),
        translations: MyTranslations(),

        // المسارات
        initialRoute: initialRoute,
        getPages: [
          GetPage(name: '/login', page: () => AuthPage()),
          GetPage(name: '/register', page: () => RegisterPage()),
          GetPage(name: '/home', page: () => NotesHomePage()),
          GetPage(name: '/notes', page: () => NotesPage()),
          GetPage(name: '/editor', page: () => const NoteEditorPage()),
          GetPage(name: '/calculator', page: () => const CalculatorPage()),
        ],
      );
    });
  }
}
