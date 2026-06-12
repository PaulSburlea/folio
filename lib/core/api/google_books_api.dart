import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/book_result.dart';

class GoogleBooksApiService {
  static const _baseUrl = 'https://www.googleapis.com/books/v1/volumes';

  Future<List<BookResult>> searchBooks(String query) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'q': query,
      'maxResults': '20',
      'langRestrict': 'en',
    });

    final response = await http.get(uri, headers: {
      'Accept': 'application/json',
    });

    if (response.statusCode != 200) {
      throw Exception('Google Books API error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>? ?? [];
    return items.map((item) => _parseItem(item as Map<String, dynamic>)).toList();
  }

  BookResult _parseItem(Map<String, dynamic> item) {
    final volumeInfo = item['volumeInfo'] as Map<String, dynamic>? ?? {};
    final imageLinks = volumeInfo['imageLinks'] as Map<String, dynamic>? ?? {};
    final industryIds = volumeInfo['industryIdentifiers'] as List<dynamic>? ?? [];

    String? isbn;
    for (final id in industryIds) {
      final map = id as Map<String, dynamic>;
      if (map['type'] == 'ISBN_13') {
        isbn = map['identifier'] as String?;
        break;
      }
    }

    return BookResult(
      title: volumeInfo['title'] as String? ?? 'Unknown',
      author: _authors(volumeInfo),
      coverUrl: imageLinks['thumbnail'] as String?,
      isbn: isbn,
      totalPages: volumeInfo['pageCount'] as int?,
      description: volumeInfo['description'] as String?,
      source: 'google_books',
    );
  }

  String _authors(Map<String, dynamic> volumeInfo) {
    final authors = volumeInfo['authors'] as List<dynamic>?;
    if (authors == null || authors.isEmpty) return 'Unknown Author';
    return authors.map((a) => a as String).join(', ');
  }
}
