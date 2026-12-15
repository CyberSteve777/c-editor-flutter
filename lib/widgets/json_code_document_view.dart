import 'package:flutter/material.dart';
import 'package:re_editor/re_editor.dart';
import 'package:re_highlight/languages/json.dart';
import 'package:c_editor/utils/json_syntax_highlight.dart';

/// JSON document surface backed by [re_editor] so line numbers share layout
/// metrics with the code (read + edit).
class JsonCodeDocumentView extends StatelessWidget {
  const JsonCodeDocumentView({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.findController,
    required this.fontSize,
    required this.readOnly,
    this.onChanged,
  });

  final CodeLineEditingController controller;
  final CodeScrollController scrollController;
  final CodeFindController findController;
  final double fontSize;
  final bool readOnly;
  final ValueChanged<CodeLineEditingValue>? onChanged;

  static const fontFamily = 'monospace';
  static const fontHeight = 1.5;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    // CodeEditor padding applies only to the text pane; the line-number
    // indicator is a sibling flush to the left. On phones that clips wide
    // counters under rounded corners / edge insets, so pad the gutter itself.
    final leftInset = MediaQuery.viewPaddingOf(context).left;
    final gutterStyle = TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      height: fontHeight,
      color: scheme.onSurface.withValues(alpha: 0.5),
    );
    return CodeEditor(
      controller: controller,
      scrollController: scrollController,
      findController: findController,
      readOnly: readOnly,
      showCursorWhenReadOnly: false,
      wordWrap: true,
      autocompleteSymbols: false,
      chunkAnalyzer: const NonCodeChunkAnalyzer(),
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
      onChanged: onChanged,
      style: CodeEditorStyle(
        fontSize: fontSize,
        fontFamily: fontFamily,
        fontHeight: fontHeight,
        textColor: scheme.onSurface,
        backgroundColor: scheme.surface,
        selectionColor: scheme.primary.withValues(alpha: 0.35),
        highlightColor: scheme.primaryContainer.withValues(alpha: 0.75),
        cursorColor: scheme.primary,
        codeTheme: CodeHighlightTheme(
          languages: {
            'json': CodeHighlightThemeMode(mode: langJson),
          },
          theme: jsonEditorHighlightTheme(brightness),
        ),
      ),
      indicatorBuilder: (context, editingController, chunkController, notifier) {
        return Padding(
          padding: EdgeInsets.only(left: 12 + leftInset, right: 10),
          child: DefaultCodeLineNumber(
            controller: editingController,
            notifier: notifier,
            // Default is 3; keep room for 4+ digit counters in large levels.
            minNumberCount: 4,
            textStyle: gutterStyle,
            focusedTextStyle: gutterStyle.copyWith(
              color: scheme.onSurface.withValues(alpha: 0.75),
            ),
          ),
        );
      },
    );
  }
}
