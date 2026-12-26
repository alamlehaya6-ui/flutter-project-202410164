import 'package:flutter/foundation.dart';
import '../../domain/models/book.dart';
import '../../domain/repositories/book_repository.dart';

class LibraryController extends ChangeNotifier {
  LibraryController(this._repository);
  final BookRepository _repository;
  List<Book> _books = [];
  bool _loading = false;
  String? _error;
  String _query = '';
  int _sequence = 0;
  bool _disposed = false;

  List<Book> get books => List.unmodifiable(_books);
  bool get isLoading => _loading;
  String? get error => _error;
  List<Book> get filteredBooks => List.unmodifiable(_books.where((book) =>
      book.title.toLowerCase().contains(_query) ||
      book.author.toLowerCase().contains(_query)));

  void searchBooks(String query) {
    _query = query.trim().toLowerCase();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (_loading || _disposed) return false;
    _loading = true;
    _error = null;
    _notify();
    try {
      await action();
      return true;
    } on ArgumentError catch (e) {
      _error = e.message.toString();
      return false;
    } catch (_) {
      _error = 'Library operation failed. Please retry or reload.';
      return false;
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> _reload() async {
    _books = List.of(await _repository.getBooks());
  }

  Future<bool> loadBooks() => _run(_reload);

  void _validate(String title, String author) {
    if (title.trim().isEmpty || author.trim().isEmpty) {
      throw ArgumentError('Title and author are required.');
    }
  }

  Future<bool> addBook(String title, String author) => _run(() async {
    _validate(title, author);
    final id = '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';
    await _repository.addBook(Book(id: id, title: title.trim(), author: author.trim()));
    await _reload();
  });

  Future<bool> updateBook(String id, String title, String author) => _run(() async {
    _validate(title, author);
    if (!_books.any((book) => book.id == id)) throw ArgumentError('Book not found.');
    await _repository.updateBook(Book(id: id, title: title.trim(), author: author.trim()));
    await _reload();
  });

  Future<bool> deleteBook(String id) => _run(() async {
    if (!_books.any((book) => book.id == id)) throw ArgumentError('Book not found.');
    await _repository.deleteBook(id);
    await _reload();
  });

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
