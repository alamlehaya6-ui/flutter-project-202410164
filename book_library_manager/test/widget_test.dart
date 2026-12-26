import 'package:flutter_test/flutter_test.dart';
import 'package:book_library_manager/app.dart';
import 'package:book_library_manager/features/library/domain/models/book.dart';

void main() {
  testWidgets('Library starts with its empty state', (tester) async {
    await tester.pumpWidget(const BookLibraryApp());
    expect(find.text('Book Library Manager'), findsOneWidget);
    expect(find.text('No books yet'), findsOneWidget);
  });

  test('Book model stores its initial fields', () {
    const book = Book(id: '1', title: 'Dart Basics', author: 'Example Author');
    expect(book.id, '1');
    expect(book.title, 'Dart Basics');
    expect(book.author, 'Example Author');
  });
}
