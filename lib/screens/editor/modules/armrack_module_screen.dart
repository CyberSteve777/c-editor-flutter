import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:flutter/material.dart';
import 'package:c_editor/data/armrack_type_catalog.dart';
import 'package:c_editor/data/grid_override_module_utils.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/widgets/asset_image.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/grid_override_placement_grid.dart';
import 'package:c_editor/widgets/grid_override_wave_groups_bar.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';

class ArmrackModuleScreen extends StatefulWidget {
  const ArmrackModuleScreen({
    super.key,
    required this.rtid,
    required this.levelFile,
    required this.onChanged,
    required this.onBack,
    this.initialModuleWave,
  });

  final String rtid;
  final PvzLevelFile levelFile;
  final VoidCallback onChanged;
  final VoidCallback onBack;
  final int? initialModuleWave;

  @override
  State<ArmrackModuleScreen> createState() => _ArmrackModuleScreenState();
}

class _ArmrackModuleScreenState extends State<ArmrackModuleScreen> {
  static const _objClass = 'ArmrackProperties';
  late String _alias;
  late PvzObject _moduleObj;
  late ArmrackPropertiesData _data;
  int _selectedIndex = -1;
  int _selectedX = 0;
  int _selectedY = 0;
  String _selectedType = kArmrackTypes.first.type;
  ArmrackOverrideWaveData? _overrideToDelete;

  int get _gridRows {
    final (rows, _) = LevelParser.getGridDimensionsFromFile(widget.levelFile);
    return rows;
  }

  int get _gridCols {
    final (_, cols) = LevelParser.getGridDimensionsFromFile(widget.levelFile);
    return cols;
  }

  ArmrackOverrideWaveData? get _selectedOverride {
    if (_selectedIndex < 0 || _selectedIndex >= _data.overrides.length) {
      return null;
    }
    return _data.overrides[_selectedIndex];
  }

  @override
  void initState() {
    super.initState();
    _alias = aliasFromRtid(widget.rtid);
    _loadData();
    _selectedIndex = _resolveInitialIndex();
  }

  int _resolveInitialIndex() {
    if (widget.initialModuleWave != null) {
      final idx = _data.overrides.indexWhere(
        (o) => o.wave == widget.initialModuleWave,
      );
      if (idx >= 0) return idx;
    }
    return _data.overrides.isEmpty ? -1 : 0;
  }

  void _loadData() {
    final alias = _alias;
    _moduleObj = widget.levelFile.objects.firstWhere(
      (o) => o.aliases?.contains(alias) == true,
      orElse: () => PvzObject(
        aliases: [alias],
        objClass: 'ArmrackProperties',
        objData: ArmrackPropertiesData().toJson(),
      ),
    );
    if (!widget.levelFile.objects.contains(_moduleObj)) {
      widget.levelFile.objects.add(_moduleObj);
    }
    try {
      _data = ArmrackPropertiesData.fromJson(
        Map<String, dynamic>.from(_moduleObj.objData as Map),
      );
    } catch (_) {
      _data = ArmrackPropertiesData();
    }
  }

  void _sync() {
    _moduleObj.objData = _data.toJson();
    widget.onChanged();
    setState(() {});
  }

  void _syncOverrides(List<ArmrackOverrideWaveData> overrides) {
    _data = ArmrackPropertiesData(overrides: overrides);
    _sync();
  }

