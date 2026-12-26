import 'dart:io';
import 'package:book_library_manager/features/library/data/local/library_database.dart';
import 'package:book_library_manager/features/library/data/mappers/book_mapper.dart';
import 'package:book_library_manager/features/library/data/repositories/sqlite_book_repository.dart';
import 'package:book_library_manager/features/library/domain/models/book.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

List<(String, String, String)> _records(Iterable<Book> books) {
  return books.map((b) => (b.id, b.title, b.author)).toList();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('BookMapper', () {
    test('converts Book to map and back', () {
      const book = Book(id: '101', title: 'Clean Code', author: 'Robert Martin');
      final map = BookMapper.toMap(book, createdAt: 100, updatedAt: 200);

      expect(map['id'], '101');
      expect(map['title'], 'Clean Code');
      expect(map['author'], 'Robert Martin');
      expect(map['created_at'], 100);
      expect(map['updated_at'], 200);

      final restored = BookMapper.fromMap(map);
      expect(restored.id, book.id);
      expect(restored.title, book.title);
      expect(restored.author, book.author);
    });

    test('builds insert and update maps properly', () {
      const book = Book(id: '1', title: 'Dart', author: 'Author');
      final insertMap = BookMapper.toInsertMap(book, timestamp: 500);
      expect(insertMap, {
        'id': '1',
        'title': 'Dart',
        'author': 'Author',
        'created_at': 500,
        'updated_at': 500,
      });

      final updateMap = BookMapper.toUpdateMap(book, updatedAt: 900);
      expect(updateMap, {
        'title': 'Dart',
        'author': 'Author',
        'updated_at': 900,
      });
    });

    test('throws FormatException on invalid row data', () {
      expect(
        () => BookMapper.fromMap({'id': '1', 'title': null, 'author': 'A'}),
        throwsFormatException,
      );
      expect(
        () => BookMapper.fromMap({'id': 1, 'title': 'T', 'author': 'A'}),
        throwsFormatException,
      );
    });
  });

  group('SqliteBookRepository CRUD', () {
    late LibraryDatabase database;
    late SqliteBookRepository repository;

    setUp(() {
      database = LibraryDatabase.inMemory();
      repository = SqliteBookRepository(database);
    });

    tearDown(() async {
      await repository.close();
    });

    test('returns empty list when database has no books', () async {
      final books = await repository.getBooks();
      expect(books, isEmpty);
    });

    test('adds books with trimmed values in deterministic order', () async {
      await repository.addBook(
        const Book(id: 'z', title: ' Refactoring ', author: ' Martin Fowler '),
      );
      await repository.addBook(
        const Book(id: 'a', title: 'Effective Dart', author: 'Dart Team'),
      );
      await repository.addBook(
        const Book(id: 'm', title: 'Flutter', author: 'Bob'),
      );

      final books = await repository.getBooks();
      expect(_records(books), [
        ('z', 'Refactoring', 'Martin Fowler'),
        ('a', 'Effective Dart', 'Dart Team'),
        ('m', 'Flutter', 'Bob'),
      ]);
    });

    test('updates book details while keeping ID and list order', () async {
      await repository.addBook(
        const Book(id: 'b1', title: 'Old One', author: 'Author 1'),
      );
      await repository.addBook(
        const Book(id: 'b2', title: 'Old Two', author: 'Author 2'),
      );

      await repository.updateBook(
        const Book(id: ' b1 ', title: ' New One ', author: ' Updated Author '),
      );

      final books = await repository.getBooks();
      expect(_records(books), [
        ('b1', 'New One', 'Updated Author'),
        ('b2', 'Old Two', 'Author 2'),
      ]);
    });

    test('deletes only the selected book', () async {
      await repository.addBook(
        const Book(id: '1', title: 'First', author: 'Author 1'),
      );
      await repository.addBook(
        const Book(id: '2', title: 'Second', author: 'Author 2'),
      );

      await repository.deleteBook('1');
      final books = await repository.getBooks();
      expect(_records(books), [('2', 'Second', 'Author 2')]);
    });
  });

  group('Persistence and edge cases', () {
    test('data persists after closing and reopening database file', () async {
      final dir = await Directory.systemTemp.createTemp('library_db_test_');
      final path = p.join(dir.path, 'books.db');

      LibraryDatabase? firstDb;
      LibraryDatabase? secondDb;
      try {
        firstDb = LibraryDatabase(databasePath: path);
        final firstRepo = SqliteBookRepository(firstDb);

        await firstRepo.addBook(
          const Book(id: '1', title: 'Book A', author: 'Author A'),
        );
        await firstRepo.addBook(
          const Book(id: '2', title: 'Book B', author: 'Author B'),
        );
        await firstRepo.updateBook(
          const Book(id: '1', title: 'Book A Revised', author: 'Author A'),
        );
        await firstRepo.deleteBook('2');
        await firstRepo.close();

        secondDb = LibraryDatabase(databasePath: path);
        final secondRepo = SqliteBookRepository(secondDb);
        final books = await secondRepo.getBooks();

        expect(_records(books), [('1', 'Book A Revised', 'Author A')]);
        await secondRepo.close();
      } finally {
        await firstDb?.close();
        await secondDb?.close();
        if (await dir.exists()) {
          await dir.delete(recursive: true);
        }
      }
    });

    test('rejects duplicate IDs without overwriting existing data', () async {
      final repo = SqliteBookRepository(LibraryDatabase.inMemory());
      addTearDown(repo.close);

      const original = Book(id: 'd1', title: 'Original', author: 'Alice');
      await repo.addBook(original);

      await expectLater(
        repo.addBook(original),
        throwsA(isA<DuplicateBookException>()),
      );
      await expectLater(
        repo.addBook(const Book(id: 'd1', title: 'Changed', author: 'Bob')),
        throwsA(isA<DuplicateBookException>()),
      );

      final books = await repo.getBooks();
      expect(_records(books), [('d1', 'Original', 'Alice')]);
    });

    test('throws BookNotFoundException when updating or deleting missing ID', () async {
      final repo = SqliteBookRepository(LibraryDatabase.inMemory());
      addTearDown(repo.close);

      await expectLater(
        repo.updateBook(const Book(id: 'none', title: 'Title', author: 'Author')),
        throwsA(isA<BookNotFoundException>()),
      );
      await expectLater(
        repo.deleteBook('none'),
        throwsA(isA<BookNotFoundException>()),
      );
    });

    test('rejects blank input and enforces SQLite CHECK constraints', () async {
      final database = LibraryDatabase.inMemory();
      final repo = SqliteBookRepository(database);
      addTearDown(repo.close);

      await expectLater(
        repo.addBook(const Book(id: ' ', title: 'Title', author: 'Author')),
        throwsA(isA<BookValidationException>()),
      );
      await expectLater(
        repo.addBook(const Book(id: '1', title: ' ', author: 'Author')),
        throwsA(isA<BookValidationException>()),
      );
      await expectLater(
        repo.updateBook(const Book(id: '1', title: 'Title', author: '')),
        throwsA(isA<BookValidationException>()),
      );
      await expectLater(
        repo.deleteBook(' '),
        throwsA(isA<BookValidationException>()),
      );

      final raw = await database.database;
      await expectLater(
        raw.insert(LibraryDatabase.booksTable, {
          'id': '1',
          'title': '  ',
          'author': 'Author',
          'created_at': 1,
          'updated_at': 1,
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('wraps low-level SQLite failures in BookStorageException', () async {
      final raw = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(singleInstance: false),
      );
      final repo = SqliteBookRepository(LibraryDatabase.fromDatabase(raw));

      await expectLater(
        repo.getBooks(),
        throwsA(isA<BookStorageException>()),
      );
      await repo.close();
      await expectLater(
        repo.getBooks(),
        throwsA(isA<BookStorageException>()),
      );
    });
  });
}
