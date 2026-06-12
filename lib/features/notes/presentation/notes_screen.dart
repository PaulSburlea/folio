import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;

import '../../../core/database/app_database.dart';
import '../../../core/api/ai_service.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/animated_list_wrapper.dart';
import '../../book/presentation/ai_providers.dart';
import '../../library/data/book_providers.dart';
import '../data/note_providers.dart';
import '../data/note_dao.dart';

final _notesProvider = StreamProvider.family<List<Note>, int>((ref, bookId) {
  final dao = ref.watch(noteDaoProvider);
  return dao.watchNotesByBook(bookId);
});

class NotesScreen extends ConsumerStatefulWidget {
  final int bookId;
  const NotesScreen({super.key, required this.bookId});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _searchController = TextEditingController();
  NoteType? _filterType;
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notesAsync = ref.watch(_notesProvider(widget.bookId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes & Quotes'),
        actions: [
          if (ref.watch(aiServiceProvider) != null)
            IconButton(
              icon: const Icon(Icons.auto_awesome, size: 20),
              tooltip: 'Summarize with AI',
              onPressed: () => _summarizeWithAI(context),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChip(
                    label: 'All',
                    icon: Icons.all_inclusive_rounded,
                    isSelected: _filterType == null,
                    onTap: () => setState(() => _filterType = null),
                  ),
                  const SizedBox(width: 6),
                  ...NoteType.values.map((t) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _FilterChip(
                      label: t.name[0].toUpperCase() + t.name.substring(1),
                      icon: switch (t) {
                        NoteType.note => Icons.sticky_note_2_rounded,
                        NoteType.quote => Icons.format_quote_rounded,
                        NoteType.thought => Icons.psychology_rounded,
                      },
                      isSelected: _filterType == t,
                      onTap: () => setState(() => _filterType = t),
                    ),
                  )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: notesAsync.when(
              data: (notes) {
                var filtered = notes.toList();
                if (_filterType != null) {
                  filtered = filtered.where((n) => n.type == _filterType!).toList();
                }
                if (_searchController.text.isNotEmpty) {
                  filtered = filtered.where((n) =>
                    n.content.toLowerCase().contains(_searchController.text.toLowerCase()),
                  ).toList();
                }

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: Icons.edit_note_rounded,
                    title: 'No notes yet',
                    subtitle: _searchController.text.isNotEmpty
                        ? 'No results for "${_searchController.text}"'
                        : 'Tap + to add your first note',
                  );
                }

                final grouped = <String, List<Note>>{};
                for (final note in filtered) {
                  final label = note.type.name;
                  grouped.putIfAbsent(label, () => []).add(note);
                }

                return ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: 80),
                  children: grouped.entries.map((entry) {
                    final count = entry.value.length;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
                          child: Row(
                            children: [
                              Icon(
                                switch (entry.key) {
                                  'note' => Icons.sticky_note_2_rounded,
                                  'quote' => Icons.format_quote_rounded,
                                  _ => Icons.psychology_rounded,
                                },
                                size: 14,
                                color: switch (entry.key) {
                                  'note' => theme.colorScheme.primary,
                                  'quote' => Colors.amber,
                                  _ => Colors.purple,
                                },
                              ),
                              const SizedBox(width: 6),
                              Text(entry.key.toUpperCase(),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                                  letterSpacing: 1,
                                )),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('$count', style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
                              ),
                            ],
                          ),
                        ),
                        ...entry.value.asMap().entries.map((e) => AnimatedListItem(
                          index: e.key,
                          child: _NoteTile(note: e.value, onDelete: () => _deleteNote(e.value.id)),
                        )),
                      ],
                    );
                  }).toList(),
                );
              },
              error: (e, _) => EmptyState(icon: Icons.cloud_off_rounded, title: 'Could not load notes', subtitle: e.toString()),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 108),
        child: FloatingActionButton(
          onPressed: () => _addNote(context),
          shape: const CircleBorder(),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Future<void> _summarizeWithAI(BuildContext context) async {
    final ai = ref.read(aiServiceProvider);
    if (ai == null) return;

    final bookDao = ref.read(bookDaoProvider);
    final book = await bookDao.getBookById(widget.bookId);
    if (book == null || !context.mounted) return;

    final dao = ref.read(noteDaoProvider);
    final notes = await dao.getNotesByBook(widget.bookId);
    if (!context.mounted) return;
    if (notes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Add some notes first!'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (dialogContext) =>
          _AISummaryDialog(ai: ai, bookTitle: book.title, notes: notes),
    );
  }

  void _deleteNote(int noteId) async {
    final dao = ref.read(noteDaoProvider);
    await dao.deleteNote(noteId);
  }

  void _addNote(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => _NoteDialog(
        bookId: widget.bookId,
        dao: ref.read(noteDaoProvider),
        onSaved: () {},
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.icon, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface.withValues(alpha: 0.5)),
              const SizedBox(width: 5),
              Text(label, style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface.withValues(alpha: 0.6),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  final Note note;
  final VoidCallback onDelete;
  const _NoteTile({required this.note, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = _formatDateTime(note.createdAt);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: note.type == NoteType.quote
                      ? Colors.amber.withValues(alpha: 0.1)
                      : note.type == NoteType.thought
                          ? Colors.purple.withValues(alpha: 0.1)
                          : theme.colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  note.type == NoteType.quote
                      ? Icons.format_quote_rounded
                      : note.type == NoteType.thought
                          ? Icons.psychology_rounded
                          : Icons.sticky_note_2_rounded,
                  size: 18,
                  color: note.type == NoteType.quote
                      ? Colors.amber.shade700
                      : note.type == NoteType.thought
                          ? Colors.purple.shade400
                          : theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(note.content, maxLines: 6, overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded, size: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.35)),
                        const SizedBox(width: 3),
                        Text(dateStr, style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.45))),
                        if (note.pageNumber != null) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.menu_book_rounded, size: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.35)),
                          const SizedBox(width: 3),
                          Text('p. ${note.pageNumber}', style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.45))),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, size: 18, color: theme.colorScheme.error.withValues(alpha: 0.5)),
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _AISummaryDialog extends StatefulWidget {
  final AIService ai;
  final String bookTitle;
  final List<Note> notes;
  const _AISummaryDialog({
    required this.ai,
    required this.bookTitle,
    required this.notes,
  });

  @override
  State<_AISummaryDialog> createState() => _AISummaryDialogState();
}

