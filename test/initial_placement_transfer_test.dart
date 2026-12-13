import 'dart:convert';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/grid_item_repository.dart';
import 'package:c_editor/data/repository/plant_repository.dart';
import 'package:c_editor/data/repository/zombie_properties_repository.dart';
import 'package:c_editor/data/repository/zombie_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/screens/editor/modules/initial_grid_item_entry_screen.dart';
import 'package:c_editor/screens/editor/modules/initial_plant_entry_screen.dart';
import 'package:c_editor/screens/editor/modules/initial_plant_properties_screen.dart';
import 'package:c_editor/screens/editor/modules/initial_zombie_entry_screen.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum _Kind { plants, frozenPlants, zombies, gridItems }

String _field(_Kind kind) => switch (kind) {
  _Kind.plants => 'Plants',
  _Kind.frozenPlants => 'InitialPlantPlacements',
  _Kind.zombies => 'InitialZombiePlacements',
  _Kind.gridItems => 'GridItems', // Exercise the legacy field alias as well.
};

PvzLevelFile _level(_Kind kind, {bool deepSea = false, bool outside = false}) =>
    PvzLevelFile(
      objects: [
        if (deepSea) ...[
          PvzObject(
            objClass: 'LevelDefinition',
            objData: LevelDefinitionData(
              stageModule: 'RTID(Sea@CurrentLevel)',
            ).toJson(),
          ),
          PvzObject(
            aliases: ['Sea'],
            objClass: 'DeepseaStageProperties',
            objData: {},
          ),
        ],
        PvzObject(
          aliases: ['Placement'],
          objClass: switch (kind) {
            _Kind.plants => 'InitialPlantEntryProperties',
            _Kind.frozenPlants => 'InitialPlantProperties',
            _Kind.zombies => 'InitialZombieProperties',
            _Kind.gridItems => 'InitialGridItemProperties',
          },
          objData: {
            'FutureModuleField': {'revision': 7},
            if (kind == _Kind.frozenPlants)
              'IsInitialIntensiveCarrotPlacements': true,
            _field(kind): [
              {
                'GridX': outside ? 12 : 0,
                'GridY': 0,
                ...switch (kind) {
                  _Kind.plants => {
                    'PlantTypes': ['peashooter', 'sunflower'],
                    'Level': 5,
                    'Avatar': true,
                  },
                  _Kind.frozenPlants => {
                    'TypeName': 'peashooter',
                    'Level': 4,
                    'Condition': 'legacy-condition',
                  },
                  _Kind.zombies => {
                    'TypeName': 'mummy',
                    'Condition': 'legacy-condition',
                  },
                  _Kind.gridItems => {'TypeName': 'gravestone_egypt'},
                },
                'FutureItemField': {
                  'flags': [1, 2, 3],
                },
              },
              if (!outside)
                {
                  'GridX': 0,
                  'GridY': 0,
                  ...switch (kind) {
                    _Kind.plants => {
                      'PlantTypes': ['sunflower'],
                      'Level': 2,
                      'Avatar': false,
                    },
                    _Kind.frozenPlants => {
                      'TypeName': 'sunflower',
                      'Level': 2,
                      'Condition': 'icecubed',
                    },
                    _Kind.zombies => {
                      'TypeName': 'future_gargantuar',
                      'Condition': 'stun',
                    },
                    _Kind.gridItems => {'TypeName': 'gravestone_dark'},
                  },
                },
            ],
          },
        ),
      ],
    );

PvzObject _module(PvzLevelFile level) =>
    level.objects.firstWhere((o) => o.aliases?.contains('Placement') == true);
