import 'package:collection/collection.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/reference_repository.dart';
import 'package:c_editor/data/rtid_parser.dart';
import 'package:c_editor/data/time_energy_module_data.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/modules/time_energy_trajectory_screen.dart';
import 'package:c_editor/widgets/asset_image.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';
import 'package:c_editor/widgets/portal_type_selector.dart';
import 'package:flutter/material.dart';

class TimeEnergyModuleScreen extends StatefulWidget {
  const TimeEnergyModuleScreen({
    super.key,
    required this.rtid,
    required this.levelFile,
    required this.levelDef,
    required this.onChanged,
    required this.onBack,
    this.onModeToggled,
  });

  final String rtid;
  final PvzLevelFile levelFile;
  final LevelDefinitionData levelDef;
  final VoidCallback onChanged;
  final VoidCallback onBack;
  final ValueChanged<String>? onModeToggled;

  @override
  State<TimeEnergyModuleScreen> createState() => _TimeEnergyModuleScreenState();
}

String _triggerName(AppLocalizations l10n, String type) => switch (type) {
  'wormhole' => l10n.timeEnergyTriggerWormhole,
  'portal' => l10n.timeEnergyTriggerPortal,
  'blackhole' => l10n.timeEnergyTriggerBlackhole,
  _ => l10n.timeEnergyUnknownTrigger,
};

bool _usesImmediateDrag(BuildContext context) =>
    switch (Theme.of(context).platform) {
      TargetPlatform.windows ||
      TargetPlatform.macOS ||
      TargetPlatform.linux => true,
      _ => false,
    };

Widget _triggerIcon(String type, {double size = 48}) => SizedBox.square(
  dimension: size,
  child: AssetImageWidget(
    assetPath: timeEnergyTriggerTypes.contains(type)
        ? 'assets/images/others/timeenergy_$type.webp'
        : 'assets/images/others/unknown.webp',
    fit: BoxFit.contain,
  ),
);

class _TimeEnergyModuleScreenState extends State<TimeEnergyModuleScreen> {
  late String _rtid;
  late String _alias;
  late String _baseAlias;
  late TimeEnergyModuleData _data;
  late TextEditingController _maxController;
  bool _loadingReference = false;

  bool get _isCustom => RtidParser.parse(_rtid)?.source == 'CurrentLevel';

  PvzObject? get _object => widget.levelFile.objects.firstWhereOrNull(
    (object) =>
        object.objClass == timeEnergyModuleClass &&
        object.aliases?.contains(_alias) == true,
  );

  @override
  void initState() {
    super.initState();
    _rtid = widget.rtid;
    _alias = aliasFromRtid(_rtid);
    _baseAlias =
        !_isCustom ||
            ReferenceRepository.instance.getObjClass(_alias) ==
                timeEnergyModuleClass
        ? _alias
        : timeEnergyDefaultAlias;
    final raw = _isCustom ? _object?.objData : null;
    _data = raw is Map
        ? TimeEnergyModuleData.fromJson(Map<String, dynamic>.from(raw))
        : TimeEnergyModuleData.fromJson(
            timeEnergyDefaultData(alias: _baseAlias),
          );
    _maxController = TextEditingController(text: '${_data.maxValue}');
    if (raw is! Map && !ReferenceRepository.instance.isLoaded) {
      _loadingReference = true;
      _loadReference();
    }
  }

  Future<void> _loadReference() async {
    await ReferenceRepository.init();
    if (!mounted) return;
    _data = TimeEnergyModuleData.fromJson(
      timeEnergyDefaultData(alias: _baseAlias),
    );
    _maxController.text = '${_data.maxValue}';
    setState(() => _loadingReference = false);
  }

  @override
  void dispose() {
    _maxController.dispose();
    super.dispose();
  }

  void _sync() {
    if (!_isCustom) return;
    final object = _object;
    if (object == null) {
      widget.levelFile.objects.add(
        PvzObject(
          aliases: [_alias],
          objClass: timeEnergyModuleClass,
          objData: _data.toJson(),
        ),
      );
    } else {
      object.objData = _data.toJson();
    }
    widget.onChanged();
    setState(() {});
  }

  void _toggleCustom(bool enabled) {
    if (enabled) {
      _rtid = enableToggleableModuleCustomLevel(
        levelFile: widget.levelFile,
        levelDef: widget.levelDef,
        currentRtid: _rtid,
        currentAlias: _alias,
        defaultAlias: _baseAlias,
        objClass: timeEnergyModuleClass,
        objData: _data.toJson(),
      );
    } else {
      _rtid = revertToggleableModuleToLevelModules(
        levelFile: widget.levelFile,
        levelDef: widget.levelDef,
        currentRtid: _rtid,
        currentAlias: _alias,
        defaultAlias: _baseAlias,
        onAliasUpdated: () => _alias = _baseAlias,
      );
      _alias = _baseAlias;
      _data = TimeEnergyModuleData.fromJson(
        timeEnergyDefaultData(alias: _baseAlias),
      );
      _maxController.text = '${_data.maxValue}';
    }
    widget.onChanged();
    setState(() {});
    widget.onModeToggled?.call(_rtid);
  }

