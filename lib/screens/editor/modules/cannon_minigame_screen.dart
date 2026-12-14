import 'package:c_editor/data/cannon_minigame_data.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/registry/module_registry.dart';
import 'package:c_editor/widgets/cannon_lane_canvas.dart';
import 'package:c_editor/widgets/cannon_combo_editor.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/widgets/cannon_minigame_warnings.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';
import 'package:flutter/material.dart';

Map<String, dynamic> _map(dynamic value) => value is Map<String, dynamic>
    ? value
    : value is Map
    ? value.cast<String, dynamic>()
    : <String, dynamic>{};
List<dynamic> _list(dynamic value) => value is List ? value : <dynamic>[];
num _number(dynamic value, [num fallback = 0]) =>
    value is num ? value : fallback;

bool _hasCannon(List<dynamic> flags, int row) =>
    row < flags.length && flags[row] is num && (flags[row] as num) > 0;

class CannonMinigameScreen extends StatefulWidget {
  const CannonMinigameScreen({
    super.key,
    required this.rtid,
    required this.levelFile,
    required this.onChanged,
    required this.onBack,
  });

  final String rtid;
  final PvzLevelFile levelFile;
  final VoidCallback onChanged;
  final VoidCallback onBack;

  @override
  State<CannonMinigameScreen> createState() => _CannonMinigameScreenState();
}

class _CannonMinigameScreenState extends State<CannonMinigameScreen> {
  static const _objClass = 'CannonMinigameProperties';
  late final PvzObject _object;
  late Map<String, dynamic> _data;
  late String _alias;
  int _laneIndex = 0;

