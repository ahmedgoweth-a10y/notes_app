import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({Key? key}) : super(key: key);

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isSignUp = false;
  final _formKey = GlobalKey<FormState>();

  // Controllers for login
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Controllers for sign up
  final TextEditingController nameController = TextEditingController();
  final TextEditingController signUpEmailController = TextEditingController();
  final TextEditingController signUpPasswordController = TextEditingController();
  final TextEditingController signUpConfirmController = TextEditingController();

  bool _loading = false;
  bool _obscureLogin = true;
  bool _obscureSignUp = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    signUpEmailController.dispose();
    signUpPasswordController.dispose();
    signUpConfirmController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      Get.offAllNamed('/home');
    } on FirebaseAuthException catch (e) {
      Get.snackbar('خطأ', e.message ?? 'فشل تسجيل الدخول', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء تسجيل الدخول', snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: signUpEmailController.text.trim(),
        password: signUpPasswordController.text,
      );
      // يمكنك هنا حفظ اسم المستخدم في Firestore إن أردت
      Get.offAllNamed('/home');
    } on FirebaseAuthException catch (e) {
      Get.snackbar('خطأ', e.message ?? 'فشل إنشاء الحساب', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء إنشاء الحساب', snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildRoundedField({
    required TextEditingController controller,
    required String hint,
    IconData? prefix,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Widget? suffix,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: prefix != null ? Icon(prefix) : null,
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final cardWidth = width < 420 ? width * 0.92 : 420.0;

    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: false,
        title: Text("تسجيل الدخول",style: TextStyle(color: Colors.black),
      ),),
      backgroundColor: Colors.grey.shade100,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: cardWidth),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isSignUp ? 'إنشاء حساب' : 'تسجيل الدخول',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),

                      // Sign up fields
                      if (isSignUp) ...[
                        _buildRoundedField(
                          controller: nameController,
                          hint: 'الاسم الكامل',
                          prefix: Icons.person,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل الاسم' : null,
                        ),
                        const SizedBox(height: 10),
                        _buildRoundedField(
                          controller: signUpEmailController,
                          hint: 'البريد الإلكتروني',
                          prefix: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'أدخل البريد';
                            final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim());
                            return ok ? null : 'بريد غير صالح';
                          },
                        ),
                        const SizedBox(height: 10),
                        _buildRoundedField(
                          controller: signUpPasswordController,
                          hint: 'كلمة المرور',
                          prefix: Icons.lock,
                          obscure: _obscureSignUp,
                          validator: (v) => (v == null || v.length < 6) ? 'الحد الأدنى 6 أحرف' : null,
                          suffix: IconButton(
                            icon: Icon(_obscureSignUp ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _obscureSignUp = !_obscureSignUp),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildRoundedField(
                          controller: signUpConfirmController,
                          hint: 'تأكيد كلمة المرور',
                          prefix: Icons.lock_outline,
                          obscure: _obscureSignUp,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'أعد كتابة كلمة المرور';
                            if (v != signUpPasswordController.text) return 'كلمتا المرور غير متطابقتين';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: _loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('إنشاء حساب'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(onPressed: () => setState(() => isSignUp = false), child: const Text('لديك حساب؟ تسجيل الدخول')),
                      ],

                      // Login fields
                      if (!isSignUp) ...[
                        _buildRoundedField(
                          controller: emailController,
                          hint: 'البريد الإلكتروني',
                          prefix: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'أدخل البريد';
                            final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim());
                            return ok ? null : 'بريد غير صالح';
                          },
                        ),
                        const SizedBox(height: 10),
                        _buildRoundedField(
                          controller: passwordController,
                          hint: 'كلمة المرور',
                          prefix: Icons.lock,
                          obscure: _obscureLogin,
                          validator: (v) => (v == null || v.isEmpty) ? 'أدخل كلمة المرور' : null,
                          suffix: IconButton(
                            icon: Icon(_obscureLogin ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _obscureLogin = !_obscureLogin),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: _loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('تسجيل الدخول'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(onPressed: () => setState(() => isSignUp = true), child: const Text('إنشاء حساب جديد')),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
