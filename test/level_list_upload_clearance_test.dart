import 'dart:io';

import 'package:c_editor/bloc/settings/settings_cubit.dart';
import 'package:c_editor/data/repository/level_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/level_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

String _fileName(int index) => 'clearance_${index.toString().padLeft(2, '0')}';

Finder _fileCard(int index) => find
    .ancestor(of: find.text(_fileName(index)), matching: find.byType(Card))
    .first;

Finder _fileSurface(int index) => find
    .descendant(of: _fileCard(index), matching: find.byType(Material))
    .first;

Finder _uploadButton() => find.byWidgetPredicate(
  (widget) => widget is FloatingActionButton && widget.heroTag == 'uploadLevel',
);

ScrollController _listController(WidgetTester tester) =>
    tester.widget<ListView>(find.byType(ListView)).controller!;

EdgeInsets _listPadding(WidgetTester tester) => tester
    .widget<ListView>(find.byType(ListView))
    .padding!
    .resolve(TextDirection.ltr);

Future<void> _resizeForBaselineGap(
  WidgetTester tester, {
  required int lastFile,
  double gap = 0,
}) async {
  expect(_listController(tester).offset, 0);
  final listRect = tester.getRect(find.byType(ListView));
  // The Card bounds include its bottom margin. Measure the normal content
  // extent with the original 16px padding, independent of any FAB clearance.
  final baselineHeight =
      tester.getRect(_fileCard(lastFile)).bottom - listRect.top + 16;
  final size = tester.view.physicalSize;
  tester.view.physicalSize = Size(
    size.width,
    size.height + baselineHeight + gap - listRect.height,
  );
  await tester.pumpAndSettle();
}

