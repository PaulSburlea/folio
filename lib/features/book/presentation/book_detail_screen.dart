import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/widgets/book_cover.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/animated_list_wrapper.dart';
import '../../library/data/book_providers.dart';
import '../../session/data/session_providers.dart';

final _bookDetailProvider = StreamProvider.family<Book?, int>((ref, id) {
  final dao = ref.watch(bookDaoProvider);
  return dao.watchBookById(id);
});

final _sessionsProvider = StreamProvider.family<List<ReadingSession>, int>((ref, bookId) {
  final dao = ref.watch(sessionDaoProvider);
  return dao.watchSessionsByBook(bookId);
});

class BookDetailScreen extends ConsumerWidget {
  final int bookId;
  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookAsync = ref.watch(_bookDetailProvider(bookId));
    final sessionsAsync = ref.watch(_sessionsProvider(bookId));

    return bookAsync.when(
      data: (book) => book == null
          ? const Scaffold(body: Center(child: Text('Book not found')))
          : Scaffold(
              appBar: AppBar(
                title: Text(book.title),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => _editBook(context, ref, book),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    onPressed: () => _deleteBook(context, ref, book),
                  ),
                ],
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  _BookHeader(book: book, theme: theme),
                  const SizedBox(height: 16),
                  _ProgressCard(book: book, theme: theme),
                  const SizedBox(height: 12),
                  _ShelfSelector(book: book, ref: ref, bookId: bookId),
                  const SizedBox(height: 16),
                  _ActionButtons(book: book),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: Icon(Icons.history_rounded, size: 14, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 8),
                      Text('Reading Sessions', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  sessionsAsync.when(
                    data: (sessions) => sessions.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: EmptyState(icon: Icons.timer_rounded, title: 'No sessions yet',
                                subtitle: 'Start a reading session to track your progress'),
                          )
                        : Column(
                            children: sessions.asMap().entries.map((e) => AnimatedListItem(
                              index: e.key,
                              child: _SessionTile(session: e.value),
                            )).toList(),
                          ),
                    error: (e, _) => Text('Error: $e'),
                    loading: () => const Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),
            ),
      error: (error, _) => Scaffold(body: Center(child: Text('Error: $error'))),
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }

  void _editBook(BuildContext context, WidgetRef ref, Book book) {
    showDialog(
      context: context,
      builder: (ctx) => _EditBookDialog(book: book),
    );
  }

  void _deleteBook(BuildContext context, WidgetRef ref, Book book) {
    final bookDao = ref.read(bookDaoProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red),
            SizedBox(width: 8),
            Text('Delete Book'),
          ],
        ),
        content: Text('Remove "${book.title}" from your library?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              bookDao.deleteBook(book.id);
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// --- Sub-widgets ---

class _BookHeader extends StatelessWidget {
  final Book book;
  final ThemeData theme;
  const _BookHeader({required this.book, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(imageUrl: book.coverUrl, width: 100, height: 150, bookId: book.id),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, height: 1.2)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.person_outline_rounded, size: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                      const SizedBox(width: 4),
                      Expanded(child: Text(book.author, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)))),
                    ],
                  ),
                  if (book.isbn != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.tag_rounded, size: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                        const SizedBox(width: 4),
                        Text(book.isbn!, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
                      ],
                    ),
                  ],
                  if (book.totalPages > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.auto_stories_rounded, size: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                        const SizedBox(width: 4),
                        Text('${book.totalPages} pages', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
                      ],
                    ),
                  ],
                  if (book.description != null && book.description!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _ExpandableDescription(description: book.description!),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpandableDescription extends StatefulWidget {
  final String description;
  const _ExpandableDescription({required this.description});

  @override
  State<_ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<_ExpandableDescription> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: Text(widget.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              height: 1.4,
            ),
          ),
          secondChild: Text(widget.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Text(_expanded ? 'Show less' : 'Show more',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            )),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final Book book;
  final ThemeData theme;
  const _ProgressCard({required this.book, required this.theme});

  @override
  Widget build(BuildContext context) {
    final progress = book.totalPages > 0 ? book.currentPage / book.totalPages : 0.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 48, height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 4,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: theme.colorScheme.primary,
                  ),
                  Text('${(progress * 100).toInt()}%',
                    style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Progress', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${book.currentPage} / ${book.totalPages} pages',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShelfSelector extends StatelessWidget {
  final Book book;
  final WidgetRef ref;
  final int bookId;
  const _ShelfSelector({required this.book, required this.ref, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shelfColors = {
      Shelf.reading: theme.colorScheme.primary,
      Shelf.read: Colors.teal,
      Shelf.wantToRead: Colors.amber,
      Shelf.onHold: Colors.purple,
      Shelf.didNotFinish: Colors.red,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: (shelfColors[book.shelf] ?? theme.colorScheme.primary).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.library_books_rounded, size: 16,
                color: shelfColors[book.shelf] ?? theme.colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Text('Shelf', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (shelfColors[book.shelf] ?? theme.colorScheme.primary).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(book.shelf.name[0].toUpperCase() + book.shelf.name.substring(1),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: shelfColors[book.shelf] ?? theme.colorScheme.primary)),
            ),
            const Spacer(),
            DropdownButton<Shelf>(
              value: book.shelf,
              underline: const SizedBox(),
              icon: Icon(Icons.expand_more_rounded, size: 18, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
              items: Shelf.values.map((s) => DropdownMenuItem(
                value: s,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 8, height: 8,
                      decoration: BoxDecoration(color: shelfColors[s] ?? theme.colorScheme.primary, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(s.name[0].toUpperCase() + s.name.substring(1)),
                  ],
                ),
              )).toList(),
              onChanged: (shelf) {
                if (shelf != null) {
                  ref.read(bookDaoProvider).moveToShelf(book.id, shelf);
                  ref.invalidate(_bookDetailProvider(bookId));
                  ref.invalidate(booksByShelfProvider(shelf));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final Book book;
  const _ActionButtons({required this.book});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: () => context.push('/library/${book.id}/session'),
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('Read'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context.push('/library/${book.id}/notes'),
            icon: const Icon(Icons.notes_rounded, size: 18),
            label: const Text('Notes'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }
}

class _SessionTile extends ConsumerWidget {
  final ReadingSession session;
  const _SessionTile({required this.session});

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pagesRead = (session.pagesEnd ?? session.pagesStart) - session.pagesStart;
    final duration = session.durationSeconds ?? 0;
    final speed = duration > 0 ? (pagesRead / (duration / 3600.0)).round() : 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.timer_rounded, size: 16, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(_formatDate(session.startTime),
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(_formatDuration(duration),
                            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('$pagesRead pages · $speed pages/hr',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, size: 18, color: theme.colorScheme.error.withValues(alpha: 0.5)),
                onPressed: () {
                  ref.read(sessionDaoProvider).deleteSession(session.id);
                  ref.invalidate(_sessionsProvider(session.bookId));
                },
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditBookDialog extends ConsumerStatefulWidget {
  final Book book;
  const _EditBookDialog({required this.book});

  @override
  ConsumerState<_EditBookDialog> createState() => _EditBookDialogState();
}

class _EditBookDialogState extends ConsumerState<_EditBookDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _authorCtrl;
  late final TextEditingController _isbnCtrl;
  late final TextEditingController _pagesCtrl;
  late final TextEditingController _descCtrl;
  String? _coverPath;
  int _rating = 0;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.book.title);
    _authorCtrl = TextEditingController(text: widget.book.author);
    _isbnCtrl = TextEditingController(text: widget.book.isbn ?? '');
    _pagesCtrl = TextEditingController(text: widget.book.totalPages.toString());
    _descCtrl = TextEditingController(text: widget.book.description ?? '');
    _coverPath = widget.book.coverUrl;
    _rating = widget.book.rating ?? 0;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _isbnCtrl.dispose();
    _pagesCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;

    final appDir = await getApplicationDocumentsDirectory();
    final booksDir = Directory('${appDir.path}/books');
    if (!await booksDir.exists()) await booksDir.create(recursive: true);

    final ext = picked.path.split('.').last;
    final dest = '${booksDir.path}/${widget.book.id}.$ext';
    await File(picked.path).copy(dest);

    if (mounted) setState(() => _coverPath = dest);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.edit_outlined, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          const Text('Edit Book'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _pickCover,
              child: Stack(
                children: [
                  BookCover(imageUrl: _coverPath, width: 80, height: 120),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text('Tap to change cover', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
            const SizedBox(height: 16),
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(labelText: 'Title', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _authorCtrl,
              decoration: InputDecoration(labelText: 'Author', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _isbnCtrl,
              decoration: InputDecoration(labelText: 'ISBN', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _pagesCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Total Pages', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: InputDecoration(labelText: 'Description', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.star_rounded, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                const SizedBox(width: 6),
                Text('Rating', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                const Spacer(),
                ...List.generate(5, (i) => GestureDetector(
                  onTap: () => setState(() => _rating = i + 1),
                  child: Icon(i < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 24, color: i < _rating ? Colors.amber : theme.colorScheme.onSurface.withValues(alpha: 0.2)),
                )),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton.tonal(
          style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          onPressed: () async {
            final bookDao = ref.read(bookDaoProvider);
            final nav = Navigator.of(context);
            await bookDao.updateBook(widget.book.id, BooksCompanion(
              title: Value(_titleCtrl.text),
              author: Value(_authorCtrl.text),
              totalPages: Value(int.tryParse(_pagesCtrl.text) ?? widget.book.totalPages),
              isbn: Value(_isbnCtrl.text.isEmpty ? null : _isbnCtrl.text),
              description: Value(_descCtrl.text.isEmpty ? null : _descCtrl.text),
              coverUrl: Value(_coverPath),
              rating: Value(_rating > 0 ? _rating : null),
            ));
            if (mounted) {
              nav.pop();
              ref.invalidate(_bookDetailProvider(widget.book.id));
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
