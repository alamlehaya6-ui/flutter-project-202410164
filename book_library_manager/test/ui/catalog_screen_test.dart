import 'package:book_library_manager/demo/mock_book_repository.dart';
import 'package:book_library_manager/features/library/domain/models/book.dart';
import 'package:book_library_manager/features/library/presentation/controllers/library_controller.dart';
import 'package:book_library_manager/ui/screens/catalog_screen.dart';
import 'package:book_library_manager/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FailingMockRepository extends MockBookRepository {
  bool failOnLoad = false;

  @override
  Future<List<Book>> getBooks() async {
    if (failOnLoad) {
      throw StateError('Database unavailable');
    }
    return super.getBooks();
  }
}

Widget _buildTestApp(LibraryController controller) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: CatalogScreen(controller: controller),
  );
}

void main() {
  testWidgets('initial load renders books from controller.filteredBooks', (tester) async {
    final repo = MockBookRepository();
    await repo.addBook(
      const Book(id: 'b1', title: 'Clean Code', author: 'Robert Martin'),
    );
    await repo.addBook(
      const Book(id: 'b2', title: 'Flutter in Action', author: 'Eric Windmill'),
    );
    final controller = LibraryController(repo);
    addTearDown(controller.dispose);

    await tester.pumpWidget(_buildTestApp(controller));
    await tester.pumpAndSettle();

    expect(find.text('Explore Catalog'), findsOneWidget);
    expect(find.text('2 Books in Library'), findsOneWidget);
    expect(find.text('Clean Code'), findsOneWidget);
    expect(find.text('Robert Martin'), findsOneWidget);
    expect(find.text('Flutter in Action'), findsOneWidget);
    expect(find.text('Eric Windmill'), findsOneWidget);
  });

  testWidgets('typing in search bar filters displayed books and handles empty matches', (tester) async {
    final repo = MockBookRepository();
    await repo.addBook(
      const Book(id: '1', title: 'Effective Dart', author: 'Dart Team'),
    );
    await repo.addBook(
      const Book(id: '2', title: 'Design Patterns', author: 'Erich Gamma'),
    );
    final controller = LibraryController(repo);
    addTearDown(controller.dispose);

    await tester.pumpWidget(_buildTestApp(controller));
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'gamma');
    await tester.pumpAndSettle();

    expect(find.text('Design Patterns'), findsOneWidget);
    expect(find.text('Effective Dart'), findsNothing);

    await tester.enterText(searchField, 'nonexistent');
    await tester.pumpAndSettle();

    expect(find.text('No matching search results'), findsOneWidget);

    await tester.tap(find.text('Clear Search'));
    await tester.pumpAndSettle();

    expect(find.text('Effective Dart'), findsOneWidget);
    expect(find.text('Design Patterns'), findsOneWidget);
  });

  testWidgets('adding a book updates list while blank input is rejected', (tester) async {
    final repo = MockBookRepository();
    final controller = LibraryController(repo);
    addTearDown(controller.dispose);

    await tester.pumpWidget(_buildTestApp(controller));
    await tester.pumpAndSettle();

    expect(find.text('No books in library yet'), findsOneWidget);

    await tester.tap(find.text('Add Book'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Book'));
    await tester.pumpAndSettle();

    expect(find.text('Title is required'), findsOneWidget);
    expect(find.text('Author is required'), findsOneWidget);
    expect(controller.books, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Book Title'),
      'Refactoring',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Author Name'),
      'Martin Fowler',
    );
    await tester.tap(find.text('Save Book'));
    await tester.pumpAndSettle();

    expect(find.text('Refactoring'), findsOneWidget);
    expect(find.text('Martin Fowler'), findsOneWidget);
    expect(find.text('1 Book in Library'), findsOneWidget);
  });

  testWidgets('editing and deleting a book updates UI and detail screen', (tester) async {
    final repo = MockBookRepository();
    await repo.addBook(
      const Book(id: 'book-42', title: 'Draft Title', author: 'Draft Author'),
    );
    final controller = LibraryController(repo);
    addTearDown(controller.dispose);

    await tester.pumpWidget(_buildTestApp(controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Draft Title'));
    await tester.pumpAndSettle();

    expect(find.text('Book Details'), findsOneWidget);
    expect(find.text('book-42'), findsOneWidget);

    await tester.tap(find.text('Edit Book'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Book Title'),
      'Final Title',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Author Name'),
      'Final Author',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Final Title'), findsOneWidget);
    expect(find.text('Final Author'), findsOneWidget);

    await tester.tap(find.text('Delete Book'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Book'), findsWidgets);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Explore Catalog'), findsOneWidget);
    expect(find.text('No books in library yet'), findsOneWidget);
    expect(find.text('Deleted "Final Title"'), findsOneWidget);
  });

  testWidgets('displays error banner when repository throws and recovers on retry', (tester) async {
    final repo = FailingMockRepository();
    await repo.addBook(
      const Book(id: '1', title: 'Resilient Book', author: 'Author'),
    );
    repo.failOnLoad = true;
    final controller = LibraryController(repo);
    addTearDown(controller.dispose);

    await tester.pumpWidget(_buildTestApp(controller));
    await tester.pumpAndSettle();

    expect(
      find.text('Library operation failed. Please retry or reload.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);

    repo.failOnLoad = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(
      find.text('Library operation failed. Please retry or reload.'),
      findsNothing,
    );
    expect(find.text('Resilient Book'), findsOneWidget);
  });
}
