import 'dart:convert';
import 'dart:io';

import 'package:c_editor/bundled_plugins/preview_img_cplugin/lib/src/preview/preview_sticker_catalog.dart';
import 'package:c_editor/data/asset_loader.dart';
import 'package:c_editor/data/dino_type_catalog.dart';
import 'package:c_editor/data/repository/fish_type_repository.dart';
import 'package:c_editor/data/repository/stage_repository.dart';
import 'package:c_editor/data/repository/tool_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _localeRoot = 'lib/bundled_plugins/preview_img_cplugin/assets/l10n';

Map<String, dynamic> _messages(String locale) =>
    jsonDecode(File('$_localeRoot/$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<PreviewSticker> stickers;
  late Set<String> images;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    stickers = await loadPreviewStickerCatalog();
    images = (await AssetManifest.loadFromAssetBundle(
      rootBundle,
    )).listAssets().where((path) => path.startsWith('assets/images/')).toSet();
  });

  test(
    'all combines tag order and preserves original per-tag catalog order',
    () {
      final actual = orderPreviewStickers(
        assetPaths: const [
          'assets/images/others/last.webp',
          'assets/images/zombies/a.webp',
          'assets/images/zombies/z.webp',
          'assets/images/plants/b.webp',
        ],
        orderedEntries: const [
          PreviewSticker(
            assetPath: 'assets/images/zombies/z.webp',
            tag: 'zombies',
          ),
          PreviewSticker(
            assetPath: 'assets/images/others/last.webp',
            tag: 'others',
          ),
          PreviewSticker(
            assetPath: 'assets/images/zombies/a.webp',
            tag: 'zombies',
          ),
          PreviewSticker(
            assetPath: 'assets/images/plants/b.webp',
            tag: 'plants',
          ),
        ],
      );
      expect(actual.map((entry) => entry.assetPath), [
        'assets/images/plants/b.webp',
        'assets/images/zombies/z.webp',
        'assets/images/zombies/a.webp',
        'assets/images/others/last.webp',
      ]);
      expect(kPreviewStickerTags.last, 'others');
      expect(kPreviewStickerTags.take(9), [
        'plants',
        'zombies',
        'griditems',
        'creatures',
        'tool_packets',
        'components',
        'npcs',
        'armors',
        'round_icons',
      ]);
    },
  );

  test(
    'uses GIFs before static alternatives and deduplicates shared icons',
    () {
      final actual = orderPreviewStickers(
        assetPaths: const [
          'assets/images/zombies/Animated.png',
          'assets/images/zombies/Animated.webp',
          'assets/images/zombies/Animated.gif',
        ],
        orderedEntries: const [
          PreviewSticker(
            assetPath: 'assets/images/zombies/animated.webp',
            tag: 'zombies',
            resourceNameKey: 'first_name',
          ),
          PreviewSticker(
            assetPath: 'assets/images/zombies/Animated.png',
            tag: 'zombies',
            resourceNameKey: 'second_name',
          ),
        ],
      );
      expect(actual, hasLength(1));
      expect(actual.single.assetPath, 'assets/images/zombies/Animated.gif');
      expect(actual.single.resourceNameKey, 'first_name');
    },
  );

  test('lunar vein stickers have variant names and keep picker order', () {
    const types = [
      'lunar_mine_vein',
      'lunar_mine_vein_hardened',
      'lunar_mine_vein_fragile',
      'lunar_mine_vein_fragile_plantfood',
      'lunar_mine_vein_radiation',
    ];
    final variants = stickers
        .where(
          (entry) => types.any(
            (type) => entry.assetPath == 'assets/images/griditems/$type.webp',
          ),
        )
        .toList();
    expect(
      variants.map((entry) => entry.resourceNameKey),
      types.map((type) => 'griditem_$type'),
    );
    for (final entry in variants) {
      expect(entry.tag, 'griditems');
      for (final locale in ['zh', 'en', 'ru']) {
        expect(
          ResourceNames.lookupWithLocale(locale, entry.resourceNameKey!),
          isNot(entry.resourceNameKey),
        );
      }
    }
  });

  test('zombie stickers follow Zombies, ZombossMechs, then Zombosses JSON', () {
    final expected = <String>[];
    final seen = <String>{};
    for (final catalog in ['Zombies', 'ZombossMechs', 'Zombosses']) {
      final entries =
          jsonDecode(File('assets/resources/$catalog.json').readAsStringSync())
              as List;
      for (final entry in entries.cast<Map>()) {
        final icon = entry['icon'] as String?;
        if (icon == null) continue;
        final path = 'assets/images/zombies/$icon';
        if (images.contains(path) && seen.add(path)) expected.add(path);
      }
    }
    final actual = stickers
        .where((entry) => entry.tag == 'zombies')
        .map((entry) => entry.assetPath)
        .toList();
    expect(actual.take(expected.length), expected);
    expect(actual.toSet(), hasLength(actual.length));
  });

  test('plant and grid item stickers retain their editor JSON order', () {
    for (final catalog in {
      'Plants': 'plants',
      'GridItems': 'griditems',
    }.entries) {
      final expected = <String>[];
      final seen = <String>{};
      final entries =
          jsonDecode(
                File('assets/resources/${catalog.key}.json').readAsStringSync(),
              )
              as List;
      for (final entry in entries.cast<Map>()) {
        final icon = entry['icon'] as String?;
        if (icon == null) continue;
        final path = 'assets/images/${catalog.value}/$icon';
        if (images.contains(path) && seen.add(path)) expected.add(path);
      }
      expect(
        stickers
            .where((entry) => entry.tag == catalog.value)
            .take(expected.length)
            .map((entry) => entry.assetPath),
        expected,
      );
    }
    final tunnelPickerSource = File(
      'lib/screens/editor/modules/tunnel_defend_module_screen.dart',
    ).readAsStringSync();
    final moduleImages = RegExp(
      r"static const _availableAssets = \[([\s\S]*?)\];",
    ).firstMatch(tunnelPickerSource)!.group(1)!;
    final expectedTunnels = RegExp(r"'(IMAGE_UI_MAUSOLEUM_TUNNEL_[A-Z0-9_]+)'")
        .allMatches(moduleImages)
        .map((match) => 'assets/images/tunnels/${match.group(1)}.webp');
    expect(
      stickers
          .where(
            (sticker) =>
                sticker.assetPath.contains('/IMAGE_UI_MAUSOLEUM_TUNNEL_'),
          )
          .map((sticker) => sticker.assetPath),
      expectedTunnels,
    );
  });

  test('creatures and tool packets follow their dedicated editor catalogs', () {
    String stem(String path) => path.replaceFirst(RegExp(r'\.[^/.]+$'), '');
    final creatures = stickers.where((sticker) => sticker.tag == 'creatures');
    expect(creatures.map((sticker) => stem(sticker.assetPath)), [
      for (final id in kDinoSpawnTypeIds) stem(dinoSpawnImageAsset(id)),
      for (final fish in FishTypeRepository().allFishes)
        if (FishInfo.hasEditorIcon(fish.alias)) stem(fish.iconAssetPath),
    ]);
    expect(
      creatures.first.resourceNameKey,
      'dinoType_${kDinoSpawnTypeIds.first}',
    );
    final tools = stickers.where((sticker) => sticker.tag == 'tool_packets');
    expect(tools.map((sticker) => sticker.resourceNameKey), [
      for (final tool in ToolRepository.toolCards)
        if (tool.icon != null) tool.id,
    ]);
    expect(tools.map((sticker) => stem(sticker.assetPath)), [
      for (final tool in ToolRepository.toolCards)
        if (tool.icon != null) stem('assets/images/tools/${tool.icon}'),
    ]);
    expect(
      stickers
          .where((sticker) => sticker.tag == 'griditems')
          .any(
            (sticker) =>
                sticker.assetPath.startsWith('assets/images/tools/') ||
                sticker.assetPath.startsWith('assets/images/dinos/') ||
                sticker.assetPath.startsWith('assets/images/fishes/'),
          ),
      isFalse,
    );
  });

  test('jamNone is a localized map-and-music sticker', () {
    final jamNone = stickers.singleWhere(
      (sticker) => sticker.assetPath == 'assets/images/others/jamNone.webp',
    );
    expect(jamNone.tag, 'round_icons');
    expect(jamNone.labelKey, 'previewStickerNameJamNone');
    expect(jamNone.searchTerms, containsAll(['jamNone', 'LevelJam', 'None']));
    expect(_messages('en')['previewStickerNameJamNone'], 'Level Jam — None');
    expect(_messages('zh')['previewStickerNameJamNone'], '魔音音乐切换（默认/无）');
    expect(_messages('ru')['previewStickerNameJamNone'], 'Level Jam — нет');
  });

  test('autumn stickers keep distinct early and late localized names', () {
    const autumnIcons = {
      'Stage_AutumnEarly': 'customStagePreset_autumnEarly',
      'Stage_AutumnLate': 'stage_AutumnLateStage',
    };
    for (final entry in autumnIcons.entries) {
      final path = 'assets/images/round_icons/${entry.key}.webp';
      final sticker = stickers.singleWhere((item) => item.assetPath == path);
      expect(sticker.tag, 'round_icons');
      expect(sticker.resourceNameKey, entry.value);
      for (final locale in ['zh', 'en', 'ru']) {
        expect(
          ResourceNames.lookupWithLocale(locale, entry.value),
          isNot(entry.value),
        );
      }
    }
    expect(
      stickers.any((item) => item.assetPath.endsWith('/Stage_Autumn.webp')),
      isFalse,
    );
  });

  test('Roman Glory uses its renamed localized map sticker', () {
    final roman = stickers.singleWhere(
      (entry) =>
          entry.assetPath == 'assets/images/round_icons/Stage_Roman.webp',
    );
    expect(roman.tag, 'round_icons');
    expect(roman.resourceNameKey, 'stage_UnchartedRomaStage');
    expect(images, contains(roman.assetPath));
    expect(
      stickers.any((entry) => entry.assetPath.endsWith('/Suffix_Roman.webp')),
      isFalse,
    );
  });

  test('Expedition Gate retains its named GIF and original stage order', () {
    const path = 'assets/images/round_icons/Stage_SouDaChe.gif';
    expect(images, contains(path));
    final stage = StageRepository.allItems.singleWhere(
      (entry) => entry.alias == 'SouDaCheStage',
    );
    expect(stage.iconName, 'Stage_SouDaChe.gif');
    final sticker = stickers.singleWhere((entry) => entry.assetPath == path);
    expect(sticker.resourceNameKey, 'stage_SouDaCheStage');
    expect(sticker.searchTerms, contains('SouDaCheStage'));
    final roundIcons = stickers
        .where((entry) => entry.tag == 'round_icons')
        .map((entry) => entry.assetPath)
        .toList();
    expect(
      roundIcons.indexOf('assets/images/round_icons/Stage_DaveCup.webp'),
      lessThan(roundIcons.indexOf(path)),
    );
    expect(
      roundIcons.indexOf(path),
      lessThan(
        roundIcons.indexOf('assets/images/round_icons/Stage_Twister.webp'),
      ),
    );
  });

  test(
    'Spacetime Energy stickers follow module order before loose resources',
    () {
      const types = ['wormhole', 'portal', 'blackhole'];
      final others = stickers.where((entry) => entry.tag == 'others').toList();
      final paths = others.map((entry) => entry.assetPath).toList();
      final timePaths = [
        for (final type in types) 'assets/images/others/timeenergy_$type.webp',
      ];
      expect(images, containsAll(timePaths));
      final first = paths.indexOf(timePaths.first);
      expect(first, greaterThan(-1));
      expect(paths.sublist(first, first + 3), timePaths);
      expect(
        paths.indexOf('assets/images/others/oaktrain_triple.webp'),
        lessThan(first),
      );
      expect(
        first + 2,
        lessThan(paths.indexOf('assets/images/others/sun_large.webp')),
      );
      expect(
        first + 2,
        lessThan(paths.indexOf('assets/images/others/unknown.webp')),
      );
      for (final entry in others.where(
        (entry) => timePaths.contains(entry.assetPath),
      )) {
        expect(entry.nameResolver, isNotNull);
        expect(entry.searchTerms, contains('TimeEnergy'));
      }
    },
  );

  test('pool music stickers use the new suffix icons and localized names', () {
    for (final expected in const [
      (suffix: 'Pool', zh: '泳池白天', en: 'Pool (Day)'),
      (suffix: 'Fog', zh: '泳池夜晚', en: 'Pool (Night)'),
    ]) {
      final path = 'assets/images/round_icons/Suffix_${expected.suffix}.webp';
      final sticker = stickers.singleWhere((entry) => entry.assetPath == path);
      expect(sticker.tag, 'round_icons');
      expect(sticker.resourceNameKey, 'musicSuffix_${expected.suffix}');
      expect(sticker.searchTerms, contains(expected.suffix));
      expect(images, contains(path));
      expect(
        ResourceNames.lookupWithLocale('zh', sticker.resourceNameKey!),
        expected.zh,
      );
      expect(
        ResourceNames.lookupWithLocale('en', sticker.resourceNameKey!),
        expected.en,
      );
      expect(
        ResourceNames.lookupWithLocale('ru', sticker.resourceNameKey!),
        isNot(sticker.resourceNameKey),
      );
    }
  });

  test('mode and NPC icons use dedicated tags and three-language names', () {
    final roundIcons = stickers
        .where((sticker) => sticker.tag == 'round_icons')
        .map((sticker) => sticker.assetPath)
        .toList();
    expect(
      roundIcons.indexOf('assets/images/round_icons/Mode_MemoryLaneS34.webp'),
      roundIcons.indexOf('assets/images/round_icons/Mode_MemoryLaneS33.webp') +
          1,
    );
    const season34Name = 'previewStickerNameModeMemoryLaneS34';
    expect(_messages('zh')[season34Name], '回忆之旅 - 第34赛季');
    expect(_messages('en')[season34Name], 'Memory Lane - Season 34');
    expect(
      _messages('ru')[season34Name],
      'Путешествие по воспоминаниям — сезон 34',
    );
    for (final entry in kPreviewModeStickerLabels.entries) {
      final path = 'assets/images/round_icons/${entry.key}.webp';
      final sticker = stickers.singleWhere((item) => item.assetPath == path);
      expect(sticker.tag, 'round_icons', reason: path);
      expect(sticker.labelKey, entry.value, reason: path);
      expect(sticker.searchTerms, contains(entry.key), reason: path);
      for (final locale in ['en', 'zh', 'ru']) {
        expect(_messages(locale)[entry.value], isNotEmpty, reason: path);
      }
    }
    for (final entry in kPreviewNpcStickerLabels.entries) {
      final path = 'assets/images/npcs/${entry.key}.webp';
      final sticker = stickers.singleWhere((item) => item.assetPath == path);
      expect(sticker.tag, 'npcs', reason: path);
      expect(sticker.labelKey, entry.value, reason: path);
      expect(sticker.searchTerms, contains(entry.key), reason: path);
      for (final locale in ['en', 'zh', 'ru']) {
        expect(_messages(locale)[entry.value], isNotEmpty, reason: path);
      }
    }
  });

  test('armor stickers use their own category and shared data names', () {
    expect(_messages('zh')['previewStickerTagArmors'], '僵尸防具');
    expect(_messages('en')['previewStickerTagArmors'], 'Zombie armors');
    expect(_messages('ru')['previewStickerTagArmors'], isNotEmpty);
    final armorStickers = stickers.where((entry) => entry.tag == 'armors');
    String stem(String path) => path.replaceFirst(RegExp(r'\.[^/.]+$'), '');
    expect(
      armorStickers.map((entry) => stem(entry.assetPath)),
      unorderedEquals(
        images
            .where((path) => path.startsWith('assets/images/armors/'))
            .map(stem)
            .toSet(),
      ),
    );
    for (final (image, key) in const [
      ('Pogo', 'armor_Pogo'),
      ('CosmicEnergyShield', 'armor_CosmicEnergyShield'),
      ('ZCorpConeDefault', 'armor_ZCorpConeDefault'),
      ('CamelSignHeadDefault', 'armor_CamelSignHeadDefault'),
    ]) {
      final sticker = armorStickers.singleWhere(
        (entry) => entry.assetPath == 'assets/images/armors/$image.webp',
      );
      expect(sticker.resourceNameKey, key);
    }
  });

  test(
    'armor stickers follow the first wearer in the zombie catalog',
    () async {
      final zombies =
          jsonDecode(await loadJsonString('assets/resources/Zombies.json'))
              as List;
      final zombieOrder = {
        for (final (index, zombie) in zombies.indexed) zombie['id']: index,
      };
      final wearers = {
        'Cone': 'mummy_armor1',
        'CamelSignBlankDefault': 'camel_segment',
        'Stick': 'treasureyeti_egypt',
        'Crown': 'dark_armor3',
        'Shell': 'beach_shell',
        'KongfuMarshalHelmet': 'kongfu_basic_armor3',
        'Eggshell': 'dino_eggshell',
        'Newspaper': 'modern_newspaper',
        'MiningTool': 'modern_miner',
        'Box': 'Neuropathy',
        'Ladder': 'ladder',
        'Sled': 'sled_armor_punk',
        'Pogo': 'pogo',
        'ScreenDoor': 'ScreenDoor',
        'Gliding': 'renai_gliding',
        'ShovelRomeo': 'renai_romeo',
        'Meteorite': 'moon_armor3',
        'CosmicEnergyShield': 'moon_ship5000',
        'FairyTaleArmedGargantuarArmor': 'fairy_tale_armed_gargantuar',
        'ZCorpConeDefault': 'zcorp_armor1',
        'StickJourneyToTheWest': 'journey_to_the_west_miner',
        'GladiatorShield': 'gladiator_zombie',
        'MiningToolUncharted': 'uncharted_miner',
        'GoalkeeperGlove': 'Goalkeeper_Zombie',
        'GiftBox': 'giftbox',
        'NutCrackerArm': 'nutcracker',
      };
      final expected = wearers.keys.toList()
        ..sort(
          (a, b) =>
              zombieOrder[wearers[a]]!.compareTo(zombieOrder[wearers[b]]!),
        );
      final selectedPaths = expected.map(
        (name) => 'assets/images/armors/$name.webp',
      );
      expect(
        stickers
            .where((sticker) => selectedPaths.contains(sticker.assetPath))
            .map((sticker) => sticker.assetPath),
        selectedPaths,
      );
    },
  );

  test('lawn components keep their module labels and internal ordering', () {
    final components = stickers
        .where((sticker) => sticker.tag == 'components')
        .toList();
    expect(components.take(11).map((sticker) => sticker.labelKey), [
      'previewStickerNameRails',
      'previewStickerNameRailcart',
      'previewStickerNamePiratePlanks',
      'previewStickerNameKongfuTracks',
      'previewStickerNameKongfuCartLeft',
      'previewStickerNameKongfuCartMiddle',
      'previewStickerNameKongfuCartRight',
      'previewStickerNameGulliverLeft',
      'previewStickerNameGulliverRight',
      'previewStickerNameExpeditionRoad',
      'previewStickerNameExpeditionRoadBlocked',
    ]);
    expect(
      stickers
          .where(
            (sticker) => sticker.assetPath.startsWith('assets/images/tunnels/'),
          )
          .every((sticker) => sticker.tag == 'components'),
      isTrue,
    );
    final iceRoad = components.singleWhere(
      (sticker) => sticker.assetPath == 'assets/images/tunnels/IceRoad.webp',
    );
    expect(iceRoad.nameResolver, isNotNull);
    expect(
      components
          .where((sticker) => sticker.assetPath.contains('MAUSOLEUM'))
          .every((sticker) => sticker.searchTerms.isNotEmpty),
      isTrue,
    );
    expect(
      stickers
          .firstWhere(
            (sticker) =>
                sticker.searchTerms.contains('cosmoss') &&
                sticker.assetPath.startsWith('assets/images/griditems/'),
          )
          .tag,
      'griditems',
    );
  });

  test(
    'the complete catalog is grouped, unique and names every packaged image',
    () {
      expect(stickers, isNotEmpty);
      final expectedImageStems = images
          .where(
            (path) => RegExp(
              r'\.(gif|webp|png|jpe?g)$',
              caseSensitive: false,
            ).hasMatch(path),
          )
          .map(
            (path) => path.replaceFirst(RegExp(r'\.[^/.]+$'), '').toLowerCase(),
          )
          .toSet();
      expect(stickers, hasLength(expectedImageStems.length));
      expect(
        stickers.map((entry) => entry.assetPath).toSet(),
        hasLength(stickers.length),
      );
      var previousRank = -1;
      for (final sticker in stickers) {
        final rank = kPreviewStickerTags.indexOf(sticker.tag);
        expect(
          rank,
          greaterThanOrEqualTo(previousRank),
          reason: sticker.assetPath,
        );
        previousRank = rank;
        final resourceIsNamed =
            sticker.resourceNameKey != null &&
            ['en', 'zh', 'ru'].every(
              (locale) =>
                  ResourceNames.lookupWithLocale(
                    locale,
                    sticker.resourceNameKey!,
                  ) !=
                  sticker.resourceNameKey,
            );
        expect(
          resourceIsNamed ||
              sticker.labelKey != null ||
              sticker.nameResolver != null,
          isTrue,
          reason: 'Missing a real localized name for ${sticker.assetPath}',
        );
        if (sticker.labelKey != null) {
          for (final locale in ['en', 'zh', 'ru']) {
            expect(
              _messages(locale)[sticker.labelKey],
              isNotEmpty,
              reason: sticker.assetPath,
            );
          }
        }
      }
    },
  );

  for (final locale in ['en', 'zh', 'ru']) {
    testWidgets('every $locale hint is localized, never a raw filename', (
      tester,
    ) async {
      final messages = _messages(locale);
      late BuildContext appContext;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              appContext = context;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      String translate(String key, [String? fallback]) =>
          messages[key] as String? ?? fallback ?? key;
      for (final sticker in stickers) {
        final name = sticker.localizedName(appContext, translate);
        expect(name, isNotEmpty, reason: sticker.assetPath);
        expect(
          name,
          isNot(messages['previewStickerUnnamed']),
          reason: sticker.assetPath,
        );
        expect(
          name,
          isNot(sticker.assetPath.split('/').last),
          reason: sticker.assetPath,
        );
        expect(name, isNot(sticker.labelKey), reason: sticker.assetPath);
        expect(name, isNot(sticker.resourceNameKey), reason: sticker.assetPath);
      }
      expect(
        stickers
            .firstWhere((entry) => entry.assetPath.endsWith('/sun_large.webp'))
            .localizedName(appContext, translate),
        {'zh': '阳光', 'en': 'Sun', 'ru': 'Солнце'}[locale],
      );
      final unknown = stickers.firstWhere(
        (entry) => entry.assetPath == 'assets/images/others/unknown.webp',
      );
      expect(unknown.labelKey, 'previewStickerNameUnknown');
      expect(
        unknown.localizedName(appContext, translate),
        {'zh': '未知', 'en': 'Unknown', 'ru': 'Неизвестно'}[locale],
      );
      expect(
        messages['previewGenUnknownBanner'],
        {
          'zh': '时空主界面',
          'en': 'Spacetime Main Menu',
          'ru': 'Главное меню пространства-времени',
        }[locale],
      );
      final l10n = AppLocalizations.of(appContext)!;
      final sharedCone = stickers.singleWhere(
        (entry) => entry.assetPath == 'assets/images/armors/Cone.webp',
      );
      final coneNames = sharedCone
          .localizedName(appContext, translate)
          .split(' / ');
      expect(
        coneNames,
        containsAll({
          ResourceNames.lookupWithLocale(locale, 'armor_Cone'),
          ResourceNames.lookupWithLocale(locale, 'armor_BasicCone'),
        }),
      );
      expect(coneNames, hasLength(coneNames.toSet().length));
      for (final expected in {
        'wormhole': l10n.timeEnergyTriggerWormhole,
        'portal': l10n.timeEnergyTriggerPortal,
        'blackhole': l10n.timeEnergyTriggerBlackhole,
      }.entries) {
        final sticker = stickers.singleWhere(
          (entry) =>
              entry.assetPath ==
              'assets/images/others/timeenergy_${expected.key}.webp',
        );
        expect(sticker.localizedName(appContext, translate), expected.value);
      }
      final expedition = stickers.singleWhere(
        (entry) =>
            entry.assetPath == 'assets/images/round_icons/Stage_SouDaChe.gif',
      );
      expect(
        expedition.localizedName(appContext, translate),
        ResourceNames.lookupWithLocale(locale, 'stage_SouDaCheStage'),
      );
    });
  }
}
