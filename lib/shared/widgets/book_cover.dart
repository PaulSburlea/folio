import 'dart:io';
import 'package:flutter/material.dart';

class BookCover extends StatelessWidget {
  final String? imageUrl;
  final double width;
  final double height;
  final int? bookId;

  const BookCover({
    super.key,
    this.imageUrl,
    this.width = 48,
    this.height = 68,
    this.bookId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = Container(
      width: width, height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.book_rounded, size: width * 0.45, color: theme.colorScheme.onSurface.withValues(alpha: 0.25)),
    );

    Widget image;
    if (imageUrl != null && imageUrl!.startsWith('http')) {
      image = Image.network(imageUrl!, width: width, height: height, fit: BoxFit.cover,
          errorBuilder: (_, e, s) => placeholder);
    } else if (imageUrl != null) {
      image = Image.file(File(imageUrl!), width: width, height: height, fit: BoxFit.cover,
          errorBuilder: (_, e, s) => placeholder);
    } else {
      image = placeholder;
    }

    final wrapped = ClipRRect(borderRadius: BorderRadius.circular(8), child: image);

    if (bookId != null) {
      return Hero(tag: 'book-cover-$bookId', child: wrapped);
    }

    return wrapped;
  }
}
