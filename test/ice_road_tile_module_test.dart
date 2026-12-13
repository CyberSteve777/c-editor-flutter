import 'dart:convert';

import 'package:c_editor/data/ice_road_tile_data.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/registry/module_registry.dart';
import 'package:c_editor/data/registry/object_order_registry.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/modules/ice_road_tile_module_screen.dart';
import 'package:c_editor/screens/select/module_selection_screen.dart';
import 'package:c_editor/widgets/ice_road_tile_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _alias = 'IceRoadTile';

Map<String, dynamic> _fixture() => {
  'Tiles': [
    {'mX': 0, 'mY': 0, 'FuturePointFlag': 7},
    {'mX': 14, 'mY': -1},
  ],
  'Platforms': [
    {'mX': 0, 'mY': 0},
  ],
  'BlizzardTimes': [20.0, 5.5, 20.0],
  'ResourceGroupNames': ['ExistingEffects', 'PVZ2SnowMan'],
  'FutureModuleData': {
    'enabled': true,
    'nested': [1, 2],
  },
};

PvzObject _module([Map<String, dynamic>? data]) => PvzObject(
  aliases: [_alias],
  objClass: IceRoadTileData.objClass,
  objData: data ?? _fixture(),
);

PvzLevelFile _level(PvzObject module, {bool deepSea = false}) => PvzLevelFile(
  objects: [
    PvzObject(
      aliases: ['LevelDefinition'],
      objClass: 'LevelDefinition',
      objData: LevelDefinitionData(
        stageModule: 'RTID(TestStage@CurrentLevel)',
        modules: ['RTID($_alias@CurrentLevel)'],
      ).toJson(),
    ),
    PvzObject(
      aliases: ['TestStage'],
      objClass: deepSea ? 'DeepseaStageProperties' : 'StageModuleProperties',
      objData: {},
    ),
    module,
  ],
);

Widget _editor(PvzLevelFile level, {VoidCallback? onChanged}) =>
    IceRoadTileModuleScreen(
      rtid: 'RTID($_alias@CurrentLevel)',
      levelFile: level,
      onChanged: onChanged ?? () {},
      onBack: () {},
    );

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  String locale = 'en',
  Size size = const Size(1100, 1200),
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(brightness: brightness),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _text(String value) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data == value);

