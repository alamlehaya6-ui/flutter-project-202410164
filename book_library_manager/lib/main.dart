import 'dart:async';
import 'package:flutter/material.dart';
import 'features/library/domain/repositories/book_repository.dart';
import 'features/library/presentation/controllers/library_controller.dart';
import 'ui/platform/default_repository.dart';
import 'ui/screens/catalog_screen.dart';
import 'ui/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LibraryManagerApp());
}

class LibraryManagerApp extends StatefulWidget {
  final BookRepository? repository;

  const LibraryManagerApp({super.key, this.repository});

  @override
  State<LibraryManagerApp> createState() => _LibraryManagerAppState();
}

class _LibraryManagerAppState extends State<LibraryManagerApp> {
  Future<void> Function()? _cleanup;
  late final LibraryController _controller;

  @override
  void initState() {
    super.initState();
    if (widget.repository != null) {
      _controller = LibraryController(widget.repository!);
    } else {
      final (repo, cleanup) = createDefaultRepository();
      _cleanup = cleanup;
      _controller = LibraryController(repo);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    final cleanup = _cleanup;
    if (cleanup != null) {
      unawaited(cleanup());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book Library Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: CatalogScreen(controller: _controller),
    );
  }
}
