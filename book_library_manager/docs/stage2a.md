# Stage 2 — Develop | 2A UI Layer
Student: Aya Yousef Mahmoud Alamleh  
ID: 202410164 | Group: G01 | Book Library Manager | Allocation: 12 marks

## Contribution
Implemented the Stage 2A user interface and Material Design 3 theme following the Stage 1B Orange and White specification. `AppTheme.lightTheme` (`lib/ui/theme/app_theme.dart`) defines the palette with Primary Orange (`#EA580C`), Soft Peach (`#FFF3E0`), Pure White (`#FFFFFF`), Deep Charcoal (`#1E293B`), and status accents (`#16A34A` and `#2563EB`), along with rounded cards, form fields, buttons, dialogs, and snackbars. Built `CatalogScreen`, `BookDetailScreen`, `BookCard`, `BookFormSheet`, and the delete confirmation dialog (`confirmAndDeleteBook`), and wired `lib/main.dart` to launch the themed catalog app.

## Integration notes (2B & 2C)
`CatalogScreen` holds one `LibraryController` instance, triggers `loadBooks()` in `initState`, disposes owned controllers cleanly, and rebuilds through `ListenableBuilder`. It binds the list to `controller.filteredBooks`, connects the Soft Peach search bar directly to `controller.searchBooks(query)`, disables mutation controls (`Add Book`, `Edit`, `Delete`, `Refresh`, and form submit) whenever `controller.isLoading` is `true`, and displays an inline error banner with a `Retry` button whenever `controller.error` is non-null. `BookFormSheet` validates non-empty title and author inputs before awaiting `addBook` or `updateBook`, closing only when the returned `bool` is `true`. `lib/main.dart` initializes Flutter bindings, injects `SqliteBookRepository` backed by `LibraryDatabase` into `LibraryController`, and disposes both the controller and database on teardown.

## Scope and verification
The UI strictly implements catalog browsing, live search, book details, adding, editing, and confirmed deletion within the existing `Book` and `LibraryController` contract, without modifying Stage 2B/2C classes or introducing out-of-scope features such as authentication, loans, fines, or QR scanning. Five widget tests in `test/ui/catalog_screen_test.dart` verify initial rendering, live search and empty search results, form validation and book creation, detail editing and confirmed deletion, and repository error display with retry recovery.

Run from the project root:

```sh
flutter pub get
flutter analyze
flutter test
```
