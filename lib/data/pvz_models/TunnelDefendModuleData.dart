import 'package:c_editor/data/pvz_models/PvzModel.dart';

import 'package:c_editor/data/pvz_models/TunnelRoadData.dart';

class TunnelDefendModuleData extends PvzModel {
  TunnelDefendModuleData({
    List<TunnelRoadData>? roads,
    this.brickMapIndex = 1,
    this.tunnelSequenceInterval = 0.4,
    this.reportError = true,
  }) : roads = roads ?? [];

  List<TunnelRoadData> roads;

  /// Tile style preset in game (`BrickMapIndex`): 1, 2, or SouDaChe's 3.
  /// Preserve other imported numeric values until the user selects a preset.
  num brickMapIndex;

  double tunnelSequenceInterval;

  bool reportError;

  factory TunnelDefendModuleData.fromJson(
    Map<String, dynamic> json, {
    bool defaultReportError = true,
  }) {
    return TunnelDefendModuleData(
      roads:
          (json['Roads'] as List<dynamic>?)
              ?.map((e) => TunnelRoadData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      brickMapIndex: json['BrickMapIndex'] as num? ?? 1,
      tunnelSequenceInterval:
          (json['TunnelSequenceInterval'] as num?)?.toDouble() ?? 0.4,
      reportError: json['reportError'] is bool
          ? json['reportError'] as bool
          : defaultReportError,
    );
  }

  Map<String, dynamic> toJson({bool includeTunnelSequenceInterval = true}) {
    final json = <String, dynamic>{
      'Roads': roads.map((e) => e.toJson()).toList(),
      'BrickMapIndex': brickMapIndex,
      'reportError': reportError,
    };
    if (includeTunnelSequenceInterval) {
      json['TunnelSequenceInterval'] = tunnelSequenceInterval;
    }
    return json;
  }
}
