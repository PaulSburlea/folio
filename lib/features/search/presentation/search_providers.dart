import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/book_result.dart';
import '../data/book_search_service.dart';

final bookSearchServiceProvider = Provider<BookSearchService>((ref) {
  return BookSearchService();
});

final searchResultsProvider = FutureProvider.family<List<BookResult>, String>((ref, query) {
  final service = ref.watch(bookSearchServiceProvider);
  return service.search(query);
});
