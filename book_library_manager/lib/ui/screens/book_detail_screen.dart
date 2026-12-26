import 'package:flutter/material.dart';
import '../../features/library/domain/models/book.dart';
import '../../features/library/presentation/controllers/library_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/book_form_sheet.dart';
import '../widgets/delete_book_dialog.dart';

class BookDetailScreen extends StatelessWidget {
  final LibraryController controller;
  final Book initialBook;

  const BookDetailScreen({
    super.key,
    required this.controller,
    required this.initialBook,
  });

  Book _resolveBook() {
    for (final item in controller.books) {
      if (item.id == initialBook.id) {
        return item;
      }
    }
    return initialBook;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final book = _resolveBook();
        final busy = controller.isLoading;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Book Details'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (controller.error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      controller.error!,
                      style: const TextStyle(
                        color: AppTheme.errorRed,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppTheme.softPeach,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: AppTheme.primaryOrange,
                                size: 30,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.softPeach,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    size: 15,
                                    color: AppTheme.statusGreen,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'In Catalog',
                                    style: TextStyle(
                                      color: AppTheme.statusGreen,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          book.title,
                          style: const TextStyle(
                            color: AppTheme.deepCharcoal,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              size: 18,
                              color: AppTheme.statusBlue,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                book.author,
                                style: const TextStyle(
                                  color: AppTheme.deepCharcoal,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 18),
                          child: Divider(color: AppTheme.borderLight, height: 1),
                        ),
                        const Text(
                          'Catalog ID',
                          style: TextStyle(
                            color: AppTheme.mutedSlate,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.id,
                          style: const TextStyle(
                            color: AppTheme.deepCharcoal,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: busy
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.maybeOf(context);
                          final updated = await showBookFormSheet(
                            context,
                            controller: controller,
                            book: book,
                          );
                          if (updated) {
                            messenger?.showSnackBar(
                              const SnackBar(content: Text('Book updated')),
                            );
                          }
                        },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Book'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorRed,
                    side: const BorderSide(color: AppTheme.errorRed),
                  ),
                  onPressed: busy
                      ? null
                      : () async {
                          final navigator = Navigator.of(context);
                          final deleted = await confirmAndDeleteBook(
                            context,
                            controller: controller,
                            book: book,
                          );
                          if (deleted) {
                            navigator.pop();
                          }
                        },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete Book'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
