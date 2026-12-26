import '../../domain/models/book.dart';
import '../local/library_database.dart';

class BookMapper {
  const BookMapper._();

  static Map<String, Object?> toMap(
    Book book, {
    int? createdAt,
    int? updatedAt,
  }) {
    final map = <String, Object?>{
      LibraryDatabase.columnId: book.id,
      LibraryDatabase.columnTitle: book.title,
      LibraryDatabase.columnAuthor: book.author,
    };
    if (createdAt != null) {
      map[LibraryDatabase.columnCreatedAt] = createdAt;
    }
    if (updatedAt != null) {
      map[LibraryDatabase.columnUpdatedAt] = updatedAt;
    }
    return map;
  }

  static Map<String, Object?> toInsertMap(Book book, {required int timestamp}) {
    return toMap(book, createdAt: timestamp, updatedAt: timestamp);
  }

  static Map<String, Object?> toUpdateMap(Book book, {required int updatedAt}) {
    return <String, Object?>{
      LibraryDatabase.columnTitle: book.title,
      LibraryDatabase.columnAuthor: book.author,
      LibraryDatabase.columnUpdatedAt: updatedAt,
    };
  }

  static Book fromMap(Map<String, Object?> map) {
    final id = map[LibraryDatabase.columnId];
    final title = map[LibraryDatabase.columnTitle];
    final author = map[LibraryDatabase.columnAuthor];

    if (id is! String || title is! String || author is! String) {
      throw const FormatException('Invalid book row.');
    }

    return Book(id: id, title: title, author: author);
  }
}
