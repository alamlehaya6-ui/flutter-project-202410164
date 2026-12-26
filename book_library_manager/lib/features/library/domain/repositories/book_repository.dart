import '../models/book.dart';

/// Proposed contract for book storage in the development stage.
/// The presentation layer should not depend on a storage implementation.
abstract class BookRepository {
  Future<List<Book>> getBooks();
  Future<void> addBook(Book book);
  Future<void> updateBook(Book book);
  Future<void> deleteBook(String id);
}
