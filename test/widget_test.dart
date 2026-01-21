import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:untitled12/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    // شغل التطبيق بدون باراميتر
    await tester.pumpWidget(const MyApp());

    // نتأكد أن التطبيق اشتغل وظهر العنوان
    expect(find.text('ملاحظاتي'), findsOneWidget);
  });
}
