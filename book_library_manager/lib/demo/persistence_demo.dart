import 'dart:async';
import 'package:flutter/material.dart';
import '../features/library/data/local/library_database.dart';
import '../features/library/data/repositories/sqlite_book_repository.dart';
import '../features/library/domain/models/book.dart';
import '../features/library/presentation/controllers/library_controller.dart';
import '../ui/platform/default_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(home: PersistenceDemo()));
}

class PersistenceDemo extends StatefulWidget {
  final LibraryDatabase? database;
  const PersistenceDemo({super.key, this.database});

  @override
  State<PersistenceDemo> createState() => _PersistenceDemoState();
}

class _PersistenceDemoState extends State<PersistenceDemo> {
  Future<void> Function()? _cleanup;
  late final LibraryController controller;
  final title = TextEditingController();
  final author = TextEditingController();
  Book? editing;

  @override
  void initState() {
    super.initState();
    if (widget.database != null) {
      controller = LibraryController(SqliteBookRepository(widget.database));
    } else {
      final (repo, cleanup) = createDefaultRepository();
      _cleanup = cleanup;
      controller = LibraryController(repo);
    }
    controller.loadBooks();
  }

  @override
  void dispose() {
    controller.dispose();
    title.dispose();
    author.dispose();
    final cleanup = _cleanup;
    if (cleanup != null) {
      unawaited(cleanup());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Stage 2C — Persistence Demo'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: controller.loadBooks,
            ),
          ],
        ),
        body: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: author,
                  decoration: const InputDecoration(labelText: 'Author'),
                ),
                ElevatedButton(
                  onPressed: controller.isLoading
                      ? null
                      : () async {
                          final book = editing;
                          final ok = book == null
                              ? await controller.addBook(
                                  title.text,
                                  author.text,
                                )
                              : await controller.updateBook(
                                  book.id,
                                  title.text,
                                  author.text,
                                );
                          if (!mounted || !ok) return;
                          setState(() {
                            editing = null;
                            title.clear();
                            author.clear();
                          });
                        },
                  child: Text(editing == null ? 'Add book' : 'Save changes'),
                ),
                TextField(
                  onChanged: controller.searchBooks,
                  decoration: const InputDecoration(labelText: 'Search'),
                ),
                if (controller.isLoading) const LinearProgressIndicator(),
                if (controller.error != null) Text(controller.error!),
                Expanded(
                  child: ListView.builder(
                    itemCount: controller.filteredBooks.length,
                    itemBuilder: (context, index) {
                      final book = controller.filteredBooks[index];
                      return ListTile(
                        title: Text(book.title),
                        subtitle: Text(book.author),
                        onTap: controller.isLoading
                            ? null
                            : () => setState(() {
                                  editing = book;
                                  title.text = book.title;
                                  author.text = book.author;
                                }),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: controller.isLoading
                              ? null
                              : () async {
                                  final ok =
                                      await controller.deleteBook(book.id);
                                  if (mounted &&
                                      ok &&
                                      editing?.id == book.id) {
                                    setState(() {
                                      editing = null;
                                      title.clear();
                                      author.clear();
                                    });
                                  }
                                },
                        ),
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
