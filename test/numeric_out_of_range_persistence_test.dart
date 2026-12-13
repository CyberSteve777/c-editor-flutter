import 'dart:convert';

import 'package:c_editor/data/firework_event_data.dart';
import 'package:c_editor/data/halloween_content.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/grid_item_repository.dart';
import 'package:c_editor/data/repository/plant_repository.dart';
import 'package:c_editor/data/repository/zombie_properties_repository.dart';
import 'package:c_editor/data/repository/zombie_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/screens/editor/events/firework_event_screen.dart';
import 'package:c_editor/screens/editor/events/gravity_generator_event_screen.dart';
import 'package:c_editor/screens/editor/halloween_placement_screen.dart';
import 'package:c_editor/screens/editor/modules/camel_minigame_screen.dart';
import 'package:c_editor/screens/editor/modules/gladiator_row_module_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

PvzObject _object(String objClass, Map<String, dynamic> data) =>
    PvzObject(aliases: ['Subject'], objClass: objClass, objData: data);

Future<void> _pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(1100, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );
  await tester.pumpAndSettle();
}

Finder _key(String value) => find.byKey(ValueKey(value));
Finder _suffix(String suffix) => find.byWidgetPredicate((widget) {
  final key = widget.key;
  return widget is TextFormField &&
      key is ValueKey<String> &&
      key.value.endsWith('_$suffix');
});

String _text(WidgetTester tester, Finder field) => tester
    .widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    )
    .controller
    .text;

Future<void> _enter(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
  expect(_text(tester, field), text);
}

