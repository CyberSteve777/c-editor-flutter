import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:c_editor/data/firework_event_data.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';
import 'package:c_editor/widgets/placement_item_header.dart';

/// Places seasonal fireworks, with independently editable stacked items.
class FireworkEventScreen extends StatefulWidget {
  const FireworkEventScreen({
    super.key,
    required this.rtid,
    required this.levelFile,
    required this.kind,
    required this.onChanged,
    required this.onBack,
  });

  final String rtid;
  final PvzLevelFile levelFile;
  final FireworkEventKind kind;
  final VoidCallback onChanged;
  final VoidCallback onBack;

  @override
  State<FireworkEventScreen> createState() => _FireworkEventScreenState();
}

class _FireworkEventScreenState extends State<FireworkEventScreen> {
  late PvzObject _object;
  late FireworkEventData _data;
  late String _alias;
  int _selectedX = 0;
  int _selectedY = 0;

  Iterable<Map> get _placements => _data.placements.whereType<Map>();
  int _numberAt(Map item, String field) {
    final raw = item[field];
    final value = raw is num ? raw : num.tryParse('$raw');
    return value != null && value.isFinite ? value.toInt() : 1;
  }

  int _x(Map item) => _numberAt(item, 'Column') - 1;
  int _y(Map item) => _numberAt(item, 'Row') - 1;

  @override
  void initState() {
    super.initState();
    _alias = aliasFromRtid(widget.rtid);
    _object =
        widget.levelFile.objects.firstWhereOrNull(
          (object) => object.aliases?.contains(_alias) == true,
        ) ??
        PvzObject(
          aliases: [_alias],
          objClass: widget.kind.objClass,
          objData: FireworkEventData(kind: widget.kind).toJson(),
        );
    if (!widget.levelFile.objects.contains(_object)) {
      widget.levelFile.objects.add(_object);
    }
    _data = FireworkEventData.fromJson(
      _object.objData is Map
          ? Map<String, dynamic>.from(_object.objData as Map)
          : <String, dynamic>{},
      kind: widget.kind,
    );
    final (rows, columns) = LevelParser.getGridDimensionsFromFile(
      widget.levelFile,
    );
    final first = _placements.firstWhereOrNull(
      (item) => _inBounds(item, columns, rows),
    );
    if (first != null) {
      _selectedX = _x(first);
      _selectedY = _y(first);
    }
  }

  bool _inBounds(Map item, int columns, int rows) =>
      _x(item) >= 0 && _y(item) >= 0 && _x(item) < columns && _y(item) < rows;

  void _sync() {
    _object.objData = _data.toJson();
    widget.onChanged();
    setState(() {});
  }

  void _rename(String alias) {
    renameLevelObjectAlias(
      levelFile: widget.levelFile,
      oldAlias: _alias,
      newAlias: alias,
      onChanged: widget.onChanged,
    );
    setState(() => _alias = alias);
  }

  void _add() {
    _data.placements.add(
      newFireworkPlacement(column: _selectedX + 1, row: _selectedY + 1),
    );
    _sync();
  }

  void _selectCell(int x, int y) {
    _selectedX = x;
    _selectedY = y;
    if (_placements.any((item) => _x(item) == x && _y(item) == y)) {
      setState(() {});
    } else {
      _add();
    }
  }

  void _copy(Map item) {
    if (!_data.placements.contains(item)) return;
    _data.placements.add(jsonDecode(jsonEncode(item)));
    _sync();
  }

  void _move(Object item, int column, int row) {
    if (item is! Map || !_data.placements.contains(item)) return;
    if (_x(item) == column && _y(item) == row) return;
    item['Column'] = column + 1;
    item['Row'] = row + 1;
    _selectedX = column;
    _selectedY = row;
    _sync();
  }

  String _itemName(BuildContext context) => ResourceNames.lookupOrFallback(
    context,
    'griditem_${widget.kind.iconType}',
    widget.kind.iconType,
  );

