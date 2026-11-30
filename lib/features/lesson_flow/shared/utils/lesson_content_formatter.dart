import 'dart:convert';

class LessonContentFormatter {
  LessonContentFormatter._();

  static String toPlainText(String content) {
    final input = content.trim();

    if (input.isEmpty) return '';

    // Convert Quill Delta JSON into readable text.
    try {
      final decoded = jsonDecode(input);

      if (decoded is List) {
        final buffer = StringBuffer();

        for (final operation in decoded) {
          if (operation is Map && operation['insert'] is String) {
            buffer.write(operation['insert']);
          }
        }

        return buffer.toString().trim();
      }
    } catch (_) {
      // Continue processing if the content isn't JSON.
    }

    // Convert HTML content into readable text.
    return input
        .replaceAll(
          RegExp(r'<br\s*/?>', caseSensitive: false),
          '\n',
        )
        .replaceAll(
          RegExp(r'</(p|div|li|h[1-6])\s*>', caseSensitive: false),
          '\n',
        )
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }
}
