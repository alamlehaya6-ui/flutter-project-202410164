# Stage 2 — Develop | 2C Data & Backend
Student: Abd Elrahman Munther Alqudah  
ID: 202410100 | Group: G01 | Book Library Manager | Allocation: 12 marks

## Contribution
Implemented local SQLite persistence using `sqflite` and `path` while keeping the Stage 1 `Book` model, `BookRepository` interface, and Stage 2B `LibraryController` untouched. `LibraryDatabase` opens a versioned `book_library.db` database (`v1`) and creates the `books` table (`id TEXT PRIMARY KEY NOT NULL`, `title TEXT NOT NULL`, `author TEXT NOT NULL`, `created_at INTEGER NOT NULL`, `updated_at INTEGER NOT NULL`) with non-empty `CHECK` constraints, injectable `Database` / `inMemoryDatabasePath` support for tests, and a `close()` method. `BookMapper` maps between `Book` and `Map<String, Object?>` outside the domain model. `SqliteBookRepository` implements CRUD in deterministic insertion order (`created_at ASC, rowid ASC, id ASC`), validates input, checks missing IDs, and wraps SQLite errors in readable `BookRepositoryException` types (`BookValidationException`, `DuplicateBookException`, `BookNotFoundException`, `BookStorageException`) so `LibraryController` surfaces failures through its `error` state. Unit and integration tests using `sqflite_common_ffi` cover CRUD, reopen persistence, edge cases, and `LibraryController` wiring.

## Integration handoff (2A & 2B)
Replace `MockBookRepository()` with `SqliteBookRepository` in `main.dart` when creating `LibraryController`, and close the database when disposing the owner:

```dart
WidgetsFlutterBinding.ensureInitialized();
final database = LibraryDatabase();
final controller = LibraryController(SqliteBookRepository(database));
controller.dispose();
await database.close();
```

Call `await controller.loadBooks()` after setup as documented in Stage 2B. Existing controller getters (`books`, `filteredBooks`, `isLoading`, `error`) work without changes.

## Scope and verification
Persistence follows the Stage 1 `BookRepository` contract (`getBooks`, `addBook`, `updateBook`, `deleteBook`) without adding out-of-scope features such as borrowing, fines, or authentication. `books.id` is a `TEXT PRIMARY KEY` and `addBook` runs inside a transaction with `ConflictAlgorithm.abort`, throwing `DuplicateBookException` on existing IDs so retries never create duplicate-ID rows or overwrite stored records; as noted in Stage 2B, callers should reload via `loadBooks()` before retrying a failed add mutation so persisted rows appear before a new timestamp-sequence ID is generated. Both `updateBook` and `deleteBook` check affected row counts and throw `BookNotFoundException` if the target `id` does not exist.

Run from the project root:

```sh
flutter pub get
flutter analyze
flutter test
flutter run -t lib/demo/persistence_demo.dart
```

The persistence demo uses `SqliteBookRepository` (run on an Android/iOS/macOS target for native `sqflite` plugin support) and retains books across app restarts, leaving `lib/main.dart` and `lib/demo/controller_demo.dart` unchanged.
