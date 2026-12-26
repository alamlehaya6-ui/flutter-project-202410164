import 'package:flutter/material.dart';
import '../widgets/empty_library.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Library Manager')),
      body: const EmptyLibrary(),
    );
  }
}
