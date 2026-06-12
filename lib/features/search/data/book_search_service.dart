import '../../../core/models/book_result.dart';
import '../../../core/api/google_books_api.dart';
import '../../../core/api/open_library_api.dart';

class BookSearchService {
  final GoogleBooksApiService _googleBooks;
  final OpenLibraryApiService _openLibrary;

  BookSearchService({
    GoogleBooksApiService? googleBooks,
    OpenLibraryApiService? openLibrary,
  })  : _googleBooks = googleBooks ?? GoogleBooksApiService(),
        _openLibrary = openLibrary ?? OpenLibraryApiService();

  Future<List<BookResult>> search(String query) async {
    if (query.trim().isEmpty) return [];

    final results = await Future.wait([
      _safeSearch(_googleBooks.searchBooks(query)),
      _safeSearch(_openLibrary.searchBooks(query)),
    ]);

    return _mergeAndDeduplicate(results[0], results[1]);
  }

  Future<List<BookResult>> _safeSearch(Future<List<BookResult>> search) async {
    try {
      return await search;
    } catch (_) {
      return [];
    }
  }

  List<BookResult> _mergeAndDeduplicate(
    List<BookResult> googleResults,
    List<BookResult> openLibraryResults,
  ) {
    final seen = <String?>{};
    final merged = <BookResult>[];

    for (final book in googleResults) {
      final key = book.isbn ?? '${book.title}|${book.author}';
      if (!seen.contains(key)) {
        seen.add(key);
        merged.add(book);
      }
    }

    for (final book in openLibraryResults) {
      final key = book.isbn ?? '${book.title}|${book.author}';
      if (!seen.contains(key)) {
        seen.add(key);
        merged.add(book);
      }
    }

    return merged;
  }
}
