import 'package:c_editor/data/ice_road_tile_data.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';
import 'package:c_editor/widgets/ice_road_tile_preview.dart';
import 'package:c_editor/widgets/responsive_segmented_button.dart';
import 'package:flutter/material.dart';

class IceRoadTileModuleScreen extends StatefulWidget {
  const IceRoadTileModuleScreen({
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
  State<IceRoadTileModuleScreen> createState() =>
      _IceRoadTileModuleScreenState();
}

class _IceRoadTileModuleScreenState extends State<IceRoadTileModuleScreen> {
  late String _alias;
  late PvzObject _moduleObj;
  late IceRoadTileData _data;
  late int _gridCols;
  late int _gridRows;
  IceRoadTileKind _selectedKind = IceRoadTileKind.trail;
  IceRoadTilePosition? _selectedPosition;
  final List<int> _timeIds = [];
  int _nextTimeId = 0;

  @override
  void initState() {
    super.initState();
    _alias = aliasFromRtid(widget.rtid);
    final isDeepSea = LevelParser.isDeepSeaLawnFromFile(widget.levelFile);
    _gridCols = isDeepSea ? 10 : 9;
    _gridRows = isDeepSea ? 6 : 5;
    _moduleObj = widget.levelFile.objects.firstWhere(
      (object) => object.aliases?.contains(_alias) == true,
      orElse: () => PvzObject(
        aliases: [_alias],
        objClass: IceRoadTileData.objClass,
        objData: IceRoadTileData().toJson(),
      ),
    );
    if (!widget.levelFile.objects.contains(_moduleObj)) {
      widget.levelFile.objects.add(_moduleObj);
    }
    _data = IceRoadTileData.fromJson(
      Map<String, dynamic>.from(_moduleObj.objData as Map),
    );
    for (final _ in _data.blizzardTimes) {
      _timeIds.add(_nextTimeId++);
    }
  }

  void _sync() {
    _data.ensurePlatformResources();
    _moduleObj.objData = _data.toJson();
    widget.onChanged();
    setState(() {});
  }

  void _handleAliasChanged(String alias) {
    renameLevelObjectAlias(
      levelFile: widget.levelFile,
      oldAlias: _alias,
      newAlias: alias,
      onChanged: widget.onChanged,
    );
    setState(() => _alias = alias);
  }

  void _toggleTile(int column, int row) {
    _selectedPosition = IceRoadTilePosition(column: column, row: row);
    _data.toggleTile(_selectedKind, column, row);
    _sync();
  }

  bool _isInside(IceRoadTilePosition position) =>
      position.column >= 0 &&
      position.column < _gridCols &&
      position.row >= 0 &&
      position.row < _gridRows;

  void _addTime() {
    _data.addBlizzardTime(0);
    _timeIds.add(_nextTimeId++);
    _sync();
  }

  void _setTime(int id, num seconds) {
    final index = _timeIds.indexOf(id);
    if (index < 0) return;
    _data.setBlizzardTime(index, seconds);
    _sync();
  }

  void _removeTime(int id) {
    final index = _timeIds.indexOf(id);
    if (index < 0) return;
    _data.removeBlizzardTime(index);
    _timeIds.removeAt(index);
    _sync();
  }

  Future<void> _confirmClear() async {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n?.iceRoadClearTitle ?? 'Clear all ice road settings?'),
        content: Text(
          l10n?.iceRoadClearMessage ??
              'Remove all ice trails, planting platforms and blizzard times, including positions outside the lawn. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            child: Text(l10n?.clearAll ?? 'Clear all'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _data.clear();
    _timeIds.clear();
    _selectedPosition = null;
    _sync();
  }

  void _showHelp() {
    final l10n = AppLocalizations.of(context);
    showEditorHelpDialog(
      context,
      isEvent: false,
      title:
          l10n?.moduleTitle_IceRoadTileModuleProperties ??
          'Jingle Bells Ice Trails',
      themeColor: Theme.of(context).colorScheme.primary,
      sections: [
        HelpSectionData(
          title: l10n?.overview ?? 'Overview',
          body:
              l10n?.iceRoadHelpOverview ??
              'Configure ice trails, frostproof planting platforms and blizzard times.',
        ),
        HelpSectionData(
          title: l10n?.iceRoadHelpPlacementTitle ?? 'Placement instructions',
          body:
              l10n?.iceRoadHelpPlacement ??
              'Select a type, then tap a cell to add it. Tap again to remove it. Both types may share a cell, but the game creates only the planting platform.\nWhen editing JSON manually, rows (mY) and columns (mX) are zero-based. For example, mX: 0 is the first column from the left.',
        ),
        HelpSectionData(
          title: l10n?.iceRoadTrailsLabel ?? 'Ice trails',
          body:
              l10n?.iceRoadHelpTrails ??
              'Ice trails freeze the selected lawn cells. Configure their positions on the grid.',
        ),
        HelpSectionData(
          title: l10n?.iceRoadPlatformsLabel ?? 'Frostproof planting platforms',
          body:
              l10n?.iceRoadHelpPlatforms ??
              'Platforms allow planting on frozen cells. When both types occupy a cell, the game creates the platform first.',
        ),
      ],
    );
  }

  String _kindLabel(AppLocalizations? l10n, IceRoadTileKind kind) =>
      kind == IceRoadTileKind.trail
      ? l10n?.iceRoadTrailsLabel ?? 'Ice trails'
      : l10n?.iceRoadPlatformsLabel ?? 'Frostproof planting platforms';

  Color _kindColor(IceRoadTileKind kind) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return kind == IceRoadTileKind.trail
        ? (isDark ? Colors.lightBlue.shade200 : Colors.blue.shade700)
        : (isDark ? Colors.orange.shade200 : Colors.deepOrange.shade700);
  }

  IconData _kindIcon(IceRoadTileKind kind) =>
      kind == IceRoadTileKind.trail ? Icons.ac_unit : Icons.yard;

  String _positionLabel(AppLocalizations? l10n, IceRoadTilePosition position) =>
      l10n?.gridPositionLabel(
        '${position.row + 1}',
        '${position.column + 1}',
      ) ??
      'Row ${position.row + 1}, column ${position.column + 1}';

  Widget _buildGrid(AppLocalizations? l10n) {
    final colors = Theme.of(context).colorScheme;
    return scaleTableForDesktop(
      context: context,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: AspectRatio(
            aspectRatio: _gridCols / _gridRows,
            child: Material(
              color: colors.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: colors.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: List.generate(
                  _gridRows,
                  (row) => Expanded(
                    child: Row(
                      children: List.generate(_gridCols, (column) {
                        final trail = _data.hasTile(
                          IceRoadTileKind.trail,
                          column,
                          row,
                        );
                        final platform = _data.hasTile(
                          IceRoadTileKind.platform,
                          column,
                          row,
                        );
                        final selected =
                            _selectedPosition?.column == column &&
                            _selectedPosition?.row == row;
                        final position = IceRoadTilePosition(
                          column: column,
                          row: row,
                        );
                        final enabled = l10n?.pluginEnabled ?? 'Enabled';
                        final disabled = l10n?.pluginDisabled ?? 'Disabled';
                        final description =
                            '${_positionLabel(l10n, position)}; '
                            '${_kindLabel(l10n, IceRoadTileKind.trail)}: ${trail ? enabled : disabled}; '
                            '${_kindLabel(l10n, IceRoadTileKind.platform)}: ${platform ? enabled : disabled}';
                        return Expanded(
                          child: Semantics(
                            button: true,
                            selected: selected,
                            label: description,
                            excludeSemantics: true,
                            onTap: () => _toggleTile(column, row),
                            child: InkWell(
                              key: ValueKey('ice-road-cell-$column-$row'),
                              onTap: () => _toggleTile(column, row),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (trail || platform)
                                    IceRoadTilePreview(
                                      kind: platform
                                          ? IceRoadTileKind.platform
                                          : IceRoadTileKind.trail,
                                    ),
                                  if (trail && platform)
                                    Positioned(
                                      top: 2,
                                      right: 2,
                                      child: Icon(
                                        Icons.ac_unit,
                                        size: 14,
                                        color: _kindColor(
                                          IceRoadTileKind.trail,
                                        ),
                                      ),
                                    ),
                                  IgnorePointer(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: selected
                                              ? colors.primary
                                              : colors.outlineVariant,
                                          width: selected ? 2 : 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(AppLocalizations? l10n) {
    final theme = Theme.of(context);
    final hasConfiguration =
        _data.blizzardTimes.isNotEmpty ||
        IceRoadTileKind.values.any((kind) => _data.positions(kind).isNotEmpty);
    return Card(
      key: const ValueKey('ice-road-summary'),
      color: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: EditorResponsiveActionRow(
          scaleBreakpointWithText: true,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final kind in IceRoadTileKind.values)
                Text(
                  '${_kindLabel(l10n, kind)}: ${_data.positions(kind).length}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          action: FilledButton.icon(
            key: const ValueKey('ice-road-clear-all'),
            onPressed: hasConfiguration ? _confirmClear : null,
            icon: const Icon(Icons.delete_outline, size: 18),
            label: Text(l10n?.clearAll ?? 'Clear all'),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOutsidePositions(AppLocalizations? l10n) {
    final outside = <(IceRoadTileKind, IceRoadTilePosition)>[
      for (final kind in IceRoadTileKind.values)
        for (final position in _data.positions(kind))
          if (!_isInside(position)) (kind, position),
    ];
    if (outside.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n?.iceRoadOutsideLawn ?? 'Imported positions outside the lawn',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (kind, position) in outside)
                  Chip(
                    avatar: Icon(_kindIcon(kind), size: 20),
                    label: Text(
                      '${_kindLabel(l10n, kind)} · ${_positionLabel(l10n, position)}',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimes(AppLocalizations? l10n) {
    final times = _data.blizzardTimes;
    return Card(
      key: const ValueKey('ice-road-times'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n?.iceRoadBlizzardsLabel ?? 'Blizzard times'} (${times.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (var index = 0; index < times.length; index++)
              _BlizzardTimeField(
                key: ValueKey('ice-road-time-row-${_timeIds[index]}'),
                id: _timeIds[index],
                number: index + 1,
                initialValue: times[index],
                onChanged: (seconds) => _setTime(_timeIds[index], seconds),
                onDelete: () => _removeTime(_timeIds[index]),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const ValueKey('ice-road-add-time'),
              onPressed: _addTime,
              icon: const Icon(Icons.add),
              label: Text(l10n?.iceRoadAddTime ?? 'Add blizzard time'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n?.back ?? 'Back',
          onPressed: widget.onBack,
        ),
        title: buildEditorObjectAppBarTitle(
          context: context,
          localizedName:
              l10n?.moduleTitle_IceRoadTileModuleProperties ??
              'Jingle Bells Ice Trails',
          isEvent: false,
          objClass: IceRoadTileData.objClass,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n?.tooltipAboutModule ?? 'About this module',
            onPressed: _showHelp,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ModuleAliasInputField(
              rtid: widget.rtid,
              alias: _alias,
              levelFile: widget.levelFile,
              onAliasChanged: _handleAliasChanged,
              onChanged: widget.onChanged,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ResponsiveSegmentedButton<IceRoadTileKind>(
                      child: SegmentedButton<IceRoadTileKind>(
                        segments: [
                          for (final kind in IceRoadTileKind.values)
                            ButtonSegment(
                              value: kind,
                              icon: Icon(_kindIcon(kind)),
                              label: Text(
                                _kindLabel(l10n, kind),
                                key: ValueKey('ice-road-kind-${kind.name}'),
                              ),
                            ),
                        ],
                        selected: {_selectedKind},
                        onSelectionChanged: (selection) =>
                            setState(() => _selectedKind = selection.first),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildGrid(l10n),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildOutsidePositions(l10n),
            _buildTimes(l10n),
            const SizedBox(height: 16),
            _buildSummary(l10n),
          ],
        ),
      ),
    );
  }
}

/// Owns the controller independently of the source list index. A partial edit
/// such as `1.` keeps its text, selection and focus after any module update.
class _BlizzardTimeField extends StatefulWidget {
  const _BlizzardTimeField({
    super.key,
    required this.id,
    required this.number,
    required this.initialValue,
    required this.onChanged,
    required this.onDelete,
  });

  final int id;
  final int number;
  final dynamic initialValue;
  final ValueChanged<num> onChanged;
  final VoidCallback onDelete;

  @override
  State<_BlizzardTimeField> createState() => _BlizzardTimeFieldState();
}

class _BlizzardTimeFieldState extends State<_BlizzardTimeField> {
  late final TextEditingController _controller;
  late bool _isValid;

  @override
  void initState() {
    super.initState();
    final value = widget.initialValue;
    _controller = TextEditingController(text: value.toString());
    _isValid = value is num && value.isFinite && value >= 0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleChanged(String text) {
    final seconds = num.tryParse(text.trim());
    final isValid = seconds != null && seconds.isFinite && seconds >= 0;
    if (isValid != _isValid) setState(() => _isValid = isValid);
    if (seconds != null && seconds.isFinite) widget.onChanged(seconds);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final numberStyle = theme.textTheme.titleMedium;
    final label = l10n?.iceRoadTimeLabel ?? 'Trigger time (seconds)';
    final error =
        l10n?.iceRoadTimeError ??
        'Enter a finite number of seconds greater than or equal to 0';
    final number = Text('#${widget.number}', style: numberStyle);
    final deleteButton = IconButton(
      key: ValueKey('ice-road-remove-time-${widget.id}'),
      onPressed: widget.onDelete,
      tooltip: l10n?.delete ?? 'Delete',
      icon: const Icon(Icons.delete_outline),
    );
    final field = Semantics(
      label: label,
      child: TextFormField(
        key: ValueKey('ice-road-time-${widget.id}'),
        controller: _controller,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          enabledBorder: _isValid
              ? null
              : OutlineInputBorder(
                  borderSide: BorderSide(color: theme.colorScheme.error),
                ),
          focusedBorder: _isValid
              ? null
              : OutlineInputBorder(
                  borderSide: BorderSide(
                    color: theme.colorScheme.error,
                    width: 2,
                  ),
                ),
        ),
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        onChanged: _handleChanged,
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scaler = MediaQuery.textScalerOf(context);
          final numberPainter = TextPainter(
            text: TextSpan(text: '#${widget.number}', style: numberStyle),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          )..layout();
          final numberWidth = numberPainter.width;
          numberPainter.dispose();
          final scale = scaler.scale(16) / 16;
          final minFieldWidth = 140 * (scale < 1 ? 1 : scale);
          final compact =
              constraints.maxWidth < numberWidth + minFieldWidth + 72;
          final inputInset = EdgeInsetsDirectional.only(
            start: compact ? 0 : numberWidth + 12,
            end: compact ? 0 : 60,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              compact
                  ? Row(children: [number, const Spacer(), deleteButton])
                  : const SizedBox.shrink(),
              SizedBox(height: compact ? 8 : 0),
              Padding(
                padding: inputInset,
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (!compact) ...[number, const SizedBox(width: 12)],
                  Expanded(
                    key: const ValueKey('ice-road-time-input'),
                    child: field,
                  ),
                  if (!compact) ...[const SizedBox(width: 12), deleteButton],
                ],
              ),
              if (!_isValid) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: inputInset,
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
