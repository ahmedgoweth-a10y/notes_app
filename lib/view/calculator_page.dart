// lib/view/calculator_page.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mime/mime.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../controller/notes_controller.dart';
import '../model/note_model.dart';
import 'notes_home_page.dart';
import '../view/note_editor_page.dart';
import '../controller/settings_controller.dart';

class CalculatorPage extends StatefulWidget {
  final String? targetHeroTag;
  final String? heroLabel;

  const CalculatorPage({Key? key, this.targetHeroTag, this.heroLabel}) : super(key: key);

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final NotesController notesController = Get.find<NotesController>();
  final SettingsController settingsController = Get.put(SettingsController());
  String input = "";
  String result = "";
  bool isConfirming = false;

  // هذا المتغير يتحكم بعرض "الصفحة" الداخلية للملاحظات المخفية
  bool showHiddenInline = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      settingsController.fetchSettings();
      _checkAndPromptPinIfNeeded();
    });
  }

  Future<void> _checkAndPromptPinIfNeeded() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final docRef = FirebaseFirestore.instance.collection('settings').doc(uid);
      final snapshot = await docRef.get();
      final data = snapshot.data() ?? {};
      final savedPin = (data['pinCode'] ?? "").toString();
      if (savedPin.isEmpty) {
        _showCreatePinDialog();
      }
    } catch (_) {}
  }

  void _showCreatePinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("إنشاء رمز PIN"),
          content: const Text(
            "لم تقم بإنشاء رمز PIN بعد.\n\n"
                "لإنشاء رمز: اكتب الأرقام في الآلة الحاسبة ثم اضغط '=' لتخزينه مؤقتًا، "
                "ثم أعد كتابة نفس الأرقام واضغط '=' لتأكيد الحفظ.",
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("حسناً")),
          ],
        );
      },
    );
  }

  void onButtonClick(String value) {
    setState(() {
      if (value == "C") {
        input = "";
        result = "";
      } else if (value == "=") {
        _handleEquals();
      } else {
        input += value;
      }
    });
  }

  Future<void> _handleEquals() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => result = "المستخدم غير مسجل دخول ❌");
      return;
    }

    await settingsController.fetchSettings();
    final savedPin = settingsController.pinCode.value.trim();
    final entered = input.trim();

    debugPrint('DEBUG handleEquals: entered="$entered" savedPin="$savedPin" isConfirming=$isConfirming');

    final settingsDoc = FirebaseFirestore.instance.collection('settings').doc(uid);

    // إنشاء PIN إذا لم يكن موجوداً
    if (savedPin.isEmpty) {
      if (!isConfirming) {
        if (entered.isEmpty) {
          setState(() {
            result = "أدخل أرقاماً ثم اضغط '=' لإنشاء الرمز";
          });
          return;
        }
        await settingsDoc.set({'tempPin': entered, 'userId': uid}, SetOptions(merge: true));
        setState(() {
          result = "تم حفظ الرمز مؤقتًا. أعد إدخاله للتأكيد";
          input = "";
          isConfirming = true;
        });
        return;
      }

      final reSnapshot = await settingsDoc.get();
      final reData = reSnapshot.data() ?? {};
      final tempPinNow = (reData['tempPin'] ?? "").toString().trim();

      if (tempPinNow.isNotEmpty && entered == tempPinNow) {
        await settingsDoc.set({'pinCode': entered, 'userId': uid}, SetOptions(merge: true));
        try {
          await settingsDoc.update({'tempPin': FieldValue.delete()});
        } catch (_) {}
        await settingsController.fetchSettings();
        setState(() {
          result = "تم حفظ الرمز بنجاح ✅";
          input = "";
          isConfirming = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ رمز PIN بنجاح')));
      } else {
        setState(() {
          result = "الرمز غير مطابق ❌ أعد المحاولة";
          input = "";
          isConfirming = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرمز غير مطابق، حاول مرة أخرى')));
      }
      return;
    }

    // إذا تطابق PIN: عرض صفحة الملاحظات المخفية داخل نفس صفحة الآلة (عرض كامل)
    if (entered.isNotEmpty && entered == savedPin) {
      setState(() {
        input = "";
        showHiddenInline = true;
      });
      return;
    }

    // عملية حسابية عادية
    final calc = _calculate(input);
    setState(() {
      result = calc;
      input = "";
    });
  }

  String _calculate(String expression) {
    try {
      if (expression.contains("+")) {
        final parts = expression.split("+");
        final sum = parts.map((e) => double.tryParse(e) ?? 0).reduce((a, b) => a + b);
        return _formatNumber(sum);
      } else if (expression.contains("-")) {
        final parts = expression.split("-");
        final first = double.tryParse(parts.first) ?? 0;
        final rest = parts.sublist(1).map((e) => double.tryParse(e) ?? 0).fold(0.0, (a, b) => a + b);
        return _formatNumber(first - rest);
      } else if (expression.contains("*")) {
        final parts = expression.split("*");
        final prod = parts.map((e) => double.tryParse(e) ?? 1).reduce((a, b) => a * b);
        return _formatNumber(prod);
      } else if (expression.contains("/")) {
        final parts = expression.split("/");
        final first = double.tryParse(parts.first) ?? 0;
        final second = double.tryParse(parts[1]) ?? 1;
        if (second == 0) return "خطأ: قسمة على صفر";
        return _formatNumber(first / second);
      }
      return expression;
    } catch (_) {
      return "خطأ";
    }
  }

  String _formatNumber(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toString();
  }

  // عند إغلاق العرض الداخلي للمخفي نعيد showHiddenInline = false
  void _closeHiddenInline() {
    setState(() {
      showHiddenInline = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // إذا وضع العرض الداخلي مفعل، نعرض واجهة الملاحظات المخفية كاملة داخل نفس الصفحة
    if (showHiddenInline) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('الملاحظات المخفية'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _closeHiddenInline, // العودة إلى الآلة
          ),
        ),
        body: HiddenNotesInline(
          notesController: notesController,
          onUnhideAndReturnHome: () {
            // عند فك الإخفاء نغلق العرض الداخلي ثم ننتقل إلى الصفحة الرئيسية لعمل Hero عكسي
            _closeHiddenInline();
            Navigator.of(context).pushReplacement(PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 600),
              pageBuilder: (context, animation, secondaryAnimation) {
                return FadeTransition(opacity: animation, child: NotesHomePage());
              },
            ));
          },
        ),
      );
    }

    // العرض الافتراضي: واجهة الآلة
    final buttons = [
      "7", "8", "9", "/",
      "4", "5", "6", "*",
      "1", "2", "3", "-",
      "0", ".", "=", "+",
      "C"
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("الآلة الحاسبة"),
        actions: [
          if (widget.targetHeroTag != null)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Hero(
                tag: widget.targetHeroTag!,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: Colors.blue.shade100, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(widget.heroLabel ?? 'N', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
        ],
      ),
      body: Center(
        child: Container(
          width: 320,
          height: 460,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Container(alignment: Alignment.centerRight, padding: const EdgeInsets.all(8), child: Text(input, style: const TextStyle(fontSize: 20))),
              Container(alignment: Alignment.centerRight, padding: const EdgeInsets.all(8), child: Text(result, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
              const SizedBox(height: 8),
              Expanded(
                child: GridView.builder(
                  itemCount: buttons.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 1.2),
                  itemBuilder: (context, index) {
                    final value = buttons[index];
                    return Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: ElevatedButton(onPressed: () => onButtonClick(value), child: Text(value, style: const TextStyle(fontSize: 18))),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// واجهة داخلية تعرض الملاحظات المخفية بملء الشاشة داخل صفحة الآلة
class HiddenNotesInline extends StatefulWidget {
  final NotesController notesController;
  final VoidCallback onUnhideAndReturnHome;

  const HiddenNotesInline({Key? key, required this.notesController, required this.onUnhideAndReturnHome}) : super(key: key);

  @override
  State<HiddenNotesInline> createState() => _HiddenNotesInlineState();
}

class _HiddenNotesInlineState extends State<HiddenNotesInline> {
  final ImagePicker _picker = ImagePicker();
  bool _uploading = false;

  // طلب إذن الوصول للمعرض (iOS/Android)
  Future<bool> requestGalleryPermission() async {
    try {
      // permission_handler يترجم Permission.photos إلى الإذن المناسب على الأنظمة المختلفة
      final status = await Permission.photos.request();

      // على أندرويد قد يكون Permission.photos غير كافٍ لبعض الإصدارات، نتحقق أيضاً من storage إذا لزم
      if (!status.isGranted) {
        // جرب طلب storage كبديل للأندرويد القديم
        final storageStatus = await Permission.storage.request();
        return storageStatus.isGranted;
      }
      return status.isGranted;
    } catch (_) {
      return false;
    }
  }

  Future<void> _pickAndUploadImage() async {
    try {
      // 1) اطلب إذن الوصول أولاً
      final granted = await requestGalleryPermission();
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يرجى منح إذن الوصول إلى الصور من إعدادات الجهاز')),
        );
        return;
      }

      // 2) اختر الصورة
      final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      setState(() => _uploading = true);

      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('المستخدم غير مسجل')));
        setState(() => _uploading = false);
        return;
      }

      final File originalFile = File(picked.path);

      // 3) إعداد مسارات التخزين
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String storagePath = 'hidden_images/$uid/$timestamp.jpg';
      final String thumbPath = 'hidden_images/$uid/${timestamp}_thumb.jpg';

      // 4) رفع الملف الأصلي إلى Firebase Storage
      final Reference origRef = FirebaseStorage.instance.ref().child(storagePath);
      final UploadTask origUpload = origRef.putFile(originalFile);
      final TaskSnapshot origSnapshot = await origUpload.whenComplete(() {});
      final String downloadUrl = await origSnapshot.ref.getDownloadURL();

      // 5) إنشاء مصغرة محلياً (thumbnail) باستخدام flutter_image_compress
      //    نضغط الصورة إلى عرض 300 بكسل تقريباً للحجم المصغر
      final tempDir = Directory.systemTemp;
      final String thumbLocalPath = '${tempDir.path}/${timestamp}_thumb.jpg';

      final compressedBytes = await FlutterImageCompress.compressWithFile(
        originalFile.path,
        minWidth: 300,
        quality: 70,
        rotate: 0,
      );

      String thumbnailUrl = '';
      if (compressedBytes != null && compressedBytes.isNotEmpty) {
        final File thumbFile = await File(thumbLocalPath).writeAsBytes(compressedBytes);

        // 6) رفع المصغرة إلى Firebase Storage
        final Reference thumbRef = FirebaseStorage.instance.ref().child(thumbPath);
        final UploadTask thumbUpload = thumbRef.putFile(thumbFile);
        final TaskSnapshot thumbSnapshot = await thumbUpload.whenComplete(() {});
        thumbnailUrl = await thumbSnapshot.ref.getDownloadURL();

        // احذف الملف المؤقت إن أردت
        try {
          if (await File(thumbLocalPath).exists()) {
            await File(thumbLocalPath).delete();
          }
        } catch (_) {}
      }

      // 7) معلومات الملف: الحجم والنوع
      final int size = await originalFile.length();
      final String? mimeType = lookupMimeType(originalFile.path) ?? 'image/jpeg';

      // 8) أنشئ مستند في Firestore مع الحقول المقترحة
      await FirebaseFirestore.instance.collection('notes').add({
        'userId': uid,
        'title': 'صورة مخفية',
        'body': downloadUrl,               // رابط الصورة الكامل
        'isImage': true,
        'isHidden': true,
        'storagePath': storagePath,
        'thumbnailPath': thumbPath,
        'mimeType': mimeType,
        'size': size,
        'thumbnailUrl': thumbnailUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'deleted': false,
        'encrypted': false,
      });

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم رفع الصورة والمصغرة وإخفاؤها بنجاح')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ أثناء الرفع: $e')));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hidden = widget.notesController.notes.where((n) => n.isHidden).toList();
      if (hidden.isEmpty) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Center(child: Text('لا توجد ملاحظات مخفية')),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.photo_library),
              label: _uploading
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('أضف صورة مخفية'),
              onPressed: _uploading ? null : _pickAndUploadImage,
            ),
          ],
        );
      }

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(child: Text('الملاحظات المخفية', style: Theme.of(context).textTheme.titleMedium)),
                ElevatedButton.icon(
                  icon: const Icon(Icons.photo_library),
                  label: _uploading ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('أضف صورة'),
                  onPressed: _uploading ? null : _pickAndUploadImage,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: hidden.length,
              itemBuilder: (context, index) {
                final Note note = hidden[index];
                final heroTag = 'note-${note.id}';

                // تحديد ما إذا كانت الملاحظة صورة: نتحقق من الحقل isImage أو وجود رابط في النص
                final bool isImage = (note is Note && (note.isImage == true)) || (note.text.isNotEmpty && note.text.startsWith('http'));

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Hero(
                    tag: heroTag,
                    flightShuttleBuilder: (flightContext, animation, flightDirection, fromContext, toContext) {
                      return ScaleTransition(
                        scale: animation.drive(Tween(begin: 1.0, end: 1.05).chain(CurveTween(curve: Curves.easeInOut))),
                        child: fromContext.widget,
                      );
                    },
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: Colors.blue.shade100, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Text(note.title.isNotEmpty ? note.title[0].toUpperCase() : 'N', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        title: Text(note.title.isEmpty ? '(بدون عنوان)' : note.title),
                        subtitle: isImage
                            ? Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: SizedBox(
                            height: 120,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                note.text,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image)),
                                loadingBuilder: (c, child, progress) {
                                  if (progress == null) return child;
                                  return const Center(child: CircularProgressIndicator());
                                },
                              ),
                            ),
                          ),
                        )
                            : Text(note.text.isEmpty ? '(فارغ)' : (note.text.length > 80 ? "${note.text.substring(0, 80)}..." : note.text)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility, color: Colors.green),
                              onPressed: () async {
                                final success = await widget.notesController.updateNote(note.id, title: note.title, body: note.text, isHidden: false);
                                if (!success) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خطأ أثناء الإظهار')));
                                  return;
                                }
                                // بعد فك الإخفاء: نغلق العرض الداخلي ثم نعيد المستخدم إلى الصفحة الرئيسية
                                widget.onUnhideAndReturnHome();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blueGrey),
                              onPressed: () {
                                Get.to(() => NoteEditorPage(noteId: note.id, initialTitle: note.title, initialText: note.text));
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          Get.to(() => NoteEditorPage(noteId: note.id, initialTitle: note.title, initialText: note.text));
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
