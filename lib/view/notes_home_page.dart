import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/notes_controller.dart';
import '../controller/theme_controller.dart';
import '../model/note_model.dart';
import '../view/note_editor_page.dart';
import '../view/calculator_page.dart';

class NotesHomePage extends StatelessWidget {
  final NotesController controller = Get.put(NotesController());
  final ThemeController themeController = Get.find<ThemeController>();

  NotesHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: themeController.appBarColorFor('home'),
        centerTitle: true,
        elevation: 0,
        title: Text('notes'.tr), // ✅ مفتاح من MyTranslations
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              final current = Get.locale;
              if (current?.languageCode == 'ar') {
                Get.updateLocale(const Locale('en', 'US'));
              } else {
                Get.updateLocale(const Locale('ar', 'SA'));
              }
            },
          ),
        ],
      ),

      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: themeController.appBarColorFor('home')),
                child: Center(
                  child: Text('settings'.tr,
                      style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(color: Colors.white)),
                ),
              ),

              // تبديل إلى العربية
              ListTile(
                leading: const Icon(Icons.language),
                title: Center(child: Text('arabic'.tr)),
                onTap: () {
                  Get.updateLocale(const Locale('ar', 'SA'));
                  Navigator.pop(context);
                },
              ),

              // تبديل إلى الإنجليزية
              ListTile(
                leading: const Icon(Icons.language),
                title: Center(child: Text('english'.tr)),
                onTap: () {
                  Get.updateLocale(const Locale('en', 'US'));
                  Navigator.pop(context);
                },
              ),

              const Divider(),

              ListTile(
                leading: const Icon(Icons.wb_sunny),
                title: Center(child: Text('light_mode'.tr)),
                onTap: () {
                  themeController.setLight();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.nights_stay),
                title: Center(child: Text('dark_mode'.tr)),
                onTap: () {
                  themeController.setDark();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: Center(child: Text('toggle_mode'.tr)),
                onTap: () {
                  themeController.toggle();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calculate),
                title: Center(child: Text('calculator'.tr)),
                onTap: () {
                  Navigator.pop(context);
                  Get.toNamed('/calculator');
                },
              ),

              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Text('app_version'.tr,
                    style: TextStyle(color: Colors.grey.shade600)),
              ),
            ],
          ),
        ),
      ),

      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Obx(() {
              return TextField(
                onChanged: (v) {
                  controller.searchQuery.value = v;
                },
                decoration: InputDecoration(
                  hintText: 'search_notes'.tr,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: controller.searchQuery.value.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      controller.searchQuery.value = '';
                    },
                  )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              );
            }),
          ),

          // قائمة الملاحظات المفلترة (مرئية فقط)
          Expanded(
            child: Obx(() {
              final visibleNotes = controller.filteredNotes.where((note) => !note.isHidden).toList();

              if (visibleNotes.isEmpty) {
                return Center(child: Text('no_notes'.tr));
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: visibleNotes.length,
                itemBuilder: (context, index) {
                  final Note note = visibleNotes[index];
                  final heroTag = 'note-${note.id}';

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Hero(
                      tag: heroTag,
                      flightShuttleBuilder: (flightContext, animation, flightDirection, fromContext, toContext) {
                        return ScaleTransition(
                          scale: animation.drive(Tween(begin: 1.0, end: 0.85).chain(CurveTween(curve: Curves.easeInOut))),
                          child: fromContext.widget,
                        );
                      },
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Get.to(() => NoteEditorPage(
                              noteId: note.id,
                              initialTitle: note.title,
                              initialText: note.text,
                            ));
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(color: Colors.blue.shade100, shape: BoxShape.circle),
                                  alignment: Alignment.center,
                                  child: Text(note.title.isNotEmpty ? note.title[0].toUpperCase() : 'N',
                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(note.title.isEmpty ? '(no_title)'.tr : note.title,
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 6),
                                      Text(
                                        note.text.isEmpty
                                            ? '(empty)'.tr
                                            : (note.text.length > 80 ? "${note.text.substring(0, 80)}..." : note.text),
                                        style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                                      onPressed: () => controller.deleteNote(note.id),
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.visibility_off, color: Colors.grey.shade700),
                                      onPressed: () async {
                                        final success = await controller.updateNote(
                                            note.id, title: note.title, body: note.text, isHidden: true);
                                        if (!success) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('hide_error'.tr)));
                                          return;
                                        }

                                        await showDialog(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (ctx) {
                                            return Center(
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 420),
                                                width: 220,
                                                height: 120,
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius: BorderRadius.circular(16),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black.withOpacity(0.25),
                                                      blurRadius: 20,
                                                      offset: const Offset(0, 8),
                                                    ),
                                                  ],
                                                ),
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    const Icon(Icons.check_circle, color: Colors.green, size: 36),
                                                    const SizedBox(height: 8),
                                                    Text('note_hidden'.tr,
                                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                                    const SizedBox(height: 6),
                                                    Text('goto_calculator'.tr,
                                                        style: TextStyle(color: Colors.grey.shade600)),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );

                                        Get.to(() => CalculatorPage(
                                            targetHeroTag: heroTag,
                                            heroLabel: note.title.isNotEmpty ? note.title[0].toUpperCase() : 'N'));
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Get.to(() => const NoteEditorPage());
        },
      ),
    );
  }
}
