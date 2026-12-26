import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../exceptions/book_repository_exception.dart';

class LibraryDatabase {
  static const String defaultDatabaseName = 'book_library.db';
  static const int schemaVersion = 1;
  static const String booksTable = 'books';
  static const String columnId = 'id';
  static const String columnTitle = 'title';
  static const String columnAuthor = 'author';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  final String? _databasePath;
  final DatabaseFactory? _factory;
  final bool _injected;

  Database? _database;
  Future<Database>? _opening;
  bool _closedInjected = false;

  LibraryDatabase({
    Database? database,
    String? databasePath,
    DatabaseFactory? factory,
  })  : assert(database == null || databasePath == null),
        _database = database,
        _databasePath = databasePath,
        _factory = factory,
        _injected = database != null;

  factory LibraryDatabase.inMemory({DatabaseFactory? factory}) {
    return LibraryDatabase(databasePath: inMemoryDatabasePath, factory: factory);
  }

  factory LibraryDatabase.fromDatabase(Database database) {
    return LibraryDatabase(database: database);
  }

  bool get isOpen => _database != null && _database!.isOpen;

  static Future<void> createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE $booksTable (
        $columnId TEXT PRIMARY KEY NOT NULL CHECK(length(trim($columnId)) > 0),
        $columnTitle TEXT NOT NULL CHECK(length(trim($columnTitle)) > 0),
        $columnAuthor TEXT NOT NULL CHECK(length(trim($columnAuthor)) > 0),
        $columnCreatedAt INTEGER NOT NULL,
        $columnUpdatedAt INTEGER NOT NULL
      )
    ''');
  }

  Future<Database> get database async {
    if (_injected) {
      if (_closedInjected || _database == null) {
        throw const BookStorageException('Database is closed.');
      }
      return _database!;
    }

    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    if (_opening != null) {
      return _opening!;
    }

    final future = _open();
    _opening = future;
    try {
      final db = await future;
      _database = db;
      return db;
    } finally {
      if (identical(_opening, future)) {
        _opening = null;
      }
    }
  }

  Future<Database> _open() async {
    try {
      final activeFactory = _factory ?? databaseFactory;
      final path = _databasePath ??
          p.join(await activeFactory.getDatabasesPath(), defaultDatabaseName);
      return await activeFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: schemaVersion,
          singleInstance: path != inMemoryDatabasePath,
          onCreate: (db, _) => createSchema(db),
          onUpgrade: (db, oldVersion, newVersion) async {},
        ),
      );
    } on BookRepositoryException {
      rethrow;
    } catch (e) {
      throw BookStorageException('Failed to open database.', cause: e);
    }
  }

  Future<void> close() async {
    final pending = _opening;
    _opening = null;
    if (pending != null) {
      try {
        final db = await pending;
        if (db.isOpen) await db.close();
      } catch (_) {}
    }

    final current = _database;
    _database = null;
    if (_injected) {
      _closedInjected = true;
    }
    if (current != null && current.isOpen) {
      try {
        await current.close();
      } catch (e) {
        throw BookStorageException('Failed to close database.', cause: e);
      }
    }
  }
}
