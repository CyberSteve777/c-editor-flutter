import 'package:c_editor/utils/json_syntax_highlight.dart';
import 'package:c_editor/utils/json_viewer_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const baseStyle = TextStyle(
    fontFamily: 'monospace',
    fontSize: 12,
    height: 1.5,
    color: Color(0xFFCCCCCC),
  );

  test('JSON syntax span colors keys, strings, and numbers', () {
    const source = '{\n  "aliases": ["Wave"],\n  "Count": 3\n}';
    final span = buildJsonViewerCodeSpan(
      text: source,
      baseStyle: baseStyle,
      brightness: Brightness.dark,
    );
    final leaves = flattenTextSpans(span);
    final byText = {for (final leaf in leaves) leaf.text!: leaf.style};

    expect(byText['"aliases"']?.color, const Color(0xFFD19A66)); // keys
    expect(byText['"Wave"']?.color, const Color(0xFF98C379)); // strings
    expect(byText['3']?.color, const Color(0xFF56B6C2)); // numbers
    expect(byText['3']?.color, isNot(byText['"Wave"']?.color));
    expect(byText['3']?.color, isNot(byText['"aliases"']?.color));
  });

  test('search highlights keep a background over syntax colors', () {
    const source = '{"Value": "before"}';
    final matches = findJsonViewerMatches(
      source,
      'before',
      const JsonViewerSearchOptions(),
    );
    final span = buildJsonViewerCodeSpan(
      text: source,
      baseStyle: baseStyle,
      brightness: Brightness.dark,
      searchMatches: matches,
      activeMatchIndex: 0,
      highlightStyle: baseStyle.copyWith(
        backgroundColor: const Color(0xFF224466),
        color: const Color(0xFFFFFFFF),
      ),
      activeHighlightStyle: baseStyle.copyWith(
        backgroundColor: const Color(0xFF4466AA),
        color: const Color(0xFFFFFFFF),
      ),
    );
    final matchLeaf = flattenTextSpans(
      span,
    ).firstWhere((leaf) => leaf.text == 'before');
    expect(matchLeaf.style?.backgroundColor, const Color(0xFF4466AA));
  });
}
