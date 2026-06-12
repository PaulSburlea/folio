import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:drift/drift.dart' hide Column;

import '../../../core/database/app_database.dart';
import '../../../core/models/book_result.dart';
import '../../../core/api/google_books_api.dart';
import '../../../core/api/open_library_api.dart';
import '../../library/data/book_providers.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController();
  final GoogleBooksApiService _googleBooks = GoogleBooksApiService();
  final OpenLibraryApiService _openLibrary = OpenLibraryApiService();

  String? _lastScannedIsbn;
  BookResult? _foundBook;
  bool _isSearching = false;
  bool _hasError = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isSearching || _foundBook != null) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    final isbn = barcode.rawValue!;
    if (isbn == _lastScannedIsbn) return;
    _lastScannedIsbn = isbn;

    _lookupBook(isbn);
  }

  Future<void> _lookupBook(String isbn) async {
    setState(() {
      _isSearching = true;
      _hasError = false;
    });

    try {
      final results = await Future.wait([
        _safeSearch(_googleBooks.searchBooks(isbn)),
        _safeSearch(_openLibrary.searchBooks(isbn)),
      ]);

      final merged = _mergeAndDeduplicate(results[0], results[1]);
      if (merged.isNotEmpty && mounted) {
        setState(() {
          _foundBook = merged.first;
          _isSearching = false;
        });
      } else if (mounted) {
        setState(() {
          _isSearching = false;
          _hasError = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _hasError = true;
        });
      }
    }
  }

  Future<List<BookResult>> _safeSearch(Future<List<BookResult>> search) async {
    try { return await search; } catch (_) { return []; }
  }

  List<BookResult> _mergeAndDeduplicate(List<BookResult> a, List<BookResult> b) {
    final seen = <String?>{};
    final merged = <BookResult>[];
    for (final book in [...a, ...b]) {
      final key = book.isbn ?? '${book.title}|${book.author}';
      if (!seen.contains(key)) { seen.add(key); merged.add(book); }
    }
    return merged;
  }

  Future<void> _addBook() async {
    if (_foundBook == null) return;
    final dao = ref.read(bookDaoProvider);
    await dao.insertBook(BooksCompanion(
      title: Value(_foundBook!.title),
      author: Value(_foundBook!.author),
      coverUrl: Value(_foundBook!.coverUrl),
      isbn: Value(_foundBook!.isbn),
      totalPages: Value(_foundBook!.totalPages ?? 0),
      currentPage: const Value(0),
      shelf: Value(Shelf.wantToRead),
      description: Value(_foundBook!.description),
    ));
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Scan ISBN'),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
          ),
          // Focus frame
          Center(
            child: Container(
              width: 250,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          if (_isSearching)
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text('Looking up book...', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          if (_hasError)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search_off, color: Colors.white, size: 48),
                  const SizedBox(height: 8),
                  const Text('Book not found', style: TextStyle(color: Colors.white)),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() { _hasError = false; _lastScannedIsbn = null; });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                  ),
                ],
              ),
            ),
          if (_foundBook != null && !_isSearching)
            Positioned(
              bottom: 40,
              left: 16,
              right: 16,
              child: _BookPreviewCard(
                book: _foundBook!,
                onAdd: _addBook,
                onDismiss: () => setState(() { _foundBook = null; _lastScannedIsbn = null; }),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookPreviewCard extends StatelessWidget {
  final BookResult book;
  final VoidCallback onAdd;
  final VoidCallback onDismiss;
  const _BookPreviewCard({required this.book, required this.onAdd, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: book.coverUrl != null
                  ? Image.network(book.coverUrl!, width: 48, height: 72, fit: BoxFit.cover,
                      errorBuilder: (_, e, s) => const Icon(Icons.book, size: 48))
                  : const Icon(Icons.book, size: 48),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2),
                  Text(book.author, style: TextStyle(color: Colors.grey[600])),
                  if (book.totalPages != null) Text('${book.totalPages} pages'),
                ],
              ),
            ),
            IconButton(onPressed: onDismiss, icon: const Icon(Icons.close)),
            FilledButton.tonal(onPressed: onAdd, child: const Text('Add')),
          ],
        ),
      ),
    );
  }
}