  Future<void> _remove(Map item) async {
    if (!_data.placements.contains(item)) return;
    final l10n = AppLocalizations.of(context)!;
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(l10n.removeItem),
        content: Text(
          l10n.removeItemConfirm(
            'R${_y(item) + 1} : C${_x(item) + 1} ${_itemName(context)}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(l10n.remove),
          ),
        ],
      ),
    );
    if (!mounted || remove != true || !_data.placements.contains(item)) return;
    _data.placements.remove(item);
    _sync();
  }

  Widget _drag(Map item, Widget child) => PlacementDraggable(
    key: ObjectKey(item),
    scope: this,
    item: item,
    feedback: GridItemIcon(
      typeName: widget.kind.iconType,
      size: 48,
      fit: BoxFit.contain,
      borderRadius: 0,
    ),
    child: child,
  );

  Widget _grid(int rows, int columns) {
    final theme = Theme.of(context);
    const border = Color(0xFF6B899A);
    return scaleTableForDesktop(
      context: context,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: EditorItemCardLayout.gridPreviewMaxWidth(context),
        ),
        child: AspectRatio(
          aspectRatio: columns / rows,
          child: Container(
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark
                  ? const Color(0xFF31383B)
                  : const Color(0xFFD7ECF1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: List.generate(
                rows,
                (y) => Expanded(
                  child: Row(
                    children: List.generate(columns, (x) {
                      final items = _placements
                          .where((item) => _x(item) == x && _y(item) == y)
                          .toList();
                      final selected = _selectedX == x && _selectedY == y;
                      final cell = InkWell(
                        onTap: () => _selectCell(x, y),
                        child: Container(
                          decoration: BoxDecoration(
                            color: selected
                                ? theme.colorScheme.primary.withValues(
                                    alpha: .2,
                                  )
                                : null,
                            border: Border.all(
                              color: selected
                                  ? theme.colorScheme.primary
                                  : border.withValues(alpha: .5),
                              width: selected ? 1.5 : .5,
                            ),
                          ),
                          child: items.isEmpty
                              ? null
                              : LayoutBuilder(
                                  builder: (context, constraints) => Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(2),
                                        child: GridItemIcon(
                                          typeName: widget.kind.iconType,
                                          size: constraints.maxWidth,
                                          fit: BoxFit.contain,
                                          borderRadius: 0,
                                        ),
                                      ),
                                      if (items.length > 1)
                                        GridCellCountBadge(
                                          label: '+${items.length - 1}',
                                          cellWidth: constraints.maxWidth,
                                        ),
                                    ],
                                  ),
                                ),
                        ),
                      );
                      return Expanded(
                        child: PlacementDropTarget(
                          key: ValueKey('fireworkCell_${x}_$y'),
                          scope: this,
                          column: x,
                          row: y,
                          onMove: _move,
                          child: items.isEmpty
                              ? cell
                              : _drag(items.first, cell),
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
    );
  }

  Widget _number(Map item, String field, String label, num defaultValue) =>
      EditorResponsiveInputField(
        label: label,
        decoration: const InputDecoration(border: OutlineInputBorder()),
        builder: (context, decoration) => TextFormField(
          key: ValueKey('firework_${identityHashCode(item)}_$field'),
          initialValue: '${item[field] ?? defaultValue}',
          decoration: decoration,
          autovalidateMode: AutovalidateMode.always,
          validator: (text) => validateEditorNumber(context, text, min: 0),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (text) {
            final value = parseEditorNumber(text);
            if (value == null) return;
            item[field] = value;
            _sync();
          },
        ),
      );

  Widget _itemCard(Map item, {bool outside = false}) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return _drag(
      item,
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PlacementItemHeader(
                icon: GridItemIcon(
                  typeName: widget.kind.iconType,
                  size: 48,
                  fit: BoxFit.contain,
                  borderRadius: 0,
                ),
                title: _itemName(context),
                subtitle: widget.kind.iconType,
                onCopy: () => _copy(item),
                onDelete: () => _remove(item),
                deleteKey: const ValueKey('deleteFirework'),
              ),
              if (outside) ...[
                const SizedBox(height: 8),
                Text(
                  'R${_y(item) + 1} : C${_x(item) + 1}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: editorWarningBannerForeground(theme.brightness),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _number(item, 'Hitpoints', l10n.hitpoints, 20000),
              const SizedBox(height: 16),
              _number(
                item,
                'ExplodeDamageAmount',
                l10n.fireworkExplosionDamage,
                2000,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final title = widget.kind == FireworkEventKind.springFirecrackers
        ? l10n.eventTitle_NewYearFireCrackerWaveActionProps
        : l10n.eventTitle_SummerFireworksWaveActionProps;
    final (rows, columns) = LevelParser.getGridDimensionsFromFile(
      widget.levelFile,
    );
    final selected = _placements
        .where((item) => _x(item) == _selectedX && _y(item) == _selectedY)
        .toList();
    final outside = _placements
        .where((item) => !_inBounds(item, columns, rows))
        .toList();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.back,
          onPressed: widget.onBack,
        ),
        title: buildEditorObjectAppBarTitle(
          context: context,
          localizedName: title,
          isEvent: true,
          objClass: widget.kind.objClass,
        ),
        actions: [
          IconButton(
            key: const ValueKey('fireworkHelp'),
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.tooltipAboutEvent,
            onPressed: () => showEditorHelpDialog(
              context,
              title: title,
              isEvent: true,
              sections: [
                HelpSectionData(
                  title: l10n.overview,
                  body: widget.kind == FireworkEventKind.springFirecrackers
                      ? l10n.springFirecrackersHelpOverview
                      : l10n.summertimeFireworksHelpOverview,
                ),
                HelpSectionData(
                  title: l10n.fireworkHelpParametersTitle,
                  body: l10n.fireworkHelpParameters,
                ),
              ],
            ),
          ),
        ],
      ),
      body: PlacementDragScrollArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorAliasInputField(
                alias: _alias,
                levelFile: widget.levelFile,
                onAliasChanged: _rename,
                onChanged: widget.onChanged,
              ),
              const SizedBox(height: 16),
              EditorPlacementGridCard(
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.selectedPosition,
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
                grid: _grid(rows, columns),
              ),
              const SizedBox(height: 16),
              for (final item in selected) _itemCard(item),
              if (selected.isNotEmpty) const SizedBox(height: 24),
              Center(
                child: FilledButton.icon(
                  key: const ValueKey('addFirework'),
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                  label: Text(
                    selected.isNotEmpty
                        ? l10n.continueAdding
                        : widget.kind == FireworkEventKind.springFirecrackers
                        ? l10n.firecrackerAdd
                        : l10n.fireworkAdd,
                  ),
                ),
              ),
              if (outside.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(l10n.outsideLawnItems, style: theme.textTheme.titleSmall),
                for (final item in outside) _itemCard(item, outside: true),
              ],
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
