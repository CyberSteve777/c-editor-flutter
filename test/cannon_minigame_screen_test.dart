import 'dart:convert';

import 'package:c_editor/data/cannon_minigame_data.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/modules/cannon_minigame_screen.dart';
import 'package:c_editor/screens/editor/modules/pirate_cannon_tutorial_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _fixtureData() => {
  'BaseMovementRate': 80,
  'SlowdownMovementRate': 45,
  'BufferDistance': 50,
  'BaseZombieKillScore': 100,
  'MinScore': 5000,
  'MinRewardGold': 10,
  'MaxRewardGold': 1500,
  'RowHasCannon': [1, 1, 1, 1, 1],
  'FutureRoot': 'preserve',
  'Lanes': [
    {
      'FutureLane': true,
      'SplinePoints': [
        {'x': 100, 'y': 100, 'FuturePoint': 'first'},
        {'x': 200, 'y': 200, 'FuturePoint': 'second'},
      ],
    },
  ],
  'ComboBrackets': [
    {
      'FutureCombo': true,
      'ZombiesKilled': 3,
      'ScoreMultiplier': 2,
      'AudioCue': 'Play_CrazyDave_Short',
      'MessageColor': {
        'mAlpha': 255,
        'mRed': 220,
        'mGreen': 255,
        'mBlue': 220,
        'FutureColor': true,
      },
      'Exclamations': ['[DAVE_CANNONMINIGAME_3_KILLED_1]'],
    },
  ],
};

PvzLevelFile _level(Map<String, dynamic> data, {bool tutorial = false}) =>
    PvzLevelFile(
      objects: [
        PvzObject(
          aliases: ['LevelDefinition'],
          objClass: 'LevelDefinition',
          objData: {
            'Modules': ['RTID(Cannon@CurrentLevel)'],
          },
        ),
        PvzObject(
          aliases: ['Cannon'],
          objClass: tutorial
              ? 'PirateCannonTutorialProperties'
              : 'CannonMinigameProperties',
          objData: data,
        ),
      ],
    );