List<Map<String, dynamic>> _items(PvzLevelFile level, _Kind kind) =>
    ((_module(level).objData as Map)[_field(kind)] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

Widget _screen(_Kind kind, PvzLevelFile level, VoidCallback changed) =>
    switch (kind) {
      _Kind.plants => InitialPlantEntryScreen(
        rtid: 'RTID(Placement@CurrentLevel)',
        levelFile: level,
        onChanged: changed,
        onBack: () {},
      ),
      _Kind.frozenPlants => InitialPlantPropertiesScreen(
        rtid: 'RTID(Placement@CurrentLevel)',
        levelFile: level,
        onChanged: changed,
        onBack: () {},
      ),
      _Kind.zombies => InitialZombieEntryScreen(
        rtid: 'RTID(Placement@CurrentLevel)',
        levelFile: level,
        onChanged: changed,
        onBack: () {},
      ),
      _Kind.gridItems => InitialGridItemEntryScreen(
        rtid: 'RTID(Placement@CurrentLevel)',
        levelFile: level,
        onChanged: changed,
        onBack: () {},
      ),
    };

Future<void> _pump(
  WidgetTester tester,
  _Kind kind,
  PvzLevelFile level,
  VoidCallback changed,
) async {
  tester.view.physicalSize = const Size(900, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: _screen(kind, level, changed),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _cell(int x, int y) => find.byKey(ValueKey('placementCell-$x-$y'));

Finder _firstCard() => find
    .descendant(
      of: find.byType(EditorItemCardGrid),
      matching: find.byType(Card),
    )
    .first;

Future<TestGesture> _start(WidgetTester tester, Finder source) async {
  await tester.ensureVisible(source);
  await tester.pumpAndSettle();
  final gesture = await tester.startGesture(tester.getCenter(source));
  await tester.pump(const Duration(milliseconds: 800));
  return gesture;
}

Future<void> _drop(
  WidgetTester tester,
  Finder source,
  Finder target, {
  bool iconFeedback = false,
}) async {
  final label = iconFeedback
      ? tester
            .widgetList<Text>(
              find.descendant(of: source, matching: find.byType(Text)),
            )
            .map((text) => text.data)
            .whereType<String>()
            .first
      : null;
  final labelCount = label == null ? 0 : find.text(label).evaluate().length;
  final gesture = await _start(tester, source);
  if (label != null) {
    expect(
      find.text(label),
      findsNWidgets(labelCount),
      reason: 'drag feedback contains only the artwork, not another full card',
    );
  }
  await gesture.moveTo(tester.getCenter(target));
  await tester.pump(const Duration(milliseconds: 100));
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Future.wait([
      ResourceNames.ensureLoaded(),
      PlantRepository().init(),
      ZombieRepository().init(),
      ZombiePropertiesRepository.init(),
      GridItemRepository.init(),
    ]);
  });

  testWidgets(
    'imported initial zombie condition stays visible in preset mode',
    (tester) async {
      final level = _level(_Kind.zombies);
      final before = jsonEncode(level.toJson());
      var changes = 0;
      await _pump(tester, _Kind.zombies, level, () => changes++);
      Future<void> openEditor() async {
        final title = find
            .descendant(of: _firstCard(), matching: find.byType(Text))
            .first;
        await tester.ensureVisible(title);
        await tester.tap(title);
        await tester.pumpAndSettle();
      }

      Future<void> presetMode() async {
        final manualSwitch = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Switch),
        );
        expect(tester.widget<Switch>(manualSwitch).value, isTrue);
        await tester.tap(manualSwitch);
        await tester.pumpAndSettle();
      }

      DropdownButton<String> dropdown() =>
          tester.widget<DropdownButton<String>>(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(DropdownButton<String>),
            ),
          );
      Future<void> save() async {
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(FilledButton, 'Save'),
          ),
        );
        await tester.pumpAndSettle();
      }

      await openEditor();
      await presetMode();
      expect(dropdown().value, 'legacy-condition');
      expect(
        (dropdown().items!
                    .singleWhere((item) => item.value == 'legacy-condition')
                    .child
                as Text)
            .data,
        'legacy-condition',
      );
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('legacy-condition'),
        ),
        findsOneWidget,
      );
      expect(jsonEncode(level.toJson()), before);
      expect(changes, 0);
      await save();
      expect(level.toJson(), jsonDecode(before));
      final serialized = PvzLevelFile.fromJson(
        jsonDecode(jsonEncode(level.toJson())) as Map<String, dynamic>,
      );
      expect(
        _items(serialized, _Kind.zombies).first['Condition'],
        'legacy-condition',
      );

      await openEditor();
      await presetMode();
      dropdown().onChanged!('stun');
      await tester.pumpAndSettle();
      expect(dropdown().value, 'stun');
      await save();
      final item = _items(level, _Kind.zombies).first;
      expect(item['Condition'], 'stun');
      expect(item['FutureItemField'], {
        'flags': [1, 2, 3],
      });
      expect(_items(level, _Kind.zombies).last['Condition'], 'stun');
      expect(tester.takeException(), isNull);
    },
  );

  for (final kind in _Kind.values) {
    testWidgets('${kind.name} copies only one item with independent metadata', (
      tester,
    ) async {
      final level = _level(kind);
      var changes = 0;
      final original = _items(level, kind).first;
      await _pump(tester, kind, level, () => changes++);
      final copy = find.descendant(
        of: _firstCard(),
        matching: find.byTooltip('Copy'),
      );
      await tester.ensureVisible(copy);
      await tester.tap(copy);
      await tester.pumpAndSettle();
      final items = _items(level, kind);
      expect(items.length, 3);
      expect(items.first, original);
      expect(items.last, original);
      expect(
        identical(
          items.first['FutureItemField'],
          items.last['FutureItemField'],
        ),
        isFalse,
      );
      expect(
        identical(
          (items.first['FutureItemField'] as Map)['flags'],
          (items.last['FutureItemField'] as Map)['flags'],
        ),
        isFalse,
      );
      if (kind == _Kind.plants) {
        expect(
          identical(items.first['PlantTypes'], items.last['PlantTypes']),
          isFalse,
        );
      }
      expect(_module(level).objData['FutureModuleField'], {'revision': 7});
      if (kind == _Kind.frozenPlants) {
        expect(
          _module(level).objData['IsInitialIntensiveCarrotPlacements'],
          isTrue,
        );
      }
      if (kind == _Kind.gridItems) {
        expect(
          (_module(level).objData as Map).containsKey(
            'InitialGridItemPlacements',
          ),
          isFalse,
        );
      }
      expect(changes, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '${kind.name} moves the first stacked icon and a specific card',
      (tester) async {
        final level = _level(kind);
        var changes = 0;
        final original = _items(level, kind);
        await _pump(tester, kind, level, () => changes++);
        await _drop(tester, _cell(0, 0), _cell(2, 1));
        var items = _items(level, kind);
        expect(items.length, 2);
        expect(items.first, {...original.first, 'GridX': 2, 'GridY': 1});
        expect(items.last, original.last);
        expect(changes, 1);
        // Dropping onto an occupied cell must append, never replace its item.
        await _drop(tester, _firstCard(), _cell(0, 0), iconFeedback: true);
        items = _items(level, kind);
        expect(items, original);
        expect(changes, 2);
        expect(_module(level).objData['FutureModuleField'], {'revision': 7});
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('${kind.name} ignores same-cell drops and cancelled drags', (
      tester,
    ) async {
      final level = _level(kind);
      var changes = 0;
      final original = jsonEncode(level.toJson());
      await _pump(tester, kind, level, () => changes++);
      await _drop(tester, _cell(0, 0), _cell(0, 0));
      final gesture = await _start(tester, _firstCard());
      await gesture.moveTo(const Offset(20, 20));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(jsonEncode(level.toJson()), original);
      expect(changes, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('off-lawn cards can move into the last cell of a six-row lawn', (
    tester,
  ) async {
    final level = _level(_Kind.plants, deepSea: true, outside: true);
    final original = _items(level, _Kind.plants).single;
    var changes = 0;
    await _pump(tester, _Kind.plants, level, () => changes++);
    final card = find
        .ancestor(of: find.text('Peashooter'), matching: find.byType(Card))
        .first;
    await _drop(tester, card, _cell(9, 5));
    expect(_items(level, _Kind.plants).single, {
      ...original,
      'GridX': 9,
      'GridY': 5,
    });
    expect(changes, 1);
    expect(tester.takeException(), isNull);
  });
}