class _AISummaryDialogState extends State<_AISummaryDialog> {
  late Future<String> _summary;

  @override
  void initState() {
    super.initState();
    final notesText = widget.notes.map((n) => '- ${n.content}').join('\n');
    _summary = widget.ai.summarizeNotes(widget.bookTitle, notesText);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.auto_awesome, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          const Text('AI Summary'),
        ],
      ),
      content: FutureBuilder(
        future: _summary,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          return SingleChildScrollView(child: Text(snapshot.data ?? 'No summary'));
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _NoteDialog extends StatefulWidget {
  final int bookId;
  final NoteDao dao;
  final VoidCallback onSaved;
  const _NoteDialog({required this.bookId, required this.dao, required this.onSaved});

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _contentController = TextEditingController();
  final _pageController = TextEditingController();
  NoteType _type = NoteType.note;

  @override
  void dispose() {
    _contentController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.edit_note_rounded, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text('Add Note', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: NoteType.values.map((t) {
                final isSelected = _type == t;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: t == NoteType.note ? 0 : 4,
                      right: t == NoteType.thought ? 0 : 4,
                    ),
                    child: ChoiceChip(
                      label: Text(t.name[0].toUpperCase() + t.name.substring(1),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        )),
                      selected: isSelected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _type = t),
                      selectedColor: theme.colorScheme.primary,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      labelStyle: theme.textTheme.labelSmall?.copyWith(
                        color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Write your note...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _pageController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Page (optional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                isDense: true,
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
          onPressed: _save,
          style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _save() async {
    if (_contentController.text.trim().isEmpty) return;
    await widget.dao.insertNote(NotesCompanion(
      bookId: Value(widget.bookId),
      content: Value(_contentController.text.trim()),
      pageNumber: Value(int.tryParse(_pageController.text)),
      type: Value(_type),
      createdAt: Value(DateTime.now()),
    ));
    widget.onSaved();
    if (mounted) Navigator.pop(context);
  }
}