  void _rename(String alias) {
    renameLevelObjectAlias(
      levelFile: widget.levelFile,
      oldAlias: _alias,
      newAlias: alias,
      onChanged: widget.onChanged,
    );
    setState(() {
      _alias = alias;
      _rtid = RtidParser.build(alias, 'CurrentLevel');
    });
  }

  void _reorder(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    final item = _data.triggers.removeAt(oldIndex);
    _data.triggers.insert(newIndex, item);
    _sync();
  }

  void _addTrigger(String type) {
    _data.triggers.add(TimeEnergyTriggerData.create(type));
    _sync();
  }

  void _showHelp() {
    final l10n = AppLocalizations.of(context)!;
    showEditorHelpDialog(
      context,
      isEvent: false,
      title: l10n.moduleTitle_TimeEnergyModuleProperties,
      sections: [
        HelpSectionData(
          title: l10n.overview,
          body: l10n.timeEnergyHelpOverview,
        ),
        HelpSectionData(
          title: l10n.timeEnergyHelpParametersTitle,
          body: l10n.timeEnergyHelpParameters,
        ),
        HelpSectionData(
          title: l10n.timeEnergyHelpEndConditionTitle,
          body: l10n.timeEnergyHelpEndCondition,
        ),
        HelpSectionData(
          title: l10n.timeEnergyHelpTipsTitle,
          body: l10n.timeEnergyHelpTips,
        ),
      ],
    );
  }

  Widget _header() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ResponsiveSwitchTile(
            tile: SwitchListTile(
              key: const ValueKey('timeEnergyCustomSwitch'),
              secondary: Icon(
                Icons.hourglass_bottom,
                color: theme.colorScheme.primary,
              ),
              title: Text(l10n.customLocalParams),
              subtitle: Text(
                _isCustom ? l10n.currentModeLocal : l10n.currentModeSystem,
              ),
              value: _isCustom,
              onChanged: _loadingReference ? null : _toggleCustom,
            ),
          ),
        ),
        if (_loadingReference) const LinearProgressIndicator(),
        if (_isCustom && !_loadingReference) ...[
          const SizedBox(height: 16),
          ModuleAliasInputField(
            rtid: _rtid,
            alias: _alias,
            levelFile: widget.levelFile,
            onAliasChanged: _rename,
            onChanged: widget.onChanged,
            requiresCustomLocal: true,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: EditorResponsiveInputField(
                label: l10n.timeEnergyValueMax,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  errorMaxLines: 3,
                ),
                builder: (context, decoration) => TextFormField(
                  key: const ValueKey('timeEnergyValueMax'),
                  controller: _maxController,
                  decoration: decoration,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  autovalidateMode: AutovalidateMode.always,
                  validator: (text) => validateEditorNumber(
                    context,
                    text,
                    min: 0,
                    minExclusive: true,
                  ),
                  onChanged: (text) {
                    final value = parseEditorNumber(text);
                    if (value == null) return;
                    _data.maxValue = value;
                    _sync();
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.timeEnergyTriggers,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _usesImmediateDrag(context)
                ? l10n.presetPlantListReorderHintDesktop
                : l10n.presetPlantListReorderHint,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Future<void> _chooseTrigger() async {
    final l10n = AppLocalizations.of(context)!;
    final type = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('timeEnergyTriggerDialog'),
        title: Text(l10n.timeEnergyAddTrigger),
        scrollable: true,
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final type in timeEnergyTriggerTypes)
                ListTile(
                  key: ValueKey('timeEnergyAdd_$type'),
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: _triggerIcon(type, size: 40),
                  title: Text(_triggerName(l10n, type)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pop(context, type),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
    if (type != null && mounted) _addTrigger(type);
  }

  Widget _footer() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isCustom) ...[
            EditorFilledButton(
              key: const ValueKey('timeEnergyAddTrigger'),
              onPressed: _chooseTrigger,
              icon: const Icon(Icons.add),
              label: Text(l10n.timeEnergyAddTrigger),
            ),
            const SizedBox(height: 24),
          ],
          OutlinedButton.icon(
            key: const ValueKey('timeEnergyTrajectory'),
            onPressed: _loadingReference
                ? null
                : () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TimeEnergyTrajectoryScreen(
                        data: TimeEnergyModuleData.fromJson(_data.toJson()),
                      ),
                    ),
                  ),
            icon: const Icon(Icons.timeline),
            label: Text(l10n.viewTimeEnergyTrajectory),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.back,
          onPressed: widget.onBack,
        ),
        title: buildEditorObjectAppBarTitle(
          context: context,
          localizedName: l10n.moduleTitle_TimeEnergyModuleProperties,
          isEvent: false,
          objClass: timeEnergyModuleClass,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.tooltipAboutModule,
            onPressed: _showHelp,
          ),
        ],
      ),
      body: _isCustom && !_loadingReference
          ? ReorderableListView.builder(
              key: const ValueKey('timeEnergyTriggerList'),
              padding: const EdgeInsets.all(16),
              buildDefaultDragHandles: false,
              header: _header(),
              footer: _footer(),
              itemCount: _data.triggers.length,
              onReorderItem: _reorder,
              itemBuilder: (context, index) {
                final trigger = _data.triggers[index];
                return _TimeEnergyTriggerCard(
                  key: ObjectKey(trigger),
                  trigger: trigger,
                  index: index,
                  levelFile: widget.levelFile,
                  onChanged: _sync,
                  onDelete: () {
                    _data.triggers.remove(trigger);
                    _sync();
                  },
                );
              },
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_header(), const SizedBox(height: 16), _footer()],
              ),
            ),
    );
  }
}