  Future<void> _addOverride() async {
    if (_data.overrides.isNotEmpty &&
        !levelUsesWaveGenerator(widget.levelFile)) {
      final l10n = AppLocalizations.of(context);
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            l10n?.gridOverrideWaveSpawnUnsupportedTitle ??
                'Cannot spawn items by wave',
          ),
          content: Text(
            l10n?.gridOverrideModuleWaveSpawnTimelineNote ??
                'Wave Manager cannot spawn grid items by wave using this module.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n?.ok ?? 'OK'),
            ),
          ],
        ),
      );
      return;
    }
    final newOverride = ArmrackOverrideWaveData(
      wave: _data.overrides.isEmpty
          ? gridOverrideFirstWave
          : _data.overrides.last.wave + 1,
    );
    _syncOverrides([..._data.overrides, newOverride]);
    setState(() => _selectedIndex = _data.overrides.length - 1);
  }

  void _deleteOverride(ArmrackOverrideWaveData target) {
    _syncOverrides(_data.overrides.where((e) => e != target).toList());
    if (_selectedIndex >= _data.overrides.length) {
      _selectedIndex = _data.overrides.isEmpty
          ? -1
          : _data.overrides.length - 1;
    }
  }

  void _updateSelectedOverride(ArmrackOverrideWaveData updated) {
    if (_selectedIndex < 0 || _selectedIndex >= _data.overrides.length) return;
    final list = List<ArmrackOverrideWaveData>.from(_data.overrides);
    list[_selectedIndex] = updated;
    _syncOverrides(list);
  }

  void _writeSelectedItems(List<ArmrackOverrideItemData> items) {
    final current = _selectedOverride;
    if (current == null) return;
    _updateSelectedOverride(
      ArmrackOverrideWaveData(wave: current.wave, itemList: items),
    );
  }

  ArmrackOverrideItemData? _itemAt(int col, int row) {
    final items = _selectedOverride?.itemList ?? [];
    for (final item in items) {
      if (item.mX == col && item.mY == row) return item;
    }
    return null;
  }

  void _placeAt(int col, int row) {
    final items = _selectedOverride?.itemList ?? [];
    _selectedX = col;
    _selectedY = row;
    final next = List<ArmrackOverrideItemData>.from(items)
      ..removeWhere((e) => e.mX == col && e.mY == row)
      ..add(ArmrackOverrideItemData(mX: col, mY: row, type: _selectedType));
    _writeSelectedItems(next);
  }

  void _removeAt(int col, int row) {
    final item = _itemAt(col, row);
    if (item == null) return;
    final items = List<ArmrackOverrideItemData>.from(
      _selectedOverride?.itemList ?? [],
    )..remove(item);
    _writeSelectedItems(items);
  }

  void _handlePrimaryTap(int col, int row) {
    final existing = _itemAt(col, row);
    if (existing != null && existing.type == _selectedType) {
      setState(() {
        _selectedX = col;
        _selectedY = row;
      });
      return;
    }
    _placeAt(col, row);
  }

  void _handleAliasChanged(String newAlias) {
    renameLevelObjectAlias(
      levelFile: widget.levelFile,
      oldAlias: _alias,
      newAlias: newAlias,
      onChanged: widget.onChanged,
    );
    setState(() => _alias = newAlias);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final helpTitle = l10n?.armrackModuleHelpTitle ?? 'Weapon Stands module';
    final selected = _selectedOverride;
    final hasWaveGenerator = levelUsesWaveGenerator(widget.levelFile);
    final hasWaveManager = levelUsesWaveManager(widget.levelFile);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n?.back ?? 'Back',
          onPressed: widget.onBack,
        ),
        title: buildEditorObjectAppBarTitle(
          context: context,
          localizedName: resolveModuleTitleByObjClass(context, _objClass),
          isEvent: false,
          objClass: _objClass,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n?.tooltipAboutModule ?? 'About this module',
            onPressed: () => showEditorHelpDialog(
              context,
              isEvent: false,
              title: helpTitle,
              sections: [
                HelpSectionData(
                  title: l10n?.armrackModuleHelpOverview ?? 'Overview',
                  body:
                      l10n?.armrackModuleHelpOverviewBody ??
                      'Places weapon stands on the lawn. Wave 1 is the initial '
                          'preset (before the level starts); later wave groups '
                          'spawn during wave-generator waves using the N−1 rule.',
                ),
                HelpSectionData(
                  title: l10n?.armrackModuleHelpPlacement ?? 'Placement',
                  body:
                      l10n?.armrackModuleHelpPlacementBody ??
                      'Choose a stand type, then tap a tile to place it (one per tile). '
                          'Right-click or long-press a tile to remove its stand.',
                ),
                HelpSectionData(
                  title:
                      l10n?.gridOverrideModuleHelpWaveNumbering ??
                      'Wave numbering',
                  body:
                      l10n?.gridOverrideModuleHelpWaveNumberingBody ??
                      'Wave 1 is the initial preset: objects appear on the lawn '
                          'before the level starts. From wave 2 onward, module '
                          'wave N spawns when wave-generator wave N−1 begins '
                          '(wave 2 → generator wave 1, wave 3 → generator wave 2, …).',
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ModuleAliasInputField(
                  rtid: widget.rtid,
                  alias: _alias,
                  levelFile: widget.levelFile,
                  onAliasChanged: _handleAliasChanged,
                  onChanged: widget.onChanged,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n?.gridOverrideModuleAppearances ?? 'Wave groups',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                GridOverrideWaveGroupsBar(
                  itemCount: _data.overrides.length,
                  selectedIndex: _selectedIndex,
                  onSelected: (idx) => setState(() => _selectedIndex = idx),
                  onDeleteAt: (idx) =>
                      setState(() => _overrideToDelete = _data.overrides[idx]),
                  onAdd: _addOverride,
                  groupLabel: (idx) =>
                      l10n?.groupN(idx + 1) ?? 'Group ${idx + 1}',
                ),
                if (selected != null) ...[
                  const SizedBox(height: 24),
                  Card(
                    margin: EdgeInsets.zero,
                    key: ValueKey('armrack_panel_$_selectedIndex'),
                    child: Padding(
                      padding: kGridOverrideModuleSectionPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.groupN(_selectedIndex + 1) ??
                                'Group ${_selectedIndex + 1}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          EditorResponsiveInputField(
                            label:
                                l10n?.gridOverrideModuleWaveFieldOneBased ??
                                'Wave (1 = first wave)',
                            decoration: InputDecoration(
                              border: const OutlineInputBorder(),
                            ),
                            builder: (context, decoration) => TextFormField(
                              autovalidateMode: AutovalidateMode.always,
                              validator: (text) => validateEditorNumber(
                                context,
                                text,
                                integer: true,
                                min: 1,
                              ),

                              initialValue: '${selected.wave}',
                              decoration: decoration,
                              keyboardType: TextInputType.number,
                              onChanged: (v) {
                                final n = int.tryParse(v);
                                if (n != null && n.isFinite) {
                                  _updateSelectedOverride(
                                    ArmrackOverrideWaveData(
                                      wave: n,
                                      itemList: selected.itemList,
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          if (selected.wave == gridOverrideInitialWave) ...[
                            const SizedBox(height: 8),
                            Text(
                              l10n?.gridOverrideModuleInitialWaveNote ??
                                  'These objects are the initial preset and appear '
                                      'on the lawn before the level starts.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.tertiary,
                              ),
                            ),
                          ] else ...[
                            const SizedBox(height: 8),
                            if (hasWaveGenerator)
                              Text(
                                l10n?.gridOverrideModuleWaveSpawnNote(
                                      waveGeneratorWaveForModuleWave(
                                            selected.wave,
                                          ) ??
                                          selected.wave - 1,
                                    ) ??
                                    'This group spawns when wave-generator wave '
                                        '${waveGeneratorWaveForModuleWave(selected.wave) ?? selected.wave - 1} begins.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.tertiary,
                                ),
                              ),
                            if (!hasWaveGenerator || hasWaveManager) ...[
                              if (hasWaveGenerator) const SizedBox(height: 4),
                              Text(
                                l10n?.gridOverrideModuleWaveSpawnTimelineNote ??
                                    'These entries do not take effect in the '
                                        'wave manager tab.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.tertiary,
                                ),
                              ),
                            ],
                          ],
                          const SizedBox(height: 16),
                          Text(
                            l10n?.armrackModuleTypePalette ?? 'Stand type',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: kArmrackTypes.map((info) {
                              final typeSelected = _selectedType == info.type;
                              final resourceKey = 'armrack_${info.type}';
                              final label = ResourceNames.lookup(
                                context,
                                resourceKey,
                              );
                              final displayLabel = label != resourceKey
                                  ? label
                                  : info.type;
                              return InkWell(
                                onTap: () =>
                                    setState(() => _selectedType = info.type),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  width: 112,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: typeSelected
                                        ? theme.colorScheme.primaryContainer
                                        : theme
                                              .colorScheme
                                              .surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: typeSelected
                                          ? theme.colorScheme.primary
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 48,
                                        child: AssetImageWidget(
                                          assetPath:
                                              'assets/images/griditems/${info.iconFile}',
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        displayLabel,
                                        textAlign: TextAlign.center,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        info.type,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${l10n?.selectedPosition ?? "Selected position"}: R${_selectedY + 1} : C${_selectedX + 1}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GridOverridePlacementGrid(
                            gridRows: _gridRows,
                            gridCols: _gridCols,
                            selectedCol: _selectedX,
                            selectedRow: _selectedY,
                            onPrimaryTap: _handlePrimaryTap,
                            onRemoveAt: _removeAt,
                            cellImageAt: (col, row) {
                              final item = _itemAt(col, row);
                              if (item == null) return null;
                              return armrackIconAsset(item.type);
                            },
                            cellImageScaleAt: (col, row) {
                              final item = _itemAt(col, row);
                              if (item == null) return 1.0;
                              return armrackGridScale(item.type);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_overrideToDelete != null) _buildDeleteDialog(l10n),
        ],
      ),
    );
  }

  Widget _buildDeleteDialog(AppLocalizations? l10n) {
    final target = _overrideToDelete!;
    final index = _data.overrides.indexOf(target);
    return AlertDialog(
      title: Text(l10n?.removeItem ?? 'Remove item'),
      content: Text(
        l10n?.removeItemConfirm(l10n.groupN(index + 1)) ??
            'Remove group ${index + 1}?',
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() => _overrideToDelete = null),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        TextButton(
          onPressed: () {
            _deleteOverride(target);
            setState(() => _overrideToDelete = null);
          },
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: Text(l10n?.remove ?? 'Remove'),
        ),
      ],
    );
  }
}