Finder _within(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

Rect _inputBoxRect(WidgetTester tester, Finder field) {
  final editable = _within(field, find.byType(EditableText));
  final box = InputDecorator.containerOf(tester.element(editable))!;
  return box.localToGlobal(Offset.zero) & box.size;
}

void main() {
  test('native point schema round-trips without normalizing source data', () {
    final source = _fixture();
    final encoded = jsonEncode(source);
    final data = IceRoadTileData.fromJson(source);
    expect(data.toJson(), source);
    expect(data.hasTile(IceRoadTileKind.trail, 0, 0), isTrue);
    expect(data.hasTile(IceRoadTileKind.platform, 0, 0), isTrue);
    expect(data.positions(IceRoadTileKind.trail).last.column, 14);
    expect(data.positions(IceRoadTileKind.trail).last.row, -1);
    expect(data.blizzardTimes, [20, 5.5, 20]);
    expect(jsonEncode(source), encoded);
    ((source['FutureModuleData'] as Map)['nested'] as List).add(3);
    final exported = data.toJson();
    expect((exported['FutureModuleData'] as Map)['nested'], [1, 2]);
    ((exported['FutureModuleData'] as Map)['nested'] as List).clear();
    expect((data.toJson()['FutureModuleData'] as Map)['nested'], [1, 2]);
  });

  test('tile edits affect only the chosen kind and preserve other points', () {
    final data = IceRoadTileData.fromJson(_fixture());
    data.toggleTile(IceRoadTileKind.platform, 0, 0);
    expect(data.hasTile(IceRoadTileKind.trail, 0, 0), isTrue);
    expect(data.hasTile(IceRoadTileKind.platform, 0, 0), isFalse);
    data.toggleTile(IceRoadTileKind.platform, 3, 2);
    expect(data.toJson()['Platforms'], [
      {'mX': 3, 'mY': 2},
    ]);
    expect(data.toJson()['Tiles'], _fixture()['Tiles']);
    data.toggleTile(IceRoadTileKind.trail, 0, 0);
    expect(data.toJson()['Tiles'], [
      {'mX': 14, 'mY': -1},
    ]);
    expect(data.toJson()['BlizzardTimes'], [20, 5.5, 20]);
  });

  test(
    'schedule changes preserve order, duplicates, and untouched imports',
    () {
      final data = IceRoadTileData.fromJson(_fixture());
      data.setBlizzardTime(1, 6.25);
      data.addBlizzardTime(0);
      expect(data.blizzardTimes, [20, 6.25, 20, 0]);
      data.removeBlizzardTime(2);
      expect(data.blizzardTimes, [20, 6.25, 0]);
      expect(data.toJson()['Tiles'], _fixture()['Tiles']);
      data.clear();
      expect(data.toJson(), {
        'Tiles': [],
        'Platforms': [],
        'BlizzardTimes': [],
        'ResourceGroupNames': ['ExistingEffects', 'PVZ2SnowMan'],
        'FutureModuleData': _fixture()['FutureModuleData'],
      });
    },
  );

  test('viewing omitted fields does not add them to imported JSON', () {
    final data = IceRoadTileData.fromJson({'OtherData': 42});
    expect(data.positions(IceRoadTileKind.trail), isEmpty);
    expect(data.positions(IceRoadTileKind.platform), isEmpty);
    expect(data.blizzardTimes, isEmpty);
    expect(data.hasTile(IceRoadTileKind.trail, 0, 0), isFalse);
    expect(data.toJson(), {'OtherData': 42});
    data.addBlizzardTime(2.5);
    expect(data.toJson(), {
      'OtherData': 42,
      'BlizzardTimes': [2.5],
    });
  });

  test(
    'module is a local scene configuration directly after Gulliver tunnels',
    () {
      final metadata = ModuleRegistry.getMetadata(IceRoadTileData.objClass);
      expect(metadata.icon, Icons.ac_unit);
      expect(metadata.category, ModuleCategory.scene);
      expect(metadata.defaultSource, 'CurrentLevel');
      expect(metadata.allowMultiple, isFalse);
      expect(metadata.initialData, {
        'Tiles': [],
        'Platforms': [],
        'BlizzardTimes': [],
      });
      final classes = ModuleRegistry.registry.keys.toList();
      final gulliver = classes.indexOf(
        'InitialGridItemGulliverTunnelProperties',
      );
      expect(classes[gulliver + 1], IceRoadTileData.objClass);
      expect(
        ObjectOrderRegistry.getPriority(IceRoadTileData.objClass),
        ObjectOrderRegistry.getPriority(
              'InitialGridItemGulliverTunnelProperties',
            ) +
            1,
      );
    },
  );

  test('new platforms add their current artwork resources exactly once', () {
    final data = IceRoadTileData.fromJson({
      'ResourceGroupNames': ['ExistingEffects'],
    });
    data.toggleTile(IceRoadTileKind.platform, 0, 0);
    data.ensurePlatformResources();
    data.toggleTile(IceRoadTileKind.platform, 1, 0);
    expect(data.toJson()['ResourceGroupNames'], [
      'ExistingEffects',
      'PVZ2SnowMan',
    ]);
    expect(
      IceRoadTileKind.platform.assetPath,
      contains('planted_platform.webp'),
    );
    expect(IceRoadTileKind.trail.assetPath, contains('IceRoad.webp'));
  });

  for (final locale in ['zh', 'en', 'ru']) {
    testWidgets('module picker resolves the new module in $locale', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(Locale(locale));
      await _pump(
        tester,
        ModuleSelectionScreen(
          existingObjClasses: const {},
          stateBucketId: 'ice-road-$locale',
        ),
        locale: locale,
      );
      await tester.enterText(
        find.byType(TextField).first,
        IceRoadTileData.objClass,
      );
      await tester.pumpAndSettle();
      expect(
        _text(l10n.moduleTitle_IceRoadTileModuleProperties),
        findsOneWidget,
      );
      expect(
        _text(l10n.moduleDesc_IceRoadTileModuleProperties),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.ac_unit), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('placement selectors use Material icons instead of artwork', (
    tester,
  ) async {
    await _pump(tester, _editor(_level(_module())));
    final selector = find.byType(SegmentedButton<IceRoadTileKind>);
    final segments = tester
        .widget<SegmentedButton<IceRoadTileKind>>(selector)
        .segments;
    expect(segments.map((segment) => segment.value), IceRoadTileKind.values);
    expect((segments[0].icon! as Icon).icon, Icons.ac_unit);
    expect((segments[1].icon! as Icon).icon, Icons.yard);
    expect(_within(selector, find.byType(Image)), findsNothing);
    expect(_within(selector, find.byType(IceRoadTilePreview)), findsNothing);
    await _tap(tester, find.byKey(const ValueKey('ice-road-kind-platform')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('grid cells keep a uniform size and fill for every tile kind', (
    tester,
  ) async {
    final source = {
      'Tiles': [
        {'mX': 0, 'mY': 0},
        {'mX': 1, 'mY': 0},
      ],
      'Platforms': [
        {'mX': 0, 'mY': 0},
        {'mX': 2, 'mY': 0},
      ],
      'BlizzardTimes': <num>[],
    };
    final module = _module(source);
    await _pump(tester, _editor(_level(module)));
    Finder cell(int column, int row) =>
        find.byKey(ValueKey('ice-road-cell-$column-$row'));
    final empty = tester.getRect(cell(3, 0));
    final cellColors = <List<Color?>>[];
    for (var row = 0; row < 5; row++) {
      for (var column = 0; column < 9; column++) {
        final target = cell(column, row);
        final rect = tester.getRect(target);
        expect(rect.width, closeTo(empty.width, 0.01));
        expect(rect.height, closeTo(empty.height, 0.01));
        expect(rect.width, closeTo(rect.height, 0.01));
        expect(
          rect.left,
          closeTo(
            tester.getRect(cell(0, row)).left + column * rect.width,
            0.01,
          ),
        );
        expect(
          rect.top,
          closeTo(
            tester.getRect(cell(column, 0)).top + row * rect.height,
            0.01,
          ),
        );
        cellColors.add([
          for (final decorated in tester.widgetList<DecoratedBox>(
            _within(target, find.byType(DecoratedBox)),
          ))
            if (decorated.decoration case BoxDecoration(:final color)) ?color,
        ]);
      }
    }
    for (final colors in cellColors) {
      expect(colors, cellColors[3]);
    }
    for (final (column, kind) in [
      (0, IceRoadTileKind.platform),
      (1, IceRoadTileKind.trail),
      (2, IceRoadTileKind.platform),
    ]) {
      final preview = _within(cell(column, 0), find.byType(IceRoadTilePreview));
      expect(preview, findsOneWidget);
      expect(tester.widget<IceRoadTilePreview>(preview).kind, kind);
    }
    expect(_within(cell(3, 0), find.byType(IceRoadTilePreview)), findsNothing);
    expect(module.objData, source);
    expect(tester.takeException(), isNull);
  });

  for (final locale in ['zh', 'en', 'ru']) {
    testWidgets(
      'placement guidance appears in help in section order in $locale',
      (tester) async {
        final l10n = lookupAppLocalizations(Locale(locale));
        await _pump(tester, _editor(_level(_module())), locale: locale);
        expect(_text(l10n.rowCol0Index), findsNothing);
        expect(_text(l10n.iceRoadGridHint), findsNothing);
        expect(_text(l10n.iceRoadHelpPlacement), findsNothing);
        await _tap(tester, find.byTooltip(l10n.tooltipAboutModule));
        final help = find.byType(AlertDialog);
        final sections = [
          l10n.iceRoadHelpOverview,
          l10n.iceRoadHelpPlacementTitle,
          l10n.iceRoadHelpPlacement,
          l10n.iceRoadHelpTrails,
          l10n.iceRoadHelpPlatforms,
        ];
        final text = tester
            .widgetList<Text>(_within(help, find.byType(Text)))
            .map((widget) => widget.data)
            .whereType<String>()
            .toList();
        var previous = -1;
        for (final section in sections) {
          final index = text.indexWhere(
            (value) => value == section || value == '• $section',
          );
          expect(index, greaterThan(previous), reason: section);
          previous = index;
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'wide blizzard rows place number, field, and icon-only delete inline',
    (tester) async {
      final module = _module();
      final l10n = lookupAppLocalizations(const Locale('en'));
      await _pump(tester, _editor(_level(module)));
      for (var index = 0; index < 3; index++) {
        final row = find.byKey(ValueKey('ice-road-time-row-$index'));
        final number = _within(row, _text('#${index + 1}'));
        final field = find.byKey(ValueKey('ice-road-time-$index'));
        final remove = find.byKey(ValueKey('ice-road-remove-time-$index'));
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        final numberRect = tester.getRect(number);
        final fieldRect = _inputBoxRect(tester, field);
        final removeRect = tester.getRect(remove);
        expect(numberRect.right, lessThan(fieldRect.left));
        expect(fieldRect.right, lessThan(removeRect.left));
        expect(numberRect.center.dy, closeTo(fieldRect.center.dy, 0.01));
        expect(removeRect.center.dy, closeTo(fieldRect.center.dy, 0.01));
        final button = tester.widget<IconButton>(remove);
        expect(button.tooltip, l10n.delete);
        expect((button.icon as Icon).icon, Icons.delete_outline);
        expect(_within(remove, find.byType(Text)), findsNothing);
      }
      await _tap(tester, find.byKey(const ValueKey('ice-road-remove-time-1')));
      expect(module.objData['BlizzardTimes'], [20, 20]);
      expect(
        _within(find.byKey(const ValueKey('ice-road-time-row-2')), _text('#2')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'blizzard controls center on the input below its label and above errors',
    (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      await _pump(
        tester,
        _editor(_level(_module())),
        size: const Size(500, 1000),
        textScale: 1.2,
      );
      final row = find.byKey(const ValueKey('ice-road-time-row-0'));
      final field = find.byKey(const ValueKey('ice-road-time-0'));
      final number = _within(row, _text('#1'));
      final remove = find.byKey(const ValueKey('ice-road-remove-time-0'));
      final label = _within(row, _text(l10n.iceRoadTimeLabel));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();

      void expectCentered() {
        final input = _inputBoxRect(tester, field);
        expect(tester.getRect(label).bottom, lessThan(input.top));
        expect(tester.getRect(label).left, closeTo(input.left, 0.01));
        expect(
          tester.getRect(number).center.dy,
          closeTo(input.center.dy, 0.01),
        );
        expect(
          tester.getRect(remove).center.dy,
          closeTo(input.center.dy, 0.01),
        );
      }

      expectCentered();
      await tester.enterText(field, '-1');
      await tester.pumpAndSettle();
      expectCentered();
      expect(
        tester.getRect(_text(l10n.iceRoadTimeError)).top,
        greaterThan(_inputBoxRect(tester, field).bottom),
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'the final $brightness summary uses the neutral surface, two count lines, and a red clear button',
      (tester) async {
        await _pump(tester, _editor(_level(_module())), brightness: brightness);
        final l10n = lookupAppLocalizations(const Locale('en'));
        final summary = find.byKey(const ValueKey('ice-road-summary'));
        final times = find.byKey(const ValueKey('ice-road-times'));
        final clear = find.byKey(const ValueKey('ice-road-clear-all'));
        final trails = _within(summary, _text('${l10n.iceRoadTrailsLabel}: 2'));
        final platforms = _within(
          summary,
          _text('${l10n.iceRoadPlatformsLabel}: 1'),
        );
        await tester.ensureVisible(summary);
        await tester.pumpAndSettle();
        final colors = Theme.of(tester.element(summary)).colorScheme;
        expect(tester.widget<Card>(summary).color, colors.surface);
        expect(
          tester.widget<Card>(summary).surfaceTintColor,
          Colors.transparent,
        );
        expect(
          tester.widgetList<Card>(find.byType(Card)).last.key,
          summary.evaluate().single.widget.key,
        );
        expect(trails, findsOneWidget);
        expect(platforms, findsOneWidget);
        final trailsRect = tester.getRect(trails);
        final platformsRect = tester.getRect(platforms);
        expect(platformsRect.left, closeTo(trailsRect.left, 0.01));
        expect(platformsRect.top, greaterThanOrEqualTo(trailsRect.bottom));
        for (final count in [trails, platforms]) {
          expect(
            tester
                .widget<RichText>(_within(count, find.byType(RichText)))
                .text
                .style
                ?.color,
            colors.onSurfaceVariant,
          );
        }
        expect(_within(summary, clear), findsOneWidget);
        expect(tester.widget(clear), isA<FilledButton>());
        expect(
          tester.widget<Material>(_within(clear, find.byType(Material))).color,
          colors.error,
        );
        expect(
          tester
              .widget<RichText>(
                _within(
                  _within(clear, _text(l10n.clearAll)),
                  find.byType(RichText),
                ),
              )
              .text
              .style
              ?.color,
          colors.onError,
        );
        final deleteIcon = _within(clear, find.byIcon(Icons.delete_outline));
        expect(tester.widget<Icon>(deleteIcon).size, 18);
        expect(IconTheme.of(tester.element(deleteIcon)).color, colors.onError);
        expect(_within(times, clear), findsNothing);
        expect(
          tester.getRect(times).bottom,
          lessThan(tester.getRect(summary).top),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('grid uses zero-based points and toggles kinds independently', (
    tester,
  ) async {
    final module = _module();
    var changes = 0;
    await _pump(tester, _editor(_level(module), onChanged: () => changes++));
    expect(changes, 0);
    expect(module.objData, _fixture());
    await _tap(tester, find.byKey(const ValueKey('ice-road-cell-0-0')));
    expect(module.objData['Tiles'], [
      {'mX': 14, 'mY': -1},
    ]);
    expect(module.objData['Platforms'], _fixture()['Platforms']);
    await _tap(tester, find.byKey(const ValueKey('ice-road-kind-platform')));
    await _tap(tester, find.byKey(const ValueKey('ice-road-cell-2-3')));
    expect((module.objData['Platforms'] as List).last, {'mX': 2, 'mY': 3});
    expect(module.objData['FutureModuleData'], _fixture()['FutureModuleData']);
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            (widget.data?.startsWith('${l10n.selectedPosition}:') ?? false),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('six-row maps allow placements on the last row and column', (
    tester,
  ) async {
    final module = _module(IceRoadTileData().toJson());
    await _pump(tester, _editor(_level(module, deepSea: true)));
    await _tap(tester, find.byKey(const ValueKey('ice-road-cell-9-5')));
    expect(module.objData['Tiles'], [
      {'mX': 9, 'mY': 5},
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'editing a schedule saves invalid finite seconds and retains focus',
    (tester) async {
      final module = _module();
      final l10n = lookupAppLocalizations(const Locale('en'));
      await _pump(tester, _editor(_level(module)));
      final times = find.descendant(
        of: find.byKey(const ValueKey('ice-road-times')),
        matching: find.byType(TextFormField),
      );
      final first = times.first;
      await tester.ensureVisible(first);
      final editable = find.descendant(
        of: first,
        matching: find.byType(EditableText),
      );
      final controller = tester.widget<EditableText>(editable).controller;
      for (final invalid in ['-1', 'NaN', 'Infinity', '']) {
        await tester.enterText(first, invalid);
        await tester.pumpAndSettle();
        expect(module.objData['BlizzardTimes'], [-1, 5.5, 20]);
        expect(find.text(l10n.iceRoadTimeError), findsOneWidget);
      }
      for (final text in ['1', '1.', '1.2', '1.25']) {
        await tester.enterText(first, text);
        await tester.pumpAndSettle();
        final field = tester.widget<EditableText>(editable);
        expect(identical(field.controller, controller), isTrue);
        expect(field.focusNode.hasFocus, isTrue);
        expect(field.controller.text, text);
        expect(field.controller.selection.baseOffset, text.length);
      }
      expect(module.objData['BlizzardTimes'], [1.25, 5.5, 20]);
      expect(module.objData['Tiles'], _fixture()['Tiles']);
      await _tap(tester, find.text(l10n.iceRoadAddTime));
      expect(times, findsNWidgets(4));
      expect((module.objData['BlizzardTimes'] as List).last, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'negative blizzard time survives JSON save and reopen with a warning',
    (tester) async {
      final module = _module();
      final level = _level(module);
      await _pump(tester, _editor(level));
      final first = find.byKey(const ValueKey('ice-road-time-0'));
      await tester.ensureVisible(first);
      await tester.enterText(first, '-2.5');
      await tester.pumpAndSettle();
      expect(module.objData['BlizzardTimes'], [-2.5, 5.5, 20]);
      final saved = PvzLevelFile.fromJson(
        jsonDecode(jsonEncode(level.toJson())) as Map<String, dynamic>,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, _editor(saved));
      final reopened = find.byKey(const ValueKey('ice-road-time-0'));
      await tester.ensureVisible(reopened);
      await tester.pumpAndSettle();
      expect(tester.widget<TextFormField>(reopened).controller!.text, '-2.5');
      expect(
        find.text(lookupAppLocalizations(const Locale('en')).iceRoadTimeError),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('removing another time keeps the surviving editing session', (
    tester,
  ) async {
    final module = _module();
    await _pump(tester, _editor(_level(module)));
    final second = find.byKey(const ValueKey('ice-road-time-1'));
    await tester.ensureVisible(second);
    await tester.enterText(second, '7.');
    await tester.pumpAndSettle();
    final editable = find.descendant(
      of: second,
      matching: find.byType(EditableText),
    );
    final controller = tester.widget<EditableText>(editable).controller;
    await _tap(tester, find.byKey(const ValueKey('ice-road-remove-time-0')));
    expect(module.objData['BlizzardTimes'], [7, 20]);
    expect(tester.widget<EditableText>(editable).controller, same(controller));
    expect(controller.text, '7.');
    await tester.ensureVisible(second);
    await tester.enterText(second, '7.25');
    await tester.pumpAndSettle();
    expect(module.objData['BlizzardTimes'], [7.25, 20]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clear requires confirmation and retains unrelated module data', (
    tester,
  ) async {
    final module = _module();
    final l10n = lookupAppLocalizations(const Locale('en'));
    await _pump(tester, _editor(_level(module)));
    final clear = find.byKey(const ValueKey('ice-road-clear-all'));
    await _tap(tester, clear);
    expect(find.text(l10n.iceRoadClearTitle), findsOneWidget);
    await _tap(tester, find.widgetWithText(TextButton, l10n.cancel));
    expect(module.objData, _fixture());
    await _tap(tester, clear);
    await _tap(
      tester,
      _within(
        find.byType(AlertDialog),
        find.widgetWithText(FilledButton, l10n.clearAll),
      ),
    );
    expect(module.objData, {
      'Tiles': [],
      'Platforms': [],
      'BlizzardTimes': [],
      'ResourceGroupNames': ['ExistingEffects', 'PVZ2SnowMan'],
      'FutureModuleData': _fixture()['FutureModuleData'],
    });
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('narrow $brightness editor and help fit large Russian text', (
      tester,
    ) async {
      final module = _module();
      final l10n = lookupAppLocalizations(const Locale('ru'));
      await _pump(
        tester,
        _editor(_level(module)),
        locale: 'ru',
        size: const Size(320, 900),
        textScale: 1.8,
        brightness: brightness,
      );
      await _tap(tester, find.byKey(const ValueKey('ice-road-kind-platform')));
      expect(tester.takeException(), isNull);
      expect(_text(l10n.rowCol0Index), findsNothing);
      expect(_text(l10n.iceRoadGridHint), findsNothing);
      final lastTime = find
          .descendant(
            of: find.byKey(const ValueKey('ice-road-times')),
            matching: find.byType(TextFormField),
          )
          .last;
      await tester.ensureVisible(lastTime);
      await tester.pumpAndSettle();
      final fieldRect = tester.getRect(lastTime);
      expect(fieldRect.left, greaterThanOrEqualTo(0));
      expect(fieldRect.right, lessThanOrEqualTo(320));
      final row = find.byKey(const ValueKey('ice-road-time-row-2'));
      final number = _within(row, _text('#3'));
      final remove = find.byKey(const ValueKey('ice-road-remove-time-2'));
      final numberRect = tester.getRect(number);
      final removeRect = tester.getRect(remove);
      expect(numberRect.right, lessThan(removeRect.left));
      expect(numberRect.center.dy, closeTo(removeRect.center.dy, 0.01));
      expect(fieldRect.top, greaterThan(removeRect.bottom));
      expect(fieldRect.left, closeTo(numberRect.left, 0.01));
      expect(fieldRect.right, closeTo(removeRect.right, 0.01));
      expect(tester.widget<IconButton>(remove).tooltip, l10n.delete);
      expect(_within(remove, find.byType(Text)), findsNothing);
      final summary = find.byKey(const ValueKey('ice-road-summary'));
      await tester.ensureVisible(summary);
      await tester.pumpAndSettle();
      final summaryRect = tester.getRect(summary);
      final clearRect = tester.getRect(
        _within(summary, find.byKey(const ValueKey('ice-road-clear-all'))),
      );
      expect(summaryRect.left, greaterThanOrEqualTo(0));
      expect(summaryRect.right, lessThanOrEqualTo(320));
      expect(clearRect.left, greaterThanOrEqualTo(summaryRect.left));
      expect(clearRect.right, lessThanOrEqualTo(summaryRect.right));
      expect(tester.takeException(), isNull);
      await _tap(tester, find.byTooltip(l10n.tooltipAboutModule));
      expect(_text(l10n.iceRoadHelpOverview), findsOneWidget);
      expect(_text('• ${l10n.iceRoadHelpPlacementTitle}'), findsOneWidget);
      expect(_text(l10n.iceRoadHelpPlacement), findsOneWidget);
      expect(_text(l10n.iceRoadHelpTrails), findsOneWidget);
      expect(_text(l10n.iceRoadHelpPlatforms), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(module.objData, _fixture());
    });
  }
}
