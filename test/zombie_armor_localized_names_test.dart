import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/data/zombie_armor_catalog.dart';
import 'package:c_editor/screens/editor/others/zombie_armor_settings.dart';
import 'package:c_editor/widgets/asset_image.dart';
import 'package:c_editor/widgets/custom_stage_editor_widgets.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _catalogPath = 'assets/reference/ArmorTypes.json';
const _layerIndexPath = 'assets/resources/ZombiePopAnimLayers.json';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<ZombieArmorOption> options;
  late String catalog;
  late String layerIndex;

  setUpAll(() async {
    await ResourceNames.ensureLoaded();
    catalog = await rootBundle.loadString(_catalogPath);
    layerIndex = await rootBundle.loadString(_layerIndexPath);
    options = await ZombieArmorOption.loadGameOptions(rootBundle);
  });

  test('every built-in armor has an icon in the asset manifest', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets().toSet();
    const variantIcons = {
      'CamelSignBlankDefault',
      'CamelSignHeadDefault',
      'CamelSignMiddleDefault',
      'CamelSignTailDefault',
      'ShoulderArmorDefault',
      'VeteranNewspaperDefault',
      'ZCorpBucketDefault',
      'ZCorpConeDefault',
    };
    expect(options, isNotEmpty);
    expect(options.map((option) => option.alias), containsAll(variantIcons));
    for (final option in options) {
      expect(
        assets,
        contains('assets/images/armors/${option.icon}.webp'),
        reason: option.alias,
      );
      if (variantIcons.contains(option.alias)) {
        expect(option.icon, option.alias);
      }
    }
  });

  test('legacy equipment resolves to dedicated armor assets', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets().toSet();
    const cases = [
      ('box', null, null, 'Box'),
      ('miningtool', 'modern_miner', null, 'MiningTool'),
      (
        'miningtool',
        null,
        'POPANIM_ZOMBIE_ZOMBIE_MODERN_MINER_UNCHARED',
        'MiningToolUncharted',
      ),
      ('shovel', null, null, 'Shovel'),
      ('shovel', 'renai_romeo', null, 'ShovelRomeo'),
      ('stick', null, null, 'Stick'),
      (
        'stick',
        null,
        'POPANIM_ZOMBIE_ZOMBIE_JOURNEY_TO_THE_WEST_MINER',
        'StickJourneyToTheWest',
      ),
    ];
    for (final (helm, typeName, animation, icon) in cases) {
      final appearance = ZombieArmorOption.legacyHelmetAppearance(
        helm,
        zombieTypeName: typeName,
        animation: animation,
      );
      final path = 'assets/images/armors/$icon.webp';
      expect(appearance?.icon, icon);
      expect(assets, contains(path));
    }
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('names all bundled armor in $locale', (tester) async {
      const key = ValueKey('armor-name-context');
      await tester.pumpWidget(_app(locale, const SizedBox(key: key)));
      final context = tester.element(find.byKey(key));

      expect(options, isNotEmpty);
      for (final option in options) {
        expect(
          option.displayName(context),
          isNot(anyOf(isEmpty, option.alias)),
          reason: '${option.rtid} in $locale',
        );
      }

      if (locale.languageCode == 'zh') {
        final names = {
          for (final option in options)
            option.alias: option.displayName(context),
        };
        expect(names['NutCrackerArm'], '胡桃夹子手臂');
        expect(names['NutCrackerBody'], '胡桃夹子躯干');
        expect(names['NutCrackerWindUpKey'], '胡桃夹子发条');
      }
      if (locale.languageCode == 'en') {
        final dagger = options.singleWhere(
          (option) => option.alias == 'QinJingkeDagger',
        );
        expect(dagger.displayName(context), "Assassin's dagger");
      }
    });

    testWidgets('names imported generic armor in $locale', (tester) async {
      const key = ValueKey('armor-name-context');
      await tester.pumpWidget(_app(locale, const SizedBox(key: key)));
      final context = tester.element(find.byKey(key));
      const namesByLocale = {
        'zh': ['头盔', '镐子', '未注明防具'],
        'en': ['Helmet', 'Pickaxe', 'Unspecified armor'],
        'ru': ['Шлем', 'Железная кирка', 'Неуказанная броня'],
      };
      const types = ['Helmet', 'MiningTool', 'Unknown'];
      final imported = ZombieArmorOption.levelOptions(
        PvzLevelFile(
          objects: [
            for (final type in types)
              PvzObject(
                aliases: ['Imported_$type'],
                objClass: 'ArmorPropertySheet',
                objData: {'ArmorType': type, 'BaseHealth': 150},
              ),
          ],
        ),
      );

      expect(
        imported.map((option) => option.displayName(context)),
        namesByLocale[locale.languageCode],
      );
    });
  }

  testWidgets('uses an unknown local armor alias as its title', (tester) async {
    const key = ValueKey('armor-name-context');
    await tester.pumpWidget(_app(const Locale('zh'), const SizedBox(key: key)));
    final context = tester.element(find.byKey(key));
    final armor = PvzObject(
      aliases: ['ImportedShield'],
      objClass: 'ArmorPropertySheet',
      objData: {'ArmorType': 'Unrecognized', 'BaseHealth': 150},
    );
    final option = ZombieArmorOption.levelOptions(
      PvzLevelFile(objects: [armor]),
    ).single;

    expect(option.displayName(context), 'ImportedShield');
  });

  testWidgets(
    'clears helmet focus on mouse selection and keeps keyboard focus',
    (tester) async {
      final focusManager = FocusManager.instance;
      final previousStrategy = focusManager.highlightStrategy;
      focusManager.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => focusManager.highlightStrategy = previousStrategy);
      final props = PvzObject(
        objClass: 'ZombiePropertySheet',
        objData: {'Helm': 'bucket', 'HelmHitpoints': 1100},
      );
      await _mountArmorSettings(
        tester,
        catalog: catalog,
        level: PvzLevelFile(objects: [props]),
        props: props,
        onChanged: () {},
      );

      final helmetField = find.byKey(const ValueKey('zombie-armor-helmet'));
      final dropdown = find.descendant(
        of: helmetField,
        matching: find.byWidgetPredicate(
          (widget) => widget is DropdownButton<Object>,
        ),
      );
      final decorator = find.descendant(
        of: helmetField,
        matching: find.byType(InputDecorator),
      );
      final focusNode = tester
          .widget<DropdownButton<Object>>(dropdown)
          .focusNode!;
      for (var selection = 0; selection < 2; selection++) {
        await tester.tap(dropdown, kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();
        await tester.tap(find.text('无头盔').last, kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();
        expect(props.objData.containsKey('Helm'), isFalse);
        expect(focusNode.hasPrimaryFocus, isFalse);
        expect(tester.widget<InputDecorator>(decorator).isFocused, isFalse);
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusNode.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(props.objData['Helm'], 'cone');
      expect(_helmetIcon('Cone').hitTestable(), findsOneWidget);
      expect(focusNode.hasPrimaryFocus, isTrue);
      expect(tester.widget<InputDecorator>(decorator).isFocused, isTrue);
    },
  );

  for (final (original, selected) in const [
    (null, '无头盔'),
    ('none', '无头盔'),
    ('cone', '路障'),
    ('bucket', '铁桶'),
  ]) {
    testWidgets('shows only the standard helmet choices for $original', (
      tester,
    ) async {
      final originalData = {
        'Hitpoints': 175,
        'Helm': ?original,
        if (original == 'cone' || original == 'bucket') 'HelmHitpoints': 250,
      };
      final props = PvzObject(
        objClass: 'ZombiePropertySheet',
        objData: {...originalData},
      );
      await _mountArmorSettings(
        tester,
        catalog: catalog,
        level: PvzLevelFile(objects: [props]),
        props: props,
        onChanged: () {},
      );

      expect(find.text(selected).hitTestable(), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('zombie-armor-helmet')));
      await tester.pumpAndSettle();
      _expectHelmetMenuOrder(tester, ['无头盔', '路障', '铁桶']);
      expect(props.objData, originalData);
    });
  }

  testWidgets('uses the configured damage stage count for a stock helmet', (
    tester,
  ) async {
    for (final stages in [1, null]) {
      final props = PvzObject(
        objClass: 'ZombiePropertySheet',
        objData: {
          'Helm': 'cone',
          'HelmHitpoints': 370,
          'HelmDamageLayerIndices': ?stages,
        },
      );
      await _mountArmorSettings(
        tester,
        catalog: catalog,
        level: PvzLevelFile(objects: [props]),
        props: props,
        zombieAnimation: 'POPANIM_ZOMBIE_UNIVERSE_UNCHARTED_BASIC_ARMOR1',
        zombieAnimationRig: 'ZombieAnimRig_Tutorial',
        layerIndex: layerIndex,
        onChanged: () {},
      );

      final damageWarning = find.widgetWithText(
        EditorWarningBanner,
        '缺少受损外观图层',
      );
      if (stages == 1) {
        expect(find.byType(EditorWarningBanner), findsNothing);
      } else {
        expect(damageWarning, findsOneWidget);
        for (final layer in [
          'zombie_armor_cone_damage_01',
          'zombie_armor_cone_damage_02',
        ]) {
          expect(
            find.descendant(of: damageWarning, matching: find.text(layer)),
            findsOneWidget,
          );
        }
      }
    }
  });

  testWidgets('edits helmet health inline and rejects invalid values', (
    tester,
  ) async {
    final props = PvzObject(
      objClass: 'ZombiePropertySheet',
      objData: {'Helm': 'bucket', 'HelmHitpoints': 1100, 'Hitpoints': 175},
    );
    await _mountArmorSettings(
      tester,
      catalog: catalog,
      level: PvzLevelFile(objects: [props]),
      props: props,
      onChanged: () {},
    );

    final health = find.byKey(const ValueKey('zombie-armor-helmet-health'));
    expect(
      find.descendant(of: health, matching: find.byType(EditableText)),
      findsOneWidget,
    );
    await tester.enterText(health, '162.5');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(props.objData, {
      'Helm': 'bucket',
      'HelmHitpoints': 162.5,
      'Hitpoints': 175,
    });

    await tester.enterText(health, '-5');
    await tester.pumpAndSettle();
    expect(find.text('请输入大于或等于0的有效数值。'), findsOneWidget);
    expect(props.objData['HelmHitpoints'], 162.5);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('localizes the original Marshal helmet and restores its data', (
    tester,
  ) async {
    final props = PvzObject(
      objClass: 'ZombiePropertySheet',
      objData: {'Helm': 'helmet', 'HelmHitpoints': 162.5, 'Hitpoints': 175},
    );
    await _mountArmorSettings(
      tester,
      catalog: '{"objects":[]}',
      level: PvzLevelFile(objects: [props]),
      props: props,
      zombieType: ZombieTypeData(typeName: 'kongfu_basic_armor3'),
      onChanged: () {},
    );

    final helmet = find.byKey(const ValueKey('zombie-armor-helmet'));
    final health = find.byKey(const ValueKey('zombie-armor-helmet-health'));
    final marshal = find.text('功夫元帅帽');
    expect(marshal.hitTestable(), findsOneWidget);
    expect(_helmetIcon('KongfuMarshalHelmet').hitTestable(), findsOneWidget);
    expect(find.text('保留原配置'), findsNothing);
    expect(find.text('helmet'), findsNothing);
    expect(tester.widget<TextField>(health).controller!.text, '162.5');

    await tester.tap(helmet);
    await tester.pumpAndSettle();
    _expectHelmetMenuOrder(tester, ['无头盔', '路障', '铁桶', '功夫元帅帽']);
    await tester.tap(find.text('铁桶').last);
    await tester.pumpAndSettle();
    expect(props.objData['Helm'], 'bucket');
    expect(_helmetIcon('Bucket').hitTestable(), findsOneWidget);
    expect(marshal.hitTestable(), findsNothing);

    await tester.tap(helmet);
    await tester.pumpAndSettle();
    await tester.tap(marshal.last);
    await tester.pumpAndSettle();
    expect(marshal.hitTestable(), findsOneWidget);
    expect(_helmetIcon('KongfuMarshalHelmet').hitTestable(), findsOneWidget);
    expect(tester.widget<TextField>(health).controller!.text, '162.5');
    expect(props.objData, {
      'Helm': 'helmet',
      'HelmHitpoints': 162.5,
      'Hitpoints': 175,
    });
  });

  for (final (animation, helm, name, icon) in const [
    ('POPANIM_ZOMBIE_ZOMBIE_DINO_EGGSHELL', 'helmet', '蛋壳', 'Eggshell'),
    ('POPANIM_ZOMBIE_ZOMBIE_ROMAN_BASIC', 'crown', '百夫长头盔', 'RomanHelmet'),
    ('POPANIM_ZOMBIE_ZOMBIE_DINO_BASIC', 'crown', '头骨', 'Skull'),
  ]) {
    testWidgets('names the $helm used by $animation', (tester) async {
      final props = PvzObject(
        objClass: 'ZombiePropertySheet',
        objData: {'Helm': helm, 'HelmHitpoints': 200},
      );
      await _mountArmorSettings(
        tester,
        catalog: catalog,
        level: PvzLevelFile(objects: [props]),
        props: props,
        zombieType: ZombieTypeData(typeName: 'custom_zombie'),
        zombieAnimation: animation,
        onChanged: () {},
      );

      expect(find.text(name).hitTestable(), findsOneWidget);
      expect(_helmetIcon(icon).hitTestable(), findsOneWidget);
      expect(props.objData['Helm'], helm);
    });
  }

  testWidgets('preserves an unknown helmet type with its raw code visible', (
    tester,
  ) async {
    final props = PvzObject(
      objClass: 'ZombiePropertySheet',
      objData: {'Helm': 'legacy_helmet', 'HelmHitpoints': 25.5},
    );
    await _mountArmorSettings(
      tester,
      catalog: catalog,
      level: PvzLevelFile(objects: [props]),
      props: props,
      onChanged: () {},
    );

    expect(find.text('保留原配置').hitTestable(), findsOneWidget);
    expect(find.text('legacy_helmet'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('zombie-armor-helmet')));
    await tester.pumpAndSettle();
    _expectHelmetMenuOrder(tester, ['无头盔', '路障', '铁桶', '保留原配置']);
    expect(props.objData, {'Helm': 'legacy_helmet', 'HelmHitpoints': 25.5});
  });

  testWidgets('drags armor attachments while preserving repeated references', (
    tester,
  ) async {
    const arm = 'RTID(NutCrackerArm@ArmorTypes)';
    const cone = 'RTID(ConeDefault@ArmorTypes)';
    const malformed = 37;
    final props = PvzObject(
      objClass: 'ZombiePropertySheet',
      objData: {
        'ZombieArmorProps': [arm, malformed, cone, arm],
      },
    );
    var changes = 0;
    await _mountArmorSettings(
      tester,
      catalog: catalog,
      level: PvzLevelFile(objects: [props]),
      props: props,
      onChanged: () => changes++,
    );
    await _dragRowToTop(
      tester,
      handle: find.byKey(const ValueKey('zombie-armor-drag-3')),
      row: find.byKey(const ValueKey('zombie-armor-item-3')),
      firstRow: find.byKey(const ValueKey('zombie-armor-item-0')),
    );

    expect(props.objData['ZombieArmorProps'], [arm, arm, malformed, cone]);
    expect(changes, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('searches by localized name and alias and saves the RTID', (
    tester,
  ) async {
    final props = PvzObject(objClass: 'ZombiePropertySheet', objData: {});
    const armRtid = 'RTID(NutCrackerArm@ArmorTypes)';
    await _mountArmorSettings(
      tester,
      catalog: catalog,
      level: PvzLevelFile(objects: [props]),
      props: props,
      onChanged: () {},
    );
    await tester.tap(find.byKey(const ValueKey('zombie-armor-add')));
    await tester.pumpAndSettle();

    final search = find.byKey(const ValueKey('zombie-armor-search'));
    final match = find.byKey(const ValueKey('zombie-armor-option-$armRtid'));
    for (final query in ['胡桃夹子手臂', 'NutCrackerArm']) {
      await tester.enterText(search, query);
      await tester.pumpAndSettle();
      expect(match, findsOneWidget);
      expect(
        find.descendant(of: match, matching: find.text('胡桃夹子手臂')),
        findsOneWidget,
      );
    }
    expect(find.textContaining('游戏防具'), findsNothing);
    expect(
      find.descendant(of: match, matching: find.byType(IconButton)),
      findsNothing,
    );

    await tester.tap(match);
    await tester.pumpAndSettle();
    expect(props.objData['ZombieArmorProps'], [armRtid]);
    expect(find.text('胡桃夹子手臂'), findsOneWidget);
    expect(find.byKey(const ValueKey('zombie-armor-menu-0')), findsNothing);
    final remove = find.byKey(const ValueKey('zombie-armor-delete-0'));
    expect(
      tester
          .widget<Icon>(
            find.descendant(of: remove, matching: find.byType(Icon)),
          )
          .icon,
      Icons.delete_outline,
    );
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(props.objData['ZombieArmorProps'], isEmpty);
  });

  testWidgets('badges custom armor and shows compact picker health', (
    tester,
  ) async {
    const localRtid = 'RTID(SharedTest_ConeDefault@CurrentLevel)';
    const builtInRtid = 'RTID(ConeDefault@ArmorTypes)';
    final armor = PvzObject(
      aliases: ['SharedTest_ConeDefault'],
      objClass: 'ArmorPropertySheet',
      objData: {'ArmorType': 'Cone', 'BaseHealth': 100},
    );
    final props = PvzObject(
      objClass: 'ZombiePropertySheet',
      objData: {
        'ZombieArmorProps': [localRtid],
      },
    );
    await _mountArmorSettings(
      tester,
      catalog: catalog,
      level: PvzLevelFile(objects: [armor, props]),
      props: props,
      onChanged: () {},
    );

    void expectCustomTitle(Finder row) {
      final badge = find.descendant(
        of: row,
        matching: find.byType(CustomResourceBadge),
      );
      final name = find.descendant(of: row, matching: find.text('路障'));
      expect(
        tester.widget<CustomResourceBadge>(badge).color,
        const Color(0xffffc107),
      );
      expect(
        tester.getTopRight(badge).dx,
        lessThan(tester.getTopLeft(name).dx),
      );
    }

    expectCustomTitle(find.byKey(const ValueKey('zombie-armor-item-0')));
    await tester.tap(find.byKey(const ValueKey('zombie-armor-add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('zombie-armor-search')),
      'ConeDefault',
    );
    await tester.pumpAndSettle();

    final local = find.byKey(const ValueKey('zombie-armor-option-$localRtid'));
    final builtIn = find.byKey(
      const ValueKey('zombie-armor-option-$builtInRtid'),
    );
    expectCustomTitle(local);
    expect(
      find.descendant(of: builtIn, matching: find.byType(CustomResourceBadge)),
      findsNothing,
    );
    for (final row in [local, builtIn]) {
      final details = tester.widget<ListTile>(row).subtitle! as Text;
      expect(details.data, contains('基础血量'));
      expect(details.data, isNot(contains('(BaseHealth)')));
    }
  });

  testWidgets('warns about the effect on renamed cosmic energy shields', (
    tester,
  ) async {
    const shieldAlias = 'RenamedArmor';
    const warning =
        '宇宙能量盾作为附加防具直接添加时，可以正常承受伤害，但不会显示护盾特效。'
        '该特效需由机械战斗巡洋舰5000型的赋盾动作触发。';
    final shield = PvzObject(
      aliases: [shieldAlias],
      objClass: 'ZombieEnergyShieldArmorProps',
      objData: {
        'ArmorType': 'CosmicEnergyShield',
        'ClassName': 'ZombieEnergyShieldArmor',
        'BaseHealth': 1000,
        'ArmorLayers': [],
      },
    );
    final ordinaryArmor = PvzObject(
      aliases: ['OrdinaryArmor'],
      objClass: 'ArmorPropertySheet',
      objData: {'ArmorType': 'Cone', 'BaseHealth': 100, 'ArmorLayers': []},
    );
    final props = PvzObject(
      objClass: 'ZombiePropertySheet',
      objData: {
        'ZombieArmorProps': [
          'RTID($shieldAlias@CurrentLevel)',
          'RTID(OrdinaryArmor@CurrentLevel)',
        ],
      },
    );
    await _mountArmorSettings(
      tester,
      catalog: catalog,
      level: PvzLevelFile(objects: [props, shield, ordinaryArmor]),
      props: props,
      onChanged: () {},
      zombieAnimation: 'POPANIM_TEST',
    );

    final banner = find.widgetWithText(EditorWarningBanner, warning);
    expect(find.byKey(const ValueKey('zombie-armor-item-1')), findsOneWidget);
    expect(find.byType(EditorWarningBanner), findsOneWidget);
    expect(banner, findsOneWidget);

    await _openAttachedArmor(tester, const Locale('zh'));
    expect(
      find.descendant(of: find.byType(AlertDialog), matching: banner),
      findsOneWidget,
    );
  });

  testWidgets('imports armor layers and updates the compatibility warning', (
    tester,
  ) async {
    const alias = 'CustomNewspaper';
    final armor = PvzObject(
      objClass: 'NewspaperArmorPropertySheet',
      aliases: [alias],
      objData: {
        'ArmorType': 'Newspaper',
        'BaseHealth': 800,
        'ArmorFlags': ['damageable'],
        'ArmorLayers': ['_zombie_newspaper', '_zombie_newspaper_typo'],
        'ArmorLayerHealth': [466, 233],
      },
    );
    final props = PvzObject(
      objClass: 'ZombiePropertySheet',
      objData: {
        'ZombieArmorProps': ['RTID($alias@CurrentLevel)'],
      },
    );
    await _mountArmorSettings(
      tester,
      catalog: catalog,
      level: PvzLevelFile(objects: [props, armor]),
      props: props,
      onChanged: () {},
      zombieAnimation: 'POPANIM_ZOMBIE_ZOMBIE_MODERN_NEWSPAPER',
      zombieAnimationRig: 'ZombieAnimRig_Newspaper',
      layerIndex: layerIndex,
    );

    Future<void> press(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Finder key(String label) => find.byKey(ValueKey(label));
    final warning = find.widgetWithText(EditorWarningBanner, '缺少受损外观图层');
    expect(warning, findsOneWidget);
    expect(
      find.descendant(of: warning, matching: find.text('• ')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: warning,
        matching: find.text('_zombie_newspaper_typo'),
      ),
      findsOneWidget,
    );
    await press(key('zombie-armor-menu-0'));
    await press(find.text('编辑'));
    final dialog = find.byType(AlertDialog);
    Finder dialogText(String label) =>
        find.descendant(of: dialog, matching: find.text(label));
    expect(dialogText('缺少受损外观图层'), findsOneWidget);
    await press(key('zombie-armor-layer-remove-1'));
    expect(dialogText('缺少受损外观图层'), findsNothing);

    await press(key('zombie-armor-layers-import'));
    await press(key('zombie-armor-layers-import-individual'));
    await tester.enterText(
      key('zombie-armor-layer-search'),
      '_zombie_newspaper_dmg1',
    );
    await tester.pumpAndSettle();
    await press(key('zombie-armor-layer-option-_zombie_newspaper_dmg1'));
    expect(key('zombie-armor-layer-row-1'), findsOneWidget);

    await press(key('zombie-armor-layers-import'));
    await press(key('zombie-armor-layers-import-from-armor'));
    await tester.enterText(
      key('zombie-armor-layer-search'),
      'NewspaperDefault',
    );
    await tester.pumpAndSettle();
    final source = key(
      'zombie-armor-layer-source-RTID(NewspaperDefault@ArmorTypes)',
    );
    final confirmation = key('zombie-armor-layer-import-confirmation');
    Finder confirmationText(String label) =>
        find.descendant(of: confirmation, matching: find.text(label));
    final newLayerRow = find.byKey(
      const ValueKey('zombie-armor-layer-row-2'),
      skipOffstage: false,
    );

    await press(source);
    expect(confirmationText('从防具添加图层？'), findsOneWidget);
    expect(confirmationText('将从「报纸」添加以下图层。'), findsOneWidget);
    expect(confirmationText('当前列表已包含其中 2 个图层，导入时会跳过。'), findsOneWidget);
    expect(confirmationText('_zombie_newspaper_dmg2'), findsOneWidget);
    expect(confirmationText('_zombie_newspaper'), findsNothing);
    expect(confirmationText('_zombie_newspaper_dmg1'), findsNothing);
    expect(newLayerRow, findsNothing);

    await press(confirmationText('取消'));
    expect(confirmation, findsNothing);
    expect(
      find.descendant(
        of: key('zombie-armor-layer-search'),
        matching: find.text('NewspaperDefault'),
      ),
      findsOneWidget,
    );
    expect(newLayerRow, findsNothing);

    await press(source);
    await press(confirmationText('确定'));
    expect(confirmation, findsNothing);
    expect(key('zombie-armor-layer-search'), findsNothing);
    expect(newLayerRow, findsOneWidget);

    await press(find.text('保存'));
    expect(armor.objData['ArmorLayers'], [
      '_zombie_newspaper',
      '_zombie_newspaper_dmg1',
      '_zombie_newspaper_dmg2',
    ]);
    expect(armor.objData['ArmorLayerHealth'], [466, 233]);
    expect(warning, findsNothing);
  });

  testWidgets('edits localized flags while preserving imported armor data', (
    tester,
  ) async {
    const alias = 'ImportedTestArmor';
    const unknownFlag = 'custom_patch_flag';
    const data = {
      'ArmorType': 'Cone',
      'BaseHealth': 100,
      'ArmorFlags': ['damageable', unknownFlag, 'metallic', 'body'],
      'ArmorLayers': ['undamaged', 'damaged'],
      'ArmorLayerHealth': [50],
      'ImportedProperty': 'preserve me',
    };
    final armor = PvzObject(
      aliases: [alias],
      objClass: 'ArmorPropertySheet',
      objData: data,
    );
    final props = PvzObject(
      objClass: 'ZombiePropertySheet',
      objData: {
        'ZombieArmorProps': ['RTID($alias@CurrentLevel)'],
      },
    );
    var changes = 0;
    await _mountArmorSettings(
      tester,
      catalog: catalog,
      level: PvzLevelFile(objects: [armor, props]),
      props: props,
      onChanged: () => changes++,
    );
    await tester.tap(find.byKey(const ValueKey('zombie-armor-menu-0')));
    await tester.pumpAndSettle();
    expect(find.text('更换防具'), findsNothing);
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();

    Finder input(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(TextField),
    );
    TextField editor(String key) => tester.widget<TextField>(input(key));
    const healthKey = 'zombie-armor-health-input';
    expect(editor(healthKey).decoration?.labelText, '基础血量 (BaseHealth)');
    expect(find.text('防具图层 (ArmorLayers)'), findsOneWidget);
    expect(find.text('undamaged'), findsOneWidget);
    expect(find.text('damaged'), findsOneWidget);
    final l10n = lookupAppLocalizations(const Locale('zh'));
    final layersHint = find.text(
      l10n.zombieArmorLayersHint,
      findRichText: true,
    );
    const thresholdsKey = 'zombie-armor-ArmorLayerHealth';
    expect(
      editor(thresholdsKey).decoration?.labelText,
      '防具损伤点 (ArmorLayerHealth)',
    );
    final thresholdsHint = find.text(
      l10n.zombieArmorLayerHealthHint.replaceAll('**', ''),
      findRichText: true,
    );
    expect(layersHint, findsOneWidget);
    expect(thresholdsHint, findsOneWidget);
    expect(
      tester.getTopLeft(thresholdsHint).dy,
      greaterThan(tester.getBottomLeft(input(thresholdsKey)).dy),
    );
    expect(
      tester.getTopLeft(thresholdsHint).dx,
      closeTo(tester.getTopLeft(input(thresholdsKey)).dx, 0.01),
    );
    expect(find.text('防具标签 (ArmorFlags)'), findsOneWidget);
    Finder flag(String code) => find.byKey(ValueKey('zombie-armor-flag-$code'));
    const labels = {
      'metallic': '金属防具',
      'damageable': '启用受损图层',
      'droppable': '可掉落',
      'passdamage': '传递所受伤害',
      'absorboverflow': '吸收溢出伤害',
      'body': '身体防具',
      'helm': '头部防具',
      'invincible': '普攻不掉血',
    };
    for (final entry in labels.entries) {
      final tile = tester.widget<CheckboxListTile>(flag(entry.key));
      expect((tile.title! as Text).data, '${entry.value} (${entry.key})');
      expect(tile.subtitle, isNull);
      expect(tile.value, (data['ArmorFlags']! as List).contains(entry.key));
    }
    final unknown = tester.widget<CheckboxListTile>(
      find.ancestor(
        of: find.text(unknownFlag),
        matching: find.byType(CheckboxListTile),
      ),
    );
    expect(unknown.value, isTrue);
    expect(unknown.onChanged, isNotNull);

    await tester.enterText(find.byKey(const ValueKey(healthKey)), '120');
    for (final code in ['metallic', 'helm']) {
      await tester.ensureVisible(flag(code));
      await tester.pumpAndSettle();
      await tester.tap(flag(code));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(armor.objData, {
      ...data,
      'BaseHealth': 120,
      'ArmorFlags': ['damageable', unknownFlag, 'body', 'helm'],
    });
    expect(changes, 1);
  });

  testWidgets(
    'flag checkboxes keep one fixed list and preserve untouched raw values',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const alias = 'OrderedTestArmor';
      const unknown = 'custom_patch_flag';
      const original = [
        'damageable',
        unknown,
        'metallic',
        37,
        'body',
        'damageable',
      ];
      final armor = PvzObject(
        aliases: [alias],
        objClass: 'ArmorPropertySheet',
        objData: {
          'ArmorType': 'Cone',
          'BaseHealth': 100,
          'ArmorFlags': original,
        },
      );
      final props = PvzObject(
        objClass: 'ZombiePropertySheet',
        objData: {
          'ZombieArmorProps': ['RTID($alias@CurrentLevel)'],
        },
      );
      var changes = 0;
      await _mountArmorSettings(
        tester,
        catalog: catalog,
        level: PvzLevelFile(objects: [armor, props]),
        props: props,
        onChanged: () => changes++,
      );

      Future<void> openEditor() async {
        await tester.tap(find.byKey(const ValueKey('zombie-armor-menu-0')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('编辑'));
        await tester.pumpAndSettle();
      }

      Finder flag(String code) =>
          find.byKey(ValueKey('zombie-armor-flag-$code'));
      void expectOrder(List<String> codes) {
        for (var i = 1; i < codes.length; i++) {
          expect(
            tester.getTopLeft(flag(codes[i])).dy,
            greaterThan(tester.getTopLeft(flag(codes[i - 1])).dy),
          );
        }
      }

      await openEditor();
      final flags = find.byKey(const ValueKey('zombie-armor-flags'));
      expect(
        find.descendant(of: flags, matching: find.byType(ReorderableListView)),
        findsNothing,
      );
      expect(
        find.descendant(of: flags, matching: find.byIcon(Icons.drag_indicator)),
        findsNothing,
      );
      expect(find.text('拖动 ⋮⋮ 调整已勾选标签的顺序'), findsNothing);
      const order = [
        'metallic',
        'damageable',
        'droppable',
        'passdamage',
        'absorboverflow',
        'body',
        'helm',
        'invincible',
        'visibleondestroy',
        unknown,
      ];
      expectOrder(order);
      for (final code in ['damageable', unknown]) {
        for (final checked in [false, true]) {
          await _tapVisible(tester, flag(code));
          expect(tester.widget<CheckboxListTile>(flag(code)).value, checked);
          expect(flag(code), findsOneWidget);
          expectOrder(order);
        }
      }
      expect(armor.objData['ArmorFlags'], original);
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(armor.objData['ArmorFlags'], original);
      expect(changes, 0);

      await openEditor();
      await _tapVisible(tester, flag('helm'));
      expect(tester.widget<CheckboxListTile>(flag('helm')).value, isTrue);
      expectOrder(order);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(armor.objData['ArmorFlags'], original);
      expect(changes, 0);
    },
  );

  testWidgets(
    'custom flag input deduplicates codes and saves only checked flags',
    (tester) async {
      const alias = 'CustomFlagsArmor';
      const original = ['metallic', 'imported_custom', 37, 'metallic'];
      final armor = PvzObject(
        aliases: [alias],
        objClass: 'ArmorPropertySheet',
        objData: {
          'ArmorType': 'Cone',
          'BaseHealth': 100,
          'ArmorFlags': original,
        },
      );
      final props = PvzObject(
        objClass: 'ZombiePropertySheet',
        objData: {
          'ZombieArmorProps': ['RTID($alias@CurrentLevel)'],
        },
      );
      var changes = 0;
      await _mountArmorSettings(
        tester,
        catalog: catalog,
        level: PvzLevelFile(objects: [armor, props]),
        props: props,
        onChanged: () => changes++,
      );
      await _openAttachedArmor(tester, const Locale('zh'));
      Finder flag(String code) =>
          find.byKey(ValueKey('zombie-armor-flag-$code'));
      const addKey = ValueKey('zombie-armor-add-custom-flag');
      const inputKey = ValueKey('zombie-armor-custom-flag-input');
      const confirmKey = ValueKey('zombie-armor-custom-flag-add');
      const cancelKey = ValueKey('zombie-armor-custom-flag-cancel');

      await _tapVisible(tester, find.byKey(addKey));
      expect(
        tester.widget<FilledButton>(find.byKey(confirmKey)).onPressed,
        isNull,
      );
      await tester.enterText(find.byKey(inputKey), 'cancelled_flag');
      await tester.tap(find.byKey(cancelKey));
      await tester.pumpAndSettle();
      expect(flag('cancelled_flag'), findsNothing);
      expect(armor.objData['ArmorFlags'], original);

      await _tapVisible(tester, find.byKey(addKey));
      await tester.enterText(
        find.byKey(inputKey),
        '  extension_flag  \ndamageable\nextension_flag\n\nmetallic\nanother_flag ',
      );
      await tester.pump();
      await tester.tap(find.byKey(confirmKey));
      await tester.pumpAndSettle();
      for (final code in [
        'metallic',
        'damageable',
        'extension_flag',
        'another_flag',
      ]) {
        expect(flag(code), findsOneWidget);
        expect(tester.widget<CheckboxListTile>(flag(code)).value, isTrue);
      }
      expect(armor.objData['ArmorFlags'], original);
      for (final checked in [false, true]) {
        await _tapVisible(tester, flag('extension_flag'));
        expect(flag('extension_flag'), findsOneWidget);
        expect(
          tester.widget<CheckboxListTile>(flag('extension_flag')).value,
          checked,
        );
      }
      await _tapVisible(tester, flag('imported_custom'));
      expect(flag('imported_custom'), findsOneWidget);
      expect(
        tester.widget<CheckboxListTile>(flag('imported_custom')).value,
        isFalse,
      );
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      const saved = [
        'metallic',
        37,
        'metallic',
        'damageable',
        'extension_flag',
        'another_flag',
      ];
      expect(armor.objData['ArmorFlags'], saved);
      expect(changes, 1);

      await _openAttachedArmor(tester, const Locale('zh'));
      await _tapVisible(tester, find.byKey(addKey));
      await tester.enterText(find.byKey(inputKey), 'unsaved_flag');
      await tester.pump();
      await tester.tap(find.byKey(confirmKey));
      await tester.pumpAndSettle();
      expect(flag('unsaved_flag'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(armor.objData['ArmorFlags'], saved);
      expect(changes, 1);
      expect(tester.takeException(), isNull);
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'custom flags remain usable at 320px and 2x Russian text in $brightness',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 900);
        addTearDown(tester.view.reset);
        const alias = 'NarrowFlagsArmor';
        const original = ['damageable', 'imported_custom'];
        final armor = PvzObject(
          aliases: [alias],
          objClass: 'ArmorPropertySheet',
          objData: {
            'ArmorType': 'Cone',
            'BaseHealth': 100,
            'ArmorFlags': original,
          },
        );
        final props = PvzObject(
          objClass: 'ZombiePropertySheet',
          objData: {
            'ZombieArmorProps': ['RTID($alias@CurrentLevel)'],
          },
        );
        var changes = 0;
        const locale = Locale('ru');
        await _mountArmorSettings(
          tester,
          catalog: catalog,
          level: PvzLevelFile(objects: [armor, props]),
          props: props,
          onChanged: () => changes++,
          locale: locale,
          brightness: brightness,
          textScale: 2,
          scrollable: true,
        );
        await _openAttachedArmor(tester, locale);
        final imported = find.byKey(
          const ValueKey('zombie-armor-flag-imported_custom'),
        );
        await _tapVisible(tester, imported);
        expect(tester.widget<CheckboxListTile>(imported).value, isFalse);
        expect(tester.takeException(), isNull);
        await _tapVisible(
          tester,
          find.byKey(const ValueKey('zombie-armor-add-custom-flag')),
        );
        await tester.enterText(
          find.byKey(const ValueKey('zombie-armor-custom-flag-input')),
          'narrow_custom',
        );
        await tester.pump();
        await _tapVisible(
          tester,
          find.byKey(const ValueKey('zombie-armor-custom-flag-add')),
        );
        final added = find.byKey(
          const ValueKey('zombie-armor-flag-narrow_custom'),
        );
        await tester.ensureVisible(added);
        await tester.pumpAndSettle();
        expect(tester.widget<CheckboxListTile>(added).value, isTrue);
        expect(tester.takeException(), isNull);
        final l10n = lookupAppLocalizations(locale);
        await tester.tap(find.text(l10n.save));
        await tester.pumpAndSettle();
        expect(armor.objData['ArmorFlags'], ['damageable', 'narrow_custom']);
        expect(changes, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('creates custom armor after selecting a base and saving', (
    tester,
  ) async {
    const existingRtid = 'RTID(NutCrackerArm@ArmorTypes)';
    const baseRtid = 'RTID(NewspaperDefault@ArmorTypes)';
    final base = options.singleWhere((option) => option.rtid == baseRtid);
    final props = PvzObject(
      objClass: 'ZombiePropertySheet',
      objData: {
        'ZombieArmorProps': [existingRtid],
      },
    );
    final level = PvzLevelFile(objects: [props]);
    var changes = 0;
    await _mountArmorSettings(
      tester,
      catalog: catalog,
      level: level,
      props: props,
      onChanged: () => changes++,
    );

    Future<void> chooseBase() async {
      await tester.tap(find.byKey(const ValueKey('zombie-armor-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('zombie-armor-create')));
      await tester.pumpAndSettle();
      expect(find.text('选择基础防具'), findsOneWidget);

      final search = find.byKey(const ValueKey('zombie-armor-search'));
      await tester.enterText(search, 'NewspaperDefault');
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('zombie-armor-option-$baseRtid')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('zombie-armor-health-input')),
        findsOneWidget,
      );
      expect(level.objects, [props]);
      expect(props.objData['ZombieArmorProps'], [existingRtid]);
    }

    await chooseBase();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(changes, 0);
    expect(level.objects, [props]);
    expect(props.objData['ZombieArmorProps'], [existingRtid]);

    await chooseBase();
    await tester.enterText(
      find.byKey(const ValueKey('zombie-armor-health-input')),
      '162.5',
    );
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    final armor = level.objects.singleWhere((object) => object != props);
    expect(armor.objClass, 'NewspaperArmorPropertySheet');
    expect(armor.objData, {...base.data, 'BaseHealth': 162.5});
    expect(props.objData['ZombieArmorProps'], [
      existingRtid,
      'RTID(${armor.aliases!.single}@CurrentLevel)',
    ]);
    expect(changes, 1);
  });
}

Future<void> _dragRowToTop(
  WidgetTester tester, {
  required Finder handle,
  required Finder row,
  required Finder firstRow,
}) async {
  final first = tester.getRect(firstRow);
  final start = tester.getCenter(handle);
  final destination =
      first.top + first.height / 4 + start.dy - tester.getTopLeft(row).dy;
  final gesture = await tester.startGesture(start);
  await tester.pump();
  await gesture.moveBy(const Offset(0, -24));
  await tester.pump();
  for (var step = 1; step <= 8; step++) {
    await gesture.moveTo(
      Offset(
        start.dx,
        start.dy - 24 + (destination - start.dy + 24) * step / 8,
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _openAttachedArmor(WidgetTester tester, Locale locale) async {
  await _tapVisible(tester, find.byKey(const ValueKey('zombie-armor-menu-0')));
  await tester.tap(find.text(lookupAppLocalizations(locale).edit));
  await tester.pumpAndSettle();
}

Widget _app(
  Locale locale,
  Widget home, {
  Brightness? brightness,
  double textScale = 1,
}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: brightness == null ? null : ThemeData(brightness: brightness),
  builder: textScale == 1
      ? null
      : (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
  home: home,
);

Finder _helmetIcon(String icon) => find.byWidgetPredicate(
  (widget) =>
      widget is AssetImageWidget &&
      widget.assetPath == 'assets/images/armors/$icon.webp',
);

void _expectHelmetMenuOrder(WidgetTester tester, List<String> labels) {
  final dropdown = find.descendant(
    of: find.byKey(const ValueKey('zombie-armor-helmet')),
    matching: find.byWidgetPredicate(
      (widget) => widget is DropdownButton<Object>,
    ),
  );
  expect(
    tester.widget<DropdownButton<Object>>(dropdown).items,
    hasLength(labels.length),
  );
  final positions = [
    for (final label in labels)
      tester.getTopLeft(find.text(label).hitTestable()).dy,
  ];
  expect(positions, orderedEquals([...positions]..sort()));
}

Future<void> _mountArmorSettings(
  WidgetTester tester, {
  required String catalog,
  required PvzLevelFile level,
  required PvzObject props,
  required VoidCallback onChanged,
  ZombieTypeData? zombieType,
  String? zombieAnimation,
  String? zombieAnimationRig,
  String layerIndex = '{}',
  Locale locale = const Locale('zh'),
  Brightness? brightness,
  double textScale = 1,
  bool scrollable = false,
}) async {
  final settings = ZombieArmorSettings(
    levelFile: level,
    zombieAlias: 'test_zombie',
    propertyObject: props,
    onChanged: onChanged,
    zombieType: zombieType,
    zombieAnimation: zombieAnimation,
    zombieAnimationRig: zombieAnimationRig,
  );
  await tester.pumpWidget(
    _app(
      locale,
      DefaultAssetBundle(
        bundle: _ArmorCatalogBundle(catalog, layerIndex),
        child: Scaffold(
          body: scrollable ? SingleChildScrollView(child: settings) : settings,
        ),
      ),
      brightness: brightness,
      textScale: textScale,
    ),
  );
  await tester.pumpAndSettle();
}

class _ArmorCatalogBundle extends CachingAssetBundle {
  _ArmorCatalogBundle(this.catalog, this.layerIndex);

  final String catalog;
  final String layerIndex;

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      switch (key) {
        _catalogPath => catalog,
        _layerIndexPath => layerIndex,
        _ => rootBundle.loadString(key, cache: cache),
      };
}
