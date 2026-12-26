/// Initial domain model. The ID stays stable when book details change.
class Book {
  final String id;
  final String title;
  final String author;

  const Book({required this.id, required this.title, required this.author});
}