class _TimeEnergyTriggerCard extends StatefulWidget {
  const _TimeEnergyTriggerCard({
    super.key,
    required this.trigger,
    required this.index,
    required this.levelFile,
    required this.onChanged,
    required this.onDelete,
  });

  final TimeEnergyTriggerData trigger;
  final int index;
  final PvzLevelFile levelFile;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  @override
  State<_TimeEnergyTriggerCard> createState() => _TimeEnergyTriggerCardState();
}

class _TimeEnergyTriggerCardState extends State<_TimeEnergyTriggerCard> {
  late final _cooldown = TextEditingController(
    text: '${widget.trigger.cooldown}',
  );
  late final _min = TextEditingController(text: '${widget.trigger.rangeMin}');
  late final _max = TextEditingController(text: '${widget.trigger.rangeMax}');
  late final _dragColumns = TextEditingController(
    text: '${widget.trigger.dragColumnsValue}',
  );
  bool _rangeError = false;

  @override
  void dispose() {
    _cooldown.dispose();
    _min.dispose();
    _max.dispose();
    _dragColumns.dispose();
    super.dispose();
  }

  void _updateRange(String text, {required bool minimum}) {
    final min = parseEditorNumber(_min.text);
    final max = parseEditorNumber(_max.text);
    final invalid =
        min == null || max == null || min < 0 || max > 1 || min > max;
    setState(() => _rangeError = invalid);
    final value = parseEditorNumber(text);
    if (value == null) return;
    if (minimum) {
      widget.trigger.rangeMin = value;
    } else {
      widget.trigger.rangeMax = value;
    }
    widget.onChanged();
  }

  Widget _field({
    required String key,
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    bool integer = false,
    num? max,
  }) => EditorResponsiveInputField(
    label: label,
    decoration: const InputDecoration(
      border: OutlineInputBorder(),
      isDense: true,
      errorMaxLines: 3,
    ),
    builder: (context, decoration) => TextFormField(
      key: ValueKey('timeEnergy${widget.index}_$key'),
      controller: controller,
      decoration: decoration,
      keyboardType: TextInputType.numberWithOptions(
        decimal: !integer,
        signed: true,
      ),
      autovalidateMode: AutovalidateMode.always,
      validator: (text) => validateEditorNumber(
        context,
        text,
        integer: integer,
        min: 0,
        max: max,
      ),
      onChanged: onChanged,
    ),
  );

