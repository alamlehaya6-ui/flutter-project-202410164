class BookRepositoryException implements Exception {
  final String message;
  final Object? cause;

  const BookRepositoryException(this.message, {this.cause});

  @override
  String toString() => message;
}

class BookValidationException extends BookRepositoryException {
  const BookValidationException(super.message);
}

class DuplicateBookException extends BookRepositoryException {
  final String bookId;

  const DuplicateBookException(this.bookId, [String? message])
      : super(message ?? 'Book with ID "$bookId" already exists.');
}

class BookNotFoundException extends BookRepositoryException {
  final String bookId;

  const BookNotFoundException(this.bookId, [String? message])
      : super(message ?? 'Book with ID "$bookId" was not found.');
}

class BookStorageException extends BookRepositoryException {
  const BookStorageException(super.message, {super.cause});
}
