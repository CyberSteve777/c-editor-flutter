import 'dart:convert';

import 'package:c_editor/data/repository/reference_repository.dart';

const timeEnergyModuleClass = 'TimeEnergyModuleProperties';
const timeEnergyDefaultAlias = 'TimeEnergy';
const timeEnergyDefaultRtid = 'RTID(TimeEnergy@LevelModules)';
const timeEnergyTriggerTypes = ['wormhole', 'portal', 'blackhole'];
const timeEnergyBlackholeAnimation = 'POPANIM_EFFECTS_BLACK_HOLE';

Map<String, dynamic> _clone(Map value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

num _number(Object? value, num fallback) =>
    value is num && value.isFinite ? value : fallback;

/// An independent copy of the selected built-in configuration.
Map<String, dynamic> timeEnergyDefaultData({
  String alias = timeEnergyDefaultAlias,
}) {
  final reference = ReferenceRepository.instance.objectForAlias(alias);
  if (reference != null &&
      reference.objClass == timeEnergyModuleClass &&
      reference.objData is Map) {
    return _clone(reference.objData as Map);
  }
  // Exact TimeEnergy defaults from assets/reference/LevelModules.json.
  final firstPortal = TimeEnergyTriggerData.create('portal');
  final secondPortal = TimeEnergyTriggerData.create('portal');
  secondPortal.setRange(0.66, 0.68);
  secondPortal.setPortalPositions([
    {'x': 6, 'y': 0},
  ]);
  final secondWormhole = TimeEnergyTriggerData.create('wormhole');
  secondWormhole.setRange(0.2, 0.66);
  secondWormhole.cooldown = 30;
  return {
    'TimeEnergyValueMax': 300,
    'TimeEnergyTriggers': [
      TimeEnergyTriggerData.create('wormhole').toJson(),
      firstPortal.toJson(),
      secondPortal.toJson(),
      secondWormhole.toJson(),
      TimeEnergyTriggerData.create('blackhole').toJson(),
    ],
  };
}

/// Map-backed data retains imported fields this editor does not understand.
class TimeEnergyModuleData {
  TimeEnergyModuleData({Map<String, dynamic>? json})
    : this.fromJson(json ?? timeEnergyDefaultData());

  TimeEnergyModuleData.fromJson(Map<String, dynamic> json)
    : _json = _clone(json),
      triggers = [
        for (final entry in json['TimeEnergyTriggers'] as List? ?? const [])
          if (entry is Map)
            TimeEnergyTriggerData.fromJson(Map<String, dynamic>.from(entry)),
      ];

  final Map<String, dynamic> _json;
  final List<TimeEnergyTriggerData> triggers;

  num get maxValue => _number(_json['TimeEnergyValueMax'], 300);
  set maxValue(num value) => _json['TimeEnergyValueMax'] = value;

  Map<String, dynamic> toJson() => {
    ..._clone(_json),
    if (_json.containsKey('TimeEnergyTriggers') || triggers.isNotEmpty)
      'TimeEnergyTriggers': [for (final trigger in triggers) trigger.toJson()],
  };
}

class TimeEnergyTriggerData {
  TimeEnergyTriggerData.fromJson(Map<String, dynamic> json)
    : _json = _clone(json);

  factory TimeEnergyTriggerData.create(String type) {
    return TimeEnergyTriggerData.fromJson(switch (type) {
      'wormhole' => {
        'TriggerType': 'wormhole',
        'TriggerRange': {'Min': 0.7, 'Max': 0.8},
        'Cooldown': 15,
        'WormHoleProperty': <String, dynamic>{},
      },
      'portal' => {
        'TriggerType': 'portal',
        'TriggerRange': {'Min': 0.68, 'Max': 0.7},
        'Cooldown': 8,
        'PortalProperty': {
          'PortalPos': [
            {'x': 6, 'y': 4},
          ],
          'PortalType': 'pvz1_A',
        },
      },
      'blackhole' => {
        'TriggerType': 'blackhole',
        'TriggerRange': {'Min': 0, 'Max': 0.2},
        'Cooldown': 60,
        'BlackHoleProperty': {
          'ColNumsPlantIsDrag': 1,
          'BlackHoleAnim': timeEnergyBlackholeAnimation,
        },
      },
      _ => throw ArgumentError.value(type, 'type'),
    });
  }

  final Map<String, dynamic> _json;

  String get type => _json['TriggerType']?.toString() ?? '';
  num get cooldown => _number(_json['Cooldown'], 0);
  set cooldown(num value) => _json['Cooldown'] = value;

  Map<String, dynamic> _property(String key) => _json[key] is Map
      ? Map<String, dynamic>.from(_json[key] as Map)
      : <String, dynamic>{};

  void _setPropertyField(String property, String key, Object value) {
    _json[property] = {..._property(property), key: value};
  }

  num get rangeMin => _number(_property('TriggerRange')['Min'], 0);
  set rangeMin(num value) => _setPropertyField('TriggerRange', 'Min', value);
  num get rangeMax => _number(_property('TriggerRange')['Max'], 1);
  set rangeMax(num value) => _setPropertyField('TriggerRange', 'Max', value);

  void setRange(num min, num max) {
    _json['TriggerRange'] = {
      ..._property('TriggerRange'),
      'Min': min,
      'Max': max,
    };
  }

  String get portalType =>
      _property('PortalProperty')['PortalType']?.toString() ?? '';
  set portalType(String value) =>
      _setPropertyField('PortalProperty', 'PortalType', value);

  List<Map<String, dynamic>> get portalPositions => [
    for (final item
        in _property('PortalProperty')['PortalPos'] as List? ?? const [])
      if (item is Map) Map<String, dynamic>.from(item),
  ];

  void setPortalPositions(List<Map<String, dynamic>> value) =>
      _setPropertyField(
        'PortalProperty',
        'PortalPos',
        value.map(_clone).toList(),
      );

  void togglePortalPosition(int x, int y) {
    final positions = portalPositions;
    final index = positions.indexWhere(
      (item) => item['x'] == x && item['y'] == y,
    );
    if (index < 0) {
      positions.add({'x': x, 'y': y});
    } else {
      positions.removeAt(index);
    }
    setPortalPositions(positions);
  }

  void removePortalPositionAt(int index) {
    final positions = portalPositions;
    if (index < 0 || index >= positions.length) return;
    positions.removeAt(index);
    setPortalPositions(positions);
  }

  num get dragColumnsValue =>
      _number(_property('BlackHoleProperty')['ColNumsPlantIsDrag'], 1);
  int get dragColumns => dragColumnsValue.toInt();
  set dragColumns(num value) =>
      _setPropertyField('BlackHoleProperty', 'ColNumsPlantIsDrag', value);

  String get _animationKey {
    final property = _property('BlackHoleProperty');
    return !property.containsKey('BlackHoleAnim') &&
            property.containsKey('BlackholeAnim')
        ? 'BlackholeAnim'
        : 'BlackHoleAnim';
  }

  String get blackholeAnimation =>
      _property('BlackHoleProperty')[_animationKey]?.toString() ??
      timeEnergyBlackholeAnimation;
  set blackholeAnimation(String value) =>
      _setPropertyField('BlackHoleProperty', _animationKey, value);

  Map<String, dynamic> toJson() => _clone(_json);
}
