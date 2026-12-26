import 'package:sqflite/sqflite.dart';
import '../../domain/models/book.dart';
import '../../domain/repositories/book_repository.dart';
import '../exceptions/book_repository_exception.dart';
import '../local/library_database.dart';
import '../mappers/book_mapper.dart';

export '../exceptions/book_repository_exception.dart';

class SqliteBookRepository implements BookRepository {
  final LibraryDatabase _database;

  SqliteBookRepository([LibraryDatabase? database])
      : _database = database ?? LibraryDatabase();

  LibraryDatabase get database => _database;

  @override
  Future<List<Book>> getBooks() async {
    try {
      final db = await _database.database;
      final rows = await db.query(
        LibraryDatabase.booksTable,
        columns: const [
          LibraryDatabase.columnId,
          LibraryDatabase.columnTitle,
          LibraryDatabase.columnAuthor,
        ],
        orderBy:
            '${LibraryDatabase.columnCreatedAt} ASC, rowid ASC, ${LibraryDatabase.columnId} ASC',
      );
      return List.unmodifiable(rows.map(BookMapper.fromMap));
    } on BookRepositoryException {
      rethrow;
    } on FormatException catch (e) {
      throw BookStorageException('Invalid book data in storage.', cause: e);
    } on DatabaseException catch (e) {
      throw BookStorageException('Failed to load books.', cause: e);
    } catch (e) {
      throw BookStorageException('Could not load books.', cause: e);
    }
  }

  @override
  Future<void> addBook(Book book) async {
    final valid = _validateBook(book);
    try {
      final db = await _database.database;
      final now = DateTime.now().microsecondsSinceEpoch;

      await db.transaction((txn) async {
        final existing = await txn.query(
          LibraryDatabase.booksTable,
          columns: const [LibraryDatabase.columnId],
          where: '${LibraryDatabase.columnId} = ?',
          whereArgs: [valid.id],
          limit: 1,
        );
        if (existing.isNotEmpty) {
          throw DuplicateBookException(valid.id);
        }
        await txn.insert(
          LibraryDatabase.booksTable,
          BookMapper.toInsertMap(valid, timestamp: now),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      });
    } on BookRepositoryException {
      rethrow;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicateBookException(valid.id);
      }
      throw BookStorageException('Failed to add book.', cause: e);
    } catch (e) {
      throw BookStorageException('Could not add book.', cause: e);
    }
  }

  @override
  Future<void> updateBook(Book book) async {
    final valid = _validateBook(book);
    try {
      final db = await _database.database;
      final now = DateTime.now().microsecondsSinceEpoch;
      final count = await db.update(
        LibraryDatabase.booksTable,
        BookMapper.toUpdateMap(valid, updatedAt: now),
        where: '${LibraryDatabase.columnId} = ?',
        whereArgs: [valid.id],
      );
      if (count == 0) {
        throw BookNotFoundException(valid.id);
      }
    } on BookRepositoryException {
      rethrow;
    } on DatabaseException catch (e) {
      throw BookStorageException('Failed to update book.', cause: e);
    } catch (e) {
      throw BookStorageException('Could not update book.', cause: e);
    }
  }

  @override
  Future<void> deleteBook(String id) async {
    final cleanId = _validateId(id);
    try {
      final db = await _database.database;
      final count = await db.delete(
        LibraryDatabase.booksTable,
        where: '${LibraryDatabase.columnId} = ?',
        whereArgs: [cleanId],
      );
      if (count == 0) {
        throw BookNotFoundException(cleanId);
      }
    } on BookRepositoryException {
      rethrow;
    } on DatabaseException catch (e) {
      throw BookStorageException('Failed to delete book.', cause: e);
    } catch (e) {
      throw BookStorageException('Could not delete book.', cause: e);
    }
  }

  Future<void> close() => _database.close();

  Book _validateBook(Book book) {
    final id = _validateId(book.id);
    final title = book.title.trim();
    final author = book.author.trim();
    if (title.isEmpty || author.isEmpty) {
      throw const BookValidationException('Title and author are required.');
    }
    return Book(id: id, title: title, author: author);
  }

  String _validateId(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) {
      throw const BookValidationException('Book ID is required.');
    }
    return trimmed;
  }
}
