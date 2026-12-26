# Stage 2 — Develop | 2B State Management & Logic
Student: Ahmad Saddam Tayel Al-Khasawneh (احمد صدام طايل الخصاونه)  
ID: 202410750 | Group: G01 | Book Library Manager | Allocation: 12 marks

## Contribution
Implemented LibraryController using ChangeNotifier as proposed in Stage 1. The original immutable Book and asynchronous BookRepository contract are unchanged. Controller exposes read-only books, filteredBooks, isLoading and error. CRUD operations validate input, preserve IDs on edit, reload from the repository, and notify listeners. Overlapping operations are rejected. Search matches title or author without case sensitivity. Failed reloads preserve the previous displayed list.

## UI handoff (2A)
Create one LibraryController with the agreed repository, call loadBooks on initialization, dispose it when its owner is removed, and rebuild using ListenableBuilder(listenable: controller, builder: ...). Use filteredBooks for the list, isLoading to disable mutation buttons, and error for feedback. Await addBook(title, author), updateBook(id, title, author), deleteBook(id), or loadBooks(); each returns bool. Call searchBooks(query) on input changes. The demo shows these calls in context; it is not the final UI.

## Backend handoff (2C)
Implement the existing BookRepository interface (getBooks, addBook, updateBook, deleteBook). Inject that implementation instead of MockBookRepository. The mock is memory-only and intentionally not a database. A mutation can succeed in storage even if the subsequent reload fails; reload before retrying a failed mutation to avoid duplicates. IDs are locally generated from time and a sequence; a production backend may need a stronger cross-device ID strategy.

## Scope and verification
CRUD and validation follow the Stage 1 proposal; search is an additional local convenience. Borrowing is not implemented because the original model and contract do not include loan status. No official detailed Stage 2 rubric or teammate implementation was provided. Six controller tests are included, not claimed to have passed. Flutter SDK was unavailable during preparation. Final UI and persistence remain team responsibilities.

Run from the project root:

```sh
flutter pub get
flutter analyze
flutter test
flutter run -t lib/demo/controller_demo.dart
```

Manual demo: add a book, tap its row to edit, search by author, delete, and try blank input. Restarting the demo clears data by design. The original main.dart remains the Stage 1 entry point for the team to integrate.
