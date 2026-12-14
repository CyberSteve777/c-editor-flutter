import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:flutter/material.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';

/// Heian Wind module editor. Configures winds that affect zombies on waves.
class HeianWindModuleScreen extends StatefulWidget {
  const HeianWindModuleScreen({
    super.key,
    required this.rtid,
    required this.levelFile,
    required this.onChanged,
    required this.onBack,
    this.initialWaveNumber,
  });

  final String rtid;
  final PvzLevelFile levelFile;
  final VoidCallback onChanged;
  final VoidCallback onBack;
  final int? initialWaveNumber;

  @override
  State<HeianWindModuleScreen> createState() => _HeianWindModuleScreenState();
}

class _HeianWindModuleScreenState extends State<HeianWindModuleScreen> {
  static const _objClass = 'HeianWindModuleProperties';
  late String _alias;
  late PvzObject _moduleObj;
  late HeianWindModulePropertiesData _data;
  int _selectedWaveIndex = -1;
  HeianWindWaveWindInfoData? _waveToDelete;

  int get _gridRows {
    final (rows, _) = LevelParser.getGridDimensionsFromFile(widget.levelFile);
    return rows;
  }

  @override
  void initState() {
    super.initState();
    _alias = aliasFromRtid(widget.rtid);
    _loadData();
    _selectedWaveIndex = _resolveInitialIndex();
  }

  int _resolveInitialIndex() {
    if (widget.initialWaveNumber != null) {
      final idx = _data.waveWindInfos.indexWhere(
        (w) => w.waveNumber == widget.initialWaveNumber,
      );
      if (idx >= 0) return idx;
    }
    return _data.waveWindInfos.isEmpty ? -1 : 0;
  }

  void _loadData() {
    final alias = _alias;
    _moduleObj = widget.levelFile.objects.firstWhere(
      (o) => o.aliases?.contains(alias) == true,
      orElse: () => PvzObject(
        aliases: [alias],
        objClass: 'HeianWindModuleProperties',
        objData: HeianWindModulePropertiesData().toJson(),
      ),
    );
    if (!widget.levelFile.objects.contains(_moduleObj)) {
      widget.levelFile.objects.add(_moduleObj);
    }
    try {
      _data = HeianWindModulePropertiesData.fromJson(
        Map<String, dynamic>.from(_moduleObj.objData as Map),
      );
    } catch (_) {
      _data = HeianWindModulePropertiesData();
    }
  }

  void _sync() {
    _moduleObj.objData = _data.toJson();
    widget.onChanged();
    setState(() {});
  }

  void _addWave() {
    final newWave = HeianWindWaveWindInfoData(
      waveNumber: _data.waveWindInfos.isEmpty
          ? 0
          : _data.waveWindInfos.last.waveNumber + 1,
      windDelay: 3,
      windInfos: [],
    );
    _data = HeianWindModulePropertiesData(
      waveWindInfos: [..._data.waveWindInfos, newWave],
    );
    _sync();
    setState(() => _selectedWaveIndex = _data.waveWindInfos.length - 1);
  }

  void _deleteWave(HeianWindWaveWindInfoData target) {
    _data = HeianWindModulePropertiesData(
      waveWindInfos: _data.waveWindInfos.where((e) => e != target).toList(),
    );
    _sync();
    if (_selectedWaveIndex >= _data.waveWindInfos.length) {
      _selectedWaveIndex = _data.waveWindInfos.isEmpty
          ? -1
          : _data.waveWindInfos.length - 1;
    }
  }

  void _updateWave(int index, HeianWindWaveWindInfoData updated) {
    if (index < 0 || index >= _data.waveWindInfos.length) return;
    final list = List<HeianWindWaveWindInfoData>.from(_data.waveWindInfos);
    list[index] = updated;
    _data = HeianWindModulePropertiesData(waveWindInfos: list);
    _sync();
  }