PvzLevelFile _roundTrip(PvzLevelFile level) => PvzLevelFile(
  objects: [
    for (final object in level.objects)
      PvzObject.fromJson(
        jsonDecode(jsonEncode(object.toJson())) as Map<String, dynamic>,
      ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Future.wait([
      ResourceNames.ensureLoaded(),
      GridItemRepository.init(),
      PlantRepository().init(),
      ZombieRepository().init(),
      ZombiePropertiesRepository.init(),
    ]);
  });

  testWidgets(
    'camel negative and fractional numbers persist with errors after reopening',
    (tester) async {
      var level = PvzLevelFile(
        objects: [
          _object('CamelMinigameProperties', {
            ...CamelMinigamePropertiesData().toJson(),
            'Unknown': {'keep': true},
          }),
        ],
      );
      Widget editor() => CamelMinigameScreen(
        rtid: 'RTID(Subject@CurrentLevel)',
        levelFile: level,
        onChanged: () {},
        onBack: () {},
      );
      await _pump(tester, editor());
      await _enter(tester, _key('camelCardMatchTime'), '-1');
      await _enter(tester, _key('camelAdditionalXBufferBetweenChains'), '12.5');
      expect(level.objects.single.objData['CardMatchTime'], -1);
      expect(
        level.objects.single.objData['AdditionalXBufferBetweenChains'],
        12.5,
      );
      expect(
        find.text('Enter a value greater than or equal to 0'),
        findsOneWidget,
      );
      expect(find.text('Enter an integer'), findsOneWidget);
      level = _roundTrip(level);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, editor());
      expect(_text(tester, _key('camelCardMatchTime')), '-1');
      expect(
        _text(tester, _key('camelAdditionalXBufferBetweenChains')),
        '12.5',
      );
      expect(level.objects.single.objData['Unknown'], {'keep': true});
      expect(find.text('Enter an integer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'gladiator encounter and spawn numbers keep invalid ranges and fractions',
    (tester) async {
      var level = PvzLevelFile(
        objects: [
          _object('GladiatorRowModuleProperties', {
            ...GladiatorRowModulePropertiesData().toJson(),
            'Encounters': [
              {
                ...GladiatorEncounterData().toJson(),
                'Spawns': [GladiatorSpawnData().toJson()],
              },
            ],
          }),
        ],
      );
      Widget editor() => GladiatorRowModuleScreen(
        rtid: 'RTID(Subject@CurrentLevel)',
        levelFile: level,
        onChanged: () {},
        onBack: () {},
      );
      await _pump(tester, editor());
      await _enter(tester, _key('gladiator-encounter-Wave'), '-1');
      await _enter(tester, _key('gladiator-encounter-Row'), '12.5');
      await _enter(tester, _key('gladiator-spawn-0-GridX'), '15');
      await _enter(tester, _key('gladiator-spawn-0-Count'), '1.5');
      final encounter = level.objects.first.objData['Encounters'][0];
      expect(encounter['Wave'], -1);
      expect(encounter['Row'], 12.5);
      expect(encounter['Spawns'][0]['GridX'], 15);
      expect(encounter['Spawns'][0]['Count'], 1.5);
      level = _roundTrip(level);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, editor());
      expect(_text(tester, _key('gladiator-encounter-Wave')), '-1');
      expect(_text(tester, _key('gladiator-encounter-Row')), '12.5');
      expect(_text(tester, _key('gladiator-spawn-0-GridX')), '15');
      expect(_text(tester, _key('gladiator-spawn-0-Count')), '1.5');
      expect(find.text('Enter an integer'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'gravity keeps fractional coordinate JSON separate from its integer preview',
    (tester) async {
      var level = PvzLevelFile(
        objects: [
          _object('GravityGeneratorWaveActionProps', {
            ...GravityGeneratorWaveActionPropsData(
              targetType: 'grid',
              targetGrid: TileLocationData(),
            ).toJson(),
            'Range': {
              'mX': -1,
              'mY': 0,
              'mWidth': 3,
              'mHeight': 1,
              'Unknown': 7,
            },
            'TargetGrid': {'mX': 0, 'mY': 0, 'Unknown': true},
          }),
        ],
      );
      Widget editor() => GravityGeneratorEventScreen(
        rtid: 'RTID(Subject@CurrentLevel)',
        levelFile: level,
        onChanged: () {},
        onBack: () {},
      );
      await _pump(tester, editor());
      await _enter(tester, _key('gravity-ActivationDelay'), '-5');
      await _enter(tester, _key('gravity-TargetX'), '2.5');
      await _enter(tester, _key('gravity-RangeWidth'), '0.5');
      await _enter(tester, _key('gravity-RangeHeight'), '-1');
      expect(level.objects.single.objData['ActivationDelay'], -5);
      expect(level.objects.single.objData['TargetGrid'], {
        'mX': 2.5,
        'mY': 0,
        'Unknown': true,
      });
      expect(level.objects.single.objData['Range'], {
        'mX': -1,
        'mY': 0,
        'mWidth': 0.5,
        'mHeight': -1,
        'Unknown': 7,
      });
      level = _roundTrip(level);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, editor());
      expect(_text(tester, _key('gravity-ActivationDelay')), '-5');
      expect(_text(tester, _key('gravity-TargetX')), '2.5');
      expect(_text(tester, _key('gravity-RangeWidth')), '0.5');
      expect(_text(tester, _key('gravity-RangeHeight')), '-1');
      expect(find.text('Enter an integer'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'scarecrow count fractions and negative health persist after reopening',
    (tester) async {
      var level = PvzLevelFile(
        objects: [
          _object(
            scarecrowClass,
            HalloweenContentData(cauldron: false).toJson(),
          ),
        ],
      );
      Widget editor() => HalloweenPlacementScreen(
        rtid: 'RTID(Subject@CurrentLevel)',
        levelFile: level,
        cauldron: false,
        onChanged: () {},
        onBack: () {},
      );
      await _pump(tester, editor());
      await _enter(tester, _suffix('Count'), '2.5');
      await _enter(tester, _suffix('Hitpoints'), '-1');
      expect(
        level.objects.single.objData['PumpkinScarecrowPool'][0]['Count'],
        2.5,
      );
      expect(level.objects.single.objData['Hitpoints'], -1);
      level = _roundTrip(level);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, editor());
      expect(_text(tester, _suffix('Count')), '2.5');
      expect(_text(tester, _suffix('Hitpoints')), '-1');
      expect(find.text('Enter an integer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'firework negative numeric fields persist and still show errors',
    (tester) async {
      const kind = FireworkEventKind.springFirecrackers;
      var level = PvzLevelFile(
        objects: [
          _object(kind.objClass, {
            kind.listKey: [newFireworkPlacement()],
          }),
        ],
      );
      Widget editor() => FireworkEventScreen(
        rtid: 'RTID(Subject@CurrentLevel)',
        levelFile: level,
        kind: kind,
        onChanged: () {},
        onBack: () {},
      );
      await _pump(tester, editor());
      await _enter(tester, _suffix('Hitpoints'), '-1');
      await _enter(tester, _suffix('ExplodeDamageAmount'), '-12.5');
      expect(level.objects.single.objData[kind.listKey][0]['Hitpoints'], -1);
      expect(
        level.objects.single.objData[kind.listKey][0]['ExplodeDamageAmount'],
        -12.5,
      );
      level = _roundTrip(level);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, editor());
      expect(_text(tester, _suffix('Hitpoints')), '-1');
      expect(_text(tester, _suffix('ExplodeDamageAmount')), '-12.5');
      expect(
        find.text('Enter a value greater than or equal to 0'),
        findsNWidgets(2),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
