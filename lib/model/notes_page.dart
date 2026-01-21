import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/notes_controller.dart';
import '../model/note_model.dart';
import '../view/note_editor_page.dart'; // ✅ اسم الملف كله small

class NotesPage extends StatelessWidget {
  final NotesController controller = Get.put(NotesController());

  NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('notes'.tr)), // ✅ مترجم
      body: Obx(() {
        if (controller.notes.isEmpty) {
          return Center(child: Text('no_notes'.tr)); // ✅ مترجم
        }
        return ListView.builder(
          itemCount: controller.notes.length,
          itemBuilder: (context, index) {
            final Note note = controller.notes[index];
            return ListTile(
              title: Text(note.title),
              subtitle: Text(
                note.text.length > 15 ? "${note.text.substring(0, 15)}..." : note.text,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => controller.deleteNote(note.id),
              ),
              onTap: () {
                // ✅ افتح صفحة التعديل مباشرة بدل /noteDetail
                Get.to(() => NoteEditorPage(
                  noteId: note.id,
                  initialTitle: note.title,
                  initialText: note.text,
                ));

              },
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Get.to(() => const NoteEditorPage()); // ✅ يفتح صفحة كاملة لإضافة الملاحظة
        },
      ),
    );
  }
}
