import 'package:get/get.dart';
import 'package:flutter/material.dart';

class ThemeController extends GetxController {
  // الوضع الحالي
  Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  // خريطة ألوان شريط التطبيق لكل صفحة (قابلة للتعديل)
  final Map<String, Color> _appBarColors = {
    'home': Colors.blue,
    'calculator': Colors.teal,
    'hidden': Colors.deepPurple,
    'editor': Colors.indigo,
  };

  ThemeMode get current => themeMode.value;
  bool get isDark => themeMode.value == ThemeMode.dark;

  void setLight() => themeMode.value = ThemeMode.light;
  void setDark() => themeMode.value = ThemeMode.dark;
  void setSystem() => themeMode.value = ThemeMode.system;
  void toggle() => themeMode.value = isDark ? ThemeMode.light : ThemeMode.dark;

  /// إرجاع لون AppBar للمفتاح المعطى
  Color appBarColorFor(String key) {
    return _appBarColors[key] ?? Colors.blueGrey;
  }

  /// تغيير لون AppBar لمفتاح معين (اختياري)
  void setAppBarColor(String key, Color color) {
    _appBarColors[key] = color;
    update();
  }
}
