import 'dart:convert';
import 'package:flutter_quill/flutter_quill.dart';

class NoteUtils {
  static String getPlainText(String content) {
    if (content.isEmpty) return '';
    try {
      final decoded = jsonDecode(content);
      if (decoded is List) {
        final doc = Document.fromJson(decoded);
        return doc.toPlainText().trim();
      }
    } catch (_) {}
    return content;
  }

  static String getDisplayTitle({
    required String title,
    required String content,
    String fallbackTitle = 'Untitled',
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isNotEmpty) return trimmedTitle;

    final plainText = getPlainText(content).trim();
    if (plainText.isEmpty) return fallbackTitle;

    final firstLine = plainText
        .split('\n')
        .firstWhere((line) => line.trim().isNotEmpty, orElse: () => plainText)
        .trim();
    return firstLine.isEmpty ? fallbackTitle : firstLine;
  }

  /// Returns a preview snippet without repeating the first line when the note
  /// has no explicit title (since that line is used as the display title).
  static String getPreviewSnippet({required String title, required String content}) {
    final plainText = getPlainText(content).trim();
    if (plainText.isEmpty) return '';

    if (title.trim().isNotEmpty) {
      return plainText;
    }

    final nonEmptyLines = plainText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (nonEmptyLines.length <= 1) return '';
    return nonEmptyLines.sublist(1).join('\n');
  }
}
