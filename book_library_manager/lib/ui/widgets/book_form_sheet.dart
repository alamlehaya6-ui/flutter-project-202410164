import 'package:flutter/material.dart';
import '../../features/library/domain/models/book.dart';
import '../../features/library/presentation/controllers/library_controller.dart';
import '../theme/app_theme.dart';

Future<bool> showBookFormSheet(
  BuildContext context, {
  required LibraryController controller,
  Book? book,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.pureWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => BookFormSheet(
      controller: controller,
      book: book,
    ),
  );
  return result ?? false;
}

class BookFormSheet extends StatefulWidget {
  final LibraryController controller;
  final Book? book;

  const BookFormSheet({
    super.key,
    required this.controller,
    this.book,
  });

  @override
  State<BookFormSheet> createState() => _BookFormSheetState();
}

class _BookFormSheetState extends State<BookFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  bool _submittedWithError = false;

  bool get _isEditing => widget.book != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book?.title ?? '');
    _authorController = TextEditingController(text: widget.book?.author ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final existing = widget.book;
    final ok = existing == null
        ? await widget.controller.addBook(
            _titleController.text,
            _authorController.text,
          )
        : await widget.controller.updateBook(
            existing.id,
            _titleController.text,
            _authorController.text,
          );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _submittedWithError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final busy = widget.controller.isLoading;
        final errorText = widget.controller.error;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.softPeach,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _isEditing ? Icons.edit_outlined : Icons.library_add_outlined,
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isEditing ? 'Edit Book' : 'New Book',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.deepCharcoal,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: busy ? null : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close),
                      tooltip: 'Close form',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (_submittedWithError && errorText != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      errorText,
                      style: const TextStyle(
                        color: AppTheme.errorRed,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _titleController,
                  enabled: !busy,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Book Title',
                    hintText: 'Enter book title',
                    prefixIcon: Icon(Icons.menu_book_outlined, color: AppTheme.primaryOrange),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _authorController,
                  enabled: !busy,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) {
                    if (!busy) _submit();
                  },
                  decoration: const InputDecoration(
                    labelText: 'Author Name',
                    hintText: 'Enter author name',
                    prefixIcon: Icon(Icons.person_outline, color: AppTheme.primaryOrange),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Author is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: busy ? null : _submit,
                  icon: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.pureWhite,
                          ),
                        )
                      : Icon(_isEditing ? Icons.check : Icons.add),
                  label: Text(_isEditing ? 'Save Changes' : 'Save Book'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
