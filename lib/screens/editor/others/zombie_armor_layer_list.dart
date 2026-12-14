import 'dart:collection';

import 'package:c_editor/data/zombie_armor_catalog.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/utils/selection_search.dart';
import 'package:c_editor/widgets/asset_image.dart';
import 'package:c_editor/widgets/custom_stage_editor_widgets.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/stage_resource_group_list_tile.dart';
import 'package:flutter/material.dart';

enum _ImportMode { fromArmor, individual }

typedef _LayerRow = ({Object? layer, LocalKey key});

class ZombieArmorLayerList extends StatefulWidget {
  const ZombieArmorLayerList({
    super.key,
    required this.layers,
    required this.onChanged,
    required this.armorOptions,
    required this.animationLayers,
  });

  final List<Object?> layers;
  final ValueChanged<List<Object?>> onChanged;
  final List<ZombieArmorOption> armorOptions;
  final Set<String>? animationLayers;

  @override
  State<ZombieArmorLayerList> createState() => _ZombieArmorLayerListState();
}

class _ZombieArmorLayerListState extends State<ZombieArmorLayerList> {
  late List<_LayerRow> _rows;

  @override
  void initState() {
    super.initState();
    _rows = [
      for (final layer in widget.layers) (layer: layer, key: UniqueKey()),
    ];
  }

  @override
  void didUpdateWidget(covariant ZombieArmorLayerList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final keysByLayer = <Object?, Queue<LocalKey>>{};
    for (final row in _rows) {
      keysByLayer.putIfAbsent(row.layer, Queue<LocalKey>.new).addLast(row.key);
    }
    _rows = [
      for (final layer in widget.layers)
        (
          layer: layer,
          key: keysByLayer[layer]?.isNotEmpty == true
              ? keysByLayer[layer]!.removeFirst()
              : UniqueKey(),
        ),
    ];
  }

  void _emit(List<_LayerRow> next) {
    _rows = next;
    widget.onChanged([for (final row in next) row.layer]);
  }

  void _reorder(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    final next = [..._rows];
    final row = next.removeAt(oldIndex);
    next.insert(newIndex, row);
    _emit(next);
  }

  Future<void> _import(_ImportMode mode) async {
    final existing = widget.layers.whereType<String>().toSet();
    final choices = switch (mode) {
      _ImportMode.fromArmor => _armorChoices(existing),
      _ImportMode.individual => [
        for (final layer
            in (widget.animationLayers ?? const <String>{}).toList()..sort())
          if (layer.trim().isNotEmpty && !existing.contains(layer))
            _ImportChoice(name: layer, layers: [layer]),
      ],
    };
    final layers = await showDialog<List<String>>(
      context: context,
      builder: (_) => _LayerImportPicker(mode: mode, choices: choices),
    );
    if (!mounted || layers == null) return;
    final seen = widget.layers.whereType<String>().toSet();
    final added = <_LayerRow>[
      for (final layer in layers)
        if (seen.add(layer)) (layer: layer, key: UniqueKey()),
    ];
    if (added.isNotEmpty) _emit([..._rows, ...added]);
  }

