import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/notes_controller.dart';

class NoteEditorPage extends StatefulWidget {
  final String? noteId;
  final String? initialTitle;
  final String? initialText;

  const NoteEditorPage({
    super.key,
    this.noteId,
    this.initialTitle,
    this.initialText,
  });

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  final NotesController controller = Get.find<NotesController>();
  late final TextEditingController titleController;
  late final TextEditingController textController;
  int charCount = 0;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.initialTitle ?? "");
    textController = TextEditingController(text: widget.initialText ?? "");
    charCount = textController.text.length;
    textController.addListener(() {
      setState(() => charCount = textController.text.length);
    });
  }

  @override
  void dispose() {
    titleController.dispose();
    textController.removeListener(() {});
    textController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = titleController.text.trim();
    final text = textController.text.trim();

    // مثال: السماح بحفظ النص حتى لو كان العنوان فارغاً
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الملاحظة فارغة')));
      return;
    }

    try {
      if (widget.noteId == null) {
        await controller.addNote(title, text);
      } else {
        await controller.updateNote(widget.noteId!, title: title, body: text);

      }
      Get.back();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date = "${now.day} ${_monthName(now.month)}";
    final time = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";

    return Scaffold(
      appBar: AppBar(title: const Text("ملاحظة")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(hintText: "العنوان", border: InputBorder.none),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("📅 $date", style: const TextStyle(color: Colors.grey)),
                Text("🕒 $time", style: const TextStyle(color: Colors.grey)),
                Text("✍️ $charCount حرف", style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: textController,
                decoration: const InputDecoration(hintText: "اكتب ملاحظتك هنا...", border: InputBorder.none),
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _save,
              child: Text(widget.noteId == null ? "إضافة" : "حفظ التعديلات"),
            ),
          ],
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      "يناير","فبراير","مارس","أبريل","مايو","يونيو",
      "يوليو","أغسطس","سبتمبر","أكتوبر","نوفمبر","ديسمبر"
    ];
    return months[month - 1];
  }
}
