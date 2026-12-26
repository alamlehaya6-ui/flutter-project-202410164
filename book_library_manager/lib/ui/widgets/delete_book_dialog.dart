import 'package:flutter/material.dart';
import '../../features/library/domain/models/book.dart';
import '../../features/library/presentation/controllers/library_controller.dart';
import '../theme/app_theme.dart';

Future<bool> confirmAndDeleteBook(
  BuildContext context, {
  required LibraryController controller,
  required Book book,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(
        'Delete Book',
        style: TextStyle(
          color: AppTheme.deepCharcoal,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        'Remove "${book.title}" by ${book.author} from your library?',
        style: const TextStyle(color: AppTheme.deepCharcoal, fontSize: 15),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppTheme.mutedSlate),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppTheme.errorRed),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true) {
    return false;
  }

  final deleted = await controller.deleteBook(book.id);
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(
      content: Text(
        deleted
            ? 'Deleted "${book.title}"'
            : (controller.error ?? 'Could not delete book.'),
      ),
    ),
  );
  return deleted;
}
