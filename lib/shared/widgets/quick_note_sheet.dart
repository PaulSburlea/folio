import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;

import '../../core/database/app_database.dart';
import '../../features/library/data/book_providers.dart';
import '../../features/notes/data/note_providers.dart';

Future<void> showQuickNoteSheet(BuildContext context, {int? initialBookId}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: _QuickNoteSheet(initialBookId: initialBookId),
    ),
  );
}

class _QuickNoteSheet extends ConsumerStatefulWidget {
  final int? initialBookId;
  const _QuickNoteSheet({this.initialBookId});

  @override
  ConsumerState<_QuickNoteSheet> createState() => _QuickNoteSheetState();
}

class _QuickNoteSheetState extends ConsumerState<_QuickNoteSheet> {
  final _contentController = TextEditingController();
  NoteType _type = NoteType.note;
  int? _selectedBookId;

  @override
  void initState() {
    super.initState();
    _selectedBookId = widget.initialBookId;
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(booksByShelfProvider(Shelf.reading));

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16, right: 16, top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Quick Note', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          booksAsync.when(
            data: (books) =>             DropdownButtonFormField<int>(
              initialValue: _selectedBookId,
              decoration: const InputDecoration(
                labelText: 'Book',
                border: OutlineInputBorder(),
              ),
              items: books.map((b) =>
                DropdownMenuItem(value: b.id, child: Text(b.title, overflow: TextOverflow.ellipsis))
              ).toList(),
              onChanged: (v) => setState(() => _selectedBookId = v),
            ),
            error: (e, _) => Text('Error: $e'),
            loading: () => const LinearProgressIndicator(),
          ),
          const SizedBox(height: 8),
          SegmentedButton<NoteType>(
            segments: NoteType.values.map((t) =>
              ButtonSegment(value: t, label: Text(t.name))
            ).toList(),
            selected: {_type},
            onSelectionChanged: (v) => setState(() => _type = v.first),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contentController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Write your note...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: _selectedBookId != null ? _save : null,
            child: const Text('Save Note'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _save() async {
    if (_contentController.text.trim().isEmpty || _selectedBookId == null) return;
    final dao = ref.read(noteDaoProvider);
    await dao.insertNote(NotesCompanion(
      bookId: Value(_selectedBookId!),
      content: Value(_contentController.text.trim()),
      type: Value(_type),
      createdAt: Value(DateTime.now()),
    ));
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note saved!'), duration: Duration(seconds: 2)),
      );
    }
  }
}
