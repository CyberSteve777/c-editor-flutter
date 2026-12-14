import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:flutter/material.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/module_instance_utils.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/registry/issue_registry.dart';
import 'package:c_editor/data/repository/zomboss_battle_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/screens/editor/others/zomboss_battle_base_selection_screen.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/level_issue_banner.dart';
import 'package:c_editor/widgets/reserved_column_preview_grid.dart';
import 'package:c_editor/widgets/separated_option_picker_field.dart';
import 'package:c_editor/widgets/zomboss_mech_editor_widgets.dart';

class ZombossBattleTab extends StatefulWidget {
  const ZombossBattleTab({
    super.key,
    required this.levelFile,
    required this.onChanged,
    this.moduleRtid,
    this.onAutoModulesEnsured,
  });

  final PvzLevelFile levelFile;
  final VoidCallback onChanged;
  final String? moduleRtid;
  final VoidCallback? onAutoModulesEnsured;

  @override
  State<ZombossBattleTab> createState() => _ZombossBattleTabState();
}

class _ZombossBattleTabState extends State<ZombossBattleTab> {
  PvzObject? _moduleObj;
  bool _hasMultipleBattleModules = false;
  LevelDefinitionData? _levelDef;
  late ZombossLastStandMinigameData _data;
  String _selectedBaseId = '';
  late TextEditingController _startingSunController;
  late FocusNode _startingSunFocus;

  (int maxRow, int maxCol) get _gridMaxIndices {
    final (rows, cols) = LevelParser.getGridDimensionsFromFile(
      widget.levelFile,
    );
    return (rows - 1, cols - 1);
  }

  @override
  void initState() {
    super.initState();
    _startingSunController = TextEditingController();
    _startingSunFocus = FocusNode()..addListener(() => setState(() {}));
    _loadData();
    _startingSunController.text = '${_data.startingSun}';
  }

  @override
  void dispose() {
    _startingSunController.dispose();
    _startingSunFocus.dispose();
    super.dispose();
  }

