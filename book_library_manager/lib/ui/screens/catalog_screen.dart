import 'package:flutter/material.dart';
import '../../features/library/domain/models/book.dart';
import '../../features/library/domain/repositories/book_repository.dart';
import '../../features/library/presentation/controllers/library_controller.dart';
import '../platform/default_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/book_card.dart';
import '../widgets/book_form_sheet.dart';
import '../widgets/delete_book_dialog.dart';
import 'book_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  final LibraryController? controller;
  final BookRepository? repository;
  final bool disposeController;

  const CatalogScreen({
    super.key,
    this.controller,
    this.repository,
    this.disposeController = false,
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final LibraryController _controller;
  late final bool _ownsController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = widget.disposeController;
    } else {
      _controller = LibraryController(
        widget.repository ?? createDefaultRepository().$1,
      );
      _ownsController = true;
    }
    _controller.loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    _controller.searchBooks('');
    setState(() {});
  }

  Future<void> _handleAddBook() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final added = await showBookFormSheet(
      context,
      controller: _controller,
    );
    if (added) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Book added to library')),
      );
    }
  }

  Future<void> _handleEditBook(Book book) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final updated = await showBookFormSheet(
      context,
      controller: _controller,
      book: book,
    );
    if (updated) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Book updated')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final busy = _controller.isLoading;
        final totalCount = _controller.books.length;
        final visibleBooks = _controller.filteredBooks;
        final hasQuery = _searchController.text.trim().isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Explore Catalog'),
            actions: [
              IconButton(
                tooltip: 'Refresh catalog',
                onPressed: busy ? null : _controller.loadBooks,
                icon: const Icon(Icons.refresh, color: AppTheme.primaryOrange),
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: busy ? null : _handleAddBook,
            icon: const Icon(Icons.add),
            label: const Text(
              'Add Book',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (busy)
                const LinearProgressIndicator(
                  color: AppTheme.primaryOrange,
                  backgroundColor: AppTheme.softPeach,
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.softPeach,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.pureWhite,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.collections_bookmark_outlined,
                          color: AppTheme.primaryOrange,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '$totalCount ${totalCount == 1 ? 'Book' : 'Books'} in Library',
                          style: const TextStyle(
                            color: AppTheme.deepCharcoal,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.pureWhite,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          hasQuery
                              ? '${visibleBooks.length} matched'
                              : 'Active',
                          style: TextStyle(
                            color: hasQuery
                                ? AppTheme.statusBlue
                                : AppTheme.statusGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {});
                    _controller.searchBooks(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by title or author...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppTheme.primaryOrange,
                    ),
                    suffixIcon: hasQuery
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: _clearSearch,
                            icon: const Icon(
                              Icons.close,
                              color: AppTheme.deepCharcoal,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
              if (_controller.error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.errorTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppTheme.errorRed,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _controller.error!,
                            style: const TextStyle(
                              color: AppTheme.errorRed,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: busy ? null : _controller.loadBooks,
                          child: const Text(
                            'Retry',
                            style: TextStyle(
                              color: AppTheme.primaryOrange,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: _buildListArea(
                  busy: busy,
                  totalCount: totalCount,
                  visibleBooks: visibleBooks,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildListArea({
    required bool busy,
    required int totalCount,
    required List<Book> visibleBooks,
  }) {
    if (busy && totalCount == 0) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryOrange),
      );
    }

    if (visibleBooks.isEmpty) {
      final emptyLibrary = totalCount == 0;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.softPeach,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  emptyLibrary
                      ? Icons.library_books_outlined
                      : Icons.search_off_rounded,
                  size: 36,
                  color: AppTheme.primaryOrange,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                emptyLibrary
                    ? 'No books in library yet'
                    : 'No matching search results',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.deepCharcoal,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                emptyLibrary
                    ? 'Tap Add Book below to build your personal catalog.'
                    : 'Try searching with a different title or author keyword.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.mutedSlate,
                  fontSize: 14,
                ),
              ),
              if (!emptyLibrary) ...[
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: _clearSearch,
                  child: const Text('Clear Search'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
      itemCount: visibleBooks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final book = visibleBooks[index];
        return BookCard(
          book: book,
          isBusy: busy,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BookDetailScreen(
                  controller: _controller,
                  initialBook: book,
                ),
              ),
            );
          },
          onEdit: () => _handleEditBook(book),
          onDelete: () => confirmAndDeleteBook(
            context,
            controller: _controller,
            book: book,
          ),
        );
      },
    );
  }
}
