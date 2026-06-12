import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  final String apiKey;
  static const _baseUrl = 'https://api.deepseek.com/v1/chat/completions';

  AIService({required this.apiKey});

  Future<String> summarizeNotes(String bookTitle, String notes) async {
    final response = await _chat([
      {
        'role': 'system',
        'content': 'You are a helpful reading assistant. Summarize the key ideas from the reader\'s notes about a book.',
      },
      {
        'role': 'user',
        'content': 'Book: $bookTitle\n\nNotes and quotes from the reader:\n$notes\n\nPlease provide a concise summary of the main ideas and insights.',
      },
    ]);
    return response;
  }

  Future<String> getRecommendation(String readingHistory) async {
    final response = await _chat([
      {
        'role': 'system',
        'content': 'You are a knowledgeable book recommender. Suggest 3 books based on the reader\'s history.',
      },
      {
        'role': 'user',
        'content': 'Books I\'ve recently read:\n$readingHistory\n\nSuggest 3 books I might enjoy. For each, explain briefly why.',
      },
    ]);
    return response;
  }

  Future<bool> validateKey() async {
    try {
      await _chat([{'role': 'user', 'content': 'Hello'}]);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String> _chat(List<Map<String, dynamic>> messages) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'deepseek-chat',
        'messages': messages,
        'max_tokens': 1000,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('AI API error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>;
    if (choices.isEmpty) throw Exception('No response from AI');

    return (choices.first as Map<String, dynamic>)['message']['content'] as String;
  }
}
