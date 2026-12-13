import 'dart:convert';

import 'package:flutter/services.dart';

enum ZombieArmorLayerStatus {
  notApplicable,
  unknown,
  matches,
  missing,
  missingDamage,
}

class ZombieArmorLayerCheck {
  const ZombieArmorLayerCheck(
    this.status, {
    this.missingInitialLayer,
    this.missingDamageLayers = const [],
  });

  final ZombieArmorLayerStatus status;
  final String? missingInitialLayer;
  final List<String> missingDamageLayers;

  List<String> get missingLayers =>
      {?missingInitialLayer, ...missingDamageLayers}.toList();
}

class ZombieArmorLayerIndex {
  ZombieArmorLayerIndex._(this._layers);

  static const _assetPath = 'assets/resources/ZombiePopAnimLayers.json';
  final Map<String, Set<String>> _layers;

  static Future<ZombieArmorLayerIndex> load(AssetBundle bundle) async {
    final decoded = jsonDecode(await bundle.loadString(_assetPath)) as Map;
    return ZombieArmorLayerIndex._({
      for (final MapEntry(key: String popAnim, value: List layers)
          in decoded.entries)
        if (layers.every((layer) => layer is String))
          popAnim: Set<String>.unmodifiable(layers.cast<String>()),
    });
  }

  Set<String>? layersFor(String? popAnim) => _layers[popAnim];

