import 'package:flutter/material.dart';

class EmptyLibrary extends StatelessWidget {
  const EmptyLibrary({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.menu_book_outlined, size: 64),
          SizedBox(height: 16),
          Text('No books yet', style: TextStyle(fontSize: 22)),
          SizedBox(height: 8),
          Text('Library screen — initial project setup'),
        ],
      ),
    );
  }
}
