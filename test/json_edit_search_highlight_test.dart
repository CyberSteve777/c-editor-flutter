import 'dart:convert';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/json_viewer_screen.dart';
import 'package:c_editor/widgets/json_code_document_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _jsonViewer(PvzLevelFile level) {
  return MaterialApp(
    theme: ThemeData(platform: TargetPlatform.windows),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: JsonViewerScreen(
      fileName: 'test.json',
      filePath: 'test.json',
      levelFile: level,
      onBack: () {},
      saveLevel: (_, _) async {},
    ),
  );
}

PvzLevelFile _singleObjectLevel(Map<String, dynamic> data) {
  return PvzLevelFile(
    objects: [
      PvzObject(aliases: ['TestObject'], objClass: 'TestClass', objData: data),
    ],
  );
}

Finder _matchCounter(WidgetTester tester, int index, int count) {
  final l10n = AppLocalizations.of(
    tester.element(find.byType(JsonViewerScreen)),
  )!;
  return find.text(l10n.jsonViewerMatchCounter(index, count));
}

final _documentFinder = find.byKey(const Key('jsonCodeDocument'));

JsonCodeDocumentView _document(WidgetTester tester) =>
    tester.widget<JsonCodeDocumentView>(_documentFinder);

CodeLineEditingController _codeController(WidgetTester tester) =>
    _document(tester).controller;

CodeFindController _findController(WidgetTester tester) =>
    _document(tester).findController;

Finder _searchField() => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.hintText == 'Search',
);

Finder _replaceField() => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.hintText == 'Replace',
);

Future<void> _openEdit(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.more_vert));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Edit'));
  await tester.pumpAndSettle();
}

