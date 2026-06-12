import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/app_database.dart';
import 'book_dao.dart';

final bookDaoProvider = Provider<BookDao>((ref) {
  final db = ref.watch(databaseProvider);
  return BookDao(db);
});

final booksByShelfProvider = StreamProvider.family<List<Book>, Shelf>((ref, shelf) {
  final dao = ref.watch(bookDaoProvider);
  return dao.watchBooksByShelf(shelf);
});

final allBooksProvider = FutureProvider<List<Book>>((ref) async {
  final dao = ref.watch(bookDaoProvider);
  return dao.getAllBooks();
});