  Widget _portalSettings() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final (rows, cols) = LevelParser.getGridDimensionsFromFile(
      widget.levelFile,
    );
    final positions = widget.trigger.portalPositions;
    final outside = positions.indexed.where((entry) {
      final x = entry.$2['x'];
      final y = entry.$2['y'];
      return x is! num || y is! num || x < 0 || y < 0 || x >= cols || y >= rows;
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PortalTypeSingleSelectField(
          key: ValueKey('timeEnergy${widget.index}_portalType'),
          label: l10n.portalType,
          value: widget.trigger.portalType,
          levelFile: widget.levelFile,
          onLevelChanged: widget.onChanged,
          useListPicker: true,
          onChanged: (value) {
            widget.trigger.portalType = value;
            widget.onChanged();
          },
        ),
        const SizedBox(height: 16),
        Text(
          l10n.timeEnergyPortalPositions,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(l10n.tapCellsSelectDeselect, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        scaleTableForDesktop(
          context: context,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: AspectRatio(
              aspectRatio: cols / rows,
              child: Column(
                children: [
                  for (var y = 0; y < rows; y++)
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var x = 0; x < cols; x++)
                            Expanded(
                              child: Builder(
                                builder: (context) {
                                  final count = positions
                                      .where(
                                        (position) =>
                                            position['x'] == x &&
                                            position['y'] == y,
                                      )
                                      .length;
                                  return InkWell(
                                    key: ValueKey(
                                      'timeEnergy${widget.index}_portalCell_${x}_$y',
                                    ),
                                    onTap: () {
                                      widget.trigger.togglePortalPosition(x, y);
                                      widget.onChanged();
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: count > 0
                                            ? const Color(0xFF2E7D32)
                                            : theme
                                                  .colorScheme
                                                  .surfaceContainerHighest,
                                        border: Border.all(
                                          color:
                                              theme.colorScheme.outlineVariant,
                                          width: 0.5,
                                        ),
                                      ),
                                      child: count == 0
                                          ? null
                                          : LayoutBuilder(
                                              builder: (context, constraints) =>
                                                  Stack(
                                                    alignment: Alignment.center,
                                                    children: [
                                                      Icon(
                                                        Icons.check,
                                                        color: Colors.white,
                                                        size:
                                                            (constraints.maxWidth *
                                                                    0.85)
                                                                .clamp(16, 56),
                                                      ),
                                                      if (count > 1)
                                                        GridCellCountBadge(
                                                          label:
                                                              '+${count - 1}',
                                                          cellWidth: constraints
                                                              .maxWidth,
                                                        ),
                                                    ],
                                                  ),
                                            ),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.positionsCount(positions.length),
          style: theme.textTheme.bodySmall,
        ),
        if (outside.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l10n.outsideLawnItems, style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in outside)
                InputChip(
                  label: Text('x: ${entry.$2['x']}, y: ${entry.$2['y']}'),
                  onDeleted: () {
                    widget.trigger.removePortalPositionAt(entry.$1);
                    widget.onChanged();
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final trigger = widget.trigger;
    const dragIcon = Padding(
      padding: EdgeInsets.all(8),
      child: Icon(Icons.drag_indicator),
    );
    final dragKey = ValueKey('timeEnergyDragHandle_${widget.index}');
    final dragHandle = _usesImmediateDrag(context)
        ? ReorderableDragStartListener(
            key: dragKey,
            index: widget.index,
            child: dragIcon,
          )
        : ReorderableDelayedDragStartListener(
            key: dragKey,
            index: widget.index,
            child: dragIcon,
          );
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                dragHandle,
                _triggerIcon(trigger.type),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.index + 1}. ${_triggerName(l10n, trigger.type)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(trigger.type, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  key: ValueKey('timeEnergyDelete_${widget.index}'),
                  tooltip: l10n.delete,
                  onPressed: widget.onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _field(
              key: 'cooldown',
              label: l10n.timeEnergyTriggerCooldown,
              controller: _cooldown,
              onChanged: (text) {
                final value = parseEditorNumber(text);
                if (value == null) return;
                trigger.cooldown = value;
                widget.onChanged();
              },
            ),
            const SizedBox(height: 12),
            EditorResponsiveFieldRow(
              children: [
                _field(
                  key: 'rangeMin',
                  label: l10n.timeEnergyTriggerRangeMin,
                  controller: _min,
                  max: 1,
                  onChanged: (text) => _updateRange(text, minimum: true),
                ),
                _field(
                  key: 'rangeMax',
                  label: l10n.timeEnergyTriggerRangeMax,
                  controller: _max,
                  max: 1,
                  onChanged: (text) => _updateRange(text, minimum: false),
                ),
              ],
            ),
            if (_rangeError ||
                trigger.rangeMin < 0 ||
                trigger.rangeMax > 1 ||
                trigger.rangeMin > trigger.rangeMax)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.timeEnergyRangeError,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 16),
            if (trigger.type == 'wormhole')
              Text(
                l10n.timeEnergyWormholePropertyHint,
                style: theme.textTheme.bodySmall,
              ),
            if (trigger.type == 'portal') _portalSettings(),
            if (trigger.type == 'blackhole') ...[
              _field(
                key: 'dragColumns',
                label: l10n.timeEnergyBlackholeDragColumns,
                controller: _dragColumns,
                integer: true,
                onChanged: (text) {
                  final value = parseEditorNumber(text);
                  if (value == null) return;
                  trigger.dragColumns = value;
                  widget.onChanged();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
