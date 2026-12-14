import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/placement_json_preserver.dart';
import 'package:c_editor/data/repository/grid_item_repository.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';

/// Steam Ages smoke pollution module editor (SmokeManhole placements).
class SmokePollutionModuleScreen extends StatefulWidget {
  const SmokePollutionModuleScreen({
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
  State<SmokePollutionModuleScreen> createState() =>
      _SmokePollutionModuleScreenState();
}

class _SmokePollutionModuleScreenState
    extends State<SmokePollutionModuleScreen> {
  static const _objClass = 'SmokePollutionModuleProperties';
  late String _alias;
  static const _gridItemType = SmokePollutionModulePropertiesData.gridItemType;

  late PvzObject _moduleObj;
  late SmokePollutionModulePropertiesData _data;
  late PlacementJsonPreserver<SmokeManholeEntryData> _json;
  int _selectedX = 0;
  int _selectedY = 0;
  SmokeManholeEntryData? _itemToDelete;

  bool get _isDeepSeaLawn =>
      LevelParser.isDeepSeaLawnFromFile(widget.levelFile);

  int get _gridCols => _isDeepSeaLawn ? 10 : 9;
  int get _gridRows => _isDeepSeaLawn ? 6 : 5;

  @override
  void initState() {
    super.initState();
    _alias = aliasFromRtid(widget.rtid);
    _loadData();
  }

  void _loadData() {
    final alias = _alias;
    final existing = widget.levelFile.objects.firstWhereOrNull(
      (o) => o.aliases?.contains(alias) == true,
    );
    if (existing != null) {
      _moduleObj = existing;
    } else {
      _moduleObj = PvzObject(
        aliases: [alias],
        objClass: 'SmokePollutionModuleProperties',
        objData: SmokePollutionModulePropertiesData().toJson(),
      );
      widget.levelFile.objects.add(_moduleObj);
    }
    try {
      _data = SmokePollutionModulePropertiesData.fromJson(
        Map<String, dynamic>.from(_moduleObj.objData as Map),
      );
    } catch (_) {
      _data = SmokePollutionModulePropertiesData();
    }
    _json = PlacementJsonPreserver(
      moduleJson: _moduleObj.objData is Map
          ? Map<String, dynamic>.from(_moduleObj.objData as Map)
          : {},
      items: _data.smokeManholeList,
      fieldName: 'SmokeManholeList',
      itemFields: {'GridColumn', 'GridRow', 'StartTime'},
      moduleFields: {'GridItem'},
    );
  }

  void _sync() {
    _moduleObj.objData = _json.encode(
      moduleJson: _data.toJson(),
      items: _data.smokeManholeList,
      itemJson: (item) => item.toJson(),
    );
    widget.onChanged();
    setState(() {});
  }

  void _copyManhole(SmokeManholeEntryData item) {
    if (!_data.smokeManholeList.contains(item)) return;
    final copy = SmokeManholeEntryData.fromJson(item.toJson());
    _json.copyExtras(item, copy);
    _data.smokeManholeList.add(copy);
    _sync();
  }

  void _moveManhole(Object raw, int x, int y) {
    if (raw is! SmokeManholeEntryData ||
        !_data.smokeManholeList.contains(raw)) {
      return;
    }
    if (raw.gridColumn == x && raw.gridRow == y) return;
    raw.gridColumn = x;
    raw.gridRow = y;
    _selectedX = x;
    _selectedY = y;
    _sync();
  }

  Widget _dragManhole(SmokeManholeEntryData? item, Widget child) => item == null
      ? child
      : PlacementDraggable(
          key: ObjectKey(item),
          scope: this,
          item: item,
          feedback: GridItemIcon(
            typeName: _gridItemType,
            size: 48,
            fit: BoxFit.contain,
            borderRadius: 0,
          ),
          child: child,
        );

  Widget _manholeCell(
    SmokeManholeEntryData? item,
    int x,
    int y,
    Widget child,
  ) => PlacementDropTarget(
    key: ValueKey('smokePlacementCell-$x-$y'),
    scope: this,
    column: x,
    row: y,
    onMove: _moveManhole,
    child: _dragManhole(item, child),
  );

  void _addManhole() {
    _data = SmokePollutionModulePropertiesData(
      gridItem: _data.gridItem,
      smokeManholeList: [
        ..._data.smokeManholeList,
        SmokeManholeEntryData(
          gridColumn: _selectedX,
          gridRow: _selectedY,
          startTime: 0,
        ),
      ],
    );
    _sync();
  }

  void _removeManhole(SmokeManholeEntryData item) {
    _data = SmokePollutionModulePropertiesData(
      gridItem: _data.gridItem,
      smokeManholeList: _data.smokeManholeList.where((t) => t != item).toList(),
    );
    _sync();
  }

  void _updateStartTime(SmokeManholeEntryData item, int startTime) {
    if (!_data.smokeManholeList.contains(item)) return;
    item.startTime = startTime;
    _sync();
  }

  List<SmokeManholeEntryData> get _itemsAtPosition => _data.smokeManholeList
      .where(
        (t) =>
            t.gridColumn == _selectedX &&
            t.gridRow == _selectedY &&
            t.gridColumn >= 0 &&
            t.gridRow >= 0 &&
            t.gridColumn < _gridCols &&
            t.gridRow < _gridRows,
      )
      .toList();

  List<SmokeManholeEntryData> get _itemsOutsideLawn => _data.smokeManholeList
      .where(
        (t) =>
            t.gridColumn < 0 ||
            t.gridRow < 0 ||
            t.gridColumn >= _gridCols ||
            t.gridRow >= _gridRows,
      )
      .toList();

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
    final helpTitle =
        l10n?.smokePollutionModuleHelpTitle ?? 'Smoke pollution module help';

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
                  title: l10n?.smokePollutionModuleHelpOverview ?? 'Overview',
                  body: l10n?.smokePollutionModuleHelpOverviewBody ?? '',
                ),
                HelpSectionData(
                  title: l10n?.smokePollutionModuleHelpManholes ?? 'Manholes',
                  body: l10n?.smokePollutionModuleHelpManholesBody ?? '',
                ),
              ],
            ),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            PlacementDragScrollArea(
              child: SingleChildScrollView(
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
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n?.selectedPosition ?? 'Selected position',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  'R${_selectedY + 1} : C${_selectedX + 1}',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildGrid(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n?.itemsSortedByRow ?? 'Item(s) in selected tile',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    EditorItemCardGrid(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ..._itemsAtPosition.map(
                          (item) => _dragManhole(
                            item,
                            _SmokeManholeCard(
                              item: item,
                              onCopy: () => _copyManhole(item),
                              showCoordinates: false,
                              onDelete: () =>
                                  setState(() => _itemToDelete = item),
                              onStartTimeChanged: (t) =>
                                  _updateStartTime(item, t),
                              deleteTooltip: l10n?.delete ?? 'Delete',
                            ),
                          ),
                        ),
                        AddItemCard(
                          onPressed: _addManhole,
                          width: 140,
                          minHeight: 195,
                        ),
                      ],
                    ),
                    if (_itemsOutsideLawn.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text(
                        l10n?.outsideLawnItems ?? 'Objects outside the lawn',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _itemsOutsideLawn
                            .map(
                              (item) => _dragManhole(
                                item,
                                _SmokeManholeCard(
                                  item: item,
                                  onCopy: () => _copyManhole(item),
                                  showCoordinates: true,
                                  onDelete: () =>
                                      setState(() => _itemToDelete = item),
                                  onStartTimeChanged: (t) =>
                                      _updateStartTime(item, t),
                                  deleteTooltip: l10n?.delete ?? 'Delete',
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            if (_itemToDelete != null) _buildDeleteDialog(),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid() {
    final theme = Theme.of(context);
    return scaleTableForDesktop(
      context: context,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: EditorItemCardLayout.gridPreviewMaxWidth(context),
        ),
        child: AspectRatio(
          aspectRatio: _gridCols / _gridRows,
          child: Container(
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark
                  ? const Color(0xFF31383B)
                  : const Color(0xFFD7ECF1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF6B899A), width: 1),
            ),
            child: Column(
              children: List.generate(_gridRows, (row) {
                return Expanded(
                  child: Row(
                    children: List.generate(_gridCols, (col) {
                      final isSelected = row == _selectedY && col == _selectedX;
                      final cellItems = _data.smokeManholeList
                          .where((t) => t.gridColumn == col && t.gridRow == row)
                          .toList();
                      final count = cellItems.length;
                      return Expanded(
                        child: _manholeCell(
                          cellItems.firstOrNull,
                          col,
                          row,
                          GestureDetector(
                            onTap: () => setState(() {
                              _selectedX = col;
                              _selectedY = row;
                            }),
                            child: Container(
                              margin: const EdgeInsets.all(0.5),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary.withValues(
                                        alpha: 0.2,
                                      )
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : const Color(0xFF6B899A),
                                  width: 0.5,
                                ),
                              ),
                              child: count > 0
                                  ? LayoutBuilder(
                                      builder: (context, constraints) {
                                        return Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Positioned.fill(
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  2,
                                                ),
                                                child: FittedBox(
                                                  fit: BoxFit.contain,
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                    child: Image.asset(
                                                      GridItemRepository.getIconPath(
                                                        _gridItemType,
                                                      ),
                                                      fit: BoxFit.contain,
                                                      filterQuality:
                                                          FilterQuality.medium,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (count > 1)
                                              GridCellCountBadge(
                                                label: '+${count - 1}',
                                                cellWidth: constraints.maxWidth,
                                              ),
                                          ],
                                        );
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteDialog() {
    final l10n = AppLocalizations.of(context);
    final item = _itemToDelete!;
    final displayName = ResourceNames.lookup(
      context,
      'griditem_$_gridItemType',
    );
    final name = displayName != 'griditem_$_gridItemType'
        ? displayName
        : _gridItemType;
    return AlertDialog(
      title: Text(l10n?.removeItem ?? 'Remove item'),
      content: Text(
        l10n?.removeItemConfirm(
              'R${item.gridRow + 1}:C${item.gridColumn + 1} $name',
            ) ??
            'Remove R${item.gridRow + 1}:C${item.gridColumn + 1} $name?',
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() => _itemToDelete = null),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        TextButton(
          onPressed: () {
            _removeManhole(item);
            setState(() => _itemToDelete = null);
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

class _SmokeManholeCard extends StatefulWidget {
  const _SmokeManholeCard({
    required this.item,
    required this.showCoordinates,
    required this.onDelete,
    required this.onCopy,
    required this.onStartTimeChanged,
    required this.deleteTooltip,
  });

  final SmokeManholeEntryData item;
  final bool showCoordinates;
  final VoidCallback onDelete;
  final VoidCallback onCopy;
  final void Function(int startTime) onStartTimeChanged;
  final String deleteTooltip;

  @override
  State<_SmokeManholeCard> createState() => _SmokeManholeCardState();
}

class _SmokeManholeCardState extends State<_SmokeManholeCard> {
  late TextEditingController _startTimeCtrl;

  @override
  void initState() {
    super.initState();
    _startTimeCtrl = TextEditingController(text: '${widget.item.startTime}');
  }

  @override
  void didUpdateWidget(covariant _SmokeManholeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.startTime != widget.item.startTime) {
      _startTimeCtrl.text = '${widget.item.startTime}';
    }
  }

  @override
  void dispose() {
    _startTimeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    const typeName = SmokePollutionModulePropertiesData.gridItemType;
    final displayName = ResourceNames.lookup(context, 'griditem_$typeName');
    final name = displayName != 'griditem_$typeName' ? displayName : typeName;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: EditorItemCardLayout.cardWidth(context, base: 140),
        child: EditorItemCardBody(
          icon: GridItemIcon(typeName: typeName, size: 64, fit: BoxFit.contain),
          onDelete: widget.onDelete,
          onCopy: widget.onCopy,
          deleteTooltip: widget.deleteTooltip,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.showCoordinates)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(
                              editorWarningIcon,
                              color: editorWarningBannerForeground(
                                theme.brightness,
                              ),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'R${widget.item.gridRow + 1}:C${widget.item.gridColumn + 1}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: editorWarningBannerForeground(
                                  theme.brightness,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 4),
                    EditorResponsiveInputField(
                      label:
                          l10n?.smokePollutionModuleStartTimeLabel ??
                          'Start time (s)',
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

                        controller: _startTimeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: decoration,
                        onChanged: (v) {
                          final n = int.tryParse(v);
                          if (n != null && n.isFinite) {
                            widget.onStartTimeChanged(n);
                          }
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
    );
  }
}