/// CodeFindController searches on a real isolate, so wait outside fake async
/// until the result matches the current pattern and document text.
Future<void> _settleFind(WidgetTester tester) async {
  final find = _findController(tester);
  final controller = _codeController(tester);
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    final value = find.value;
    final result = value?.result;
    if (result != null &&
        result.option == value!.option &&
        result.codeLines.equals(controller.codeLines)) {
      return;
    }
  }
  fail('CodeFindController did not finish searching');
}

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(_searchField(), query);
  await tester.pump();
  await _settleFind(tester);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('raw and edit modes share one code editor', (tester) async {
    await tester.pumpWidget(_jsonViewer(_singleObjectLevel({'Value': 'a'})));
    await tester.pumpAndSettle();

    expect(_documentFinder, findsOneWidget);
    expect(find.byType(CodeEditor), findsOneWidget);
    expect(find.byType(SelectionArea), findsNothing);
    expect(_document(tester).readOnly, isTrue);
    final controller = _codeController(tester);
    expect(controller.text, contains('"Value": "a"'));
    expect(controller.options.indentSize, 4);

    await _openEdit(tester);

    expect(find.byType(CodeEditor), findsOneWidget);
    expect(_document(tester).readOnly, isFalse);
    expect(_codeController(tester), same(controller));
    expect(tester.takeException(), isNull);
  });

  testWidgets('raw-mode search drives the code find controller', (
    tester,
  ) async {
    await tester.pumpWidget(
      _jsonViewer(_singleObjectLevel({'First': 'chill', 'Second': 'chilly'})),
    );
    await tester.pumpAndSettle();

    await _search(tester, 'chill');
    var value = _findController(tester).value;
    expect(value?.option.pattern, 'chill');
    expect(value?.option.regex, isFalse);
    expect(value?.option.caseSensitive, isFalse);
    expect(value?.result?.matches, hasLength(2));
    expect(_matchCounter(tester, 1, 2), findsOneWidget);

    await tester.tap(find.byTooltip('Next match'));
    await tester.pump();
    expect(_findController(tester).value?.result?.index, 1);
    expect(_matchCounter(tester, 2, 2), findsOneWidget);

    await tester.tap(find.byTooltip('Previous match'));
    await tester.pump();
    expect(_findController(tester).value?.result?.index, 0);

    // Whole words is sent as an escaped \b...\b regex.
    await tester.tap(find.byTooltip('Words'));
    await tester.pump();
    await _settleFind(tester);
    value = _findController(tester).value;
    expect(value?.option.pattern, r'\bchill\b');
    expect(value?.option.regex, isTrue);
    expect(value?.result?.matches, hasLength(1));

    // Clearing the query closes the find controller.
    await tester.enterText(_searchField(), '');
    await tester.pump();
    expect(_findController(tester).value, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit-mode search follows text edits and replaces matches', (
    tester,
  ) async {
    final level = _singleObjectLevel({
      'Padding': 'frost',
      'First': 'chill',
      'Second': 'chill',
    });
    await tester.pumpWidget(_jsonViewer(level));
    await tester.pumpAndSettle();
    await _openEdit(tester);

    await _search(tester, 'chill');
    expect(_findController(tester).value?.result?.matches, hasLength(2));

    final controller = _codeController(tester);
    controller.text = controller.text.replaceFirst('"First": "chill"', '');
    await tester.pump();
    await _settleFind(tester);
    expect(_findController(tester).value?.result?.matches, hasLength(1));

    controller.text = controller.text.replaceFirst(
      '"Second"',
      '"First": "chill", "Second"',
    );
    await tester.pump();
    await _settleFind(tester);
    expect(_findController(tester).value?.result?.matches, hasLength(2));

    await tester.enterText(_replaceField(), 'warm');
    await tester.tap(find.byIcon(Icons.find_replace));
    await tester.pump();
    await _settleFind(tester);
    expect('warm'.allMatches(controller.text), hasLength(1));
    expect('chill'.allMatches(controller.text), hasLength(1));
    expect(_findController(tester).value?.result?.matches, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit-mode replace all keeps the document shape', (tester) async {
    await tester.pumpWidget(
      _jsonViewer(_singleObjectLevel({'First': 'before', 'Second': 'before'})),
    );
    await tester.pumpAndSettle();
    await _openEdit(tester);

    final controller = _codeController(tester);
    final originalNewlines = '\n'.allMatches(controller.text).length;
    await _search(tester, 'before');
    await tester.enterText(_replaceField(), 'after');
    await tester.tap(find.byTooltip('Replace all'));
    await tester.pump();

    expect(controller.text, isNot(contains('before')));
    expect('after'.allMatches(controller.text), hasLength(2));
    expect(controller.text.endsWith('\n'), isFalse);
    expect('\n'.allMatches(controller.text), hasLength(originalNewlines));
    expect(tester.takeException(), isNull);
  });

  testWidgets('replacing a match does not append a trailing newline', (
    tester,
  ) async {
    await tester.pumpWidget(
      _jsonViewer(_singleObjectLevel({'Value': 'before'})),
    );
    await tester.pumpAndSettle();
    await _openEdit(tester);

    final controller = _codeController(tester);
    final originalNewlines = '\n'.allMatches(controller.text).length;
    await _search(tester, 'before');
    await tester.enterText(_replaceField(), 'after');
    await tester.tap(find.byIcon(Icons.find_replace));
    await tester.pump();

    expect(controller.text, contains('"after"'));
    expect(controller.text.endsWith('\n'), isFalse);
    expect('\n'.allMatches(controller.text), hasLength(originalNewlines));
    expect(tester.takeException(), isNull);
  });

  testWidgets('code search scrolls to matches in wrapped JSON', (tester) async {
    tester.view.physicalSize = const Size(480, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const query = 'wrapped-target';
    final filler = List.filled(80, 'padding').join(' ');
    final level = _singleObjectLevel({
      for (var i = 0; i < 12; i++) 'Before$i': filler,
      'First': query,
      for (var i = 0; i < 12; i++) 'Between$i': filler,
      'Second': query,
    });
    await tester.pumpWidget(_jsonViewer(level));
    await tester.pumpAndSettle();
    await _openEdit(tester);

    final scroller = _document(tester).scrollController.verticalScroller;
    expect(scroller.offset, 0);

    await _search(tester, query);
    await tester.pumpAndSettle();
    final firstOffset = scroller.offset;
    expect(firstOffset, greaterThan(0));

    final next = find.byTooltip('Next match');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(scroller.offset, greaterThan(firstOffset));
    expect(tester.takeException(), isNull);
  });

  testWidgets('entering JSON edit mode keeps the reading scroll position', (
    tester,
  ) async {
    final level = PvzLevelFile(
      objects: List.generate(
        120,
        (index) => PvzObject(
          aliases: ['TestObject$index'],
          objClass: 'TestClass',
          objData: {
            'Index': index,
            'Value': 'A sufficiently long JSON value for scrolling $index',
          },
        ),
      ),
    );
    await tester.pumpWidget(_jsonViewer(level));
    await tester.pumpAndSettle();

    final scroller = _document(tester).scrollController.verticalScroller;
    scroller.jumpTo(900);
    await tester.pumpAndSettle();
    final before = scroller.offset;
    expect(before, greaterThan(0));

    await _openEdit(tester);

    // The replace row shrinks the viewport; re_editor re-aligns to a line edge.
    final lineHeight = JsonCodeDocumentView.fontHeight * 12;
    expect(
      _document(tester).scrollController.verticalScroller.offset,
      closeTo(before, lineHeight + 0.5),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('structured mode keeps the object list and its own search', (
    tester,
  ) async {
    await tester.pumpWidget(
      _jsonViewer(_singleObjectLevel({'Value': 'before'})),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.data_object));
    await tester.pumpAndSettle();

    expect(_documentFinder, findsNothing);
    expect(find.byType(ListView), findsOneWidget);

    await tester.enterText(_searchField(), 'before');
    await tester.pumpAndSettle();
    expect(_matchCounter(tester, 1, 1), findsOneWidget);

    // Back to raw view: the code editor takes over the search.
    await tester.tap(find.byIcon(Icons.list));
    await tester.pumpAndSettle();
    await _settleFind(tester);
    expect(_findController(tester).value?.option.pattern, 'before');
    expect(_findController(tester).value?.result?.matches, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('discarding edits restores the level JSON in the reader', (
    tester,
  ) async {
    final level = _singleObjectLevel({'Value': 'before'});
    await tester.pumpWidget(_jsonViewer(level));
    await tester.pumpAndSettle();
    await _openEdit(tester);

    _codeController(tester).text = '{ discarded';
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(_document(tester).readOnly, isTrue);
    expect(
      _codeController(tester).text,
      const JsonEncoder.withIndent('    ').convert(level.toJson()),
    );
    expect(tester.takeException(), isNull);
  });
}
