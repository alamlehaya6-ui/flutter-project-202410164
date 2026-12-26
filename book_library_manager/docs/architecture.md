# Book Library Manager
## Stage 1 — Plan & Design | Part 1C: Architecture & project set-up

| Field | Details |
|---|---|
| Student | احمد صدام طايل الخصاونه |
| Student ID | 202410750 |
| Group | G01 |
| Project | Book Library Manager |
| Part | 1C — Architecture & project set-up |
| Mark allocation | 6 marks |

## 1. Purpose and scope

Prepare an organized Flutter codebase that team members can extend during development. The proposed application will let a user view, add, edit and delete books in a personal library. These features are planning assumptions for the team to confirm, not a claim that the assignment brief explicitly requires them. This submission implements the project skeleton and the initial library screen; business logic, database integration and full UI are reserved for later stages.

## 2. Architecture choice

Use a feature-first structure with a small layered architecture inside the library feature. This keeps related files together while separating UI, domain contracts and storage. It is simpler than a full enterprise Clean Architecture implementation and appropriate for a small university project.

```text
Presentation (Pages / Widgets / future Controller)
                  |
                  v
Domain (Book model + BookRepository contract)
                  ^
                  |
Data (future BookRepository implementation)
```

At runtime, the future controller will receive a repository through constructor injection. UI will call the controller; the controller will call the repository contract; the implementation will access storage and return domain models. The domain layer does not import Flutter UI or concrete storage classes.

## 3. Folder structure

```text
lib/
  main.dart                    # application entry point
  app.dart                     # MaterialApp and app configuration
  core/
    theme/app_theme.dart        # common Material theme
  features/library/
    domain/
      models/book.dart          # immutable Book model
      repositories/
        book_repository.dart    # storage abstraction
    data/repositories/
      README.md                 # location for future storage implementation
    presentation/
      controllers/README.md     # location for future state management
      pages/library_page.dart   # initial library screen
      widgets/empty_library.dart # reusable empty-state UI

test/widget_test.dart          # starter smoke test
docs/architecture.md           # this document
pubspec.yaml                    # project dependencies and configuration
```

## 4. Design decisions

- **Presentation:** Pages and reusable widgets render the UI. They should not directly access a database.
- **Domain:** An immutable `Book` model and `BookRepository` abstraction describe core book data and storage operations.
- **Data:** Implement the repository interface here in the next stage; storage can be changed without rewriting UI.
- **State management (proposed):** Flutter `ChangeNotifier` and `ListenableBuilder` will support shared state without an extra state management dependency. The future controller will expose a book list and loading/error state.
- **Dependencies:** Keep dependencies minimal; Flutter SDK, Flutter test, the standard lints and Cupertino icons from the starter. Decide on a persistence dependency after team agreement.
- **Theme:** Centralize Material 3 styling in `AppTheme` for consistent team UI.

## 5. Planned data and flow

Initial Book fields: `id` (String, unique stable identifier), `title` (String), `author` (String). The planned controller validates nonempty title and author, calls repository operations, and notifies the UI after changes. A failed operation should show an error without losing existing displayed data. Persistent storage and optional fields are not yet selected.

Proposed example: User submits Add Book form -> controller validates input -> repository.addBook -> reload book list -> notify UI.

## 6. Project setup and verification

Prerequisites: Flutter SDK compatible with the Dart SDK constraint in pubspec.yaml, Android Studio or VS Code with Flutter/Dart extensions, and an emulator or a connected device.

```sh
flutter doctor
flutter pub get
flutter analyze
flutter test
flutter run
```

The project includes Android, iOS, web and desktop starter files, a starter screen and a smoke test. Machine-specific SDK paths, caches and build output are intentionally excluded. The smoke test checks the application title and empty state. Execution and device testing must be performed on a machine with Flutter installed; no run or test pass is claimed in this submission.

## 7. Team workflow and handoff

Use a shared Git repository, commit source files and pubspec.lock, and keep generated build files out of version control using the included .gitignore. Agree on model names, repository contract, and screen responsibilities before adding new features. Suggested workflow: short feature branches, review before merging, run analyze and test before merge.

Next stage: implement repository and controller, wire them into the UI, build the book list and editing screens, then add validation and tests. The current stage is limited to the architecture and initial project setup.
