import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:drift/drift.dart' hide Column;

import '../../../core/database/app_database.dart';
import '../../library/data/book_providers.dart';
import '../../notes/data/note_providers.dart';
import '../data/quick_entry_provider.dart';

Future<void> showQuickEntrySheet(BuildContext context) {
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  return showDialog(
    context: rootContext,
    builder: (context) => const _QuickEntrySheet(),
  );
}

class _QuickEntrySheet extends ConsumerStatefulWidget {
  const _QuickEntrySheet();

  @override
  ConsumerState<_QuickEntrySheet> createState() => _QuickEntrySheetState();
}

class _QuickEntrySheetState extends ConsumerState<_QuickEntrySheet> {
  final _contentController = TextEditingController();
  EntryType _type = EntryType.note;
  int? _selectedBookId;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    final content = _contentController.text.trim();
    if (content.isEmpty) return;
    HapticFeedback.lightImpact();
    ref.read(quickEntriesProvider.notifier).addEntry(_type, content, bookId: _selectedBookId);
    if (_selectedBookId != null) {
      final noteType = switch (_type) {
        EntryType.note => NoteType.note,
        EntryType.quote => NoteType.quote,
        EntryType.thought => NoteType.thought,
      };
      ref.read(noteDaoProvider).insertNote(NotesCompanion(
        bookId: Value(_selectedBookId!),
        content: Value(content),
        type: Value(noteType),
        createdAt: Value(DateTime.now()),
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final booksAsync = ref.watch(allBooksProvider);
    final readingBooks = ref.watch(booksByShelfProvider(Shelf.reading));

    if (_selectedBookId == null) {
      final reading = readingBooks.valueOrNull;
      if (reading != null && reading.isNotEmpty) {
        _selectedBookId = reading.last.id;
      }
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          Icon(Icons.edit_note_rounded, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text('Quick Entry', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: EntryType.values.map((type) {
                final isSelected = _type == type;
                final label = switch (type) {
                  EntryType.note => 'Note',
                  EntryType.quote => 'Quote',
                  EntryType.thought => 'Thought',
                };
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: type == EntryType.note ? 0 : 4,
                      right: type == EntryType.thought ? 0 : 4,
                    ),
                    child: ChoiceChip(
                      label: Text(label, style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      )),
                      selected: isSelected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _type = type),
                      selectedColor: theme.colorScheme.primary,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            booksAsync.when(
              data: (books) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButtonFormField<int>(
                    value: _selectedBookId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Book',
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      prefixIcon: Icon(Icons.menu_book_rounded, size: 18, color: theme.colorScheme.primary),
                    ),
                    items: books.map((b) {
                      return DropdownMenuItem(
                        value: b.id,
                        child: Text(b.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedBookId = v),
                  ),
                ),
              ),
              error: (e, _) => Text('Error: $e'),
              loading: () => const LinearProgressIndicator(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: switch (_type) {
                  EntryType.note => 'Write a note...',
                  EntryType.quote => 'Paste or type a quote...',
                  EntryType.thought => 'What\'s on your mind?',
                },
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton.tonal(
          onPressed: _contentController.text.trim().isNotEmpty ? _save : null,
          style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