  ZombieArmorLayerCheck checkArmor({
    required String? popAnim,
    required String? animRigClass,
    required String? armorObjectClass,
    required Map armorData,
  }) {
    final layers = armorData['ArmorLayers'];
    if (layers is! List || layers.isEmpty) {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.notApplicable);
    }
    final available = layersFor(popAnim);
    if (available != null &&
        _usesExplosionProofPoliceVisuals(
          popAnim,
          animRigClass,
          armorObjectClass,
          armorData,
          layers,
        )) {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.notApplicable);
    }

    final flags = armorData['ArmorFlags'];
    final initial = layers.first;
    return _check(
      available,
      initial is String && initial.isNotEmpty ? initial : null,
      flags is List && flags.contains('damageable')
          ? layers.skip(1).whereType<String>().where((name) => name.isNotEmpty)
          : const [],
    );
  }

  ZombieArmorLayerCheck checkHelmet({
    required String? popAnim,
    required String? animRigClass,
    required Object? helm,
  }) {
    final code = helm is String ? helm.trim().toLowerCase() : null;
    if (code == null || code.isEmpty || code == 'none') {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.notApplicable);
    }
    final prefix = _helmetPrefixes[(popAnim, animRigClass)]?[code];
    if (prefix == null) {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.unknown);
    }
    return _check(layersFor(popAnim), '${prefix}_norm', [
      '${prefix}_damage_01',
      '${prefix}_damage_02',
    ]);
  }

  ZombieArmorLayerCheck _check(
    Set<String>? available,
    String? initial,
    Iterable<String> damage,
  ) {
    if (initial == null && damage.isEmpty) {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.notApplicable);
    }
    if (available == null) {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.unknown);
    }
    final missingInitial = available.contains(initial) ? null : initial;
    final missingDamage = [
      for (final layer in damage.toSet())
        if (!available.contains(layer)) layer,
    ];
    return ZombieArmorLayerCheck(
      missingInitial != null
          ? ZombieArmorLayerStatus.missing
          : missingDamage.isNotEmpty
          ? ZombieArmorLayerStatus.missingDamage
          : ZombieArmorLayerStatus.matches,
      missingInitialLayer: missingInitial,
      missingDamageLayers: missingDamage,
    );
  }

  // This stock 4.3.2 configuration carries legacy newspaper names while the
  // explosion-proof police rig shows its own cone and shoulder armor sprites.
  // Match the visual configuration so health-only copies receive the exception.
  static bool _usesExplosionProofPoliceVisuals(
    String? popAnim,
    String? animRigClass,
    String? armorObjectClass,
    Map armorData,
    List layers,
  ) =>
      popAnim == 'POPANIM_ZOMBIE_ZOMBIE_EXPLOSIONPROOF_POLICE' &&
      animRigClass == 'ZombieAnimRig_ExplosionProofPolice' &&
      armorObjectClass == 'NewspaperArmorPropertySheet' &&
      armorData['ArmorType'] == 'Newspaper' &&
      armorData['ClassName'] == 'NewspaperArmor' &&
      layers.length == 3 &&
      layers[0] == '_zombie_newspaper' &&
      layers[1] == '_zombie_newspaper_dmg1' &&
      layers[2] == '_zombie_newspaper_dmg2';

  static const _coneBucket = {
    'cone': 'zombie_armor_cone',
    'bucket': 'zombie_armor_bucket',
  };
  static const _brick = 'zombie_armor_brick';
  static const _coneBucketBrick = {..._coneBucket, 'brick': _brick};

  // Legacy Helm is interpreted by the rig. Keep these expectations tied to
  // known animation/rig pairs, since worlds can use different layer names.
  static const _helmetPrefixes = {
    ('POPANIM_ZOMBIE_ZOMBIE_TUTORIAL_BASIC', 'ZombieAnimRig_Tutorial'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_EGYPT_BASIC', 'ZombieAnimRig_EgyptBasic'): {
      'cone': 'zombie_egypt_armor1',
      'bucket': 'zombie_egypt_armor2',
      'brick': _brick,
    },
    ('POPANIM_ZOMBIE_ZOMBIE_PIRATE_BASIC', 'ZombieAnimRig_PirateBasic'): {
      'cone': 'zombie_pirate_armor_cone',
      'bucket': 'zombie_pirate_armor_bucket',
      'brick': _brick,
    },
    ('POPANIM_ZOMBIE_ZOMBIE_WEST_BASIC', 'ZombieAnimRig_CowboyBasic'): {
      'cone': 'zombie_west_armor_cone',
      'bucket': 'zombie_west_armor_bucket',
      'brick': _brick,
    },
    ('POPANIM_ZOMBIE_ZOMBIE_DARK_BASIC', 'ZombieAnimRig_DarkBasic'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_BEACH_BASIC', 'ZombieAnimRig_BeachBasic'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_BEACH_BASICFEM', 'ZombieAnimRig_BeachBasic'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_ICEAGE_BASIC', 'ZombieAnimRig_IceAgeBasic'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_SKYCITY_BASIC', 'ZombieAnimRig_SkyCityBasic'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_EIGHTIES_BASIC', 'ZombieAnimRig_EightiesBasic'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_DINO_BASIC', 'ZombieAnimRig_DinoBasic'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_ROMAN_BASIC', 'ZombieAnimRig_RomanBasic'):
        _coneBucket,
    ('POPANIM_ZOMBIE_ZOMBIE_ROMAN_BASIC', 'ZombieAnimRig_RomanFlag'):
        _coneBucket,
    ('POPANIM_ZOMBIE_ZOMBIE_CORPORATE_BASIC', 'ZombieAnimRig_ZCorpBasic'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_SUMMERNIGHTS', 'ZombieAnimRig_TutorialSummer'):
        _coneBucket,
    ('POPANIM_ZOMBIE_ZOMBIE_SUMMERNIGHTS', 'ZombieAnimRig_TutorialSummerFlag'):
        _coneBucket,
    ('POPANIM_ZOMBIE_ZOMBIE_NEEDFORSPEED_BASIC', 'ZombieAnimRig_Tutorial'):
        _coneBucket,
    ('POPANIM_ZOMBIE_ZOMBIE_NEEDFORSPEED_FLAG', 'ZombieAnimRig_Tutorial'):
        _coneBucket,
    ('POPANIM_ZOMBIE_ZOMBIE_ATLANTIS_BASIC', 'ZombieAnimRig_AtlantisBasic'):
        _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_ATLANTIS_BASIC', 'ZombieAnimRig_AtlantisFlag'):
        _coneBucketBrick,
    (
      'POPANIM_ZOMBIE_ZOMBIE_ATLANTIS_LAND_BASIC',
      'ZombieAnimRig_AtlantisLandBasic',
    ): _coneBucketBrick,
    ('POPANIM_ZOMBIE_ZOMBIE_ATLANTIS_LAND_BASIC', 'ZombieAnimRig_AtlantisFlag'):
        _coneBucketBrick,
  };
}
