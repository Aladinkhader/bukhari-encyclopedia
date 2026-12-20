
import 'package:flutter/material.dart';

class SearchQueryHighlighter extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle? style;
  final Color highlightColor;

  const SearchQueryHighlighter({
    super.key,
    required this.text,
    required this.query,
    this.style,
    this.highlightColor = const Color(0xFFFFE082),
  });

  @override
  Widget build(BuildContext context) {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      return Text(
        text,
        style: style,
        textDirection: TextDirection.rtl,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = trimmedQuery.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;

    while (start < text.length) {
      final match = lowerText.indexOf(lowerQuery, start);

      if (match == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }

      if (match > start) {
        spans.add(
          TextSpan(text: text.substring(start, match)),
        );
      }

      spans.add(
        TextSpan(
          text: text.substring(match, match + lowerQuery.length),
          style: TextStyle(
            backgroundColor: highlightColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      start = match + lowerQuery.length;
    }

    return RichText(
      textDirection: TextDirection.rtl,
      text: TextSpan(
        style: DefaultTextStyle.of(context).style.merge(style),
        children: spans,
      ),
    );
  }
}
