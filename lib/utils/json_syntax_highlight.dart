import 'package:flutter/material.dart';
import 'package:re_highlight/languages/json.dart';
import 'package:re_highlight/re_highlight.dart';
import 'package:re_highlight/styles/atom-one-dark.dart';
import 'package:re_highlight/styles/atom-one-light.dart';
import 'package:c_editor/utils/json_viewer_search.dart';

final Highlight _jsonHighlighter = Highlight()
  ..registerLanguage('json', langJson);

/// Atom One themes use the same orange for JSON `attr` (keys) and `number`.
/// Override number (and keep string green) so digits stay visually distinct.
Map<String, TextStyle> jsonSyntaxTheme(Brightness brightness) {
  final source =
      brightness == Brightness.dark ? atomOneDarkTheme : atomOneLightTheme;
  final numberColor = brightness == Brightness.dark
      ? const Color(0xFF56B6C2) // cyan; strings stay green, keys amber
      : const Color(0xFF0184BB);
  final stringColor = brightness == Brightness.dark
      ? const Color(0xFF98C379)
      : const Color(0xFF50A14F);
  final attrColor = brightness == Brightness.dark
      ? const Color(0xFFD19A66)
      : const Color(0xFF986801);
  return {
    for (final entry in source.entries)
      entry.key: entry.value.copyWith(backgroundColor: null),
    'number': TextStyle(color: numberColor),
    'string': TextStyle(color: stringColor),
    'attr': TextStyle(color: attrColor),
    'literal': TextStyle(color: numberColor),
  };
}

/// Theme map for [re_editor] / [re_highlight] without search overlays.
Map<String, TextStyle> jsonEditorHighlightTheme(Brightness brightness) =>
    jsonSyntaxTheme(brightness);

TextSpan buildJsonSyntaxSpan({
  required String text,
  required TextStyle baseStyle,
  required Brightness brightness,
}) {
  if (text.isEmpty) {
    return TextSpan(text: text, style: baseStyle);
  }
  final result = _jsonHighlighter.highlight(code: text, language: 'json');
  final renderer = TextSpanRenderer(baseStyle, jsonSyntaxTheme(brightness));
  result.render(renderer);
  return renderer.span ?? TextSpan(text: text, style: baseStyle);
}

/// Flat leaf spans with inherited styles resolved.
List<TextSpan> flattenTextSpans(TextSpan root) {
  final out = <TextSpan>[];
  void walk(TextSpan span, TextStyle? inherited) {
    final style = inherited?.merge(span.style) ?? span.style;
    final text = span.text;
    if (text != null && text.isNotEmpty) {
      out.add(TextSpan(text: text, style: style));
    }
    final children = span.children;
    if (children == null) return;
    for (final child in children) {
      if (child is TextSpan) {
        walk(child, style);
      } else {
        final plain = child.toPlainText();
        if (plain.isNotEmpty) {
          out.add(TextSpan(text: plain, style: style));
        }
      }
    }
  }

  walk(root, null);
  return out;
}

/// Syntax-colored JSON with optional search-match backgrounds.
TextSpan buildJsonViewerCodeSpan({
  required String text,
  required TextStyle baseStyle,
  required Brightness brightness,
  List<JsonViewerTextMatch> searchMatches = const [],
  int activeMatchIndex = 0,
  TextStyle? highlightStyle,
  TextStyle? activeHighlightStyle,
}) {
  final syntax = buildJsonSyntaxSpan(
    text: text,
    baseStyle: baseStyle,
    brightness: brightness,
  );
  if (searchMatches.isEmpty ||
      highlightStyle == null ||
      activeHighlightStyle == null) {
    final flat = flattenTextSpans(syntax);
    if (flat.isEmpty) {
      return TextSpan(text: text, style: baseStyle);
    }
    if (flat.length == 1) return flat.first;
    return TextSpan(style: baseStyle, children: flat);
  }

  final activeMatch =
      activeMatchIndex >= 0 && activeMatchIndex < searchMatches.length
      ? searchMatches[activeMatchIndex]
      : null;

  final leaves = flattenTextSpans(syntax);
  final out = <InlineSpan>[];
  var offset = 0;
  for (final leaf in leaves) {
    final leafText = leaf.text ?? '';
    if (leafText.isEmpty) continue;
    final leafStart = offset;
    final leafEnd = offset + leafText.length;
    offset = leafEnd;

    final overlapping = <({int start, int end, bool active})>[];
    for (final match in searchMatches) {
      final start = match.start.clamp(leafStart, leafEnd);
      final end = match.end.clamp(leafStart, leafEnd);
      if (start >= end) continue;
      overlapping.add((
        start: start - leafStart,
        end: end - leafStart,
        active:
            activeMatch != null &&
            activeMatch.start == match.start &&
            activeMatch.end == match.end,
      ));
    }

    if (overlapping.isEmpty) {
      out.add(leaf);
      continue;
    }

    overlapping.sort((a, b) => a.start.compareTo(b.start));
    var cursor = 0;
    for (final range in overlapping) {
      if (range.start > cursor) {
        out.add(
          TextSpan(
            text: leafText.substring(cursor, range.start),
            style: leaf.style,
          ),
        );
      }
      out.add(
        TextSpan(
          text: leafText.substring(range.start, range.end),
          style: range.active ? activeHighlightStyle : highlightStyle,
        ),
      );
      cursor = range.end;
    }
    if (cursor < leafText.length) {
      out.add(
        TextSpan(text: leafText.substring(cursor), style: leaf.style),
      );
    }
  }

  if (out.isEmpty) {
    return TextSpan(text: text, style: baseStyle);
  }
  return TextSpan(style: baseStyle, children: out);
}
