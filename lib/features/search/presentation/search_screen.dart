import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' hide Column;

import '../../../core/database/app_database.dart';
import '../../../core/models/book_result.dart';
import '../../../shared/widgets/book_cover.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../library/data/book_providers.dart';
import '../../scanner/presentation/scanner_screen.dart';
import 'search_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('Search Books'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Add manually',
            onPressed: () => _showManualAddDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ScannerScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by title or author...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => setState(() {}),
              onSubmitted: (_) {
                final query = _searchController.text.trim();
                if (query.isNotEmpty) {
                  ref.invalidate(searchResultsProvider(query));
                }
              },
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      return const EmptyState(icon: Icons.search_rounded, title: 'Search for a book', subtitle: 'Find books by title or author');
    }

    final results = ref.watch(searchResultsProvider(query));

    return results.when(
      data: (books) => books.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const EmptyState(icon: Icons.search_off_rounded, title: 'No books found', subtitle: 'Try a different search term'),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: () => _showManualAddDialog(context),
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: const Text('Add Manually'),
                    style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: books.length,
              itemBuilder: (context, index) => _BookResultTile(
                book: books[index],
                onAdd: () => _addToLibrary(books[index]),
              ),
            ),
      error: (error, _) => EmptyState(icon: Icons.cloud_off_rounded, title: 'Search failed', subtitle: error.toString()),
      loading: () => const Padding(
        padding: EdgeInsets.only(top: 16),
        child: Column(children: [
          ShimmerBookTile(), ShimmerBookTile(), ShimmerBookTile(),
        ]),
      ),
    );
  }

  void _addToLibrary(BookResult book) async {
    final dao = ref.read(bookDaoProvider);
    final existing = book.isbn != null ? await dao.getBookByIsbn(book.isbn!) : null;

    if (existing != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book already in library')),
        );
      }
      return;
    }

    final newId = await dao.insertBook(BooksCompanion(
      title: Value(book.title),
      author: Value(book.author),
      coverUrl: Value(book.coverUrl),
      isbn: Value(book.isbn),
      totalPages: Value(book.totalPages ?? 0),
      currentPage: const Value(0),
      shelf: Value(Shelf.wantToRead),
      description: Value(book.description),
    ));

    if (mounted) {
      context.go('/library/$newId');
    }
  }

  void _showManualAddDialog(BuildContext context) {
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
            Icon(Icons.edit_note_rounded, size: 20),
            SizedBox(width: 8),
            Text('Add Book Manually'),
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
              final newId = await dao.insertBook(BooksCompanion(
                title: Value(title),
                author: Value(authorCtrl.text.trim()),
                isbn: Value(isbnCtrl.text.trim().isEmpty ? null : isbnCtrl.text.trim()),
                totalPages: Value(int.tryParse(pagesCtrl.text) ?? 0),
                currentPage: const Value(0),
                shelf: Value(Shelf.wantToRead),
              ));
              if (ctx.mounted) {
                Navigator.pop(ctx);
                context.go('/library/$newId');
              }
            },
            child: const Text('Add Book'),
          ),
        ],
      ),
    );
  }
}

class _BookResultTile extends StatelessWidget {
  final BookResult book;
  final VoidCallback onAdd;
  const _BookResultTile({required this.book, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              BookCover(imageUrl: book.coverUrl, width: 44, height: 64),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(book.author, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                    if (book.totalPages != null && book.totalPages! > 0)
                      Text('${book.totalPages} pages', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
                  ],
                ),
              ),
              FilledButton.tonal(
                onPressed: onAdd,
                style: FilledButton.styleFrom(minimumSize: const Size(60, 32), padding: const EdgeInsets.symmetric(horizontal: 12)),
                child: const Text('Add'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
