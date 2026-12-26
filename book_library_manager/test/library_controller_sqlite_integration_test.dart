import 'dart:io';
import 'package:book_library_manager/features/library/data/local/library_database.dart';
import 'package:book_library_manager/features/library/data/repositories/sqlite_book_repository.dart';
import 'package:book_library_manager/features/library/presentation/controllers/library_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late LibraryDatabase database;
  late SqliteBookRepository repository;
  late LibraryController controller;

  setUp(() {
    database = LibraryDatabase.inMemory();
    repository = SqliteBookRepository(database);
    controller = LibraryController(repository);
  });

  tearDown(() async {
    controller.dispose();
    await repository.close();
  });

  test('loads empty database through LibraryController', () async {
    expect(await controller.loadBooks(), isTrue);
    expect(controller.books, isEmpty);
    expect(controller.error, isNull);
  });

  test('add, search, update, delete, and reload with SqliteBookRepository', () async {
    expect(await controller.addBook(' Clean Code ', ' Robert Martin '), isTrue);
    expect(await controller.addBook('Flutter Guide', 'Alice'), isTrue);
    expect(controller.books.length, 2);

    final id = controller.books.first.id;
    controller.searchBooks('ROBERT');
    expect(controller.filteredBooks.single.id, id);

    controller.searchBooks('guide');
    expect(controller.filteredBooks.single.author, 'Alice');

    controller.searchBooks('');
    expect(controller.filteredBooks.length, 2);

    expect(await controller.updateBook(id, 'Clean Architecture', 'Uncle Bob'), isTrue);
    expect(controller.books.first.id, id);
    expect(controller.books.first.title, 'Clean Architecture');

    expect(await controller.deleteBook(id), isTrue);
    expect(controller.books.single.title, 'Flutter Guide');

    expect(await controller.loadBooks(), isTrue);
    expect(controller.books.single.title, 'Flutter Guide');
  });

  test('retains books across controller and database reopen', () async {
    final dir = await Directory.systemTemp.createTemp('controller_sqlite_');
    final dbPath = p.join(dir.path, 'library.db');

    LibraryDatabase? db1;
    LibraryDatabase? db2;
    LibraryController? first;
    LibraryController? second;
    try {
      db1 = LibraryDatabase(databasePath: dbPath);
      first = LibraryController(SqliteBookRepository(db1));

      expect(await first.addBook('Dart Basics', 'Author One'), isTrue);
      final savedId = first.books.single.id;
      first.dispose();
      first = null;
      await db1.close();
      db1 = null;

      db2 = LibraryDatabase(databasePath: dbPath);
      second = LibraryController(SqliteBookRepository(db2));
      expect(await second.loadBooks(), isTrue);
      expect(second.books.single.id, savedId);
      expect(second.books.single.title, 'Dart Basics');
    } finally {
      first?.dispose();
      second?.dispose();
      await db1?.close();
      await db2?.close();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
  });

  test('surfaces storage failure in controller.error without losing loaded books', () async {
    final raw = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: LibraryDatabase.schemaVersion,
        singleInstance: false,
        onCreate: (db, _) => LibraryDatabase.createSchema(db),
      ),
    );
    final customDb = LibraryDatabase.fromDatabase(raw);
    final subject = LibraryController(SqliteBookRepository(customDb));
    addTearDown(subject.dispose);

    expect(await subject.addBook('Saved Book', 'Author'), isTrue);
    await customDb.close();

    expect(await subject.loadBooks(), isFalse);
    expect(subject.error, isNotNull);
    expect(subject.books.single.title, 'Saved Book');
  });
}
