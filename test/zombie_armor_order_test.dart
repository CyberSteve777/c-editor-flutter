import 'dart:convert';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/zombie_armor_catalog.dart';
import 'package:c_editor/data/zombie_armor_layer_compatibility.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _object(
  List<String> aliases,
  Map<String, dynamic> data, {
  String objClass = 'ArmorPropertySheet',
}) => {'objclass': objClass, 'aliases': aliases, 'objdata': data};

Map<String, dynamic> _armor(String alias, {String type = 'Test'}) =>
    _object([alias], {'ArmorType': type, 'BaseHealth': 100});

Map<String, dynamic> _type(
  String alias,
  String props, {
  String? typeName,
  String? rig,
}) => _object(
  [alias],
  {
    'TypeName': typeName ?? alias,
    'Properties': 'RTID($props@PropertySheets)',
    'AnimRigClass': ?rig,
  },
  objClass: 'ZombieType',
);

class _CatalogBundle extends CachingAssetBundle {
  _CatalogBundle({
    required List<Map<String, dynamic>> armor,
    required List<Map<String, dynamic>> types,
    required List<Map<String, dynamic>> props,
    required List<String> zombies,
    this.utf16 = false,
  }) : assets = {
         'assets/reference/ArmorTypes.json': jsonEncode({'objects': armor}),
         'assets/reference/ZombieTypes.json': jsonEncode({'objects': types}),
         'assets/reference/PropertySheets.json': jsonEncode({'objects': props}),
         'assets/resources/Zombies.json': jsonEncode([
           for (final id in zombies) {'id': id},
         ]),
       };

  final Map<String, String> assets;
  final bool utf16;

  @override
  Future<ByteData> load(String key) async {
    final source = assets[key]!;
    final bytes = Uint8List.fromList(
      utf16 && key.endsWith('Zombies.json')
          ? [
              0xff,
              0xfe,
              for (final c in source.codeUnits) ...[c & 255, c >> 8],
            ]
          : utf8.encode(source),
    );
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      assets[key]!;
}

class _AnimationLayerBundle extends CachingAssetBundle {
  _AnimationLayerBundle(this.animations);