  @override
  void initState() {
    super.initState();
    _alias = aliasFromRtid(widget.rtid);
    final matches = widget.levelFile.objects.where(
      (object) => object.aliases?.contains(_alias) == true,
    );
    _object =
        matches.firstOrNull ??
        PvzObject(
          aliases: [_alias],
          objClass: _objClass,
          objData: cannonMinigameDefaultData(),
        );
    if (matches.isEmpty) widget.levelFile.objects.add(_object);
    // Imported payloads may have narrowly typed nested Dart collections.
    // Edit an independent JSON-shaped snapshot so adding points remains valid.
    _data = CannonMinigameData.fromJson(_map(_object.objData)).toJson();
    final lanes = _list(_data['Lanes']);
    _data['Lanes'] = List<dynamic>.generate(
      5,
      (index) => index < lanes.length
          ? lanes[index]
          : <String, dynamic>{'SplinePoints': <dynamic>[]},
    );
    if (lanes.length != 5) {
      _object.objData = _data;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onChanged();
      });
    }
  }

  void _sync() {
    _object.objData = _data;
    widget.onChanged();
    setState(() {});
  }

  List<dynamic> get _lanes => _list(_data['Lanes']);
  Map<String, dynamic> get _lane => _laneIndex < _lanes.length
      ? _map(_lanes[_laneIndex])
      : <String, dynamic>{};
  List<dynamic> get _points => _list(_lane['SplinePoints']);

  void _setPoints(List<dynamic> points) {
    final lane = _lane;
    lane['SplinePoints'] = points;
    _lanes[_laneIndex] = lane;
    _sync();
  }

  Future<void> _confirmDelete(
    String title,
    String name,
    VoidCallback remove,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(l10n.confirmDeleteMessage(name, '')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) remove();
  }

  void _deletePoint(int index) {
    final lane = _lane;
    final point = _points[index];
    final l10n = AppLocalizations.of(context)!;
    _confirmDelete(
      l10n.cannonDeletePoint,
      '${l10n.cannonLane(_laneIndex + 1)} · ${l10n.cannonPoint(index + 1)}',
      () {
        if (!_lanes.contains(lane)) return;
        final points = [..._list(lane['SplinePoints'])];
        if (!points.remove(point)) return;
        lane['SplinePoints'] = points;
        _sync();
      },
    );
  }

  void _deleteCombo(dynamic combo, int index) {
    final l10n = AppLocalizations.of(context)!;
    _confirmDelete(
      l10n.cannonDeleteCombo,
      '${l10n.cannonComboBrackets} ${index + 1}',
      () {
        final combos = [..._list(_data['ComboBrackets'])];
        if (!combos.remove(combo)) return;
        _data['ComboBrackets'] = combos;
        _sync();
      },
    );
  }

  void _addPoint(Offset position) {
    _setPoints([
      ..._points,
      {'x': position.dx.round(), 'y': position.dy.round()},
    ]);
  }

  void _help() {
    final l10n = AppLocalizations.of(context)!;
    showEditorHelpDialog(
      context,
      isEvent: false,
      title: l10n.moduleTitle_CannonMinigameProperties,
      icon: ModuleRegistry.getMetadata(_objClass).icon,
      sections: [
        HelpSectionData(title: l10n.overview, body: l10n.cannonHelpOverview),
        HelpSectionData(
          title: l10n.cannonHelpKillsTitle,
          body: l10n.cannonHelpKills,
        ),
        HelpSectionData(
          title: l10n.cannonHelpPlantsTitle,
          body: l10n.cannonHelpPlants,
        ),
        HelpSectionData(
          title: l10n.cannonHelpZombiesTitle,
          body: l10n.cannonHelpZombies,
        ),
        HelpSectionData(
          title: l10n.cannonHelpTipsTitle,
          body: l10n.cannonHelpTips,
        ),
      ],
    );
  }

  Widget _numeric(
    Map<String, dynamic> target,
    String field,
    String label, {
    String? id,
    bool integer = false,
    bool signed = false,
    num? min,
    num? max,
    VoidCallback? onEdited,
  }) => EditorResponsiveInputField(
    label: label == field ? label : '$label ($field)',
    decoration: const InputDecoration(
      border: OutlineInputBorder(),
      errorMaxLines: 3,
    ),
    builder: (context, decoration) => EditorNumericTextField(
      key: ValueKey(id ?? 'cannon$field'),
      value: _number(target[field]),
      decoration: decoration,
      keyboardType: TextInputType.numberWithOptions(
        decimal: !integer,
        signed: signed,
      ),
      validator: (text) => validateEditorNumber(
        context,
        text,
        integer: integer,
        min: min,
        max: max,
      ),
      onChanged: (text) {
        final value = parseEditorNumber(text);
        if (value == null) return;
        target[field] = value;
        onEdited?.call();
        _sync();
      },
    ),
  );

  Widget _section(String title, List<Widget> children, {Key? key}) => Card(
    key: key,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            children[i],
          ],
        ],
      ),
    ),
  );

  Future<void> _manualPoint() async {
    final l10n = AppLocalizations.of(context)!;
    final x = TextEditingController(text: '0');
    final y = TextEditingController(text: '0');
    final result = await showDialog<Offset>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.cannonAddPoint),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('cannonNewPointX'),
              controller: x,
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'x',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('cannonNewPointY'),
              controller: y,
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'y',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final px = double.tryParse(x.text);
              final py = double.tryParse(y.text);
              if (px != null && py != null && px.isFinite && py.isFinite) {
                Navigator.pop(context, Offset(px, py));
              }
            },
            child: Text(l10n.add),
          ),
        ],
      ),
    );
    // Dialog's closing animation may still paint its text fields.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    x.dispose();
    y.dispose();
    if (!mounted || result == null) return;
    _setPoints([
      ..._points,
      {'x': result.dx, 'y': result.dy},
    ]);
  }

  Widget _laneEditor(AppLocalizations l10n) {
    final points = _points;
    final (rows, columns) = LevelParser.getGridDimensionsFromFile(
      widget.levelFile,
    );
    return _section('${l10n.cannonLanes} (Lanes)', [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var index = 0; index < _lanes.length; index++)
            ChoiceChip(
              key: ValueKey('cannonLane$index'),
              label: Text(l10n.cannonLane(index + 1)),
              selected: _laneIndex == index,
              onSelected: (_) => setState(() => _laneIndex = index),
            ),
        ],
      ),
      if (_lanes.isNotEmpty) ...[
        Text(l10n.cannonLaneGridHint),
        CannonLaneCanvas(
          points: points,
          onAdd: _addPoint,
          onDeletePoint: _deletePoint,
          rows: rows,
          // 4.3.0 FUN_3259650: standard-cell centres are
          // (200 + 64*c + 32, 184 + 76*r + 38). These are board logic
          // coordinates; scaled board variants use different cell dimensions.
          playfieldBounds: Rect.fromLTWH(200, 184, columns * 64.0, rows * 76.0),
        ),
        // Give long paths their own viewport so dragging can scroll at its edges.
        ConstrainedBox(
          key: const ValueKey('cannonPointListViewport'),
          constraints: BoxConstraints(
            maxHeight: (MediaQuery.sizeOf(context).height * .5).clamp(220, 480),
          ),
          child: ReorderableListView.builder(
            key: ObjectKey(_lanes[_laneIndex]),
            primary: false,
            shrinkWrap: true,
            physics: const ClampingScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: points.length,
            onReorderItem: (oldIndex, newIndex) {
              final reordered = [...points];
              reordered.insert(newIndex, reordered.removeAt(oldIndex));
              _setPoints(reordered);
            },
            itemBuilder: (context, index) {
              final point = _map(points[index]);
              return Card(
                key: ObjectKey(points[index]),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          ReorderableDragStartListener(
                            index: index,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(Icons.drag_handle),
                            ),
                          ),
                          Expanded(child: Text(l10n.cannonPoint(index + 1))),
                          IconButton(
                            key: ValueKey('cannonDeletePoint$index'),
                            tooltip: l10n.delete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _deletePoint(index),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _numeric(
                              point,
                              'x',
                              'x',
                              id: 'cannonPoint${index}x',
                              signed: true,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _numeric(
                              point,
                              'y',
                              'y',
                              id: 'cannonPoint${index}y',
                              signed: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        OutlinedButton.icon(
          key: const ValueKey('cannonAddPoint'),
          onPressed: _manualPoint,
          icon: const Icon(Icons.add),
          label: Text(l10n.cannonAddPoint),
        ),
      ],
    ]);
  }

  Widget _rowSelector(AppLocalizations l10n) {
    final flags = _list(_data['RowHasCannon']);
    final rows = LevelParser.getGridDimensionsFromFile(widget.levelFile).$1;
    return _section('${l10n.cannonRowHasCannon} (RowHasCannon)', [
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = (constraints.maxWidth / 240).floor().clamp(1, 3);
          final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (var row = 0; row < rows; row++)
                SizedBox(
                  width: width,
                  child: Column(
                    children: [
                      CheckboxListTile(
                        key: ValueKey('cannonRowToggle$row'),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.rowN(row + 1),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        value: _hasCannon(flags, row),
                        onChanged: (enabled) {
                          final next = [...flags];
                          while (next.length <= row) {
                            next.add(0);
                          }
                          next[row] = enabled == true ? 1 : 0;
                          _data['RowHasCannon'] = next;
                          _sync();
                        },
                      ),
                      const Divider(height: 1),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: buildEditorObjectAppBarTitle(
          context: context,
          localizedName: l10n.moduleTitle_CannonMinigameProperties,
          isEvent: false,
          objClass: _objClass,
        ),
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.back,
        ),
        actions: [
          IconButton(
            key: const ValueKey('cannonHelp'),
            onPressed: _help,
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.tooltipAboutModule,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ModuleAliasInputField(
              rtid: widget.rtid,
              alias: _alias,
              levelFile: widget.levelFile,
              onAliasChanged: (alias) {
                renameLevelObjectAlias(
                  levelFile: widget.levelFile,
                  oldAlias: _alias,
                  newAlias: alias,
                  onChanged: widget.onChanged,
                );
                setState(() => _alias = alias);
              },
              onChanged: widget.onChanged,
            ),
            const SizedBox(height: 16),
            CannonMinigameWarnings(
              levelFile: widget.levelFile,
              showTutorialWarning: false,
            ),
            _section(l10n.cannonHelpKillsTitle, [
              _numeric(
                _data,
                'MinScore',
                l10n.cannonMinScore,
                integer: true,
                min: 0,
              ),
              _numeric(
                _data,
                'BaseZombieKillScore',
                l10n.cannonBaseZombieKillScore,
                integer: true,
                min: 0,
              ),
              _numeric(
                _data,
                'MinRewardGold',
                l10n.cannonMinRewardGold,
                integer: true,
                min: 0,
              ),
              _numeric(
                _data,
                'MaxRewardGold',
                l10n.cannonMaxRewardGold,
                integer: true,
                min: 0,
              ),
            ]),
            const SizedBox(height: 12),
            _section(l10n.cannonHelpZombiesTitle, [
              _numeric(
                _data,
                'BaseMovementRate',
                l10n.cannonBaseMovementRate,
                min: 0,
              ),
              _numeric(
                _data,
                'SlowdownMovementRate',
                l10n.cannonSlowdownMovementRate,
                min: 0,
              ),
              _numeric(
                _data,
                'BufferDistance',
                l10n.cannonBufferDistance,
                min: 0,
              ),
            ]),
            const SizedBox(height: 12),
            _rowSelector(l10n),
            const SizedBox(height: 12),
            _laneEditor(l10n),
            const SizedBox(height: 12),
            for (final (index, combo) in _list(_data['ComboBrackets']).indexed)
              CannonComboEditor(
                key: ObjectKey(combo),
                data: _map(combo),
                index: index,
                onChanged: _sync,
                onDelete: () => _deleteCombo(combo, index),
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('cannonAddCombo'),
              onPressed: () {
                _data['ComboBrackets'] = [
                  ..._list(_data['ComboBrackets']),
                  {
                    'ZombiesKilled': 1,
                    'ScoreMultiplier': 1,
                    'AudioCue': 'Play_CrazyDave_Short',
                    'MessageColor': {
                      'mAlpha': 255,
                      'mRed': 255,
                      'mGreen': 255,
                      'mBlue': 255,
                    },
                    'Exclamations': <dynamic>[],
                  },
                ];
                _sync();
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.cannonAddCombo),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
