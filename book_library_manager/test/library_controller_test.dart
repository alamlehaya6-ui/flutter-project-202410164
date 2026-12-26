import 'package:flutter_test/flutter_test.dart';
import 'package:book_library_manager/demo/mock_book_repository.dart';
import 'package:book_library_manager/features/library/domain/models/book.dart';
import 'package:book_library_manager/features/library/presentation/controllers/library_controller.dart';

class FailingRepository extends MockBookRepository {
  bool fail = false;
  @override
  Future<List<Book>> getBooks() async {
    if (fail) throw StateError('Unavailable');
    return super.getBooks();
  }
}

void main() {
  late LibraryController controller;
  setUp(() => controller = LibraryController(MockBookRepository()));
  tearDown(() => controller.dispose());
  test('load empty library', () async {
    expect(await controller.loadBooks(), isTrue);
    expect(controller.books, isEmpty);
  });
  test('add, trim, update and delete with stable ID', () async {
    expect(await controller.addBook(' Dart ', ' Author '), isTrue);
    final book = controller.books.single;
    expect(book.title, 'Dart');
    expect(book.author, 'Author');
    expect(await controller.updateBook(book.id, 'Flutter', 'Author'), isTrue);
    expect(controller.books.single.id, book.id);
    expect(controller.books.single.title, 'Flutter');
    expect(await controller.deleteBook(book.id), isTrue);
    expect(controller.books, isEmpty);
  });
  test('reject blank input and unknown ID', () async {
    expect(await controller.addBook(' ', 'Author'), isFalse);
    expect(controller.error, isNotNull);
    expect(await controller.updateBook('missing', 'Title', 'Author'), isFalse);
    expect(await controller.deleteBook('missing'), isFalse);
    expect(controller.books, isEmpty);
  });
  test('search by title and author, case insensitive', () async {
    await controller.addBook('Dart', 'Alice');
    await controller.addBook('Flutter', 'Bob');
    controller.searchBooks(' ALICE ');
    expect(controller.filteredBooks.single.title, 'Dart');
    controller.searchBooks('flutter');
    expect(controller.filteredBooks.single.author, 'Bob');
    controller.searchBooks('');
    expect(controller.filteredBooks.length, 2);
  });
  test('notifies loading and completion; rejects overlapping operations', () async {
    final states = <bool>[];
    controller.addListener(() => states.add(controller.isLoading));
    final first = controller.addBook('One', 'Author');
    expect(await controller.addBook('Two', 'Author'), isFalse);
    expect(await first, isTrue);
    expect(states, [true, false]);
    expect(controller.books.length, 1);
  });
  test('failed reload preserves existing books and supports retry', () async {
    final repo = FailingRepository();
    final subject = LibraryController(repo);
    addTearDown(subject.dispose);
    await subject.addBook('One', 'Author');
    repo.fail = true;
    expect(await subject.loadBooks(), isFalse);
    expect(subject.books.single.title, 'One');
    expect(subject.error, isNotNull);
    repo.fail = false;
    expect(await subject.loadBooks(), isTrue);
    expect(subject.error, isNull);
  });
}
