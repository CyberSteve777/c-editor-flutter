import 'package:c_editor/data/music_suffix_catalog.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/stage_catalog_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/screens/editor/others/custom_stage_properties_screen.dart';
import 'package:c_editor/screens/editor/others/custom_zombie_properties_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpEditor(WidgetTester tester, Widget editor) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(900, 1600);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: editor,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await ResourceNames.ensureLoaded();
    await StageCatalogRepository.init();
    await MusicSuffixCatalog.init();
  });

  testWidgets('unknown ground track stays visible and survives other edits', (
    tester,
  ) async {
    const importedCode = 'custom_GroundV2';
    final props = PvzObject(
      aliases: ['CustomProps'],
      objClass: 'ZombiePropertySheet',
      objData: ZombiePropertySheetData(
        hitpoints: 100,
        groundTrackName: importedCode,
      ).toJson(),
    );
    final level = PvzLevelFile(
      objects: [
        PvzObject(
          aliases: ['CustomZombie'],
          objClass: 'ZombieType',
          objData: ZombieTypeData(
            typeName: 'tutorial',
            properties: 'RTID(CustomProps@CurrentLevel)',
          ).toJson(),
        ),
        props,
      ],
    );
    var changed = 0;
    await _pumpEditor(
      tester,
      CustomZombiePropertiesScreen(
        rtid: 'RTID(CustomZombie@CurrentLevel)',
        levelFile: level,
        onChanged: () => changed++,
        onBack: () {},
      ),
    );
    final strings = AppLocalizations.of(
      tester.element(find.byType(CustomZombiePropertiesScreen)),
    )!;
    expect(find.text(importedCode), findsOneWidget);
    expect(changed, 0);

    final hitpoints = find.descendant(
      of: find.byKey(ValueKey(strings.hitpoints)),
      matching: find.byType(TextFormField),
    );
    await tester.ensureVisible(hitpoints);
    await tester.enterText(hitpoints, '101');
    await tester.pumpAndSettle();
    expect((props.objData as Map)['Hitpoints'], 101);
    expect(
      PvzLevelFile.fromJson(
        level.toJson(),
      ).objects.last.objData['GroundTrackName'],
      importedCode,
    );
    expect(find.text(importedCode), findsOneWidget);

    await tester.ensureVisible(find.text(importedCode));
    await tester.tap(find.text(importedCode));
    await tester.pumpAndSettle();
    await tester.tap(find.text(strings.groundTrackNormal).last);
    await tester.pumpAndSettle();
    expect((props.objData as Map)['GroundTrackName'], 'ground_swatch');
    expect(find.text(importedCode), findsNothing);

    await tester.ensureVisible(find.text(strings.groundTrackNormal));
    await tester.tap(find.text(strings.groundTrackNormal));
    await tester.pumpAndSettle();
    await tester.tap(find.text(strings.groundTrackNone).last);
    await tester.pumpAndSettle();
    expect((props.objData as Map)['GroundTrackName'], '');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'unknown ambient audio stays visible until a known code is chosen',
    (tester) async {
      const importedCode = 'Custom_Ambient_LP_v2';
      final stage = PvzObject(
        aliases: ['CustomStage'],
        objClass: 'ModernStageProperties',
        objData: {
          'AmbientAudioSuffix': importedCode,
          'MusicSuffix': 'Modern',
          'ResourceGroupNames': <String>[],
          'GroupsToUnloadForAds': <String>[],
        },
      );
      final level = PvzLevelFile(objects: [stage]);
      var changed = 0;
      await _pumpEditor(
        tester,
        CustomStagePropertiesScreen(
          alias: 'CustomStage',
          levelFile: level,
          onChanged: () => changed++,
          onBack: () {},
        ),
      );
      expect(find.text(importedCode), findsOneWidget);
      expect(changed, 0);

      final alias = find.byType(TextFormField).first;
      await tester.ensureVisible(alias);
      await tester.enterText(alias, 'RenamedStage');
      await tester.pumpAndSettle();
      expect(
        PvzLevelFile.fromJson(
          level.toJson(),
        ).objects.single.objData['AmbientAudioSuffix'],
        importedCode,
      );
      expect(find.text(importedCode), findsOneWidget);

      await tester.ensureVisible(find.text(importedCode));
      await tester.tap(find.text(importedCode));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Egypt_Wind_BG'));
      await tester.pumpAndSettle();
      expect((stage.objData as Map)['AmbientAudioSuffix'], 'Egypt_Wind_BG');
      expect(find.text(importedCode), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
