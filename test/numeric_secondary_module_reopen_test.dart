import 'dart:convert';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/modules/statue_maze_module_screen.dart';
import 'package:c_editor/screens/editor/modules/wave_generator_module_screen.dart';
import 'package:c_editor/screens/editor/modules/wave_manager_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

PvzLevelFile _reopen(PvzLevelFile level) => PvzLevelFile.fromJson(
  jsonDecode(jsonEncode(level.toJson())) as Map<String, dynamic>,
);

Future<void> _mount(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1300, 1800);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(_app(child));
  await tester.pumpAndSettle();
}

Finder _form(Finder field) =>
    find.descendant(of: field, matching: find.byType(TextFormField));

Future<void> _enter(WidgetTester tester, Finder field, String value) async {
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('statue maze keeps range-invalid integers after JSON reopen', (
    tester,
  ) async {
    final level = PvzLevelFile(
      objects: [
        PvzObject(
          aliases: ['Maze'],
          objClass: 'StatueMazeModuleProperties',
          objData: StatueMazeModulePropertiesData().toJson(),
        ),
      ],
    );
    Widget screen(PvzLevelFile source) => StatueMazeModuleScreen(
      rtid: 'RTID(Maze@CurrentLevel)',
      levelFile: source,
      onChanged: () {},
      onBack: () {},
    );
    await _mount(tester, screen(level));
    const values = {'DisplayTime': '0', 'TargetNum': '-2', 'BonusLife': '-3'};
    for (final entry in values.entries) {
      final field = find.byKey(ValueKey('statueMaze${entry.key}'));
      await _enter(tester, field, entry.value);
      expect(
        tester.state<FormFieldState<String>>(_form(field)).errorText,
        isNotNull,
      );
    }
    final saved = _reopen(level);
    await _mount(tester, screen(saved));
    for (final entry in values.entries) {
      final field = _form(find.byKey(ValueKey('statueMaze${entry.key}')));
      expect(tester.widget<TextFormField>(field).controller!.text, entry.value);
      expect(tester.state<FormFieldState<String>>(field).errorText, isNotNull);
    }
    expect(
      saved.objects.single.objData['SetInfos'][0],
      containsPair('TargetNum', -2),
    );
    expect(
      saved.objects.single.objData['SetInfos'][0],
      containsPair('BonusLife', -3),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('wave generator retains a zero flag interval and reports it', (
    tester,
  ) async {
    final level = PvzLevelFile(
      objects: [
        PvzObject(
          aliases: ['Generator'],
          objClass: 'WaveGeneratorProperties',
          objData: WaveGeneratorPropertiesData(
            waves: [WaveGeneratorWaveData()],
          ).toJson(),
        ),
      ],
    );
    Widget screen(PvzLevelFile source) => WaveGeneratorModuleScreen(
      rtid: 'RTID(Generator@CurrentLevel)',
      levelFile: source,
      onChanged: () {},
      onBack: () {},
      onRequestZombieSelection: (_) {},
    );
    await _mount(tester, screen(level));
    await _enter(tester, find.byType(TextFormField).first, '0');
    expect(level.objects.single.objData['FlagWaveInterval'], 0);
    final saved = _reopen(level);
    await _mount(tester, screen(saved));
    final field = find.byType(TextFormField).first;
    expect(tester.widget<TextFormField>(field).controller!.text, '0');
    expect(tester.state<FormFieldState<String>>(field).errorText, isNotNull);
    expect(saved.objects.single.objData['FlagWaveInterval'], 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'wave manager reports invalid bounds without dropping their values',
    (tester) async {
      final level = PvzLevelFile(
        objects: [
          PvzObject(
            aliases: ['Manager'],
            objClass: 'WaveManagerProperties',
            objData: WaveManagerData(waves: [[]]).toJson(),
          ),
        ],
      );
      Widget screen(PvzLevelFile source) => WaveManagerSettingsScreen(
        levelFile: source,
        waveManagerAlias: 'Manager',
        hasConveyor: false,
        onChanged: () {},
        onBack: () {},
      );
      await _mount(tester, screen(level));
      const values = {
        'waveManagerFlagInterval': '0',
        'waveManagerFirstWaveDelay': '-2',
        'waveManagerHugeWaveDelay': '-3',
      };
      for (final entry in values.entries) {
        await _enter(tester, find.byKey(ValueKey(entry.key)), entry.value);
      }
      expect(level.objects.single.objData['FlagWaveInterval'], 0);
      expect(level.objects.single.objData['ZombieCountDownFirstWaveSecs'], -2);
      expect(level.objects.single.objData['ZombieCountDownHugeWaveDelay'], -3);
      final saved = _reopen(level);
      await _mount(tester, screen(saved));
      for (final entry in values.entries) {
        final field = find.byKey(ValueKey(entry.key));
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextFormField>(field).controller!.text,
          entry.value,
        );
        expect(
          tester.state<FormFieldState<String>>(field).errorText,
          isNotNull,
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
}