Future<void> _openLibrary(
  WidgetTester tester, {
  required int fileCount,
  Size size = const Size(720, 900),
  double bottomInset = 0,
  bool returningFromLevel = false,
  bool returningAtEnd = false,
  double returnScrollOffset = 60,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = FakeViewPadding(bottom: bottomInset);
  tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
  addTearDown(tester.view.reset);

  // Use an isolated real library so the actual loading and list-building paths
  // are exercised, without touching the user's files or adding a test-only API.
  final library = (await tester.runAsync(() async {
    final directory = await Directory.systemTemp.createTemp(
      'level_list_clearance_',
    );
    for (var index = 0; index < fileCount; index++) {
      await File(
        p.join(directory.path, '${_fileName(index)}.json'),
      ).writeAsString('{}');
    }
    return directory;
  }))!;
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() => library.delete(recursive: true));
  });

  SharedPreferences.setMockInitialValues({
    'folder_path': library.path,
    'locale': 'en',
    'theme_mode': 'light',
  });
  final prefs = await SharedPreferences.getInstance();
  await LevelRepository.preloadLibrarySettings(prefs);
  final settings = SettingsCubit(prefs);
  addTearDown(settings.close);

  Future<void> mountLibrary({
    required bool afterLevelReturn,
    required double offset,
    int returnedFile = 0,
  }) async {
    await tester.pumpWidget(
      BlocProvider.value(
        value: settings,
        child: MaterialApp(
          locale: const Locale('en'),
          theme: ThemeData(platform: TargetPlatform.android),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LevelListScreen(
            returnToLevelPath: afterLevelReturn
                ? p.join(library.path, '${_fileName(returnedFile)}.json')
                : '',
            returnToScrollOffset: afterLevelReturn ? offset : 0,
            showUploadAfterLevelReturn: afterLevelReturn,
            onLevelClick: (_, _, _, _, _) {},
            onAboutClick: () {},
            onPluginsClick: () {},
            onLanguageTap: (_) {},
          ),
        ),
      ),
    );

    // Let directory I/O finish before settling the loading indicator.
    for (var attempt = 0; attempt < 100; attempt++) {
      await tester.pump();
      if (find.byType(ListView).evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(find.byType(ListView), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  if (returningAtEnd) {
    // Capture the actual bottom offset in this viewport, then recreate the
    // screen exactly as the app does after exiting the last opened level.
    await mountLibrary(afterLevelReturn: false, offset: 0);
    final controller = _listController(tester);
    final originalEnd = controller.position.maxScrollExtent;
    expect(originalEnd, greaterThan(0));
    controller.jumpTo(originalEnd);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await mountLibrary(
      afterLevelReturn: true,
      offset: originalEnd,
      returnedFile: fileCount - 1,
    );
  } else {
    await mountLibrary(
      afterLevelReturn: returningFromLevel,
      offset: returnScrollOffset,
    );
  }
}

void main() {
  for (final (width, bottomInset) in [(420.0, 0.0), (720.0, 24.0)]) {
    testWidgets(
      'a full first viewport retains its action toward the end and releases clearance on reversal at width $width',
      (tester) async {
        const fileCount = 5;
        await _openLibrary(
          tester,
          fileCount: fileCount,
          size: Size(width, 900),
          bottomInset: bottomInset,
        );

        // Resize the real page so these rows plus the former 16px bottom padding
        // exactly fill the list. Before the fix this made the list unscrollable
        // while its final file overlapped the floating action.
        await _resizeForBaselineGap(tester, lastFile: fileCount - 1);

        final controller = _listController(tester);
        final scrollExtent = controller.position.maxScrollExtent;
        final buttonRect = tester.getRect(_uploadButton());
        final listRect = tester.getRect(find.byType(ListView));
        expect(
          tester.getRect(_fileCard(fileCount - 1)).bottom + 16,
          closeTo(listRect.bottom, .01),
        );
        expect(controller.offset, 0);
        expect(scrollExtent, greaterThan(0));
        // The bottom navigation bar already consumes the system safe inset.
        expect(_listPadding(tester).bottom, 76);
        expect(
          tester.getRect(_fileSurface(fileCount - 1)).bottom,
          greaterThan(buttonRect.top),
        );
        expect(_uploadButton().hitTestable(), findsOneWidget);

        await tester.drag(find.byType(ListView), const Offset(0, -40));
        await tester.pumpAndSettle();
        expect(controller.offset, greaterThan(0));
        expect(
          _uploadButton().hitTestable(),
          findsOneWidget,
          reason: 'Browsing toward the end keeps the action in its own row',
        );
        expect(_listPadding(tester).bottom, 76);
        expect(controller.position.maxScrollExtent, closeTo(scrollExtent, .01));

        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(_fileSurface(fileCount - 1)).bottom,
          lessThanOrEqualTo(buttonRect.top - 16 + .01),
        );
        expect(tester.getRect(find.byType(ListView)), listRect);

        final lastFileMenu = find.descendant(
          of: _fileCard(fileCount - 1),
          matching: find.byIcon(Icons.more_vert),
        );
        expect(lastFileMenu.hitTestable(), findsOneWidget);
        expect(tester.getRect(lastFileMenu).overlaps(buttonRect), isFalse);
        await tester.tap(lastFileMenu);
        await tester.pumpAndSettle();
        expect(find.text('Rename'), findsOneWidget);
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();

        // Reverse while still inside the former 60px clearance. Assert before
        // releasing the pointer so inertia cannot carry an old implementation
        // out of the end region and make it appear to hide immediately.
        final reversal = await tester.startGesture(
          tester.getCenter(find.byType(ListView)),
        );
        await reversal.moveBy(const Offset(0, 20));
        await tester.pump();
        await reversal.moveBy(const Offset(0, 4));
        await tester.pump();
        expect(_uploadButton().hitTestable(), findsNothing);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, closeTo(0, .01));
        await reversal.up();
        await tester.pumpAndSettle();
        expect(controller.offset, closeTo(0, .01));
        expect(_uploadButton().hitTestable(), findsNothing);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        await tester.pump(const Duration(milliseconds: 500));
        expect(
          _uploadButton().hitTestable(),
          findsNothing,
          reason: 'Clamping back to zero must not reveal the hidden action',
        );
        expect(controller.position.maxScrollExtent, closeTo(0, .01));

        // Continuing toward the top keeps it hidden; a new gesture toward the
        // list end can reveal it again and recreate only the needed clearance.
        await tester.drag(find.byType(ListView), const Offset(0, 40));
        await tester.pumpAndSettle();
        expect(_uploadButton().hitTestable(), findsNothing);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        await tester.drag(find.byType(ListView), const Offset(0, -40));
        await tester.pumpAndSettle();
        expect(
          _uploadButton().hitTestable(),
          findsOneWidget,
          reason: 'A new gesture toward the end can reveal the action again',
        );
        expect(_listPadding(tester).bottom, 76);
        expect(controller.position.maxScrollExtent, closeTo(scrollExtent, .01));
        expect(tester.getRect(_uploadButton()), buttonRect);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'a long library keeps its normal footer at width $width with inset $bottomInset',
      (tester) async {
        const fileCount = 30;
        await _openLibrary(
          tester,
          fileCount: fileCount,
          size: Size(width, 720),
          bottomInset: bottomInset,
        );

        final controller = _listController(tester);
        final scrollExtent = controller.position.maxScrollExtent;
        expect(scrollExtent, greaterThan(0));
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(_uploadButton().hitTestable(), findsOneWidget);

        await tester.drag(find.byType(ListView), const Offset(0, -80));
        await tester.pumpAndSettle();
        expect(_uploadButton().hitTestable(), findsNothing);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, closeTo(scrollExtent, .01));

        controller.jumpTo(scrollExtent);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(_fileCard(fileCount - 1)).bottom + 16,
          closeTo(tester.getRect(find.byType(ListView)).bottom, .01),
          reason: 'An already scrollable list must not gain an empty footer',
        );

        controller.jumpTo(0);
        await tester.pumpAndSettle();
        expect(_uploadButton().hitTestable(), findsOneWidget);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, closeTo(scrollExtent, .01));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'returning to the last file can scroll it clear without hiding the upload action at width $width',
      (tester) async {
        const fileCount = 30;
        await _openLibrary(
          tester,
          fileCount: fileCount,
          size: Size(width, 720),
          bottomInset: bottomInset,
          returningAtEnd: true,
        );

        final controller = _listController(tester);
        final baseEnd = controller.offset;
        final listRect = tester.getRect(find.byType(ListView));
        final buttonRect = tester.getRect(_uploadButton());
        expect(baseEnd, greaterThan(0));
        expect(_uploadButton().hitTestable(), findsOneWidget);
        expect(_listPadding(tester).bottom, 76);
        expect(controller.position.extentAfter, closeTo(60, .01));
        expect(
          tester.getRect(_fileCard(fileCount - 1)).bottom + 16,
          closeTo(listRect.bottom, .01),
          reason: 'Returning preserves the original browsing position',
        );

        await tester.drag(find.byType(ListView), const Offset(0, -90));
        await tester.pumpAndSettle();
        expect(controller.offset, greaterThan(baseEnd));
        expect(controller.position.extentAfter, closeTo(0, .01));
        expect(_uploadButton().hitTestable(), findsOneWidget);
        expect(_listPadding(tester).bottom, 76);
        expect(
          tester.getRect(_fileSurface(fileCount - 1)).bottom,
          lessThanOrEqualTo(buttonRect.top - 16 + .01),
        );
        expect(tester.getRect(find.byType(ListView)), listRect);

        final lastFileMenu = find.descendant(
          of: _fileCard(fileCount - 1),
          matching: find.byIcon(Icons.more_vert),
        );
        expect(lastFileMenu.hitTestable(), findsOneWidget);
        expect(tester.getRect(lastFileMenu).overlaps(buttonRect), isFalse);
        await tester.tap(lastFileMenu);
        await tester.pumpAndSettle();
        expect(find.text('Rename'), findsOneWidget);
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();

        final reversal = await tester.startGesture(
          tester.getCenter(find.byType(ListView)),
        );
        await reversal.moveBy(const Offset(0, 20));
        await tester.pump();
        await reversal.moveBy(const Offset(0, 4));
        await tester.pump();
        expect(_uploadButton().hitTestable(), findsNothing);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, closeTo(baseEnd, .01));
        await reversal.up();
        await tester.pumpAndSettle();
        expect(controller.offset, lessThanOrEqualTo(baseEnd + .01));
        expect(controller.offset, greaterThan(0));
        expect(_uploadButton().hitTestable(), findsNothing);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, closeTo(baseEnd, .01));

        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(_uploadButton().hitTestable(), findsNothing);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(
          tester.getRect(_fileCard(fileCount - 1)).bottom + 16,
          closeTo(listRect.bottom, .01),
        );

        controller.jumpTo(0);
        await tester.pumpAndSettle();
        expect(_uploadButton().hitTestable(), findsOneWidget);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'short-list clearance starts only when its painted card overlaps at width $width',
      (tester) async {
        const lastFile = 4;
        await _openLibrary(
          tester,
          fileCount: lastFile + 1,
          size: Size(width, 900),
          bottomInset: bottomInset,
        );

        // Place the card one pixel above the action. The Card's outer margin
        // overlaps here, but its painted surface does not need extra space.
        final gap =
            tester.getRect(_uploadButton()).top -
            tester.getRect(_fileSurface(lastFile)).bottom;
        final initialSize = tester.view.physicalSize;
        tester.view.physicalSize = Size(width, initialSize.height - gap + 1);
        await tester.pumpAndSettle();
        final controller = _listController(tester);
        expect(
          tester.getRect(_uploadButton()).top -
              tester.getRect(_fileSurface(lastFile)).bottom,
          closeTo(1, .01),
        );
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, 0);

        final clearSize = tester.view.physicalSize;
        tester.view.physicalSize = Size(width, clearSize.height - 2);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(_fileSurface(lastFile)).bottom -
              tester.getRect(_uploadButton()).top,
          closeTo(1, .01),
        );
        expect(_listPadding(tester).bottom, 76);
        expect(controller.position.maxScrollExtent, greaterThan(0));

        // Resizing back must discard the temporary scroll range as well.
        tester.view.physicalSize = clearSize;
        await tester.pumpAndSettle();
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, 0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'one pixel of native scrolling does not add a footer at width $width',
      (tester) async {
        const lastFile = 4;
        await _openLibrary(
          tester,
          fileCount: lastFile + 1,
          size: Size(width, 900),
          bottomInset: bottomInset,
        );

        await _resizeForBaselineGap(tester, lastFile: lastFile, gap: -1);
        final controller = _listController(tester);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, closeTo(1, .01));
        expect(_uploadButton().hitTestable(), findsOneWidget);

        // Exactly fitting rows qualify again once that native scroll vanishes.
        final size = tester.view.physicalSize;
        tester.view.physicalSize = Size(width, size.height + 1);
        await tester.pumpAndSettle();
        expect(_listPadding(tester).bottom, 76);
        expect(controller.position.maxScrollExtent, greaterThan(1));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'a short library with room below its files remains unscrollable',
    (tester) async {
      await _openLibrary(tester, fileCount: 1);

      final controller = _listController(tester);
      expect(controller.position.maxScrollExtent, 0);
      expect(_listPadding(tester), const EdgeInsets.all(16));
      expect(_uploadButton().hitTestable(), findsOneWidget);
      expect(
        tester.getRect(_fileCard(0)).bottom,
        lessThan(tester.getRect(_uploadButton()).top - 16),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'resizing out of overlap clears the hidden-at-top state and recalculates clearance',
    (tester) async {
      const lastFile = 4;
      await _openLibrary(
        tester,
        fileCount: lastFile + 1,
        size: const Size(720, 900),
        bottomInset: 24,
      );
      await _resizeForBaselineGap(tester, lastFile: lastFile);
      final fullSize = tester.view.physicalSize;
      final controller = _listController(tester);
      expect(_uploadButton().hitTestable(), findsOneWidget);
      expect(_listPadding(tester).bottom, 76);

      await tester.drag(find.byType(ListView), const Offset(0, -40));
      await tester.pumpAndSettle();
      expect(_uploadButton().hitTestable(), findsOneWidget);
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, 40));
      await tester.pumpAndSettle();
      expect(_uploadButton().hitTestable(), findsNothing);
      expect(_listPadding(tester), const EdgeInsets.all(16));
      expect(controller.position.maxScrollExtent, closeTo(0, .01));
      expect(controller.offset, closeTo(0, .01));

      // Once the file list has genuine room below it, the previous reversal
      // must not keep suppressing the ordinary action shown at the top.
      tester.view.physicalSize = Size(fullSize.width, fullSize.height + 200);
      await tester.pumpAndSettle();
      expect(_uploadButton().hitTestable(), findsOneWidget);
      expect(_listPadding(tester), const EdgeInsets.all(16));
      expect(controller.position.maxScrollExtent, closeTo(0, .01));
      expect(controller.offset, closeTo(0, .01));
      expect(
        tester.getRect(_fileSurface(lastFile)).bottom,
        lessThanOrEqualTo(tester.getRect(_uploadButton()).top - 16),
      );

      // Resizing back recreates the needed clearance, without scrolling the
      // list or retaining the former hidden state. It can still be dismissed.
      tester.view.physicalSize = fullSize;
      await tester.pumpAndSettle();
      expect(_uploadButton().hitTestable(), findsOneWidget);
      expect(_listPadding(tester).bottom, 76);
      expect(controller.position.maxScrollExtent, closeTo(60, .01));
      expect(controller.offset, closeTo(0, .01));
      await tester.drag(find.byType(ListView), const Offset(0, -40));
      await tester.pumpAndSettle();
      expect(_uploadButton().hitTestable(), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 40));
      await tester.pumpAndSettle();
      expect(_uploadButton().hitTestable(), findsNothing);
      expect(_listPadding(tester), const EdgeInsets.all(16));
      expect(controller.position.maxScrollExtent, closeTo(0, .01));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'editing and clearing a same-count search resets the hidden upload action',
    (tester) async {
      const lastFile = 4;
      await _openLibrary(
        tester,
        fileCount: lastFile + 1,
        size: const Size(720, 900),
        bottomInset: 24,
      );
      await _resizeForBaselineGap(tester, lastFile: lastFile);
      final controller = _listController(tester);
      final search = find.byKey(const ValueKey('levelListSearchField'));

      Future<void> hideByReversing() async {
        await tester.drag(find.byType(ListView), const Offset(0, -40));
        await tester.pumpAndSettle();
        expect(_uploadButton().hitTestable(), findsOneWidget);
        await tester.drag(find.byType(ListView), const Offset(0, 40));
        await tester.pumpAndSettle();
        expect(_uploadButton().hitTestable(), findsNothing);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, closeTo(0, .01));
        expect(controller.offset, closeTo(0, .01));
      }

      await hideByReversing();
      await tester.enterText(search, 'clearance');
      await tester.pumpAndSettle();
      for (var index = 0; index <= lastFile; index++) {
        expect(find.text(_fileName(index)), findsOneWidget);
      }
      expect(_uploadButton().hitTestable(), findsOneWidget);
      expect(_listPadding(tester).bottom, 76);
      expect(controller.position.maxScrollExtent, closeTo(60, .01));
      expect(controller.offset, closeTo(0, .01));

      await hideByReversing();
      final clearSearch = find.descendant(
        of: search,
        matching: find.byIcon(Icons.clear),
      );
      expect(clearSearch, findsOneWidget);
      await tester.tap(clearSearch);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(search).controller!.text, isEmpty);
      for (var index = 0; index <= lastFile; index++) {
        expect(find.text(_fileName(index)), findsOneWidget);
      }
      expect(_uploadButton().hitTestable(), findsOneWidget);
      expect(_listPadding(tester).bottom, 76);
      expect(controller.position.maxScrollExtent, closeTo(60, .01));
      expect(controller.offset, closeTo(0, .01));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('filtering recalculates which lists need clearance', (
    tester,
  ) async {
    await _openLibrary(tester, fileCount: 20, size: const Size(720, 1500));
    final search = find.byKey(const ValueKey('levelListSearchField'));
    final controller = _listController(tester);
    expect(_listPadding(tester), const EdgeInsets.all(16));
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.enterText(search, 'clearance_0');
    await tester.pumpAndSettle();
    await _resizeForBaselineGap(tester, lastFile: 9);
    expect(_listPadding(tester).bottom, 76);
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.enterText(search, '');
    await tester.pumpAndSettle();
    expect(_listPadding(tester), const EdgeInsets.all(16));
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.enterText(search, _fileName(0));
    await tester.pumpAndSettle();
    expect(_listPadding(tester), const EdgeInsets.all(16));
    expect(controller.position.maxScrollExtent, 0);

    await tester.enterText(search, 'clearance_0');
    await tester.pumpAndSettle();
    expect(_listPadding(tester).bottom, 76);
    expect(controller.position.maxScrollExtent, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  for (final scrollDelta in [-60.0, 60.0]) {
    testWidgets(
      'returning to the middle hides its temporary upload action after scrolling by $scrollDelta',
      (tester) async {
        await _openLibrary(
          tester,
          fileCount: 12,
          size: const Size(720, 720),
          returningFromLevel: true,
          returnScrollOffset: 240,
        );

        final controller = _listController(tester);
        expect(controller.offset, 240);
        expect(_uploadButton().hitTestable(), findsOneWidget);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        final scrollExtent = controller.position.maxScrollExtent;

        await tester.drag(find.byType(ListView), Offset(0, scrollDelta));
        await tester.pumpAndSettle();
        expect(
          controller.offset,
          scrollDelta < 0 ? greaterThan(240) : lessThan(240),
        );
        expect(controller.offset, greaterThan(0));
        expect(_uploadButton().hitTestable(), findsNothing);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(controller.position.maxScrollExtent, closeTo(scrollExtent, .01));

        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(_fileCard(11)).bottom + 16,
          closeTo(tester.getRect(find.byType(ListView)).bottom, .01),
        );

        controller.jumpTo(0);
        await tester.pumpAndSettle();
        expect(_uploadButton().hitTestable(), findsOneWidget);
        expect(_listPadding(tester), const EdgeInsets.all(16));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
