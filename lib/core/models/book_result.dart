class BookResult {
  final String title;
  final String author;
  final String? coverUrl;
  final String? isbn;
  final int? totalPages;
  final String? description;
  final String source;

  BookResult({
    required this.title,
    required this.author,
    this.coverUrl,
    this.isbn,
    this.totalPages,
    this.description,
    required this.source,
  });
}
