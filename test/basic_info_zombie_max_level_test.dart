import 'dart:convert';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/basic_info_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _sliderKey = ValueKey('basicInfoZombieMaxLevelSlider');
const _descriptionKey = ValueKey('basicInfoDescription');
const _valueKey = ValueKey('basicInfoZombieMaxLevelValue');
const _futureOption = {
  'keep': true,
  'nested': [1, 'two'],
};

({PvzLevelFile level, LevelDefinitionData definition}) _importedLevel({
  Map<String, dynamic> extraFields = const {},
}) {
  final level = PvzLevelFile.fromJson({
    'version': 1,
    'objects': [
      {
        'aliases': ['LevelDefinition'],
        'objclass': 'LevelDefinition',
        'objdata': LevelDefinitionData(
          name: 'Imported level',
          description: 'Original description',
          extraFields: {'FutureOption': _futureOption, ...extraFields},
        ).toJson(),
      },
      {
        'aliases': ['DummySpawn'],
        'objclass': 'SpawnZombiesJitteredWaveActionProps',
        'objdata': {
          'Zombies': [
            {'Type': 'RTID(mummy@ZombieTypes)', 'Level': 9, 'Row': 2},
          ],
        },
      },
    ],
  });
  return (
    level: level,
    definition: LevelDefinitionData.fromJson(_savedDefinition(level)),
  );
}

Map<String, dynamic> _savedDefinition(PvzLevelFile level) =>
    Map<String, dynamic>.from(
      level.objects
              .singleWhere((object) => object.objClass == 'LevelDefinition')
              .objData
          as Map,
    );