  final Map<String, List<String>> animations;

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == 'assets/resources/ZombiePopAnimLayers.json') {
      return jsonEncode(animations);
    }
    return rootBundle.loadString(key, cache: cache);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'uses first catalog wearer, all aliases, and stable fallback order',
    () async {
      final bundle = _CatalogBundle(
        utf16: true,
        armor: [
          _armor('UnusedA'),
          _armor('Later'),
          _object(
            ['Shared', 'SharedAlias'],
            {'ArmorType': 'Test', 'BaseHealth': 1},
          ),
          _armor('Early'),
          _armor('UnusedB'),
        ],
        // Native reference order is intentionally different from picker order.
        types: [
          _type('last', 'LastProps'),
          _type('native_second', 'SecondProps', typeName: 'second_type_name'),
          _object(
            ['native_first', 'first_alias'],
            {
              'TypeName': 'first_type',
              'Properties': 'RTID(SheetAlias@PropertySheets)',
            },
            objClass: 'ZombieType',
          ),
          _type('first_alias', 'SecondProps'),
        ],
        props: [
          _object(
            ['FirstProps', 'SheetAlias'],
            {
              'ZombieArmorProps': [
                'RTID(SharedAlias@ArmorTypes)',
                'RTID(Early@ArmorTypes)',
                'RTID(Later@CurrentLevel)',
              ],
            },
            objClass: 'ZombiePropertySheet',
          ),
          _object(
            ['SecondProps'],
            {
              'ZombieArmorProps': ['RTID(Later@ArmorTypes)'],
            },
            objClass: 'ZombiePropertySheet',
          ),
          _object(
            ['LastProps'],
            {
              'ZombieArmorProps': ['RTID(Shared@ArmorTypes)'],
            },
            objClass: 'ZombiePropertySheet',
          ),
        ],
        zombies: ['first_alias', 'second_type_name', 'last'],
      );
      final options = await ZombieArmorOption.loadGameOptions(bundle);
      expect(options.map((option) => option.alias), [
        'Shared',
        'SharedAlias',
        'Early',
        'Later',
        'UnusedA',
        'UnusedB',
      ]);
    },
  );

  test('legacy helmets follow wearer rig and named variants', () async {
    final bundle = _CatalogBundle(
      armor: [
        _object(
          ['Utils'],
          {
            'ToggleLayers': {
              'RomanRig': ['roman_helmet', 'brick_extra'],
              'DarkRig': ['dark_crown'],
            },
          },
          objClass: 'ArmorPropertySheetUtils',
        ),
        _object(
          ['HelmetDefault'],
          {
            'ArmorType': 'Crown',
            'BaseHealth': 1,
            'ArmorLayers': ['roman_helmet'],
          },
        ),
        _armor('ConeDefault', type: 'Cone'),
        _object(
          ['CrownDefault'],
          {
            'ArmorType': 'Crown',
            'BaseHealth': 1,
            'ArmorLayers': ['dark_crown'],
          },
        ),
        _object(
          ['ComplexBrickDefault'],
          {
            'ArmorType': 'ComplexBrick',
            'BaseHealth': 1,
            'ArmorLayers': ['brick_extra'],
          },
        ),
        _armor('BrickDefault', type: 'Brick'),
        _armor('ZCorpConeDefault', type: 'Cone'),
      ],
      types: [
        _type('roman', 'CrownProps', rig: 'RomanRig'),
        _type('egypt', 'ConeProps'),
        _type('dark', 'CrownProps', rig: 'DarkRig'),
        _type('zcorp_armor1', 'ConeProps'),
        _type('egypt_brick', 'BrickProps'),
        _type('roman_brick', 'BrickProps', rig: 'RomanRig'),
      ],
      props: [
        _object(
          ['ConeProps'],
          {'Helm': 'cone'},
          objClass: 'ZombiePropertySheet',
        ),
        _object(
          ['BrickProps'],
          {'Helm': 'brick'},
          objClass: 'ZombiePropertySheet',
        ),
        _object(
          ['CrownProps'],
          {'Helm': 'crown'},
          objClass: 'ZombiePropertySheet',
        ),
      ],
      zombies: [
        'egypt',
        'egypt_brick',
        'dark',
        'zcorp_armor1',
        'roman',
        'roman_brick',
      ],
    );
    expect(
      (await ZombieArmorOption.loadGameOptions(
        bundle,
      )).map((option) => option.alias),
      [
        'ConeDefault',
        'BrickDefault',
        'CrownDefault',
        'ZCorpConeDefault',
        'HelmetDefault',
        'ComplexBrickDefault',
      ],
    );
  });

  test('bundled Roman helmet is grouped with Roman equipment', () async {
    final aliases = (await ZombieArmorOption.loadGameOptions(
      rootBundle,
    )).map((option) => option.alias).toList();
    expect(aliases.take(3), ['ConeDefault', 'BucketDefault', 'BrickDefault']);
    final roman = aliases.indexOf('HelmetDefault');
    expect(roman, greaterThan(aliases.indexOf('CrownDefault')));
    expect(roman, greaterThan(aliases.indexOf('CoalCartDefault')));
    expect(roman, lessThan(aliases.indexOf('RomanShieldMain')));
    expect(roman, lessThan(aliases.indexOf('RomanGargantuarHelm')));
    expect(aliases[roman + 1], 'ComplexBrickDefault');
  });

  test(
    'armor compatibility distinguishes missing, damaged and unknown layers',
    () async {
      final index = await ZombieArmorLayerIndex.load(rootBundle);
      const tutorial = 'POPANIM_ZOMBIE_ZOMBIE_TUTORIAL_BASIC';
      ZombieArmorLayerCheck check(
        String? animation,
        List<String> layers, {
        List<String> flags = const ['damageable'],
      }) => index.checkArmor(
        popAnim: animation,
        animRigClass: 'ZombieAnimRig_Tutorial',
        armorObjectClass: 'ArmorPropertySheet',
        armorData: {'ArmorLayers': layers, 'ArmorFlags': flags},
      );

      expect(index.layersFor('UNINDEXED_PAM'), isNull);
      expect(index.layersFor('POPANIM_ZOMBIE_ZOMBIE_SNOWMAN'), isEmpty);
      expect(
        check('UNINDEXED_PAM', ['cone']).status,
        ZombieArmorLayerStatus.unknown,
      );
      expect(check(null, []).status, ZombieArmorLayerStatus.notApplicable);
      expect(
        check('POPANIM_ZOMBIE_ZOMBIE_SNOWMAN', ['cone']).status,
        ZombieArmorLayerStatus.missing,
      );
      const normal = 'zombie_armor_cone_norm';
      const firstDamage = 'zombie_armor_cone_damage_01';
      final missingInitial = check(tutorial, [
        normal.toUpperCase(),
        firstDamage,
      ]);
      expect(missingInitial.status, ZombieArmorLayerStatus.missing);
      expect(missingInitial.missingLayers, [normal.toUpperCase()]);
      final missingDamage = check(tutorial, [normal, firstDamage, 'typo']);
      expect(missingDamage.status, ZombieArmorLayerStatus.missingDamage);
      expect(missingDamage.missingDamageLayers, ['typo']);
      expect(
        check(tutorial, [normal, 'typo'], flags: []).status,
        ZombieArmorLayerStatus.matches,
      );
    },
  );

  test('legacy Egyptian helmets use their own animation layers', () async {
    final index = await ZombieArmorLayerIndex.load(rootBundle);
    for (final helm in ['cone', 'bucket']) {
      final check = index.checkHelmet(
        popAnim: 'POPANIM_ZOMBIE_ZOMBIE_EGYPT_BASIC',
        animRigClass: 'ZombieAnimRig_EgyptBasic',
        helm: helm,
      );
      expect(check.status, ZombieArmorLayerStatus.matches);
    }
    expect(
      index
          .checkHelmet(
            popAnim: 'POPANIM_ZOMBIE_ZOMBIE_EGYPT_BASIC',
            animRigClass: 'CustomRig',
            helm: 'cone',
          )
          .status,
      ZombieArmorLayerStatus.unknown,
    );
  });

  test('legacy helmets distinguish animations that use the same rig', () async {
    final index = await ZombieArmorLayerIndex.load(rootBundle);
    ZombieArmorLayerCheck check(String animation) => index.checkHelmet(
      popAnim: animation,
      animRigClass: 'ZombieAnimRig_FutureBasic',
      zombieClass: 'ZombieBasic',
      helm: 'cone',
    );

    expect(
      check('POPANIM_ZOMBIE_ZOMBIE_FUTURE_BASIC').status,
      ZombieArmorLayerStatus.matches,
    );
    final flag = check('POPANIM_ZOMBIE_ZOMBIE_FUTURE_FLAG');
    expect(flag.status, ZombieArmorLayerStatus.missing);
    expect(flag.missingInitialLayer, 'zombie_armor_cone_norm');
    expect(flag.missingDamageLayers, [
      'zombie_armor_cone_damage_01',
      'zombie_armor_cone_damage_02',
    ]);
    expect(check('UNINDEXED_PAM').status, ZombieArmorLayerStatus.unknown);
  });

  test('legacy helmets use the configured number of damage stages', () async {
    final index = await ZombieArmorLayerIndex.load(rootBundle);
    ZombieArmorLayerCheck check({Object? count}) => index.checkHelmet(
      popAnim: 'POPANIM_ZOMBIE_UNIVERSE_UNCHARTED_BASIC_ARMOR1',
      animRigClass: 'ZombieAnimRig_Tutorial',
      zombieClass: 'ZombieBasic',
      helm: 'cone',
      helmDamageLayerIndices: count,
    );

    expect(check(count: 1).status, ZombieArmorLayerStatus.matches);
    expect(check(count: 1.0).status, ZombieArmorLayerStatus.matches);
    expect(check(count: 2).missingDamageLayers, [
      'zombie_armor_cone_damage_01',
    ]);
    final defaultStages = check();
    expect(defaultStages.status, ZombieArmorLayerStatus.missingDamage);
    expect(defaultStages.missingDamageLayers, [
      'zombie_armor_cone_damage_01',
      'zombie_armor_cone_damage_02',
    ]);
    for (final count in [0, -1, 1.5, '1', 4]) {
      expect(check(count: count).status, ZombieArmorLayerStatus.unknown);
    }
  });

  test('legacy Roman brick helmets can require four damage layers', () async {
    final index = await ZombieArmorLayerIndex.load(
      _AnimationLayerBundle({
        'BRICK': [
          'zombie_armor_brick_norm',
          'zombie_armor_brick_damage_01',
          'zombie_armor_brick_damage_02',
          'zombie_armor_brick_damage_03',
        ],
      }),
    );
    final check = index.checkHelmet(
      popAnim: 'BRICK',
      animRigClass: 'ZombieAnimRig_RomanBasic',
      zombieClass: 'ZombieBasic',
      helm: 'brick',
      helmDamageLayerIndices: 5,
    );
    expect(check.status, ZombieArmorLayerStatus.missingDamage);
    expect(check.missingDamageLayers, ['zombie_armor_brick_damage_04']);
  });

  test('legacy helmets check parallel layers at the same stage', () async {
    final index = await ZombieArmorLayerIndex.load(
      _AnimationLayerBundle({
        'CROWN': [
          'zombie_armor_crown_damage_01',
          'zombie_shoulder_armor_damage_01',
        ],
        'EGGSHELL': ['head_danke3', 'head_danke2', 'danke_xia3'],
      }),
    );
    final crown = index.checkHelmet(
      popAnim: 'CROWN',
      animRigClass: 'ZombieAnimRig_DarkBasic',
      zombieClass: 'ZombieBasic',
      helm: 'crown',
      helmDamageLayerIndices: 2,
    );
    expect(crown.status, ZombieArmorLayerStatus.missing);
    expect(crown.missingInitialLayer, 'zombie_armor_crown_norm');
    expect(crown.missingLayers, [
      'zombie_armor_crown_norm',
      'zombie_shoulder_armor_norm',
    ]);
    final shell = index.checkHelmet(
      popAnim: 'EGGSHELL',
      animRigClass: 'ZombieAnimRig_EggShell',
      zombieClass: 'ZombieDinoEggShell',
      helm: 'helmet',
      helmDamageLayerIndices: 2,
    );
    expect(shell.status, ZombieArmorLayerStatus.missingDamage);
    expect(shell.missingDamageLayers, ['danke_xia2']);
  });

  test('legacy special helmets require their own zombie class', () async {
    final index = await ZombieArmorLayerIndex.load(rootBundle);
    const helmets = [
      (
        'ladder',
        'ZombieAnimRig_Ladder',
        'POPANIM_ZOMBIE_ZOMBIE_LADDER',
        'ZombieLadder',
      ),
      (
        'ScreenDoor',
        'ZombieAnimRig_ScreenDoor',
        'POPANIM_ZOMBIE_ZOMBIE_TUTORIAL_SCREEN_DOOR',
        'ZombieScreenDoor',
      ),
    ];
    for (final (helm, rig, animation, expectedClass) in helmets) {
      ZombieArmorLayerStatus check(String? zombieClass) => index
          .checkHelmet(
            popAnim: animation,
            animRigClass: rig,
            zombieClass: zombieClass,
            helm: helm,
          )
          .status;

      expect(check(expectedClass), ZombieArmorLayerStatus.matches);
      expect(check('ZombieBasic'), ZombieArmorLayerStatus.unknown);
      expect(check(null), ZombieArmorLayerStatus.unknown);
    }
  });

  test(
    'explosion-proof police exception follows the stock appearance',
    () async {
      final index = await ZombieArmorLayerIndex.load(rootBundle);
      final options = await ZombieArmorOption.loadGameOptions(rootBundle);
      final stock = options.singleWhere(
        (entry) => entry.alias == 'ExplosionProofArmor',
      );
      final clone = {...stock.data, 'BaseHealth': 700.5};
      ZombieArmorLayerCheck check(
        Map armorData, {
        String rig = 'ZombieAnimRig_ExplosionProofPolice',
      }) => index.checkArmor(
        popAnim: 'POPANIM_ZOMBIE_ZOMBIE_EXPLOSIONPROOF_POLICE',
        animRigClass: rig,
        armorObjectClass: stock.object.objClass,
        armorData: armorData,
      );

      expect(check(clone).status, ZombieArmorLayerStatus.notApplicable);
      expect(
        check({
          ...clone,
          'ArmorLayers': ['typo'],
        }).status,
        ZombieArmorLayerStatus.missing,
      );
      expect(
        check(clone, rig: 'ZombieAnimRig_Tutorial').status,
        ZombieArmorLayerStatus.missing,
      );
    },
  );

  test('local armor preserves level object and alias order', () {
    final options = ZombieArmorOption.levelOptions(
      PvzLevelFile(
        objects: [
          PvzObject.fromJson(_armor('Second', type: 'Bucket')),
          PvzObject.fromJson(
            _object(
              ['First', 'FirstAlias'],
              {'ArmorType': 'Cone', 'BaseHealth': 1},
            ),
          ),
        ],
      ),
    );
    expect(options.map((option) => option.alias), [
      'Second',
      'First',
      'FirstAlias',
    ]);
  });
}
