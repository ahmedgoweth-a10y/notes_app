import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/notes_controller.dart';
import '../model/note_model.dart';
import '../view/note_editor_page.dart'; // ✅ الصفحة الجديدة

class NotesPage extends StatelessWidget {
  final NotesController controller = Get.put(NotesController());

  NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ملاحظاتي")),
      body: Obx(() {
        if (controller.notes.isEmpty) {
          return const Center(child: Text("لا توجد ملاحظات بعد"));
        }
        return ListView.builder(
          itemCount: controller.notes.length,
          itemBuilder: (context, index) {
            final note = controller.notes[index];
            return ListTile(
              title: Text(note.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.text.length > 15
                        ? note.text.substring(0, 15) + "..."
                        : note.text,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "تم الإنشاء: ${note.createdAt}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => controller.deleteNote(note.id),
              ),
              onTap: () {
                // ✅ فتح صفحة التعديل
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
          // ✅ فتح صفحة الإضافة
          Get.to(() => const NoteEditorPage());
        },
      ),
    );
  }
}
