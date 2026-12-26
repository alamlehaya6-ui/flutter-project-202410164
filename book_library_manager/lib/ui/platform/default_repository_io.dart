import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../features/library/data/local/library_database.dart';
import '../../features/library/data/repositories/sqlite_book_repository.dart';
import '../../features/library/domain/repositories/book_repository.dart';

(BookRepository, Future<void> Function()?) createDefaultRepository() {
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final database = LibraryDatabase();
  return (SqliteBookRepository(database), database.close);
}
