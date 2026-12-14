import 'dart:convert';

import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/grid_item_repository.dart';
import 'package:c_editor/data/repository/plant_repository.dart';
import 'package:c_editor/data/repository/reference_repository.dart';
import 'package:c_editor/data/repository/stage_repository.dart';
import 'package:c_editor/data/repository/zomboss_battle_repository.dart';
import 'package:c_editor/data/repository/zomboss_mech_repository.dart';
import 'package:c_editor/data/repository/zombie_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/screens/level_overview/level_overview_dialog.dart';
import 'package:c_editor/screens/level_overview/overview_equal_height_wrap.dart';
import 'package:c_editor/theme/app_theme.dart';
import 'package:c_editor/widgets/asset_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _capKey = ValueKey('overviewZombieMaxLevelChip');

PvzLevelFile _level(Map<String, dynamic> extraFields) => PvzLevelFile(
  objects: [
    PvzObject(
      aliases: ['LevelDefinition'],
      objClass: 'LevelDefinition',
      objData: LevelDefinitionData(
        name: 'Zombie cap overview',
        startingSun: 200,
        extraFields: extraFields,
      ).toJson(),
    ),
  ],
);

Future<void> _pumpOverview(
  WidgetTester tester,
  PvzLevelFile level, {
  String language = 'en',
  double width = 1200,
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 1800);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: brightness == Brightness.dark ? darkTheme : lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: LevelOverviewDialog(
        levelFile: level,
        parsed: LevelParser.parseLevel(level),
        fileName: 'zombie-cap.json',
        onClose: () {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Future.wait([
      ReferenceRepository.init(),
      PlantRepository().init(),
      ZombieRepository().init(),
      GridItemRepository.init(),
      StageRepository.init(),
      ZombossMechRepository.ensureLoaded(),
      ZombossBattleRepository.init(),
      ResourceNames.ensureLoaded(),
    ]);
  });

  testWidgets(
    'zombie cap follows sun and plant food with matching chip style',
    (tester) async {
      final level = _level({'ZombieMaxLevel': 7});
      final original = jsonEncode(level.toJson());
      await _pumpOverview(tester, level);
      final strings = lookupAppLocalizations(const Locale('en'));
      final cap = find.byKey(_capKey);
      final resources = tester.widget<OverviewEqualHeightWrap>(
        find
            .ancestor(of: cap, matching: find.byType(OverviewEqualHeightWrap))
            .first,
      );
      final tooltips = resources.children.cast<Tooltip>().toList();
      expect(tooltips.map((tooltip) => tooltip.message), [
        strings.startingSun,
        strings.previewStartingPlantFood,
        strings.overviewZombieMaxLevel,
      ]);
      final chips = tooltips.map((tooltip) => tooltip.child!).toList();
      final texts = ['200', '0', '7'];
      final rects = [
        for (final chip in chips) tester.getRect(find.byWidget(chip)),
      ];
      final foregroundLuminances = <double>[];
      for (var index = 0; index < chips.length; index++) {
        final text = find.descendant(
          of: find.byWidget(chips[index]),
          matching: find.text(texts[index]),
        );
        expect(text, findsOneWidget);
        expect(tester.widget<Text>(text).style?.fontSize, 14);
        expect(tester.widget<Text>(text).style?.fontWeight, FontWeight.bold);
        final foreground = tester.widget<Text>(text).style!.color!;
        foregroundLuminances.add(foreground.computeLuminance());
        final decoration =
            (chips[index] as Container).decoration! as BoxDecoration;
        final background = Color.alphaBlend(
          decoration.color!,
          Theme.of(tester.element(text)).colorScheme.surface,
        );
        final luminances = [
          foreground.computeLuminance(),
          background.computeLuminance(),
        ]..sort();
        expect(
          (luminances.last + .05) / (luminances.first + .05),
          greaterThan(4.5),
        );
        expect(rects[index].top, closeTo(rects.first.top, .1));
        expect(rects[index].height, closeTo(rects.first.height, .1));
        if (index > 0) {
          expect(rects[index].left, greaterThan(rects[index - 1].right));
        }
      }
      foregroundLuminances.sort();
      expect(
        foregroundLuminances.last - foregroundLuminances.first,
        lessThan(.05),
      );
      expect(
        find.descendant(of: cap, matching: find.byType(Icon)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: cap, matching: find.byType(AssetImageWidget)),
        findsNothing,
      );
      expect(find.text(strings.overviewZombieMaxLevel), findsNothing);
      expect(jsonEncode(level.toJson()), original);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('overview preserves omitted and imported cap values', (
    tester,
  ) async {
    final strings = lookupAppLocalizations(const Locale('en'));
    for (final data in <Map<String, dynamic>>[
      {},
      {'ZombieMaxLevel': -1},
      {'ZombieMaxLevel': 0},
      {'ZombieMaxLevel': 17},
      {'ZombieMaxLevel': 3.75},
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      final level = _level(data);
      final original = jsonEncode(level.toJson());
      await _pumpOverview(tester, level);
      final raw = data['ZombieMaxLevel'];
      final expected = raw == null || raw == -1
          ? strings.zombieMaxLevelUnlimited
          : raw.toString();
      expect(
        find.descendant(of: find.byKey(_capKey), matching: find.text(expected)),
        findsOneWidget,
      );
      expect(jsonEncode(level.toJson()), original);
      expect(tester.takeException(), isNull);
    }
  });

  for (final (language, brightness) in [
    ('zh', Brightness.light),
    ('en', Brightness.dark),
    ('ru', Brightness.dark),
  ]) {
    testWidgets(
      'unlimited cap stays readable at 320px and 2x text in $language',
      (tester) async {
        await _pumpOverview(
          tester,
          _level({'ZombieMaxLevel': -1}),
          language: language,
          width: 320,
          textScale: 2,
          brightness: brightness,
        );
        final strings = lookupAppLocalizations(Locale(language));
        final cap = find.byKey(_capKey);
        final tooltip = tester.widget<Tooltip>(
          find.ancestor(of: cap, matching: find.byType(Tooltip)).first,
        );
        expect(tooltip.message, strings.overviewZombieMaxLevel);
        expect(tooltip.message, isNot(contains('ZombieMaxLevel')));
        expect(strings.zombieMaxLevel, contains('(ZombieMaxLevel)'));
        await tester.ensureVisible(cap);
        await tester.pumpAndSettle();
        final text = find.descendant(
          of: cap,
          matching: find.text(strings.zombieMaxLevelUnlimited),
        );
        final icon = find.descendant(of: cap, matching: find.byType(Icon));
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: text, matching: find.byType(RichText)),
        );
        expect(paragraph.didExceedMaxLines, false);
        final capRect = tester.getRect(cap);
        final textRect = tester.getRect(text);
        expect(capRect.left, greaterThanOrEqualTo(0));
        expect(capRect.right, lessThanOrEqualTo(320));
        expect(textRect.right, lessThanOrEqualTo(capRect.right));
        expect(textRect.bottom, lessThanOrEqualTo(capRect.bottom));
        final color = tester.widget<Text>(text).style!.color!;
        expect(tester.widget<Icon>(icon).color, color);
        final decoration =
            tester.widget<Container>(cap).decoration! as BoxDecoration;
        final background = Color.alphaBlend(
          decoration.color!,
          Theme.of(tester.element(cap)).colorScheme.surface,
        );
        final luminances = [
          color.computeLuminance(),
          background.computeLuminance(),
        ]..sort();
        expect(
          (luminances.last + .05) / (luminances.first + .05),
          greaterThan(4.5),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