  void _loadData() {
    final moduleObjects = widget.levelFile.objects
        .where((o) => o.objClass == 'ZombossLastStandMinigameProperties')
        .toList();
    _hasMultipleBattleModules = moduleObjects.length > 1;
    _moduleObj = widget.moduleRtid == null
        ? (moduleObjects.length == 1 ? moduleObjects.single : null)
        : ModuleInstanceUtils.findCurrentLevelObject(
            levelFile: widget.levelFile,
            rtid: widget.moduleRtid!,
            expectedObjClass: 'ZombossLastStandMinigameProperties',
          );

    if (_moduleObj != null && _moduleObj!.objData is Map) {
      _data = ZombossLastStandMinigameData.fromJson(
        Map<String, dynamic>.from(_moduleObj!.objData as Map),
      );
    } else {
      _data = ZombossLastStandMinigameData();
    }

    _levelDef = LevelParser.parseLevel(widget.levelFile).levelDef;

    _data.zombossStartStageIndex = 0;
    if (_data.reservedColumnCount == 0) {
      _data.reservedColumnCount = 3;
    }

    _clampSpawnToGrid();

    _selectedBaseId = ZombossBattleRepository.resolveBaseId(
      null,
      _data.zombossTypeName,
    );
    if (_selectedBaseId.isEmpty &&
        ZombossBattleRepository.allZombosses.isNotEmpty) {
      _selectedBaseId = ZombossBattleRepository.allZombosses.first.id;
    }
    final base = ZombossBattleRepository.getBase(_selectedBaseId);
    if (base != null) {
      _data.resourceGroupNames = List<String>.from(base.resourceGroups);
      if (!base.variations.contains(_data.zombossTypeName) &&
          base.variations.isNotEmpty) {
        _data.zombossTypeName = base.variations.first;
      }
    }

    if (_levelDef != null && _selectedBaseId.isNotEmpty) {
      final autoModulesAdded = ZombossBattleRepository.ensureAutoModules(
        levelFile: widget.levelFile,
        levelDef: _levelDef!,
        baseId: _selectedBaseId,
      );
      if (autoModulesAdded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onAutoModulesEnsured?.call();
        });
      }
    }
  }

  void _clampSpawnToGrid() {
    final (maxRow, maxCol) = _gridMaxIndices;
    if (_data.zombossInitialGridCol > maxCol) {
      _data.zombossInitialGridCol = maxCol;
    }
    if (_data.zombossInitialGridRow > maxRow) {
      _data.zombossInitialGridRow = maxRow;
    }
  }

  void _saveData() {
    if (_moduleObj != null) {
      _data.zombossStartStageIndex = 0;
      _moduleObj!.objData = _data.toJson();
      widget.onChanged();
    }
  }

  void _sync({VoidCallback? extra}) {
    extra?.call();
    _saveData();
    setState(() {});
  }

  Future<void> _openBaseSelection() async {
    final baseId = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ZombossBattleBaseSelectionScreen(selectedBaseId: _selectedBaseId),
      ),
    );
    if (baseId != null && mounted) {
      await _onBaseChanged(baseId);
    }
  }

  Future<void> _onBaseChanged(String baseId) async {
    if (baseId == _selectedBaseId) return;
    final base = ZombossBattleRepository.getBase(baseId);
    if (base == null) return;
    final previousBaseId = _selectedBaseId;
    var removePreviousTunnelDefend = true;
    if (ZombossBattleRepository.isUndergroundPalaceBase(previousBaseId) &&
        !ZombossBattleRepository.isUndergroundPalaceBase(baseId)) {
      final choice = await _confirmLeavingUndergroundPalace(previousBaseId);
      if (choice == null || !mounted) return;
      removePreviousTunnelDefend = choice;
    }
    _sync(
      extra: () {
        _selectedBaseId = baseId;
        _data.resourceGroupNames = List<String>.from(base.resourceGroups);
        if (!base.variations.contains(_data.zombossTypeName)) {
          _data.zombossTypeName = base.variations.first;
        }
        if (_levelDef != null) {
          ZombossBattleRepository.syncAutoModules(
            levelFile: widget.levelFile,
            levelDef: _levelDef!,
            previousBaseId: previousBaseId,
            newBaseId: baseId,
            removePreviousTunnelDefend: removePreviousTunnelDefend,
          );
        }
      },
    );
  }

  Future<bool?> _confirmLeavingUndergroundPalace(String previousBaseId) {
    final l10n = AppLocalizations.of(context)!;
    final previousName = _displayName(context, previousBaseId);
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.zombossBattleLeaveUndergroundTitle),
        content: Text(l10n.zombossBattleLeaveUndergroundBody(previousName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.zombossBattleKeepTunnelDefend),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.zombossBattleRemoveTunnelDefend),
          ),
        ],
      ),
    );
  }

  void _onVariationChanged(String? variation) {
    if (variation == null || variation == _data.zombossTypeName) return;
    _sync(extra: () => _data.zombossTypeName = variation);
  }

  String _displayName(BuildContext context, String key) {
    final name = ResourceNames.lookup(context, key);
    return name == key ? key : name;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (maxRow, maxCol) = _gridMaxIndices;

    if (_moduleObj == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _hasMultipleBattleModules
                ? (l10n?.zombossMultipleModuleSelectionHint ??
                      'Multiple Boss modules were found. Select the instance to edit from the module list in Level Settings.')
                : (l10n?.missingZombossBattleModule ??
                      'Missing ZombossLastStandMinigameProperties'),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final bases = ZombossBattleRepository.allZombosses;
    final currentBase = ZombossBattleRepository.getBase(_selectedBaseId);
    final variations = currentBase?.variations ?? <String>[];

    if (bases.isEmpty) {
      return Center(
        child: Text(l10n?.noZombossBattleFound ?? 'No zomboss found'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final issue
            in LevelIssueRegistry.forLevel(context, widget.levelFile).where(
              (issue) =>
                  issue.id == 'qigongMissingArmrack' ||
                  issue.id == 'cannonNonMechBossWarning' ||
                  issue.id == 'oakTrainNonMechBossWarning',
            ))
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: LevelIssueBanner(key: ValueKey(issue.id), issue: issue),
          ),
        Text(
          l10n?.zombossBattleSelection ?? 'Zomboss selection',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        if (currentBase != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ZombossMechBaseCard(
              baseId: currentBase.id,
              icon: currentBase.icon,
              compact: true,
              hideBorder: true,
              onTap: _openBaseSelection,
              trailing: Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 12),
        Tooltip(
          message: l10n?.zombossBattleVariationHint ?? '',
          child: SeparatedOptionPickerField<String>(
            labelText: l10n?.zombossBattleVariationLabel ?? 'Zomboss variation',
            value: variations.contains(_data.zombossTypeName)
                ? _data.zombossTypeName
                : (variations.isNotEmpty ? variations.first : null),
            items: variations
                .map(
                  (v) => SeparatedOptionPickerItem(
                    value: v,
                    label: _displayName(context, v),
                    subtitle: v,
                  ),
                )
                .toList(),
            enabled: variations.isNotEmpty,
            onChanged: _onVariationChanged,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n?.parameters ?? 'Parameters',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Tooltip(
          message: l10n?.zombossBattleStartingSunHint ?? '',
          child: EditorResponsiveInputField(
            label: l10n?.zombossBattleStartingSunLabel ?? 'Starting sun',
            decoration: editorInputDecoration(
              context,

              isFocused: _startingSunFocus.hasFocus,
            ),
            builder: (context, decoration) => TextFormField(
              autovalidateMode: AutovalidateMode.always,
              validator: (text) => validateEditorNumber(
                context,
                text,
                integer: true,
                min: 0,
                max: 9990,
              ),

              controller: _startingSunController,
              focusNode: _startingSunFocus,
              keyboardType: TextInputType.number,
              decoration: decoration,
              onChanged: (text) {
                final value = int.tryParse(text.trim());
                if (value != null && value.isFinite) {
                  _data.startingSun = value;
                  _saveData();
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        _StepperControl(
          label:
              l10n?.zombossBattleStartingPlantfoodLabel ??
              'Starting plant food',
          tooltip: l10n?.zombossBattleStartingPlantfoodHint ?? '',
          value: _data.startingPlantfood,
          onChanged: (val) => _sync(extra: () => _data.startingPlantfood = val),
          min: 0,
          max: 5,
        ),
        _StepperControl(
          label:
              l10n?.zombossBattleInitialGridColLabel ?? 'Initial grid column',
          tooltip: l10n?.zombossBattleInitialGridColHint ?? '',
          value: _data.zombossInitialGridCol,
          onChanged: (val) =>
              _sync(extra: () => _data.zombossInitialGridCol = val),
          min: 0,
          max: maxCol,
        ),
        _StepperControl(
          label: l10n?.zombossBattleInitialGridRowLabel ?? 'Initial grid row',
          tooltip: l10n?.zombossBattleInitialGridRowHint ?? '',
          value: _data.zombossInitialGridRow,
          onChanged: (val) =>
              _sync(extra: () => _data.zombossInitialGridRow = val),
          min: 0,
          max: maxRow,
        ),
        _StepperControl(
          label: l10n?.reservedColumnCount ?? 'Reserved column count',
          tooltip: l10n?.reservedColumnCountHint ?? '',
          value: _data.reservedColumnCount,
          onChanged: (val) =>
              _sync(extra: () => _data.reservedColumnCount = val),
          min: 0,
          max: 9,
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            l10n?.reservedColumnPreview ?? 'Reserved column preview',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: ReservedColumnPreviewGrid(
            gridRows: maxRow + 1,
            gridCols: maxCol + 1,
            reservedColumnCount: _data.reservedColumnCount,
          ),
        ),
        const SizedBox(height: 12),
        Tooltip(
          message: l10n?.zombossBattleSkipPlantingHint ?? '',
          child: EditorResponsiveActionRow(
            scaleBreakpointWithText: true,
            content: Text(
              l10n?.zombossBattleSkipPlantingLabel ?? 'Skip planting phase',
              style: theme.textTheme.bodyLarge,
            ),
            action: Switch(
              value: _data.skipPlanting,
              onChanged: (v) => _sync(extra: () => _data.skipPlanting = v),
            ),
          ),
        ),
      ],
    );
  }
}

class _StepperControl extends StatelessWidget {
  const _StepperControl({
    required this.label,
    required this.value,
    required this.onChanged,
    this.tooltip = '',
    this.min = 0,
    this.max = 100,
  });

  final String label;
  final String tooltip;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    return EditorResponsiveStepperRow(
      label: label,
      tooltip: tooltip,
      value: value,
      min: min,
      max: max,
      onChanged: onChanged,
    );
  }
}
