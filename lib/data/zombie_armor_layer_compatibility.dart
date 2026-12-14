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
    this.missingInitialLayers = const [],
    this.missingDamageLayers = const [],
  });

  final ZombieArmorLayerStatus status;
  final List<String> missingInitialLayers;
  final List<String> missingDamageLayers;

  String? get missingInitialLayer => missingInitialLayers.firstOrNull;

  List<String> get missingLayers =>
      {...missingInitialLayers, ...missingDamageLayers}.toList();
}

class ZombieArmorLayerIndex {
  ZombieArmorLayerIndex._(this._layers, this._helmetRules);

  static const _assetPath = 'assets/resources/ZombiePopAnimLayers.json';
  static const _helmetRulesAssetPath =
      'assets/resources/LegacyHelmLayerRules.json';
  static const _defaultHelmStageCount = 3;
  static const _specialHelmZombieClasses = {
    'ladder': 'ZombieLadder',
    'screendoor': 'ZombieScreenDoor',
  };

  final Map<String, Set<String>> _layers;
  final Map<(String, String), List<List<String>>> _helmetRules;

  static Future<ZombieArmorLayerIndex> load(AssetBundle bundle) async {
    final helmetRules = _loadHelmetRules(bundle);
    final decoded = jsonDecode(await bundle.loadString(_assetPath)) as Map;
    return ZombieArmorLayerIndex._({
      for (final MapEntry(key: String popAnim, value: List layers)
          in decoded.entries)
        if (layers.every((layer) => layer is String))
          popAnim: Set<String>.unmodifiable(layers.cast<String>()),
    }, await helmetRules);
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
      initial is String && initial.isNotEmpty ? [initial] : const [],
      flags is List && flags.contains('damageable')
          ? layers.skip(1).whereType<String>().where((name) => name.isNotEmpty)
          : const [],
    );
  }

  ZombieArmorLayerCheck checkHelmet({
    required String? popAnim,
    required String? animRigClass,
    required Object? helm,
    Object? helmDamageLayerIndices,
    String? zombieClass,
  }) {
    final code = helm is String ? helm.trim().toLowerCase() : null;
    if (code == null || code.isEmpty || code == 'none') {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.notApplicable);
    }
    if (animRigClass == null) {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.unknown);
    }
    final requiredClass = _specialHelmZombieClasses[code];
    final layersByStage = _helmetRules[(animRigClass, code)];
    final stages = helmDamageLayerIndices ?? _defaultHelmStageCount;
    if ((requiredClass != null && zombieClass != requiredClass) ||
        layersByStage == null ||
        stages is! num ||
        !stages.isFinite ||
        stages < 1 ||
        stages > layersByStage.length ||
        stages != stages.toInt()) {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.unknown);
    }
    return _check(layersFor(popAnim), layersByStage.first, [
      for (var stage = 1; stage < stages; stage++) ...layersByStage[stage],
    ]);
  }

  static Future<Map<(String, String), List<List<String>>>> _loadHelmetRules(
    AssetBundle bundle,
  ) async {
    try {
      final rigs = jsonDecode(await bundle.loadString(_helmetRulesAssetPath));
      if (rigs is Map) {
        return {
          for (final rigEntry in rigs.entries)
            if (rigEntry case MapEntry(
              key: final String rig,
              value: final Map helms,
            ))
              for (final helmEntry in helms.entries)
                if (helmEntry.key case final String helm)
                  (rig, helm): ?_readHelmStages(helmEntry.value),
        };
      }
    } catch (_) {
      // Keep the PopAnim index usable for additional armor without Helm rules.
    }
    return const {};
  }

  static List<List<String>>? _readHelmStages(Object? value) {
    if (value is! List || value.isEmpty) return null;
    final stages = <List<String>>[];
    for (final layers in value) {
      if (layers is! List ||
          layers.isEmpty ||
          layers.any((layer) => layer is! String || layer.isEmpty)) {
        return null;
      }
      stages.add(List<String>.unmodifiable(layers.cast<String>()));
    }
    return stages;
  }

  ZombieArmorLayerCheck _check(
    Set<String>? available,
    Iterable<String> initial,
    Iterable<String> damage,
  ) {
    if (initial.isEmpty && damage.isEmpty) {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.notApplicable);
    }
    if (available == null) {
      return const ZombieArmorLayerCheck(ZombieArmorLayerStatus.unknown);
    }
    List<String> missing(Iterable<String> expected) =>
        expected.toSet().where((layer) => !available.contains(layer)).toList();
    final missingInitial = missing(initial);
    final missingDamage = missing(damage);
    return ZombieArmorLayerCheck(
      missingInitial.isNotEmpty
          ? ZombieArmorLayerStatus.missing
          : missingDamage.isNotEmpty
          ? ZombieArmorLayerStatus.missingDamage
          : ZombieArmorLayerStatus.matches,
      missingInitialLayers: missingInitial,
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
}
