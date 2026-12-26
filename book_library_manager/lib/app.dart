import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/library/presentation/pages/library_page.dart';

class BookLibraryApp extends StatelessWidget {
  const BookLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book Library Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LibraryPage(),
    );
  }
}