  List<_ImportChoice> _armorChoices(Set<String> existing) {
    final aliases = <String, Set<String>>{};
    for (final option in widget.armorOptions) {
      aliases.putIfAbsent(option.alias, () => {}).add(option.source);
    }
    final choices = <_ImportChoice>[];
    for (final option in widget.armorOptions) {
      final rawLayers = option.data['ArmorLayers'];
      if (rawLayers is! List) continue;
      final layers = {
        for (final layer in rawLayers.whereType<String>())
          if (layer.trim().isNotEmpty) layer,
      };
      final toAdd = layers.where((layer) => !existing.contains(layer)).toList();
      if (toAdd.isEmpty) continue;
      choices.add(
        _ImportChoice(
          name: option.displayName(context),
          layers: toAdd,
          skippedCount: layers.length - toAdd.length,
          armor: option,
          alias: aliases[option.alias]!.length > 1
              ? '${option.alias}@${option.source}'
              : option.alias,
        ),
      );
    }
    return choices;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n?.zombieArmorLayers ?? 'Armor layers (ArmorLayers)',
                style: theme.textTheme.titleSmall,
              ),
            ),
            PopupMenuButton<_ImportMode>(
              key: const ValueKey('zombie-armor-layers-import'),
              icon: const Icon(Icons.add_circle_outline),
              tooltip: l10n?.zombieArmorImportLayers ?? 'Import armor layers',
              onSelected: _import,
              itemBuilder: (_) => [
                PopupMenuItem(
                  key: const ValueKey('zombie-armor-layers-import-from-armor'),
                  value: _ImportMode.fromArmor,
                  child: Text(
                    l10n?.zombieArmorImportLayersFromArmor ??
                        'Import from armor',
                  ),
                ),
                PopupMenuItem(
                  key: const ValueKey('zombie-armor-layers-import-individual'),
                  value: _ImportMode.individual,
                  child: Text(
                    l10n?.zombieArmorImportLayerIndividually ??
                        'Import individually',
                  ),
                ),
              ],
            ),
          ],
        ),
        if (_rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n?.zombieArmorNoLayers ?? 'No layers in the list',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (MediaQuery.sizeOf(context).height * .35).clamp(
                kStageResourceGroupRowHeight + 8,
                320.0,
              ),
            ),
            child: ReorderableListView.builder(
              key: const ValueKey('zombie-armor-layer-reorder'),
              primary: false,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const ClampingScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: _rows.length,
              onReorderItem: _reorder,
              itemBuilder: (_, index) => Padding(
                key: _rows[index].key,
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildLayerRow(context, index),
              ),
            ),
          ),
        EditorFieldHint(
          l10n?.zombieArmorLayersHint ??
              'List the intact layer first, followed by its damaged layers in order.',
        ),
      ],
    );
  }

  Widget _buildLayerRow(BuildContext context, int index) {
    final theme = Theme.of(context);
    final label = '${_rows[index].layer}';
    return Material(
      key: ValueKey('zombie-armor-layer-row-$index'),
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: .45),
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: kStageResourceGroupRowHeight,
        ),
        child: Row(
          children: [
            ReorderableDragStartListener(
              key: ValueKey('zombie-armor-layer-drag-$index'),
              index: index,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: Icon(
                  Icons.drag_handle,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: Tooltip(
                message: label,
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            IconButton(
              key: ValueKey('zombie-armor-layer-remove-$index'),
              visualDensity: VisualDensity.compact,
              tooltip: AppLocalizations.of(context)?.remove ?? 'Remove',
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => _emit([..._rows]..removeAt(index)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImportChoice {
  const _ImportChoice({
    required this.name,
    required this.layers,
    this.skippedCount = 0,
    this.armor,
    this.alias,
  });

  final String name;
  final List<String> layers;
  final int skippedCount;
  final ZombieArmorOption? armor;
  final String? alias;

  Iterable<String?> get searchTerms => [name, alias, armor?.rtid];
}

class _LayerImportPicker extends StatefulWidget {
  const _LayerImportPicker({required this.mode, required this.choices});

  final _ImportMode mode;
  final List<_ImportChoice> choices;

  @override
  State<_LayerImportPicker> createState() => _LayerImportPickerState();
}

class _LayerImportPickerState extends State<_LayerImportPicker> {
  String _query = '';

  Future<void> _confirmImport(_ImportChoice choice) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          key: const ValueKey('zombie-armor-layer-import-confirmation'),
          title: Text(
            l10n?.zombieArmorImportLayersConfirmTitle ??
                'Add layers from armor?',
          ),
          scrollable: true,
          constraints: const BoxConstraints(maxWidth: 540),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n?.zombieArmorImportLayersConfirmMessage(choice.name) ??
                    'The following layers will be added from “${choice.name}”.',
                style: theme.textTheme.bodyMedium,
              ),
              if (choice.skippedCount > 0) ...[
                const SizedBox(height: 8),
                Text(
                  l10n?.zombieArmorImportLayersConfirmSkipped(
                        choice.skippedCount,
                      ) ??
                      'Layers already in the list will be skipped (${choice.skippedCount}).',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              for (final layer in choice.layers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.add_circle_outline,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(layer, style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n?.cancel ?? 'Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n?.confirm ?? 'Confirm'),
            ),
          ],
        );
      },
    );
    if (mounted && confirmed == true) Navigator.pop(context, choice.layers);
  }

  Future<void> _manualLayer() async {
    final layer = await showDialog<String>(
      context: context,
      builder: (_) => const _ManualLayerDialog(),
    );
    if (mounted && layer != null) Navigator.pop(context, [layer]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final individual = widget.mode == _ImportMode.individual;
    final matches = widget.choices
        .where((choice) => matchesSelectionSearch(_query, choice.searchTerms))
        .toList();
    final media = MediaQuery.of(context);
    return AlertDialog(
      title: Text(
        individual
            ? l10n?.zombieArmorImportLayerIndividually ?? 'Import individually'
            : l10n?.zombieArmorImportLayersFromArmor ?? 'Import from armor',
      ),
      constraints: const BoxConstraints(maxWidth: 540),
      scrollable: true,
      content: SizedBox(
        width: 480,
        height: (media.size.height - media.viewInsets.bottom - 220).clamp(
          120.0,
          380.0,
        ),
        child: Column(
          children: [
            if (widget.choices.isNotEmpty) ...[
              SelectionSearchField(
                key: const ValueKey('zombie-armor-layer-search'),
                hintText: individual
                    ? l10n?.zombieArmorSearchLayers ?? 'Search layers'
                    : l10n?.zombieArmorSearchLayerArmor ?? 'Search armor',
                query: _query,
                onChanged: (query) => setState(() => _query = query),
                onClear: () => setState(() => _query = ''),
              ),
              const SizedBox(height: 8),
            ],
            Expanded(
              child: matches.isEmpty
                  ? Center(
                      child: Text(
                        individual
                            ? l10n?.zombieArmorNoLayersFound ??
                                  'No importable layers found'
                            : l10n?.zombieArmorNoMatches ?? 'No matching armor',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, index) =>
                          _choiceTile(matches[index]),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        if (individual)
          TextButton(
            key: const ValueKey('zombie-armor-layer-manual'),
            onPressed: _manualLayer,
            child: Text(
              l10n?.zombieArmorManualLayer ?? 'Enter layer name manually',
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
      ],
    );
  }

  Widget _choiceTile(_ImportChoice choice) {
    final option = choice.armor;
    final icon = option?.icon;
    final alias = choice.alias;
    return ListTile(
      key: ValueKey(
        option == null
            ? 'zombie-armor-layer-option-${choice.name}'
            : 'zombie-armor-layer-source-${option.rtid}',
      ),
      contentPadding: EdgeInsets.zero,
      leading: option == null
          ? null
          : icon == null
          ? const SizedBox(width: 32, child: Icon(Icons.shield_outlined))
          : AssetImageWidget(
              assetPath: 'assets/images/armors/$icon.webp',
              height: 32,
              width: 32,
              fit: BoxFit.contain,
              errorWidget: const Icon(Icons.shield_outlined),
            ),
      title: option?.isLocal == true
          ? Row(
              children: [
                CustomResourceBadge(
                  color: userCustomResourceBadgeColor(context),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(choice.name)),
              ],
            )
          : Text(choice.name),
      subtitle: alias == null || alias == choice.name ? null : Text(alias),
      onTap: option == null
          ? () => Navigator.pop(context, choice.layers)
          : () => _confirmImport(choice),
    );
  }
}

class _ManualLayerDialog extends StatefulWidget {
  const _ManualLayerDialog();

  @override
  State<_ManualLayerDialog> createState() => _ManualLayerDialogState();
}

class _ManualLayerDialogState extends State<_ManualLayerDialog> {
  String _name = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n?.zombieArmorManualLayer ?? 'Enter layer name manually'),
      content: TextField(
        key: const ValueKey('zombie-armor-layer-manual-input'),
        autofocus: true,
        autocorrect: false,
        enableSuggestions: false,
        decoration: const InputDecoration(border: OutlineInputBorder()),
        onChanged: (text) => setState(() => _name = text.trim()),
        onSubmitted: (_) {
          if (_name.isNotEmpty) Navigator.pop(context, _name);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        FilledButton(
          onPressed: _name.isEmpty ? null : () => Navigator.pop(context, _name),
          child: Text(l10n?.add ?? 'Add'),
        ),
      ],
    );
  }
}
