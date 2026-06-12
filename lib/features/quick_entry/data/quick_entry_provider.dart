import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/dark_mode_provider.dart';

enum EntryType { note, quote, thought }

class QuickEntry {
  final String id;
  final EntryType type;
  final String content;
  final DateTime createdAt;
  final int? bookId;

  QuickEntry({
    required this.id,
    required this.type,
    required this.content,
    required this.createdAt,
    this.bookId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'content': content,
    'createdAt': createdAt.toIso8601String(),
    if (bookId != null) 'bookId': bookId,
  };

  factory QuickEntry.fromJson(Map<String, dynamic> json) => QuickEntry(
    id: json['id'] as String,
    type: EntryType.values.firstWhere((e) => e.name == json['type']),
    content: json['content'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    bookId: json['bookId'] as int?,
  );
}

final quickEntriesProvider = NotifierProvider<QuickEntriesNotifier, List<QuickEntry>>(QuickEntriesNotifier.new);

class QuickEntriesNotifier extends Notifier<List<QuickEntry>> {
  static const _storageKey = 'quick_entries';

  @override
  List<QuickEntry> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_storageKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => QuickEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> addEntry(EntryType type, String content, {int? bookId}) async {
    final entry = QuickEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      content: content,
      createdAt: DateTime.now(),
      bookId: bookId,
    );
    state = [entry, ...state];
    await _persist();
  }

  Future<void> deleteEntry(String id) async {
    state = state.where((e) => e.id != id).toList();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = jsonEncode(state.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, raw);
  }
}
