import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterPage extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController displayNameController = TextEditingController();

  RegisterPage({super.key});

  Future<void> registerUser(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirm = confirmPasswordController.text.trim();
    final displayName = displayNameController.text.trim();

    if (email.isEmpty || password.isEmpty || confirm.isEmpty) {
      Get.snackbar("خطأ", "يرجى ملء جميع الحقول", snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (password != confirm) {
      Get.snackbar("خطأ", "كلمتا المرور غير متطابقتين", snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user?.uid;
      debugPrint('Registered uid: $uid');

      if (uid == null) {
        Get.snackbar("خطأ", "حدث خطأ غير متوقع أثناء إنشاء الحساب", snackPosition: SnackPosition.BOTTOM);
        return;
      }

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'displayName': displayName,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('Saved user doc for uid: $uid with displayName: $displayName');

      Get.offAllNamed('/home');
    } on FirebaseAuthException catch (e) {
      String message = "فشل إنشاء الحساب";
      if (e.code == 'weak-password') {
        message = "كلمة المرور ضعيفة جداً";
      } else if (e.code == 'email-already-in-use') {
        message = "هذا البريد مستخدم مسبقاً";
      } else if (e.code == 'invalid-email') {
        message = "البريد الإلكتروني غير صالح";
      }
      Get.snackbar("خطأ", "$message: ${e.message}", snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      debugPrint('registerUser error: $e');
      Get.snackbar("خطأ", "فشل إنشاء الحساب: $e", snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إنشاء حساب جديد")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: displayNameController,
              decoration: const InputDecoration(labelText: "الاسم الظاهر (اختياري)"),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "البريد الإلكتروني"),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: "كلمة المرور"),
              obscureText: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmPasswordController,
              decoration: const InputDecoration(labelText: "تأكيد كلمة المرور"),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: const Text("تسجيل"),
                onPressed: () => registerUser(context),
              ),
            ),
            TextButton(
              child: const Text("لدي حساب بالفعل"),
              onPressed: () => Get.toNamed('/login'),
            ),
          ],
        ),
      ),
    );
  }
}