Future<void> _pump(
  WidgetTester tester,
  PvzLevelFile level, {
  String locale = 'en',
  Size size = const Size(1100, 2000),
  double scale = 1,
  bool tutorial = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: tutorial
          ? PirateCannonTutorialScreen(
              rtid: 'RTID(Cannon@CurrentLevel)',
              levelFile: level,
              onChanged: () {},
              onBack: () {},
            )
          : CannonMinigameScreen(
              rtid: 'RTID(Cannon@CurrentLevel)',
              levelFile: level,
              onChanged: () {},
              onBack: () {},
            ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Finder _input(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextFormField),
);

void main() {
  testWidgets(
    'grid and manual coordinates append in order without clipping off-field points',
    (tester) async {
      final level = _level(_fixtureData());
      await _pump(tester, level);
      final grid = find.byKey(const ValueKey('cannonLaneGrid'));
      await _show(tester, grid);
      await tester.tapAt(tester.getCenter(grid));
      await tester.pumpAndSettle();
      final data = level.objects.last.objData as Map;
      var lane = (data['Lanes'] as List).first as Map;
      expect((lane['SplinePoints'] as List).last, {'x': 400, 'y': 300});
      final add = find.byKey(const ValueKey('cannonAddPoint'));
      await _show(tester, add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('cannonNewPointX')),
        '-123.5',
      );
      await tester.enterText(
        find.byKey(const ValueKey('cannonNewPointY')),
        '900',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 350));
      lane = (data['Lanes'] as List).first as Map;
      expect((lane['SplinePoints'] as List).last, {'x': -123.5, 'y': 900.0});
      expect(lane['FutureLane'], isTrue);
      expect(data['FutureRoot'], 'preserve');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'canvas clicks use absolute expanded bounds and retain off-field coordinates',
    (tester) async {
      final source = _fixtureData();
      source['Lanes'] = [
        {
          'FutureLane': true,
          'SplinePoints': [
            {'x': -128, 'y': -64, 'FuturePoint': 'outside-left'},
            {'x': 896, 'y': 704, 'FuturePoint': 'outside-right'},
          ],
        },
      ];
      final level = _level(source);
      await _pump(tester, level);
      final grid = find.byKey(const ValueKey('cannonLaneGrid'));
      await _show(tester, grid);
      expect(find.text('x: -128–896   y: -64–704'), findsOneWidget);
      final size = tester.getSize(grid);
      await tester.tapAt(
        tester.getTopLeft(grid) + Offset(size.width / 4, size.height * .75),
      );
      await tester.pumpAndSettle();
      final lane = (level.objects.last.objData['Lanes'] as List).first as Map;
      expect(lane['SplinePoints'], [
        {'x': -128, 'y': -64, 'FuturePoint': 'outside-left'},
        {'x': 896, 'y': 704, 'FuturePoint': 'outside-right'},
        {'x': 128, 'y': 512},
      ]);
      expect(lane['FutureLane'], isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('extreme imported coordinate ranges stay editable', (
    tester,
  ) async {
    final source = _fixtureData();
    source['Lanes'] = [
      {
        'SplinePoints': [
          {'x': -1e12, 'y': -1e12, 'FuturePoint': 'far-left'},
          {'x': 1e12, 'y': 1e12, 'FuturePoint': 'far-right'},
        ],
      },
    ];
    final level = _level(source);
    await _pump(tester, level);
    final grid = find.byKey(const ValueKey('cannonLaneGrid'));
    await _show(tester, grid);
    await tester.tapAt(tester.getCenter(grid));
    await tester.pumpAndSettle();
    final points =
        level.objects.last.objData['Lanes'][0]['SplinePoints'] as List;
    expect(points, [
      {'x': -1e12, 'y': -1e12, 'FuturePoint': 'far-left'},
      {'x': 1e12, 'y': 1e12, 'FuturePoint': 'far-right'},
      {'x': 0, 'y': 0},
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'coordinate cards drag to reorder while retaining coordinate metadata',
    (tester) async {
      final level = _level(_fixtureData());
      await _pump(tester, level, size: const Size(1100, 4200));
      final handles = find.byType(ReorderableDragStartListener);
      expect(handles, findsNWidgets(2));
      final first = tester.getCenter(handles.at(0));
      final secondCard = find
          .ancestor(of: handles.at(1), matching: find.byType(Card))
          .first;
      final destination = tester.getBottomLeft(secondCard).dy - 8;
      final gesture = await tester.startGesture(first);
      await tester.pump();
      // Let the handle recognize a drag before crossing the next card. A single
      // large move can start the proxy at the destination instead of moving it.
      await gesture.moveBy(
        const Offset(0, 24),
        timeStamp: const Duration(milliseconds: 100),
      );
      await tester.pump();
      // Cross the next card in small pointer steps, as a real drag does, so its
      // gap can animate before the proxy passes beyond the target midpoint.
      for (var step = 1; step <= 8; step++) {
        await gesture.moveTo(
          Offset(
            first.dx,
            first.dy + 24 + (destination - first.dy - 24) * step / 8,
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(milliseconds: 500));
      await gesture.up();
      await tester.pumpAndSettle();
      final lane = (level.objects.last.objData['Lanes'] as List).first as Map;
      expect(
        (lane['SplinePoints'] as List).map((point) => point['FuturePoint']),
        ['second', 'first'],
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow point list auto-scrolls while dragging across off-screen coordinates',
    (tester) async {
      final source = _fixtureData();
      source['Lanes'] = [
        {
          'SplinePoints': [
            for (var index = 0; index < 14; index++)
              {'x': index * 64, 'y': 100, 'FuturePoint': index},
          ],
        },
      ];
      final level = _level(source);
      await _pump(tester, level, size: const Size(360, 880));
      final viewport = find.byKey(const ValueKey('cannonPointListViewport'));
      await _show(tester, viewport);
      final scrollable = find
          .descendant(of: viewport, matching: find.byType(Scrollable))
          .first;
      final position = tester.state<ScrollableState>(scrollable).position;
      final initialOffset = position.pixels;
      expect(position.maxScrollExtent, greaterThan(0));
      final firstHandle = find
          .descendant(
            of: viewport,
            matching: find.byType(ReorderableDragStartListener),
          )
          .first;
      final first = tester.getCenter(firstHandle);
      final bounds = tester.getRect(viewport);
      final gesture = await tester.startGesture(first);
      await tester.pump();
      await gesture.moveBy(const Offset(0, 24));
      await tester.pump();
      await gesture.moveTo(Offset(first.dx, bounds.bottom - 8));
      for (var frame = 0; frame < 240; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (position.pixels > initialOffset &&
            position.pixels >= position.maxScrollExtent - 1) {
          break;
        }
      }
      expect(position.pixels, greaterThan(initialOffset));
      final lastPoint = find.byKey(const ValueKey('cannonDeletePoint13'));
      expect(lastPoint, findsOneWidget);
      expect(bounds.overlaps(tester.getRect(lastPoint)), isTrue);
      await gesture.up();
      await tester.pumpAndSettle();
      final points =
          level.objects.last.objData['Lanes'][0]['SplinePoints'] as List;
      final order = points.map((point) => point['FuturePoint']).toList();
      expect(order, hasLength(14));
      expect(order.first, isNot(0));
      expect(order.indexOf(0), greaterThan(5));
      expect(order.toSet(), {for (var index = 0; index < 14; index++) index});
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'numeric typing and row toggles persist without discarding unknown fields',
    (tester) async {
      final level = _level(_fixtureData());
      await _pump(tester, level);
      final speed = _input('cannonBaseMovementRate');
      await _show(tester, speed);
      await tester.enterText(speed, '12.');
      await tester.pump();
      expect(tester.widget<TextFormField>(speed).controller!.text, '12.');
      await tester.enterText(speed, '12.75');
      await tester.pump();
      expect(level.objects.last.objData['BaseMovementRate'], 12.75);
      final row = find.byKey(const ValueKey('cannonRowToggle2'));
      await _show(tester, row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(level.objects.last.objData['RowHasCannon'], [1, 1, 0, 1, 1]);
      expect(level.objects.last.objData['FutureRoot'], 'preserve');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'imported cannon counts display as enabled and survive unrelated edits',
    (tester) async {
      final source = _fixtureData()..['RowHasCannon'] = [2, 3, 0, 1, 0];
      final level = _level(source);
      await _pump(tester, level);
      for (var row = 0; row < 5; row++) {
        final enabled = [0, 1, 3].contains(row);
        final checkbox = tester.widget<CheckboxListTile>(
          find.byKey(ValueKey('cannonRowToggle$row')),
        );
        expect(checkbox.value, enabled);
      }
      final speed = _input('cannonBaseMovementRate');
      await _show(tester, speed);
      await tester.enterText(speed, '90');
      await tester.pumpAndSettle();
      expect(level.objects.last.objData['RowHasCannon'], [2, 3, 0, 1, 0]);
      final firstRow = find.byKey(const ValueKey('cannonRowToggle0'));
      await _show(tester, firstRow);
      await tester.tap(firstRow);
      await tester.pumpAndSettle();
      expect(level.objects.last.objData['RowHasCannon'], [0, 3, 0, 1, 0]);
      await tester.tap(firstRow);
      await tester.pumpAndSettle();
      expect(level.objects.last.objData['RowHasCannon'], [1, 3, 0, 1, 0]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'caption sheet stores original references and validates custom Chinese input',
    (tester) async {
      final level = _level(_fixtureData());
      await _pump(tester, level, locale: 'zh');
      final add = find.byKey(const ValueKey('cannonAddExclamation0'));
      await _show(tester, add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      final option = cannonExclamationOptions[1];
      final optionFinder = find.byKey(
        ValueKey('cannonExclamation${option.value}'),
      );
      expect(find.text(option.textForLocale('zh')), findsWidgets);
      await tester.tap(optionFinder);
      await tester.pumpAndSettle();
      final combo =
          (level.objects.last.objData['ComboBrackets'] as List).first as Map;
      expect((combo['Exclamations'] as List).last, option.value);
      await _show(tester, add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      final custom = find.byKey(const ValueKey('cannonCustomExclamation'));
      await tester.scrollUntilVisible(
        custom,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(custom);
      await tester.pumpAndSettle();
      final input = find.byKey(const ValueKey('cannonCustomExclamationInput'));
      await tester.enterText(input, '中文');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pump();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text(
          lookupAppLocalizations(const Locale('zh')).cannonNoChineseInput,
        ),
        findsWidgets,
      );
      await tester.enterText(input, 'Well played!');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 350));
      expect((combo['Exclamations'] as List).last, 'Well played!');
      expect(combo['FutureCombo'], isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'message color preview edits RGB while preserving imported alpha and metadata',
    (tester) async {
      final data = _fixtureData();
      data['ComboBrackets'][0]['MessageColor']['mAlpha'] = 128;
      final level = _level(data);
      await _pump(tester, level);
      expect(find.byKey(const ValueKey('cannonCombo0mAlpha')), findsNothing);
      final red = _input('cannonCombo0mRed');
      await _show(tester, red);
      await tester.enterText(red, '10');
      await tester.pump();
      final preview = tester.widget<Container>(
        find.byKey(const ValueKey('cannonColorPreview0')),
      );
      expect(
        (preview.child as Text).style!.color,
        const Color.fromARGB(255, 10, 255, 220),
      );
      expect(
        level
            .objects
            .last
            .objData['ComboBrackets'][0]['MessageColor']['FutureColor'],
        isTrue,
      );
      expect(
        level
            .objects
            .last
            .objData['ComboBrackets'][0]['MessageColor']['mAlpha'],
        128,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final text in ['345', '-1', '12.5']) {
    testWidgets(
      'invalid RGB number $text remains saved and visible after leaving and reopening',
      (tester) async {
        final data = _fixtureData();
        data['ComboBrackets'][0]['MessageColor']['mAlpha'] = 128;
        final level = _level(data);
        await _pump(tester, level);
        final red = _input('cannonCombo0mRed');
        await _show(tester, red);
        for (final update in text == '345' ? ['3', '34', '345'] : [text]) {
          await tester.enterText(red, update);
          await tester.pump();
        }
        final error = lookupAppLocalizations(
          const Locale('en'),
        ).cannonColorValueInvalid;
        expect(find.text(error), findsOneWidget);
        expect(tester.widget<TextFormField>(red).controller!.text, text);
        expect(
          level
              .objects
              .last
              .objData['ComboBrackets'][0]['MessageColor']['mRed'],
          num.parse(text),
        );

        // The editor owns a separate snapshot. Read the persisted level object
        // through JSON after disposing that editor so a controller-only draft
        // cannot satisfy the reopen assertion.
        await tester.pumpWidget(const SizedBox.shrink());
        final saved =
            jsonDecode(jsonEncode(level.objects.last.objData))
                as Map<String, dynamic>;
        final reopenedLevel = _level(saved);
        await _pump(tester, reopenedLevel);
        await _show(tester, red);
        expect(tester.widget<TextFormField>(red).controller!.text, text);
        expect(find.text(error), findsOneWidget);
        final savedColor =
            reopenedLevel
                    .objects
                    .last
                    .objData['ComboBrackets'][0]['MessageColor']
                as Map;
        expect(savedColor['mRed'], num.parse(text));
        expect(savedColor['mAlpha'], 128);
        expect(savedColor['FutureColor'], isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('tutorial toggle preserves resource groups and imported data', (
    tester,
  ) async {
    final level = _level({
      'ResourceGroupNames': ['Custom'],
      'ShowTutorial': true,
      'Future': 42,
    }, tutorial: true);
    await _pump(tester, level, tutorial: true);
    await tester.tap(find.byKey(const ValueKey('cannonShowTutorial')));
    await tester.pumpAndSettle();
    expect(level.objects.last.objData, {
      'ResourceGroupNames': ['Custom'],
      'ShowTutorial': false,
      'Future': 42,
    });
    expect(tester.takeException(), isNull);
  });

  for (final locale in ['zh', 'en', 'ru']) {
    testWidgets(
      'cannon editor and complete help fit narrow large text in $locale',
      (tester) async {
        final level = _level(_fixtureData());
        await _pump(
          tester,
          level,
          locale: locale,
          size: const Size(360, 880),
          scale: 1.6,
        );
        await tester.tap(find.byKey(const ValueKey('cannonHelp')));
        await tester.pumpAndSettle();
        final l10n = lookupAppLocalizations(Locale(locale));
        expect(find.text(l10n.cannonHelpOverview), findsOneWidget);
        expect(find.text(l10n.cannonHelpKills), findsOneWidget);
        expect(find.text(l10n.cannonHelpPlants), findsOneWidget);
        expect(find.text(l10n.cannonHelpZombies), findsOneWidget);
        expect(find.text(l10n.cannonHelpTips), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
