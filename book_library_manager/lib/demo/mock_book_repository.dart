import '../features/library/domain/models/book.dart';
import '../features/library/domain/repositories/book_repository.dart';

/// Temporary in-memory adapter for demonstrating Stage 2B only.
class MockBookRepository implements BookRepository {
  final List<Book> _books = [];
  @override
  Future<List<Book>> getBooks() async => List.of(_books);
  @override
  Future<void> addBook(Book book) async {
    if (_books.any((b) => b.id == book.id)) throw StateError('Duplicate ID');
    _books.add(book);
  }
  @override
  Future<void> updateBook(Book book) async {
    final index = _books.indexWhere((b) => b.id == book.id);
    if (index < 0) throw StateError('Missing book');
    _books[index] = book;
  }
  @override
  Future<void> deleteBook(String id) async {
    _books.removeWhere((b) => b.id == id);
  }
}
