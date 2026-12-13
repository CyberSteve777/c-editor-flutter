import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/plant_repository.dart';
import 'package:c_editor/data/repository/zombie_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/screens/editor/modules/initial_plant_entry_screen.dart';
import 'package:c_editor/screens/editor/modules/initial_plant_properties_screen.dart';
import 'package:c_editor/screens/editor/modules/initial_zombie_entry_screen.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum _Kind { plants, frozenPlants, zombies }

String _field(_Kind kind) => switch (kind) {
  _Kind.plants => 'Plants',
  _Kind.frozenPlants => 'InitialPlantPlacements',
  _Kind.zombies => 'InitialZombiePlacements',
};

PvzLevelFile _level(_Kind kind) => PvzLevelFile(
  objects: [
    PvzObject(
      aliases: ['Placement'],
      objClass: switch (kind) {
        _Kind.plants => 'InitialPlantEntryProperties',
        _Kind.frozenPlants => 'InitialPlantProperties',
        _Kind.zombies => 'InitialZombieProperties',
      },
      objData: {
        'FutureModuleField': {'preserve': 7},
        if (kind == _Kind.frozenPlants)
          'IsInitialIntensiveCarrotPlacements': true,
        _field(kind): [
          for (final index in [0, 1, 2])
            {
              // The first two entries deliberately share a cell and type, but
              // have different parameters. The third exercises outside-lawn cards.
              'GridX': index == 2 ? 12 : 0,
              'GridY': 0,
              ...switch (kind) {
                _Kind.plants => {
                  'PlantTypes': ['peashooter'],
                  'Level': index + 1,
                  'Avatar': index == 1,
                },
                _Kind.frozenPlants => {
                  'TypeName': 'peashooter',
                  'Level': index + 1,
                  'Condition': index == 1 ? 'froststage1' : 'icecubed',
                },
                _Kind.zombies => {
                  'TypeName': 'mummy',
                  'Condition': index == 1 ? 'stun' : 'icecubed',
                },
              },
              'FutureItemField': {'marker': index},
            },
        ],
      },
    ),
  ],
);

List<Map<String, dynamic>> _items(PvzLevelFile level, _Kind kind) =>
    ((level.objects.single.objData as Map)[_field(kind)] as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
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
    };

Finder _bodies() => find.byType(EditorItemCardBody);

Finder _action(Finder body, String key) =>
    find.descendant(of: body, matching: find.byKey(ValueKey(key)));

Future<void> _tapAction(WidgetTester tester, Finder action) async {
  await tester.ensureVisible(action);
  await tester.pumpAndSettle();
  expect(action.hitTestable(), findsOneWidget);
  await tester.tap(action);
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
    ]);
  });

  for (final kind in _Kind.values) {
    for (final compact in [false, true]) {
      testWidgets(
        '${kind.name} card actions delete the exact entry and keep editing (${compact ? 'zh dark narrow 2x' : 'en light wide'})',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(compact ? 320 : 900, 1400);
          addTearDown(tester.view.reset);
          final language = compact ? 'zh' : 'en';
          final l10n = lookupAppLocalizations(Locale(language));
          final level = _level(kind);
          final original = _items(level, kind);
          var changes = 0;
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: ThemeData(
                brightness: compact ? Brightness.dark : Brightness.light,
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(compact ? 2 : 1)),
                child: child!,
              ),
              home: _screen(kind, level, () => changes++),
            ),
          );
          await tester.pumpAndSettle();

          expect(_bodies(), findsNWidgets(3));
          for (var index = 0; index < 3; index++) {
            final body = _bodies().at(index);
            final copy = _action(body, 'placementCopy');
            final delete = _action(body, 'placementDelete');
            expect(copy, findsOneWidget);
            expect(delete, findsOneWidget);
            expect(tester.widget<IconButton>(copy).tooltip, l10n.copy);
            expect(tester.widget<IconButton>(delete).tooltip, l10n.delete);
            expect(
              tester.getCenter(copy).dx,
              closeTo(tester.getCenter(delete).dx, .5),
            );
            expect(
              tester.getRect(delete).top,
              greaterThanOrEqualTo(tester.getRect(copy).bottom + 11.5),
            );
          }

          // Delete the second equal-looking placement, not the first match by
          // type or coordinates. The outside-lawn entry must also survive.
          await _tapAction(tester, _action(_bodies().at(1), 'placementDelete'));
          expect(_items(level, kind), [original.first, original.last]);
          expect(changes, 1);
          expect(find.byType(AlertDialog), findsNothing);

          await _tapAction(tester, _action(_bodies().first, 'placementCopy'));
          expect(_items(level, kind), [
            original.first,
            original.last,
            original.first,
          ]);
          expect(changes, 2);
          expect(find.byType(AlertDialog), findsNothing);

          // The outside-lawn section has the same direct action, independently
          // of the cell currently selected in the grid.
          await _tapAction(tester, _action(_bodies().last, 'placementDelete'));
          expect(_items(level, kind), [original.first, original.first]);
          expect(changes, 3);

          final title = find
              .descendant(of: _bodies().first, matching: find.byType(Text))
              .first;
          await tester.ensureVisible(title);
          await tester.tap(title);
          await tester.pumpAndSettle();
          final dialog = find.byType(AlertDialog);
          expect(dialog, findsOneWidget);
          expect(tester.widget<AlertDialog>(dialog).actions, hasLength(2));
          expect(
            find.descendant(of: dialog, matching: find.text(l10n.delete)),
            findsNothing,
          );
          expect(
            find.descendant(
              of: dialog,
              matching: find.byKey(const ValueKey('placementDelete')),
            ),
            findsNothing,
          );
          expect(changes, 3);
          final save = find.descendant(
            of: dialog,
            matching: find.widgetWithText(FilledButton, l10n.save),
          );
          await tester.ensureVisible(save);
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsNothing);
          expect(changes, 4);
          expect(_items(level, kind), [original.first, original.first]);
          final data = level.objects.single.objData as Map;
          expect(data['FutureModuleField'], {'preserve': 7});
          if (kind == _Kind.frozenPlants) {
            expect(data['IsInitialIntensiveCarrotPlacements'], isTrue);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
