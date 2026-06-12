import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' hide Column;

import '../../../core/database/app_database.dart';
import '../../../shared/widgets/book_cover.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/widgets/animated_list_wrapper.dart';
import '../../quick_entry/presentation/quick_entry_sheet.dart';
import '../data/book_providers.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  int _selectedShelf = 0;
  final _fabKey = GlobalKey();
  late final PageController _pageController;

  static const _labels = ['Reading', 'Read', 'Want', 'Hold', 'DNF'];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 38,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: List.generate(_labels.length, (i) {
                      final isFirst = i == 0;
                      final isLast = i == _labels.length - 1;
                      final isSelected = i == _selectedShelf;

                      BorderRadius? selectedBorderRadius;
                      if (isFirst) {
                        selectedBorderRadius = const BorderRadius.horizontal(left: Radius.circular(10));
                      } else if (isLast) {
                        selectedBorderRadius = const BorderRadius.horizontal(right: Radius.circular(10));
                      }

                      return Expanded(
                        child: Material(
                          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
                          borderRadius: isSelected ? (selectedBorderRadius ?? BorderRadius.zero) : BorderRadius.zero,
                          child: InkWell(
                            onTap: () {
                              setState(() => _selectedShelf = i);
                              _pageController.animateToPage(i,
                                duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                            },
                            borderRadius: isSelected
                                ? (selectedBorderRadius ?? BorderRadius.zero)
                                : BorderRadius.zero,
                            child: Center(
                              child: Text(
                                _labels[i],
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  fontSize: 12,
                                  color: isSelected
                                      ? theme.colorScheme.onPrimary
                                      : theme.colorScheme.onSurface.withValues(alpha: 0.55),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (i) => setState(() => _selectedShelf = i),
              itemCount: _labels.length,
              itemBuilder: (context, i) => _ShelfView(shelf: Shelf.values[i]),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 108),
        child: FloatingActionButton(
          key: _fabKey,
          onPressed: _showFabMenu,
          shape: const CircleBorder(),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  void _showFabMenu() {
    final renderBox = _fabKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx - 120,
        offset.dy - 160,
        offset.dx + size.width + 120,
        offset.dy,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      items: [
        PopupMenuItem(
          value: 'quick_entry',
          child: SizedBox(
            width: 180,
            child: Row(
              children: [
                Icon(Icons.edit_note_rounded, size: 20),
                const SizedBox(width: 12),
                const Text('Quick Entry'),
              ],
            ),
          ),
        ),
        PopupMenuItem(
          value: 'add_book',
          child: SizedBox(
            width: 180,
            child: Row(
              children: [
                Icon(Icons.add_circle_outline_rounded, size: 20),
                const SizedBox(width: 12),
                Text('Add to ${_labels[_selectedShelf]}'),
              ],
            ),
          ),
        ),
      ],
    ).then((value) {
      if (value == 'quick_entry') showQuickEntrySheet(context);
      if (value == 'add_book') _showAddBook();
    });
  }

  void _showAddBook() {
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final isbnCtrl = TextEditingController();
    final pagesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.add_circle_outline_rounded, size: 20),
            SizedBox(width: 8),
            Text('Add Book'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: InputDecoration(labelText: 'Title', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              const SizedBox(height: 8),
              TextField(controller: authorCtrl, decoration: InputDecoration(labelText: 'Author', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              const SizedBox(height: 8),
              TextField(controller: isbnCtrl, decoration: InputDecoration(labelText: 'ISBN (optional)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              const SizedBox(height: 8),
              TextField(controller: pagesCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Total Pages', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.library_books_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Text('Will be added to "${_labels[_selectedShelf]}" shelf',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton.tonal(
            style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              final title = titleCtrl.text.trim();
              if (title.isEmpty) return;
              final dao = ref.read(bookDaoProvider);
              final shelf = Shelf.values[_selectedShelf];
              final now = DateTime.now();
              final newId = await dao.insertBook(BooksCompanion(
                title: Value(title),
                author: Value(authorCtrl.text.trim()),
                isbn: Value(isbnCtrl.text.trim().isEmpty ? null : isbnCtrl.text.trim()),
                totalPages: Value(int.tryParse(pagesCtrl.text) ?? 0),
                currentPage: const Value(0),
                shelf: Value(shelf),
                dateStarted: shelf == Shelf.reading ? Value(now) : const Value(null),
                dateFinished: shelf == Shelf.read ? Value(now) : const Value(null),
              ));
              if (ctx.mounted) {
                Navigator.pop(ctx);
                context.push('/library/$newId');
              }
            },
            child: const Text('Add Book'),
          ),
        ],
      ),
    );
  }
}

class _ShelfView extends ConsumerWidget {
  final Shelf shelf;
  const _ShelfView({required this.shelf});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksByShelfProvider(shelf));

    return books.when(
      data: (books) => books.isEmpty
          ? EmptyState(icon: Icons.menu_book_rounded, title: 'No books here yet',
              subtitle: 'Tap + to add your first book')
          : ListView.builder(
              padding: const EdgeInsets.only(top: 4, bottom: 80),
              itemCount: books.length,
              itemBuilder: (context, index) => AnimatedListItem(
                index: index,
                child: _BookListTile(book: books[index]),
              ),
            ),
      error: (error, _) => EmptyState(icon: Icons.error_outline_rounded, title: 'Something went wrong', subtitle: error.toString()),
      loading: () => ListView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 80),
        itemCount: 5,
        itemBuilder: (context, index) => const ShimmerBookTile(),
      ),
    );
  }
}

class _BookListTile extends ConsumerWidget {
  final Book book;
  const _BookListTile({required this.book});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = book.totalPages > 0 ? book.currentPage / book.totalPages : 0.0;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/library/${book.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                BookCover(imageUrl: book.coverUrl, width: 48, height: 68, bookId: book.id),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(book.author, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                      if (progress > 0) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(value: progress, minHeight: 4,
                            backgroundColor: theme.colorScheme.surfaceContainerHighest),
                        ),
                        const SizedBox(height: 2),
                        Text('${book.currentPage}/${book.totalPages}', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
