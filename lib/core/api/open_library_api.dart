import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/book_result.dart';

class OpenLibraryApiService {
  static const _searchUrl = 'https://openlibrary.org/search.json';
  static const _coverBase = 'https://covers.openlibrary.org/b/id';

  Future<List<BookResult>> searchBooks(String query) async {
    final uri = Uri.parse(_searchUrl).replace(queryParameters: {
      'q': query,
      'limit': '20',
    });

    final response = await http.get(uri, headers: {
      'Accept': 'application/json',
    });

    if (response.statusCode != 200) {
      throw Exception('Open Library API error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final docs = data['docs'] as List<dynamic>? ?? [];
    return docs.map((doc) => _parseDoc(doc as Map<String, dynamic>)).toList();
  }

  BookResult _parseDoc(Map<String, dynamic> doc) {
    final isbnList = doc['isbn'] as List<dynamic>?;
    final coverId = doc['cover_i'] as int?;

    return BookResult(
      title: doc['title'] as String? ?? 'Unknown',
      author: _authors(doc),
      coverUrl: coverId != null ? '$_coverBase/$coverId-M.jpg' : null,
      isbn: isbnList?.isNotEmpty == true ? isbnList!.first as String : null,
      totalPages: doc['number_of_pages_median'] as int?,
      description: null,
      source: 'open_library',
    );
  }

  String _authors(Map<String, dynamic> doc) {
    final authors = doc['author_name'] as List<dynamic>?;
    if (authors == null || authors.isEmpty) return 'Unknown Author';
    return authors.map((a) => a as String).join(', ');
  }
}