  void _addWind(int waveIndex) {
    if (waveIndex < 0 || waveIndex >= _data.waveWindInfos.length) return;
    final wave = _data.waveWindInfos[waveIndex];
    final winds = [...wave.windInfos, HeianWindInfoData()];
    _updateWave(
      waveIndex,
      HeianWindWaveWindInfoData(
        waveNumber: wave.waveNumber,
        windDelay: wave.windDelay,
        windInfos: winds,
      ),
    );
  }

  void _removeWind(int waveIndex, int windIndex) {
    if (waveIndex < 0 || waveIndex >= _data.waveWindInfos.length) return;
    final wave = _data.waveWindInfos[waveIndex];
    final winds = List<HeianWindInfoData>.from(wave.windInfos)
      ..removeAt(windIndex);
    _updateWave(
      waveIndex,
      HeianWindWaveWindInfoData(
        waveNumber: wave.waveNumber,
        windDelay: wave.windDelay,
        windInfos: winds,
      ),
    );
  }

  void _updateWind(int waveIndex, int windIndex, HeianWindInfoData updated) {
    if (waveIndex < 0 || waveIndex >= _data.waveWindInfos.length) return;
    final wave = _data.waveWindInfos[waveIndex];
    final winds = List<HeianWindInfoData>.from(wave.windInfos);
    if (windIndex < 0 || windIndex >= winds.length) return;
    winds[windIndex] = updated;
    _updateWave(
      waveIndex,
      HeianWindWaveWindInfoData(
        waveNumber: wave.waveNumber,
        windDelay: wave.windDelay,
        windInfos: winds,
      ),
    );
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
    final helpTitle = l10n?.heianWindModuleHelpTitle ?? 'Heian Wind help';
    final selectedWave =
        _selectedWaveIndex >= 0 &&
            _selectedWaveIndex < _data.waveWindInfos.length
        ? _data.waveWindInfos[_selectedWaveIndex]
        : null;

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
                  title: l10n?.heianWindModuleHelpOverview ?? 'Overview',
                  body:
                      l10n?.heianWindModuleHelpOverviewBody ??
                      'Configures winds on specific waves. Winds push zombies and can summon tornados on single rows that carry zombies forward and blow away plants.',
                ),
                HelpSectionData(
                  title: l10n?.heianWindModuleHelpDistance ?? 'Distance',
                  body:
                      l10n?.heianWindModuleHelpDistanceBody ??
                      'Distance of 50 equals one grid cell. Negative values move zombies to the left; positive values move them to the right.',
                ),
                HelpSectionData(
                  title: l10n?.heianWindModuleHelpRow ?? 'Row',
                  body:
                      l10n?.heianWindModuleHelpRowBody ??
                      'You can specify any row or all rows at once. Winds on single rows also summon a tornado that carries zombies forward and blows away a plant.',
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
                  l10n?.heianWindModuleAppearances ?? 'Appearances',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ..._data.waveWindInfos.asMap().entries.map((e) {
                      final idx = e.key;
                      final w = e.value;
                      final isSelected = _selectedWaveIndex == idx;
                      return InkWell(
                        onTap: () => setState(() => _selectedWaveIndex = idx),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primaryContainer
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n?.groupN(idx + 1) ?? 'Group ${idx + 1}',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                ),
                                onPressed: () =>
                                    setState(() => _waveToDelete = w),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 28,
                                  minHeight: 28,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    Material(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: _addWave,
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(Icons.add, size: 24),
                        ),
                      ),
                    ),
                  ],
                ),
                if (selectedWave != null) ...[
                  const SizedBox(height: 24),
                  Card(
                    key: ValueKey('heian_wave_panel_$_selectedWaveIndex'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.groupN(_selectedWaveIndex + 1) ??
                                'Group ${_selectedWaveIndex + 1}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          EditorResponsiveFieldRow(
                            children: [
                              Expanded(
                                flex: 2,
                                child: EditorResponsiveInputField(
                                  label: l10n?.heianWindModuleWaves ?? 'Wave',
                                  decoration: InputDecoration(
                                    hintText:
                                        l10n?.heianWindModuleWavesHint ??
                                        '0-based',
                                    border: const OutlineInputBorder(),
                                  ),
                                  builder: (context, decoration) =>
                                      TextFormField(
                                        autovalidateMode:
                                            AutovalidateMode.always,
                                        validator: (text) =>
                                            validateEditorNumber(
                                              context,
                                              text,
                                              integer: true,
                                              min: 0,
                                            ),

                                        initialValue:
                                            '${selectedWave.waveNumber}',
                                        decoration: decoration,
                                        keyboardType: TextInputType.number,
                                        onChanged: (v) {
                                          final n = int.tryParse(v);
                                          if (n != null && n.isFinite) {
                                            _updateWave(
                                              _selectedWaveIndex,
                                              HeianWindWaveWindInfoData(
                                                waveNumber: n,
                                                windDelay:
                                                    selectedWave.windDelay,
                                                windInfos:
                                                    selectedWave.windInfos,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: EditorResponsiveInputField(
                                  label:
                                      l10n?.heianWindModuleWindDelay ??
                                      'Wind delay',
                                  decoration: InputDecoration(
                                    hintText:
                                        l10n?.heianWindModuleWindDelayHint ??
                                        'Unit: seconds',
                                    border: const OutlineInputBorder(),
                                  ),
                                  builder: (context, decoration) =>
                                      TextFormField(
                                        autovalidateMode:
                                            AutovalidateMode.always,
                                        validator: (text) =>
                                            validateEditorNumber(
                                              context,
                                              text,
                                              integer: true,
                                              min: 0,
                                            ),

                                        initialValue:
                                            '${selectedWave.windDelay}',
                                        decoration: decoration,
                                        keyboardType: TextInputType.number,
                                        onChanged: (v) {
                                          final n = int.tryParse(v);
                                          if (n != null && n.isFinite) {
                                            _updateWave(
                                              _selectedWaveIndex,
                                              HeianWindWaveWindInfoData(
                                                waveNumber:
                                                    selectedWave.waveNumber,
                                                windDelay: n,
                                                windInfos:
                                                    selectedWave.windInfos,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n?.heianWindModuleWindEntries ?? 'Wind entries',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...selectedWave.windInfos.asMap().entries.map((e) {
                            final windIdx = e.key;
                            final wind = e.value;
                            return _buildWindEntry(
                              theme,
                              l10n,
                              _selectedWaveIndex,
                              windIdx,
                              wind,
                              (updated) => _updateWind(
                                _selectedWaveIndex,
                                windIdx,
                                updated,
                              ),
                              () => _removeWind(_selectedWaveIndex, windIdx),
                            );
                          }),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const SizedBox(width: 52),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _addWind(_selectedWaveIndex),
                                  icon: const Icon(Icons.add, size: 18),
                                  label: Text(
                                    l10n?.heianWindModuleAddWind ?? 'Add wind',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const SizedBox(width: 40),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_waveToDelete != null) _buildDeleteDialog(),
        ],
      ),
    );
  }

  Widget _buildWindEntry(
    ThemeData theme,
    AppLocalizations? l10n,
    int appearanceIndex,
    int windIndex,
    HeianWindInfoData wind,
    void Function(HeianWindInfoData) onUpdate,
    VoidCallback onRemove,
  ) {
    final dropdownValue = wind.row >= -1 && wind.row < _gridRows
        ? wind.row
        : -1;
    return Card(
      key: ValueKey('heian_wind_${appearanceIndex}_$windIndex'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 52,
              child: Center(
                child: Text(
                  '${windIndex + 1})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EditorResponsiveFieldRow(
                    children: [
                      EditorResponsiveInputField(
                        label: l10n?.heianWindModuleRow ?? 'Row',
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        builder: (context, decoration) =>
                            DropdownButtonFormField<int>(
                              isExpanded: true,
                              initialValue: dropdownValue,
                              decoration: decoration,
                              items: [
                                DropdownMenuItem(
                                  value: -1,
                                  child: Text(
                                    l10n?.heianWindModuleAllRows ?? 'All rows',
                                  ),
                                ),
                                ...List.generate(
                                  _gridRows,
                                  (i) => DropdownMenuItem(
                                    value: i,
                                    child: Text(
                                      l10n?.rowN(i + 1) ?? 'Row ${i + 1}',
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  onUpdate(
                                    HeianWindInfoData(
                                      row: v,
                                      affectZombies: wind.affectZombies,
                                      distance: wind.distance,
                                      moveTime: wind.moveTime,
                                    ),
                                  );
                                }
                              },
                            ),
                      ),
                      const SizedBox(width: 12),
                      EditorResponsiveInputField(
                        label:
                            l10n?.heianWindModuleAffectZombies ??
                            'Affect zombies',
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        builder: (context, decoration) => TextFormField(
                          autovalidateMode: AutovalidateMode.always,
                          validator: (text) => validateEditorNumber(
                            context,
                            text,
                            integer: true,
                            min: 0,
                          ),

                          initialValue: '${wind.affectZombies}',
                          decoration: decoration,
                          keyboardType: TextInputType.number,
                          onChanged: (v) {
                            final n = int.tryParse(v);
                            if (n != null && n.isFinite) {
                              onUpdate(
                                HeianWindInfoData(
                                  row: wind.row,
                                  affectZombies: n,
                                  distance: wind.distance,
                                  moveTime: wind.moveTime,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  EditorResponsiveFieldRow(
                    children: [
                      EditorResponsiveInputField(
                        label: l10n?.heianWindModuleDistance ?? 'Distance',
                        decoration: InputDecoration(
                          hintText:
                              l10n?.heianWindModuleDistanceHint ??
                              '50 = 1 cell',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        builder: (context, decoration) => TextFormField(
                          initialValue: '${wind.distance}',
                          decoration: decoration,
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: true,
                            decimal: true,
                          ),
                          onChanged: (v) {
                            final n = double.tryParse(v);
                            if (n != null) {
                              onUpdate(
                                HeianWindInfoData(
                                  row: wind.row,
                                  affectZombies: wind.affectZombies,
                                  distance: n,
                                  moveTime: wind.moveTime,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      EditorResponsiveInputField(
                        label: l10n?.heianWindModuleMoveTime ?? 'Move time',
                        decoration: InputDecoration(
                          hintText:
                              l10n?.heianWindModuleMoveTimeHint ??
                              'Unit: seconds',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        builder: (context, decoration) => TextFormField(
                          autovalidateMode: AutovalidateMode.always,
                          validator: (text) => validateEditorNumber(
                            context,
                            text,
                            min: 0,
                            minExclusive: true,
                          ),

                          initialValue: '${wind.moveTime}',
                          decoration: decoration,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (v) {
                            final n = double.tryParse(v);
                            if (n != null && n.isFinite) {
                              onUpdate(
                                HeianWindInfoData(
                                  row: wind.row,
                                  affectZombies: wind.affectZombies,
                                  distance: wind.distance,
                                  moveTime: n,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 40,
              child: Center(
                child: IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: onRemove,
                  tooltip: l10n?.delete ?? 'Delete',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeleteDialog() {
    final l10n = AppLocalizations.of(context);
    final wave = _waveToDelete!;
    return AlertDialog(
      title: Text(l10n?.removeItem ?? 'Remove item'),
      content: Text(
        (l10n?.removeItemConfirm(
              l10n.groupN(_data.waveWindInfos.indexOf(wave) + 1),
            )) ??
            'Remove appearance ${_data.waveWindInfos.indexOf(wave) + 1}?',
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() => _waveToDelete = null),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        TextButton(
          onPressed: () {
            _deleteWave(wave);
            setState(() => _waveToDelete = null);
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
