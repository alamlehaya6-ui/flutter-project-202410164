import 'package:flutter/material.dart';
import '../features/library/domain/models/book.dart';
import '../features/library/presentation/controllers/library_controller.dart';
import 'mock_book_repository.dart';

void main() => runApp(const MaterialApp(home: ControllerDemo()));

/// Minimal demonstration harness, not the team's final UI.
class ControllerDemo extends StatefulWidget {
  const ControllerDemo({super.key});
  @override
  State<ControllerDemo> createState() => _ControllerDemoState();
}

class _ControllerDemoState extends State<ControllerDemo> {
  final controller = LibraryController(MockBookRepository());
  final title = TextEditingController();
  final author = TextEditingController();
  Book? editing;
  @override
  void initState() {
    super.initState();
    controller.loadBooks();
  }
  @override
  void dispose() {
    controller.dispose();
    title.dispose();
    author.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Stage 2B — Logic Demo')),
    body: ListenableBuilder(listenable: controller, builder: (context, _) => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
        TextField(controller: author, decoration: const InputDecoration(labelText: 'Author')),
        ElevatedButton(onPressed: controller.isLoading ? null : () async {
          final book = editing;
          final ok = book == null ? await controller.addBook(title.text, author.text)
            : await controller.updateBook(book.id, title.text, author.text);
          if (!mounted || !ok) return;
          setState(() { editing = null; title.clear(); author.clear(); });
        }, child: Text(editing == null ? 'Add book' : 'Save changes')),
        TextField(onChanged: controller.searchBooks, decoration: const InputDecoration(labelText: 'Search')),
        if (controller.isLoading) const LinearProgressIndicator(),
        if (controller.error != null) Text(controller.error!),
        Expanded(child: ListView.builder(itemCount: controller.filteredBooks.length,
          itemBuilder: (context, index) {
            final book = controller.filteredBooks[index];
            return ListTile(title: Text(book.title), subtitle: Text(book.author),
              onTap: controller.isLoading ? null : () => setState(() {
                editing = book; title.text = book.title; author.text = book.author;
              }), trailing: IconButton(icon: const Icon(Icons.delete),
                onPressed: controller.isLoading ? null : () async {
                  final ok = await controller.deleteBook(book.id);
                  if (mounted && ok && editing?.id == book.id) {
                    setState(() { editing = null; title.clear(); author.clear(); });
                  }
                }));
          })),
      ]),
    )),
  );
}
