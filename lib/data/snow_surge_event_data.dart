import 'dart:convert';

import 'package:c_editor/data/pvz_models/PvzModel.dart';

/// Editable snow surge parameters, retaining imported fields and omissions.
class SnowSurgeEventData extends PvzModel {
  SnowSurgeEventData()
    : _data = {
        'StartDelay': 0.0,
        'WarningDuration': 5.0,
        'MoveSpeed': 3.0,
        endColumnKey: 1,
        'ResourceGroupNames': ['SnowSurgeEffectsGroup'],
      };

  SnowSurgeEventData._(this._data);

  // Matches the official UNCHARTED_CHRISTMAS_202612_N_9 event.
  static const objClass = 'ChristmasSnowSurgeWaveActionProps';
  static const endColumnKey = 'EndColumn';

  final Map<String, dynamic> _data;

  factory SnowSurgeEventData.fromJson(Map<String, dynamic> json) =>
      SnowSurgeEventData._(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );

  double get startDelay => _number('StartDelay', 0);
  set startDelay(num value) => _data['StartDelay'] = value;

  double get moveSpeed => _number('MoveSpeed', 3);
  set moveSpeed(num value) => _data['MoveSpeed'] = value;

  int get endColumn => (_data[endColumnKey] as num?)?.toInt() ?? 0;
  set endColumn(num value) => _data[endColumnKey] = value;

  double _number(String key, double fallback) =>
      (_data[key] as num?)?.toDouble() ?? fallback;

  @override
  Map<String, dynamic> toJson() =>
      jsonDecode(jsonEncode(_data)) as Map<String, dynamic>;
}