Future<void> _pumpBasicInfo(
  WidgetTester tester, {
  required PvzLevelFile level,
  required LevelDefinitionData definition,
  required VoidCallback onChanged,
  Locale locale = const Locale('en'),
  double width = 800,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 1200);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: BasicInfoScreen(
        levelFile: level,
        levelDef: definition,
        onBack: () {},
        onStageTap: null,
        onChanged: onChanged,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _dragSliderTo(WidgetTester tester, int target) async {
  final finder = find.byKey(_sliderKey);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  final rect = tester.getRect(finder);
  final gesture = await tester.startGesture(rect.center);
  try {
    await gesture.moveTo(Offset(rect.left - rect.width, rect.center.dy));
    await tester.pump();
    // Follow the rendered discrete stops without assuming track padding.
    for (var step = 0; step <= 40; step++) {
      await gesture.moveTo(
        Offset(rect.left + rect.width * step / 40, rect.center.dy),
      );
      await tester.pump();
      if (tester.widget<Slider>(finder).value == target.toDouble()) break;
    }
  } finally {
    await gesture.up();
  }
  await tester.pumpAndSettle();
  expect(tester.widget<Slider>(finder).value, target.toDouble());
}

void main() {
  testWidgets('zombie cap follows Description and precedes scene settings', (
    tester,
  ) async {
    final fixture = _importedLevel(extraFields: {'ZombieMaxLevel': 7});
    await _pumpBasicInfo(
      tester,
      level: fixture.level,
      definition: fixture.definition,
      locale: const Locale('zh'),
      onChanged: () {},
    );

    final label = find.text('僵尸初始阶级上限 (ZombieMaxLevel): 7');
    final description = find.byKey(_descriptionKey);
    final slider = find.byKey(_sliderKey);
    final strings = AppLocalizations.of(
      tester.element(find.byType(BasicInfoScreen)),
    )!;
    final scene = find.text(strings.sceneSettingsSection);
    expect(label, findsOneWidget);
    expect(
      tester.getRect(description).bottom,
      lessThan(tester.getRect(label).top),
    );
    expect(
      tester.getRect(label).bottom,
      lessThanOrEqualTo(tester.getRect(slider).top),
    );
    expect(tester.getRect(slider).bottom, lessThan(tester.getRect(scene).top));
    final control = tester.widget<Slider>(slider);
    expect(control.min, 0);
    expect(control.max, 10);
    expect(control.divisions, 10);
    expect(control.value, 7);
    expect(control.label, '7');
    expect(
      tester.widget<Text>(find.byKey(_valueKey)).data,
      '${strings.zombieMaxLevel}: 7',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'dragging writes an integer cap and preserves it after reopening',
    (tester) async {
      final fixture = _importedLevel(extraFields: {'ZombieMaxLevel': 8});
      var changes = 0;
      final spawnBefore = jsonEncode(fixture.level.objects.last.toJson());
      await _pumpBasicInfo(
        tester,
        level: fixture.level,
        definition: fixture.definition,
        onChanged: () => changes++,
      );

      await _dragSliderTo(tester, 3);
      final saved = _savedDefinition(fixture.level);
      expect(saved['ZombieMaxLevel'], isA<int>());
      expect(saved['ZombieMaxLevel'], 3);
      expect(saved['FutureOption'], _futureOption);
      expect(changes, greaterThan(0));
      expect(jsonEncode(fixture.level.objects.last.toJson()), spawnBefore);
      final spawnData = fixture.level.objects.last.objData as Map;
      expect((spawnData['Zombies'] as List).single['Level'], 9);

      final reloaded = PvzLevelFile.fromJson(
        jsonDecode(jsonEncode(fixture.level.toJson())) as Map<String, dynamic>,
      );
      final reloadedDefinition = LevelDefinitionData.fromJson(
        _savedDefinition(reloaded),
      );
      final beforeReopening = jsonEncode(reloaded.toJson());
      changes = 0;
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await _pumpBasicInfo(
        tester,
        level: reloaded,
        definition: reloadedDefinition,
        onChanged: () => changes++,
      );

      expect(tester.widget<Slider>(find.byKey(_sliderKey)).value, 3);
      final strings = AppLocalizations.of(
        tester.element(find.byType(BasicInfoScreen)),
      )!;
      expect(
        tester.widget<Text>(find.byKey(_valueKey)).data,
        '${strings.zombieMaxLevel}: 3',
      );
      expect(_savedDefinition(reloaded)['ZombieMaxLevel'], 3);
      expect(jsonEncode(reloaded.toJson()), beforeReopening);
      expect(changes, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('dragging reaches and saves both cap endpoints', (tester) async {
    final fixture = _importedLevel(extraFields: {'ZombieMaxLevel': 5});
    await _pumpBasicInfo(
      tester,
      level: fixture.level,
      definition: fixture.definition,
      onChanged: () {},
    );

    for (final endpoint in [1, 10]) {
      await _dragSliderTo(tester, endpoint);
      final saved = _savedDefinition(fixture.level)['ZombieMaxLevel'];
      expect(saved, isA<int>());
      expect(saved, endpoint);
      expect(tester.widget<Slider>(find.byKey(_sliderKey)).label, '$endpoint');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the unlimited stop restores the native -1 default', (
    tester,
  ) async {
    final fixture = _importedLevel(extraFields: {'ZombieMaxLevel': 6});
    await _pumpBasicInfo(
      tester,
      level: fixture.level,
      definition: fixture.definition,
      onChanged: () {},
    );

    await _dragSliderTo(tester, 0);
    final saved = _savedDefinition(fixture.level)['ZombieMaxLevel'];
    final strings = AppLocalizations.of(
      tester.element(find.byType(BasicInfoScreen)),
    )!;
    expect(saved, isA<int>());
    expect(saved, -1);
    expect(
      tester.widget<Slider>(find.byKey(_sliderKey)).label,
      strings.zombieMaxLevelUnlimited,
    );
    expect(
      tester.widget<Text>(find.byKey(_valueKey)).data,
      '${strings.zombieMaxLevel}: ${strings.zombieMaxLevelUnlimited}',
    );
    expect(tester.takeException(), isNull);
  });

  for (final entry in <String, Map<String, dynamic>>{
    'existing': {'ZombieMaxLevel': 7},
    'native unlimited': {'ZombieMaxLevel': -1},
    'omitted': {},
    'zero': {'ZombieMaxLevel': 0},
    'below range': {'ZombieMaxLevel': -4},
    'above range': {'ZombieMaxLevel': 17},
    'fractional': {'ZombieMaxLevel': 3.75},
    'null': {'ZombieMaxLevel': null},
    'string': {'ZombieMaxLevel': '4'},
  }.entries) {
    testWidgets('untouched ${entry.key} cap survives another field edit', (
      tester,
    ) async {
      final fixture = _importedLevel(extraFields: entry.value);
      final before = jsonEncode(fixture.level.toJson());
      final definitionBefore = _savedDefinition(fixture.level);
      var changes = 0;
      await _pumpBasicInfo(
        tester,
        level: fixture.level,
        definition: fixture.definition,
        onChanged: () => changes++,
      );

      expect(jsonEncode(fixture.level.toJson()), before);
      expect(changes, 0);
      final displayedValue = tester
          .widget<Slider>(find.byKey(_sliderKey))
          .value;
      expect(displayedValue, inInclusiveRange(0, 10));
      final strings = AppLocalizations.of(
        tester.element(find.byType(BasicInfoScreen)),
      )!;
      if (entry.key == 'omitted' ||
          entry.key == 'null' ||
          entry.key == 'native unlimited') {
        expect(displayedValue, 0);
        expect(
          tester.widget<Text>(find.byKey(_valueKey)).data,
          '${strings.zombieMaxLevel}: ${strings.zombieMaxLevelUnlimited}',
        );
      } else {
        expect(
          tester.widget<Text>(find.byKey(_valueKey)).data,
          '${strings.zombieMaxLevel}: ${entry.value['ZombieMaxLevel']}',
        );
      }
      await tester.enterText(find.byKey(_descriptionKey), 'Edited description');
      await tester.pumpAndSettle();
      expect(changes, 1);

      final reloaded = PvzLevelFile.fromJson(
        jsonDecode(jsonEncode(fixture.level.toJson())) as Map<String, dynamic>,
      );
      final saved = _savedDefinition(reloaded);
      expect(saved, {...definitionBefore, 'Description': 'Edited description'});
      expect(saved['FutureOption'], _futureOption);
      expect(
        saved.containsKey('ZombieMaxLevel'),
        entry.value.containsKey('ZombieMaxLevel'),
      );
      if (entry.value.containsKey('ZombieMaxLevel')) {
        expect(saved['ZombieMaxLevel'], entry.value['ZombieMaxLevel']);
      }
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in ['zh', 'en', 'ru']) {
    testWidgets('zombie cap remains usable at 320px and 2x text in $language', (
      tester,
    ) async {
      final fixture = _importedLevel(extraFields: {'ZombieMaxLevel': 4});
      await _pumpBasicInfo(
        tester,
        level: fixture.level,
        definition: fixture.definition,
        locale: Locale(language),
        width: 320,
        textScale: 2,
        onChanged: () {},
      );

      final strings = AppLocalizations.of(
        tester.element(find.byType(BasicInfoScreen)),
      )!;
      final label = find.text('${strings.zombieMaxLevel}: 4');
      final slider = find.byKey(_sliderKey);
      expect(label, findsOneWidget);
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      for (final finder in [label, slider, find.byKey(_valueKey)]) {
        final rect = tester.getRect(finder);
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(320));
      }
      final paragraph = tester.renderObject<RenderParagraph>(label);
      expect(paragraph.didExceedMaxLines, false);
      expect(
        tester.getRect(label).bottom,
        lessThanOrEqualTo(tester.getRect(slider).top),
      );
      expect(tester.takeException(), isNull);

      await _dragSliderTo(tester, 10);
      expect(_savedDefinition(fixture.level)['ZombieMaxLevel'], 10);
      expect(
        tester.widget<Text>(find.byKey(_valueKey)).data,
        '${strings.zombieMaxLevel}: 10',
      );
      expect(tester.takeException(), isNull);
    });
  }
}
