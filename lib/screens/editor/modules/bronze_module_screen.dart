import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/placement_json_preserver.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/zombie_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/theme/app_theme.dart';
import 'package:c_editor/widgets/asset_image.dart'
    show AssetImageWidget, imageAltCandidates;
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';

/// Kongfu World bronze statue (铜人阵) placement editor. Revival uses spawn time, not waves.

/// Minimum height shared by the add card and content-sized statue cards.
const double _kBronzeStatueCardHeight = 175;

class BronzeModuleScreen extends StatefulWidget {
  const BronzeModuleScreen({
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
  State<BronzeModuleScreen> createState() => _BronzeModuleScreenState();
}

String _zombieIdForBronzeKind(BronzeStatueKind kind) {
  switch (kind) {
    case BronzeStatueKind.strength:
      return 'kongfu_strong_bronze';
    case BronzeStatueKind.mage:
      return 'kongfu_magic_bronze';
    case BronzeStatueKind.agile:
      return 'kongfu_agile_bronze';
  }
}

String _bronzeZombieDisplayName(BuildContext context, BronzeStatueKind kind) {
  final zid = _zombieIdForBronzeKind(kind);
  final displayName = ResourceNames.lookup(context, 'zombie_$zid');
  return displayName != 'zombie_$zid' ? displayName : zid;
}

class _BronzeItemRef {
  const _BronzeItemRef({required this.batchIndex, required this.itemIndex});

  final int batchIndex;
  final int itemIndex;
}

class _BronzeModuleScreenState extends State<BronzeModuleScreen> {
  static const _objClass = 'BronzeProperties';
  late String _alias;
  late PvzObject _moduleObj;
  late BronzePropertiesData _data;
  late PlacementJsonPreserver<BronzeStatueItemData> _itemJson;
  late Map<String, dynamic> _moduleExtras;
  final _batchExtras =
      Map<BronzeStatueBatchData, Map<String, dynamic>>.identity();
  int _selectedX = 0;
  int _selectedY = 0;
  _BronzeItemRef? _itemToDelete;

  int get _gridRows {
    final (rows, _) = LevelParser.getGridDimensionsFromFile(widget.levelFile);
    return rows;
  }

  int get _gridCols {
    final (_, cols) = LevelParser.getGridDimensionsFromFile(widget.levelFile);
    return cols;
  }

  List<_IndexedBronzeItem> get _allItemsIndexed {
    final out = <_IndexedBronzeItem>[];
    for (var b = 0; b < _data.data.length; b++) {
      final batch = _data.data[b];
      for (var i = 0; i < batch.itemList.length; i++) {
        out.add(
          _IndexedBronzeItem(
            batchIndex: b,
            itemIndex: i,
            item: batch.itemList[i],
          ),
        );
      }
    }
    return out;
  }

  List<BronzeStatueItemData> get _itemsOutsideLawn {
    return _allItemsIndexed
        .where(
          (e) =>
              e.item.mX < 0 ||
              e.item.mY < 0 ||
              e.item.mX >= _gridCols ||
              e.item.mY >= _gridRows,
        )
        .map((e) => e.item)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _alias = aliasFromRtid(widget.rtid);
    _loadData();
  }

  void _loadData() {
    final alias = _alias;
    _moduleObj = widget.levelFile.objects.firstWhere(
      (o) => o.aliases?.contains(alias) == true,
      orElse: () => PvzObject(
        aliases: [alias],
        objClass: 'BronzeProperties',
        objData: BronzePropertiesData().toJson(),
      ),
    );
    if (!widget.levelFile.objects.contains(_moduleObj)) {
      widget.levelFile.objects.add(_moduleObj);
    }
    try {
      _data = BronzePropertiesData.fromJson(
        Map<String, dynamic>.from(_moduleObj.objData as Map),
      );
    } catch (_) {
      _data = BronzePropertiesData();
    }
    final raw = _moduleObj.objData is Map
        ? Map<String, dynamic>.from(_moduleObj.objData as Map)
        : <String, dynamic>{};
    _moduleExtras = {...raw}
      ..remove('data')
      ..remove('shakeOffset');
    final rawBatches = raw['data'] as List? ?? const [];
    for (
      var index = 0;
      index < _data.data.length && index < rawBatches.length;
      index++
    ) {
      final rawBatch = rawBatches[index];
      if (rawBatch is Map) {
        _batchExtras[_data.data[index]] = Map<String, dynamic>.from(rawBatch)
          ..remove('itemList');
      }
    }
    _itemJson = PlacementJsonPreserver(
      moduleJson: {
        'items': [
          for (final batch in rawBatches.whereType<Map>())
            ...(batch['itemList'] as List? ?? const []),
        ],
      },
      items: _allItemsIndexed.map((item) => item.item),
      fieldName: 'items',
      itemFields: {'mX', 'mY', 'spawnTime', 'type'},
    );
  }

  void _sync() {
    _moduleObj.objData = {
      ..._moduleExtras,
      ..._data.toJson(),
      'data': [
        for (final batch in _data.data)
          {
            ...?_batchExtras[batch],
            'itemList': [
              for (final item in batch.itemList)
                _itemJson.encodeItem(item, item.toJson()),
            ],
          },
      ],
    };
    widget.onChanged();
    setState(() {});
  }

  void _copyBronze(BronzeStatueItemData item) {
    final batch = _data.data.firstWhereOrNull((b) => b.itemList.contains(item));
    if (batch == null) return;
    final copy = BronzeStatueItemData.fromJson(item.toJson());
    _itemJson.copyExtras(item, copy);
    batch.itemList.add(copy);
    _sync();
  }

  void _moveBronze(Object raw, int x, int y) {
    if (raw is! BronzeStatueItemData ||
        !_data.data.any((batch) => batch.itemList.contains(raw))) {
      return;
    }
    if (raw.mX == x && raw.mY == y) return;
    raw.mX = x;
    raw.mY = y;
    _selectedX = x;
    _selectedY = y;
    _sync();
  }

  Widget _dragBronze(BronzeStatueItemData? item, Widget child) => item == null
      ? child
      : PlacementDraggable(
          key: ObjectKey(item),
          scope: this,
          item: item,
          feedback: _BronzeZombieIcon(kind: item.kind, size: 48),
          child: child,
        );

  Widget _bronzeCell(BronzeStatueItemData? item, int x, int y, Widget child) =>
      PlacementDropTarget(
        key: ValueKey('bronzePlacementCell-$x-$y'),
        scope: this,
        column: x,
        row: y,
        onMove: _moveBronze,
        child: _dragBronze(item, child),
      );

  void _replaceItemAt(_BronzeItemRef ref, BronzeStatueItemData next) {
    if (ref.batchIndex < 0 || ref.batchIndex >= _data.data.length) return;
    final items = _data.data[ref.batchIndex].itemList;
    if (ref.itemIndex < 0 || ref.itemIndex >= items.length) return;
    final item = items[ref.itemIndex];
    item.mX = next.mX;
    item.mY = next.mY;
    item.spawnTime = next.spawnTime;
    item.kind = next.kind;
    _sync();
  }

  void _deleteItem(_BronzeItemRef ref) {
    final batches = List<BronzeStatueBatchData>.from(_data.data);
    if (ref.batchIndex < 0 || ref.batchIndex >= batches.length) return;
    final batch = batches[ref.batchIndex];
    final items = List<BronzeStatueItemData>.from(batch.itemList)
      ..removeAt(ref.itemIndex);
    if (items.isEmpty) {
      batches.removeAt(ref.batchIndex);
    } else {
      final updatedBatch = BronzeStatueBatchData(itemList: items);
      _batchExtras[updatedBatch] = _batchExtras[batch] ?? {};
      batches[ref.batchIndex] = updatedBatch;
    }
    _data = BronzePropertiesData(data: batches, shakeOffset: _data.shakeOffset);
    _sync();
  }

  void _addBronze(BronzeStatueKind kind) {
    final item = BronzeStatueItemData(
      mX: _selectedX,
      mY: _selectedY,
      spawnTime: 60,
      kind: kind,
    );
    _data = BronzePropertiesData(
      data: [
        ..._data.data,
        BronzeStatueBatchData(itemList: [item]),
      ],
      shakeOffset: _data.shakeOffset,
    );
    _sync();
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
    final helpTitle = l10n?.bronzeModuleHelpTitle ?? 'Bronze Properties';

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
                  title: l10n?.bronzeModuleHelpOverview ?? 'Overview',
                  body:
                      l10n?.bronzeModuleHelpOverviewBody ??
                      'Places Han, Qigong, and Knight bronze statues on the lawn. Revival uses spawn time (seconds), not waves.',
                ),
                HelpSectionData(
                  title: l10n?.bronzeModuleHelpBatches ?? 'Batches',
                  body:
                      l10n?.bronzeModuleHelpBatchesBody ??
                      'Each added statue creates a batch. Statues with the same revival timing revive together.',
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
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
                          Text(
                            l10n?.bronzeModuleShakeOffset ??
                                'Revival shake offset',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: 240,
                            child: EditorResponsiveInputField(
                              label:
                                  l10n?.bronzeModuleShakeOffsetLabel ??
                                  'Shake offset',
                              builder: (context, decoration) => TextFormField(
                                initialValue: _data.shakeOffset.toString(),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: decoration,
                                onChanged: (v) {
                                  final n = double.tryParse(v);
                                  if (n != null) {
                                    _data = BronzePropertiesData(
                                      data: _data.data,
                                      shakeOffset: n,
                                    );
                                    _sync();
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n?.selectedPosition ??
                                          'Selected position',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    Text(
                                      'R${_selectedY + 1} : C${_selectedX + 1}',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: theme.colorScheme.primary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          scaleTableForDesktop(
                            context: context,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth:
                                    EditorItemCardLayout.gridPreviewMaxWidth(
                                      context,
                                    ),
                              ),
                              child: AspectRatio(
                                aspectRatio: _gridCols / _gridRows,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: theme.brightness == Brightness.dark
                                        ? const Color(0xFF31383B)
                                        : const Color(0xFFD7ECF1),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: const Color(0xFF6B899A),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: List.generate(_gridRows, (row) {
                                      return Expanded(
                                        child: Row(
                                          children: List.generate(_gridCols, (
                                            col,
                                          ) {
                                            final isSelected =
                                                row == _selectedY &&
                                                col == _selectedX;
                                            final cellItems = _allItemsIndexed
                                                .where(
                                                  (e) =>
                                                      e.item.mX == col &&
                                                      e.item.mY == row,
                                                )
                                                .toList();
                                            final firstItem =
                                                cellItems.firstOrNull;
                                            final count = cellItems.length;
                                            return Expanded(
                                              child: _bronzeCell(
                                                firstItem?.item,
                                                col,
                                                row,
                                                GestureDetector(
                                                  onTap: () => setState(() {
                                                    _selectedX = col;
                                                    _selectedY = row;
                                                  }),
                                                  child: Container(
                                                    margin:
                                                        const EdgeInsets.all(
                                                          0.5,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: isSelected
                                                          ? theme
                                                                .colorScheme
                                                                .primary
                                                                .withValues(
                                                                  alpha: 0.2,
                                                                )
                                                          : Colors.transparent,
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? theme
                                                                  .colorScheme
                                                                  .primary
                                                            : const Color(
                                                                0xFF6B899A,
                                                              ),
                                                        width: 0.5,
                                                      ),
                                                    ),
                                                    child:
                                                        count > 0 &&
                                                            firstItem != null
                                                        ? LayoutBuilder(
                                                            builder:
                                                                (
                                                                  context,
                                                                  constraints,
                                                                ) {
                                                                  return Stack(
                                                                    fit: StackFit
                                                                        .expand,
                                                                    children: [
                                                                      Positioned.fill(
                                                                        child: Padding(
                                                                          padding:
                                                                              const EdgeInsets.all(
                                                                                2,
                                                                              ),
                                                                          child: FittedBox(
                                                                            fit:
                                                                                BoxFit.contain,
                                                                            child: _BronzeZombieIcon(
                                                                              kind: firstItem.item.kind,
                                                                              size: 38,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      if (count >
                                                                          1)
                                                                        GridCellCountBadge(
                                                                          label:
                                                                              '+${count - 1}',
                                                                          cellWidth:
                                                                              constraints.maxWidth,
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
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n?.bronzeModuleInCell ??
                                'Bronze statues in selected tile',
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
                              ..._allItemsIndexed
                                  .where(
                                    (e) =>
                                        e.item.mX == _selectedX &&
                                        e.item.mY == _selectedY,
                                  )
                                  .map(
                                    (e) => _dragBronze(
                                      e.item,
                                      _BronzeStatueCard(
                                        item: e.item,
                                        onCopy: () => _copyBronze(e.item),
                                        showCoordinates: false,
                                        onDelete: () => setState(
                                          () => _itemToDelete = _BronzeItemRef(
                                            batchIndex: e.batchIndex,
                                            itemIndex: e.itemIndex,
                                          ),
                                        ),
                                        onSpawnTimeChanged: (t) =>
                                            _replaceItemAt(
                                              _BronzeItemRef(
                                                batchIndex: e.batchIndex,
                                                itemIndex: e.itemIndex,
                                              ),
                                              BronzeStatueItemData(
                                                mX: e.item.mX,
                                                mY: e.item.mY,
                                                spawnTime: t,
                                                kind: e.item.kind,
                                              ),
                                            ),
                                        deleteTooltip: l10n?.delete ?? 'Delete',
                                      ),
                                    ),
                                  ),
                              AddItemCard(
                                onPressed: () => _showAddBronzeDialog(context),
                                width: 140,
                                minHeight: _kBronzeStatueCardHeight,
                              ),
                            ],
                          ),
                          if (_itemsOutsideLawn.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            Text(
                              l10n?.outsideLawnItems ??
                                  'Objects outside the lawn',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _allItemsIndexed
                                  .where(
                                    (e) =>
                                        e.item.mX < 0 ||
                                        e.item.mY < 0 ||
                                        e.item.mX >= _gridCols ||
                                        e.item.mY >= _gridRows,
                                  )
                                  .map(
                                    (e) => _dragBronze(
                                      e.item,
                                      _BronzeStatueCard(
                                        item: e.item,
                                        onCopy: () => _copyBronze(e.item),
                                        showCoordinates: true,
                                        onDelete: () => setState(
                                          () => _itemToDelete = _BronzeItemRef(
                                            batchIndex: e.batchIndex,
                                            itemIndex: e.itemIndex,
                                          ),
                                        ),
                                        onSpawnTimeChanged: (t) =>
                                            _replaceItemAt(
                                              _BronzeItemRef(
                                                batchIndex: e.batchIndex,
                                                itemIndex: e.itemIndex,
                                              ),
                                              BronzeStatueItemData(
                                                mX: e.item.mX,
                                                mY: e.item.mY,
                                                spawnTime: t,
                                                kind: e.item.kind,
                                              ),
                                            ),
                                        deleteTooltip: l10n?.delete ?? 'Delete',
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_itemToDelete != null) _buildDeleteDialog(),
        ],
      ),
    );
  }

  Future<void> _showAddBronzeDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cancelGreen = theme.brightness == Brightness.dark
        ? pvzGreenLight
        : pvzGreenDark;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final compact = MediaQuery.sizeOf(ctx).width < 400;
        return AlertDialog(
          scrollable: true,
          insetPadding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 40,
            vertical: 24,
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: compact ? 12 : 24),
          title: Text(l10n?.bronzeModuleAddTitle ?? 'Add bronze type'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AddBronzeKindRow(
                  kind: BronzeStatueKind.strength,
                  label: _bronzeZombieDisplayName(
                    ctx,
                    BronzeStatueKind.strength,
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _addBronze(BronzeStatueKind.strength);
                  },
                ),
                const SizedBox(height: 16),
                _AddBronzeKindRow(
                  kind: BronzeStatueKind.mage,
                  label: _bronzeZombieDisplayName(ctx, BronzeStatueKind.mage),
                  onTap: () {
                    Navigator.pop(ctx);
                    _addBronze(BronzeStatueKind.mage);
                  },
                ),
                const SizedBox(height: 16),
                _AddBronzeKindRow(
                  kind: BronzeStatueKind.agile,
                  label: _bronzeZombieDisplayName(ctx, BronzeStatueKind.agile),
                  onTap: () {
                    Navigator.pop(ctx);
                    _addBronze(BronzeStatueKind.agile);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(foregroundColor: cancelGreen),
              child: Text(l10n?.cancel ?? 'Cancel'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDeleteDialog() {
    final l10n = AppLocalizations.of(context);
    final ref = _itemToDelete!;
    BronzeStatueItemData? item;
    if (ref.batchIndex < _data.data.length) {
      final batch = _data.data[ref.batchIndex];
      if (ref.itemIndex < batch.itemList.length) {
        item = batch.itemList[ref.itemIndex];
      }
    }
    if (item == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _itemToDelete = null);
      });
      return const SizedBox.shrink();
    }
    final name = _bronzeZombieDisplayName(context, item.kind);
    return AlertDialog(
      title: Text(l10n?.removeItem ?? 'Remove item'),
      content: Text(
        l10n?.removeItemConfirm('${item.spawnTime}s $name') ??
            'Remove ${item.spawnTime}s $name?',
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() => _itemToDelete = null),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        TextButton(
          onPressed: () {
            _deleteItem(ref);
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

class _IndexedBronzeItem {
  const _IndexedBronzeItem({
    required this.batchIndex,
    required this.itemIndex,
    required this.item,
  });

  final int batchIndex;
  final int itemIndex;
  final BronzeStatueItemData item;
}

class _BronzeZombieIcon extends StatelessWidget {
  const _BronzeZombieIcon({required this.kind, this.size = 40});

  final BronzeStatueKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final id = _zombieIdForBronzeKind(kind);
    final path = ZombieRepository().getZombieById(id)?.iconAssetPath;
    if (path == null || path.isEmpty) {
      return Icon(Icons.person, size: size);
    }
    return AssetImageWidget(
      assetPath: path,
      altCandidates: imageAltCandidates(path),
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

class _AddBronzeKindRow extends StatelessWidget {
  const _AddBronzeKindRow({
    required this.kind,
    required this.label,
    required this.onTap,
  });

  final BronzeStatueKind kind;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EditorOptionTile(
      leading: _BronzeZombieIcon(kind: kind, size: 48),
      title: Text(label),
      onTap: onTap,
      contentPadding: const EdgeInsets.all(4),
    );
  }
}

class _BronzeStatueCard extends StatefulWidget {
  const _BronzeStatueCard({
    required this.item,
    required this.showCoordinates,
    required this.onDelete,
    required this.onCopy,
    required this.onSpawnTimeChanged,
    required this.deleteTooltip,
  });

  final BronzeStatueItemData item;
  final bool showCoordinates;
  final VoidCallback onDelete;
  final VoidCallback onCopy;
  final void Function(int spawnTime) onSpawnTimeChanged;
  final String deleteTooltip;

  @override
  State<_BronzeStatueCard> createState() => _BronzeStatueCardState();
}

class _BronzeStatueCardState extends State<_BronzeStatueCard> {
  late TextEditingController _spawnCtrl;

  @override
  void initState() {
    super.initState();
    _spawnCtrl = TextEditingController(text: '${widget.item.spawnTime}');
  }

  @override
  void didUpdateWidget(covariant _BronzeStatueCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.spawnTime != widget.item.spawnTime) {
      _spawnCtrl.text = '${widget.item.spawnTime}';
    }
  }

  @override
  void dispose() {
    _spawnCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final item = widget.item;
    final name = _bronzeZombieDisplayName(context, item.kind);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: EditorItemCardLayout.cardWidth(context, base: 140),
        constraints: const BoxConstraints(minHeight: _kBronzeStatueCardHeight),
        child: EditorItemCardBody(
          iconSize: 77,
          iconHeight: 88,
          icon: _BronzeZombieIcon(kind: item.kind, size: 77),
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
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize:
                            (theme.textTheme.titleSmall?.fontSize ?? 14) * 1.08,
                      ),
                    ),
                    if (widget.showCoordinates)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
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
                              'R${widget.item.mY + 1}:C${widget.item.mX + 1}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: editorWarningBannerForeground(
                                  theme.brightness,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    EditorResponsiveInputField(
                      label:
                          l10n?.bronzeModuleSpawnTimeLabel ??
                          'Revival time (s)',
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

                        controller: _spawnCtrl,
                        keyboardType: TextInputType.number,
                        decoration: decoration,
                        onChanged: (v) {
                          final n = int.tryParse(v);
                          if (n != null && n.isFinite) {
                            widget.onSpawnTimeChanged(n);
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
