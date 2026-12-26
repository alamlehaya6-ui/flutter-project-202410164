import '../../demo/mock_book_repository.dart';
import '../../features/library/domain/repositories/book_repository.dart';

(BookRepository, Future<void> Function()?) createDefaultRepository() {
  return (MockBookRepository(), null);
}
