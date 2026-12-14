import 'dart:convert';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/zombie_properties_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/modules/max_sun_module_screen.dart';
import 'package:c_editor/screens/editor/modules/power_tile_properties_screen.dart';
import 'package:c_editor/screens/editor/modules/starting_plantfood_module_screen.dart';
import 'package:c_editor/screens/editor/others/custom_zombie_properties_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

PvzLevelFile _roundTrip(PvzLevelFile level) => PvzLevelFile.fromJson(
  jsonDecode(jsonEncode(level.toJson())) as Map<String, dynamic>,
);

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

String _inputText(WidgetTester tester, Finder field) => tester
    .widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    )
    .controller
    .text;

Finder _formField(Finder field) =>
    find.descendant(of: field, matching: find.byType(TextFormField));

void _expectError(WidgetTester tester, Finder field) {
  final formField = field.evaluate().single.widget is TextFormField
      ? field
      : _formField(field);
  expect(tester.state<FormFieldState<String>>(formField).errorText, isNotNull);
}

void main() {
  setUpAll(ZombiePropertiesRepository.init);

  for (final maxSun in [true, false]) {
    testWidgets(
      '${maxSun ? 'maximum sun' : 'starting plant food'} retains out-of-range integers after reopening',
      (tester) async {
        final objClass = maxSun
            ? 'LevelMutatorMaxSunProps'
            : 'LevelMutatorStartingPlantfoodProps';
        final property = maxSun
            ? 'MaxSunOverride'
            : 'StartingPlantfoodOverride';
        var level = PvzLevelFile(
          objects: [
            PvzObject(
              aliases: ['Override'],
              objClass: objClass,
              objData: maxSun
                  ? LevelMutatorMaxSunPropsData().toJson()
                  : LevelMutatorStartingPlantfoodPropsData().toJson(),
            ),
          ],
        );
        Widget screen() => maxSun
            ? MaxSunModuleScreen(
                rtid: 'RTID(Override@CurrentLevel)',
                levelFile: level,
                onChanged: () {},
                onBack: () {},
              )
            : StartingPlantfoodModuleScreen(
                rtid: 'RTID(Override@CurrentLevel)',
                levelFile: level,
                onChanged: () {},
                onBack: () {},
              );
        final field = find.byKey(
          ValueKey(maxSun ? 'maxSunOverride' : 'startingPlantfoodOverride'),
        );
        await _pump(tester, screen());
        for (final value in [-1, maxSun ? 100000 : 1000]) {
          await tester.enterText(field, value.toString());
          await tester.pump();
          expect(level.objects.single.objData[property], value);
          _expectError(tester, field);
          await tester.pumpWidget(const SizedBox.shrink());
          level = _roundTrip(level);
          await _pump(tester, screen());
          expect(_inputText(tester, field), value.toString());
          expect(level.objects.single.objData[property], value);
          _expectError(tester, field);
          expect(tester.takeException(), isNull);
        }
      },
    );
  }

  testWidgets(
    'power tile delay retains field and dialog errors after reopening',
    (tester) async {
      var level = PvzLevelFile(
        objects: [
          PvzObject(
            aliases: ['Power'],
            objClass: 'PowerTileProperties',
            objData: PowerTilePropertiesData(
              linkedTiles: [LinkedTileData()],
            ).toJson(),
          ),
        ],
      );
      Widget screen() => PowerTilePropertiesScreen(
        rtid: 'RTID(Power@CurrentLevel)',
        levelFile: level,
        onChanged: () {},
        onBack: () {},
      );
      double storedDelay() => PowerTilePropertiesData.fromJson(
        Map<String, dynamic>.from(level.objects.single.objData as Map),
      ).linkedTiles.single.propagationDelay;
      final field = find.byKey(const ValueKey('0_0_alpha'));
      await _pump(tester, screen());
      await tester.ensureVisible(field);
      await tester.enterText(field, '6.12345');
      await tester.pump();
      expect(storedDelay(), 6.12345);
      _expectError(tester, field);
      await tester.pumpWidget(const SizedBox.shrink());
      level = _roundTrip(level);
      await _pump(tester, screen());
      expect(_inputText(tester, field), '6.12345');
      _expectError(tester, field);

      final cell = tester
          .widgetList<GestureDetector>(find.byType(GestureDetector))
          .firstWhere((widget) => widget.onLongPress != null);
      cell.onLongPress!();
      await tester.pumpAndSettle();
      final dialogField = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(dialogField, '-0.12345');
      await tester.pump();
      _expectError(tester, dialogField);
      final l10n = lookupAppLocalizations(const Locale('en'));
      await tester.tap(find.widgetWithText(FilledButton, l10n.confirm));
      await tester.pumpAndSettle();
      expect(storedDelay(), -0.12345);
      expect(_inputText(tester, field), '-0.12345');
      await tester.pumpWidget(const SizedBox.shrink());
      level = _roundTrip(level);
      await _pump(tester, screen());
      expect(_inputText(tester, field), '-0.12345');
      _expectError(tester, field);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('custom zombie resistance retains range errors and precision', (
    tester,
  ) async {
    var level = PvzLevelFile(
      objects: [
        PvzObject(
          aliases: ['CustomZombie'],
          objClass: 'ZombieType',
          objData: {
            'TypeName': 'tutorial',
            'Properties': 'RTID(CustomProps@CurrentLevel)',
          },
        ),
        PvzObject(
          aliases: ['CustomProps'],
          objClass: 'ZombiePropertySheet',
          objData: ZombiePropertySheetData().toJson(),
        ),
      ],
    );
    Widget screen() => CustomZombiePropertiesScreen(
      rtid: 'RTID(CustomZombie@CurrentLevel)',
      levelFile: level,
      onChanged: () {},
      onBack: () {},
    );
    final field = find.byKey(const ValueKey('resistance_0'));
    await _pump(tester, screen());
    for (final value in [1.23456, -0.12345]) {
      await tester.ensureVisible(field);
      await tester.enterText(field, value.toString());
      await tester.pump();
      expect(level.objects.first.objData['Resistences'][0], value);
      _expectError(tester, field);
      await tester.pumpWidget(const SizedBox.shrink());
      level = _roundTrip(level);
      await _pump(tester, screen());
      expect(_inputText(tester, field), value.toString());
      expect(level.objects.first.objData['Resistences'][0], value);
      _expectError(tester, field);
      expect(tester.takeException(), isNull);
    }
  });
}
