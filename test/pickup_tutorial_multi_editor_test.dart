import 'dart:convert';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/reference_repository.dart';
import 'package:c_editor/data/repository/zombie_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/screens/editor/modules/pickup_collectable_tutorial_screen.dart';
import 'package:c_editor/screens/editor/tabs/level_settings_tab.dart';
import 'package:c_editor/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _warningId = 'pickupCollectableTutorialMultipleWarning';

PvzLevelFile _level() => PvzLevelFile(
  objects: [
    PvzObject(
      aliases: ['LevelDefinition'],
      objClass: 'LevelDefinition',
      objData: {
        'Modules': [
          'RTID(TutorialA@CurrentLevel)',
          'RTID(TutorialB@CurrentLevel)',
        ],
      },
    ),
    for (final name in ['TutorialA', 'TutorialB', 'UnusedTutorial'])
      PvzObject(
        aliases: [name],
        objClass: 'PickupCollectableTutorialProperties',
        objData: {
          ...PickupCollectableTutorialData(
            pickupAdvice: '$name before',
            postPickupAdvice: '$name after',
          ).toJson(),
          'FutureOption': {'owner': name},
        },
      ),
  ],
);

Widget _editor(PvzLevelFile level, {String alias = 'TutorialA'}) =>
    PickupCollectableTutorialScreen(
      key: ValueKey(alias),
      rtid: 'RTID($alias@CurrentLevel)',
      levelFile: level,
      onChanged: () {},
      onBack: () {},
      onRequestZombieSelection: (_) {},
    );

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  String locale,
  Brightness brightness,
) async {
  tester.view.physicalSize = const Size(360, 900);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      locale: Locale(locale),
      theme: brightness == Brightness.dark ? darkTheme : lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(1.4)),
        child: child!,
      ),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

void _expectYellow(
  WidgetTester tester,
  AppLocalizations l10n,
  Brightness brightness,
) {
  final banner = find.byKey(const ValueKey(_warningId));
  expect(banner, findsOneWidget);
  final card = find.descendant(of: banner, matching: find.byType(Card));
  expect(
    tester.widget<Card>(card.first).color,
    editorWarningBannerBackground(brightness),
  );
  final message = find.text(l10n.pickupCollectableTutorialMultipleWarning);
  expect(message, findsOneWidget);
  expect(
    tester.widget<Text>(message).style?.color,
    editorWarningBannerForeground(brightness),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ReferenceRepository.init();
    await ZombieRepository().init();
    await ResourceNames.ensureLoaded();
  });
  testWidgets('imported pickup loot stays visible and survives advice edits', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    const importedLoot = 'CustomLoot42';
    final level = _level();
    final module = level.objects[1];
    module.objData['LootType'] = importedLoot;
    final before = jsonEncode(level.toJson());
    await _pump(tester, _editor(level), 'en', Brightness.light);
    DropdownButton<String> dropdown() => tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    expect(dropdown().value, importedLoot);
    expect(
      (dropdown().items!.singleWhere((item) => item.value == importedLoot).child
              as Text)
          .data,
      importedLoot,
    );
    expect(find.text(importedLoot), findsOneWidget);
    expect(jsonEncode(level.toJson()), before);

    final advice = find.byKey(const ValueKey('pickupTutorialPickupAdvice'));
    await tester.ensureVisible(advice);
    await tester.enterText(advice, 'Updated advice');
    await tester.pumpAndSettle();
    final reopened = PvzLevelFile.fromJson(
      jsonDecode(jsonEncode(level.toJson())) as Map<String, dynamic>,
    );
    await _pump(tester, _editor(reopened), 'en', Brightness.light);
    expect(reopened.objects[1].objData['LootType'], importedLoot);
    expect(reopened.objects[1].objData['PickupAdvice'], 'Updated advice');
    expect(reopened.objects[1].objData['FutureOption'], {'owner': 'TutorialA'});
    expect(dropdown().value, importedLoot);
    expect(find.text(importedLoot), findsOneWidget);

    dropdown().onChanged!('GoldCoin');
    await tester.pumpAndSettle();
    expect(reopened.objects[1].objData['LootType'], 'GoldCoin');
    expect(reopened.objects[1].objData['PickupAdvice'], 'Updated advice');
    expect(reopened.objects[1].objData['FutureOption'], {'owner': 'TutorialA'});
    expect(dropdown().value, 'GoldCoin');
    expect(tester.takeException(), isNull);
  });

  for (final locale in ['zh', 'en', 'ru']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$locale multiple pickup notice is yellow in settings and module: $brightness',
        (tester) async {
          addTearDown(tester.view.reset);
          final level = _level();
          final before = jsonEncode(level.toJson());
          final l10n = lookupAppLocalizations(Locale(locale));
          await _pump(tester, _editor(level), locale, brightness);
          _expectYellow(tester, l10n, brightness);
          expect(jsonEncode(level.toJson()), before);
          final parsed = LevelParser.parseLevel(level);
          await _pump(
            tester,
            Scaffold(
              body: LevelSettingsTab(
                levelDef: parsed.levelDef,
                objectMap: parsed.objectMap,
                onEditBasicInfo: () {},
                onEditModule: (_) {},
                onRemoveModule: (_) {},
                onReorderModules:
                    ({
                      required isCoreSection,
                      required oldIndex,
                      required newIndex,
                    }) {},
                onNavigateToAddModule: () {},
              ),
            ),
            locale,
            brightness,
          );
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey(_warningId)),
            160,
            scrollable: find.byType(Scrollable).first,
          );
          _expectYellow(tester, l10n, brightness);
          (level.objects.first.objData['Modules'] as List).remove(
            'RTID(TutorialB@CurrentLevel)',
          );
          await _pump(tester, _editor(level), locale, brightness);
          expect(find.byKey(const ValueKey(_warningId)), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'editing each concrete tutorial retains its independent advice and unknown fields',
    (tester) async {
      addTearDown(tester.view.reset);
      final level = _level();
      final first = level.objects[1];
      final second = level.objects[2];
      final secondBefore = jsonEncode(second.toJson());
      await _pump(tester, _editor(level), 'en', Brightness.light);
      final beforeInput = find.byKey(
        const ValueKey('pickupTutorialPickupAdvice'),
      );
      await tester.ensureVisible(beforeInput);
      await tester.enterText(beforeInput, 'First tutorial only');
      await tester.pumpAndSettle();
      expect(first.objData['PickupAdvice'], 'First tutorial only');
      expect(first.objData['FutureOption'], {'owner': 'TutorialA'});
      expect(jsonEncode(second.toJson()), secondBefore);
      await _pump(
        tester,
        _editor(level, alias: 'TutorialB'),
        'en',
        Brightness.light,
      );
      final afterInput = find.byKey(
        const ValueKey('pickupTutorialPostPickupAdvice'),
      );
      await tester.ensureVisible(afterInput);
      await tester.enterText(afterInput, 'Second tutorial only');
      await tester.pumpAndSettle();
      expect(second.objData['PostPickupAdvice'], 'Second tutorial only');
      expect(second.objData['FutureOption'], {'owner': 'TutorialB'});
      expect(first.objData['PickupAdvice'], 'First tutorial only');
      expect(first.objData['PostPickupAdvice'], 'TutorialA after');
      expect(tester.takeException(), isNull);
    },
  );
}
