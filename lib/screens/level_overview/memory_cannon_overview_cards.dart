import 'package:c_editor/data/cannon_minigame_data.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/registry/module_registry.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/common/level_preview_grid_helpers.dart';
import 'package:c_editor/screens/level_overview/overview_equal_height_wrap.dart';
import 'package:c_editor/screens/level_overview/overview_info_chip.dart';
import 'package:c_editor/screens/level_overview/overview_info_palette.dart';
import 'package:c_editor/screens/level_overview/overview_preview_browser.dart';
import 'package:c_editor/screens/level_overview/overview_section_header.dart';
import 'package:c_editor/widgets/camel_spawn_distance_preview.dart';
import 'package:c_editor/widgets/cannon_lane_canvas.dart';
import 'package:flutter/material.dart';

Map<String, dynamic> _map(Object? value) => value is Map
    ? {
        for (final entry in value.entries)
          if (entry.key is String) entry.key as String: entry.value,
      }
    : const {};

List<dynamic> _list(Object? value) => value is List ? value : const [];

Color _minigameAccent(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? Colors.green.shade300
    : Colors.green.shade700;

String _number(Object? value) {
  if (value is! num || !value.isFinite) return '—';
  return value.abs() < 1e15 && value == value.roundToDouble()
      ? '${value.toInt()}'
      : '$value';
}

bool _canPreviewSpawn(List<Object?> values, int columns) {
  var left = 0.0;
  var right = columns * 64.0;
  for (final value in values) {
    if (value is! num || !value.isFinite) return false;
    final position = value.toDouble();
    if (position < left) left = position;
    if (position > right) right = position;
  }
  return ((right + 16) - (left - 16)).isFinite;
}

/// Summarizes the imported configuration without filling or saving omissions.
Widget buildCamelMinigameOverviewCard({
  required BuildContext context,
  required PvzLevelFile levelFile,
}) {
  final object = findModuleObject(levelFile, 'CamelMinigameProperties');
  if (object == null) return const SizedBox.shrink();
  final l10n = AppLocalizations.of(context)!;
  final nativeDefaults = CamelMinigamePropertiesData.fromJson({}).toJson();
  final data = {...nativeDefaults, ..._map(object.objData)};
  final cardTypes = data['CardTypesUsed'];
  final used = cardTypes is num && cardTypes.isFinite ? cardTypes.toInt() : 0;
  final tutorial = data['ShowTutorial'] == true;
  final (rows, columns) = LevelParser.getGridDimensionsFromFile(levelFile);
  final spawnValues = [
    data['MaxSpawnX'],
    data['MinSpawnXStart'],
    data['MinSpawnXEnd'],
  ];
  final canPreview = _canPreviewSpawn(spawnValues, columns);
  // Card symbols unlock in a different order from their numbered image files.
  const symbols = [2, 3, 1, 4, 5, 7, 6];
  return _MinigameCard(
    key: const ValueKey('overviewCamelMinigameCard'),
    title: l10n.moduleTitle_CamelMinigameProperties,
    icon: ModuleRegistry.getMetadata('CamelMinigameProperties').icon,
    children: [
      _Facts(
        children: [
          OverviewInfoChip(
            key: const ValueKey('overviewCamelCardTypes'),
            icon: Icons.style_outlined,
            label: '${l10n.camelCardTypesUsed}: ${_number(cardTypes)}',
            color: overviewInfoColor(context, OverviewInfoTone.quantity),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (index, asset) in symbols.indexed)
            Opacity(
              opacity: index < used ? 1 : .25,
              child: Image.asset(
                'assets/images/others/camelminigame_$asset.webp',
                key: ValueKey('overviewCamelCardSymbol-$asset'),
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      _Facts(
        children: [
          OverviewInfoChip(
            key: const ValueKey('overviewCamelTutorial'),
            icon: Icons.school_outlined,
            label:
                '${l10n.camelShowTutorial}: '
                '${tutorial ? l10n.pluginEnabled : l10n.pluginDisabled}',
            color: overviewInfoColor(context, OverviewInfoTone.tutorial),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _Facts(
        children: [
          _Fact(
            l10n.camelRiseStagger,
            data['CamelSegmentRiseStagger'],
            tone: OverviewInfoTone.delay,
          ),
          _Fact(
            l10n.camelCardMatchTime,
            data['CardMatchTime'],
            icon: Icons.timer_outlined,
            tone: OverviewInfoTone.duration,
          ),
          _Fact(
            l10n.camelCardMatchingTime,
            data['CardMatchingTime'],
            icon: Icons.timer_outlined,
            tone: OverviewInfoTone.duration,
          ),
          _Fact(
            l10n.camelCardNoMatchTime,
            data['CardNoMatchTime'],
            icon: Icons.timer_outlined,
            tone: OverviewInfoTone.duration,
          ),
          if (tutorial)
            _Fact(
              l10n.camelTutorialRiseDelay,
              data['InitialTutorialZombieRiseDelay'],
              icon: Icons.school_outlined,
              tone: OverviewInfoTone.tutorial,
            ),
        ],
      ),
      const SizedBox(height: 16),
      _Subheading(l10n.camelSpawnDistance),
      const SizedBox(height: 10),
      if (canPreview)
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: CamelSpawnDistancePreview(
              key: const ValueKey('overviewCamelSpawnPreview'),
              rows: rows,
              columns: columns,
              maxSpawnX: (spawnValues[0] as num).toDouble(),
              minSpawnXStart: (spawnValues[1] as num).toDouble(),
              minSpawnXEnd: (spawnValues[2] as num).toDouble(),
            ),
          ),
        )
      else
        _Facts(
          children: [
            _Fact(
              l10n.camelMaxSpawnX,
              data['MaxSpawnX'],
              tone: OverviewInfoTone.position,
            ),
            _Fact(
              l10n.camelMinSpawnXStart,
              data['MinSpawnXStart'],
              tone: OverviewInfoTone.position,
            ),
            _Fact(
              l10n.camelMinSpawnXEnd,
              data['MinSpawnXEnd'],
              tone: OverviewInfoTone.position,
            ),
          ],
        ),
      const SizedBox(height: 8),
      _Facts(
        children: [
          _Fact(
            l10n.camelAdditionalXBuffer,
            data['AdditionalXBufferBetweenChains'],
            icon: Icons.space_bar,
            tone: OverviewInfoTone.position,
          ),
        ],
      ),
    ],
  );
}

Widget buildCannonMinigameOverviewCard({
  required BuildContext context,
  required PvzLevelFile levelFile,
}) {
  final object = findModuleObject(levelFile, cannonMinigameClass);
  final tutorial = findModuleObject(levelFile, pirateCannonTutorialClass);
  if (object == null && tutorial == null) return const SizedBox.shrink();
  final l10n = AppLocalizations.of(context)!;
  final data = _map(object?.objData);
  final tutorialData = _map(tutorial?.objData);
  final lanes = _list(data['Lanes']);
  final combos = _list(data['ComboBrackets']);
  final flags = _list(data['RowHasCannon']);
  final cannonRows = [
    for (var row = 0; row < flags.length; row++)
      if (flags[row] is num && (flags[row] as num) > 0) row,
  ];
  return _MinigameCard(
    key: const ValueKey('overviewCannonMinigameCard'),
    title: object == null
        ? l10n.moduleTitle_PirateCannonTutorialProperties
        : l10n.moduleTitle_CannonMinigameProperties,
    icon: ModuleRegistry.cannonMinigameIcon,
    children: [
      if (object != null) ...[
        _Facts(
          children: [
            _Fact(
              l10n.cannonMinScore,
              data['MinScore'],
              key: const ValueKey('overviewCannonMinScore'),
              icon: Icons.flag_outlined,
              tone: OverviewInfoTone.score,
            ),
            _Fact(
              l10n.cannonBaseZombieKillScore,
              data['BaseZombieKillScore'],
              key: const ValueKey('overviewCannonBaseScore'),
              icon: Icons.stars_outlined,
              tone: OverviewInfoTone.score,
            ),
            _Fact(
              l10n.cannonMinRewardGold,
              data['MinRewardGold'],
              key: const ValueKey('overviewCannonMinReward'),
              icon: Icons.monetization_on_outlined,
              tone: OverviewInfoTone.reward,
            ),
            _Fact(
              l10n.cannonMaxRewardGold,
              data['MaxRewardGold'],
              key: const ValueKey('overviewCannonMaxReward'),
              icon: Icons.monetization_on_outlined,
              tone: OverviewInfoTone.reward,
            ),
            _Fact(
              l10n.cannonBaseMovementRate,
              data['BaseMovementRate'],
              icon: Icons.speed,
              tone: OverviewInfoTone.speed,
            ),
            _Fact(
              l10n.cannonSlowdownMovementRate,
              data['SlowdownMovementRate'],
              icon: Icons.speed,
              tone: OverviewInfoTone.slowdown,
            ),
            _Fact(
              l10n.cannonBufferDistance,
              data['BufferDistance'],
              icon: Icons.space_bar,
              tone: OverviewInfoTone.position,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _Subheading('${l10n.cannonRowHasCannon} (${cannonRows.length})'),
        if (cannonRows.isNotEmpty) ...[
          const SizedBox(height: 8),
          OverviewEqualHeightWrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final row in cannonRows)
                OverviewInfoChip(
                  key: ValueKey('overviewCannonRow-$row'),
                  icon: Icons.check_circle_outline,
                  label: l10n.rowN(row + 1),
                  color: overviewInfoColor(context, OverviewInfoTone.quantity),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _Subheading('${l10n.cannonLanes} (${lanes.length})'),
        if (lanes.isNotEmpty) ...[
          const SizedBox(height: 10),
          _CannonLaneOverview(lanes: lanes, levelFile: levelFile),
        ],
        const SizedBox(height: 16),
        _Subheading('${l10n.cannonComboBrackets} (${combos.length})'),
        for (final (index, raw) in combos.indexed) ...[
          const SizedBox(height: 10),
          _ComboSummary(
            key: ValueKey('overviewCannonCombo-$index'),
            data: _map(raw),
            number: index + 1,
          ),
        ],
      ],
      if (tutorial != null) ...[
        if (object != null) ...[
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          _Subheading(l10n.moduleTitle_PirateCannonTutorialProperties),
          const SizedBox(height: 8),
        ],
        _Facts(
          children: [
            OverviewInfoChip(
              key: const ValueKey('overviewCannonTutorial'),
              icon: Icons.school_outlined,
              label:
                  '${l10n.cannonShowTutorial}: '
                  '${tutorialData['ShowTutorial'] == true ? l10n.pluginEnabled : l10n.pluginDisabled}',
              color: overviewInfoColor(context, OverviewInfoTone.tutorial),
            ),
          ],
        ),
      ],
    ],
  );
}

class _CannonLaneOverview extends StatefulWidget {
  const _CannonLaneOverview({required this.lanes, required this.levelFile});

  final List<dynamic> lanes;
  final PvzLevelFile levelFile;

  @override
  State<_CannonLaneOverview> createState() => _CannonLaneOverviewState();
}

class _CannonLaneOverviewState extends State<_CannonLaneOverview> {
  int _lane = 0;
  final _sidebarController = ScrollController(keepScrollOffset: false);

  @override
  void dispose() {
    _sidebarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final index = _lane.clamp(0, widget.lanes.length - 1).toInt();
    final points = _list(_map(widget.lanes[index])['SplinePoints']);
    final (rows, columns) = LevelParser.getGridDimensionsFromFile(
      widget.levelFile,
    );
    final accent = _minigameAccent(context);
    return OverviewPreviewBrowser(
      key: const ValueKey('overviewCannonLaneBrowser'),
      sidebar: OverviewPreviewSidebar(
        key: const ValueKey('overviewCannonLaneSidebar'),
        labels: [
          for (var lane = 0; lane < widget.lanes.length; lane++)
            l10n.cannonLane(lane + 1),
        ],
        selectedIndex: index,
        onSelected: (lane) => setState(() => _lane = lane),
        controller: _sidebarController,
        accentColor: accent,
        itemKeyBuilder: (lane) => ValueKey('overviewCannonLane-$lane'),
      ),
      preview: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OverviewInfoChip(
              key: const ValueKey('overviewCannonPointCount'),
              icon: Icons.timeline,
              label: l10n.overviewPathPointCount(points.length),
              color: overviewInfoColor(context, OverviewInfoTone.quantity),
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            label:
                '${l10n.cannonLane(index + 1)}, ${l10n.overviewPathPointCount(points.length)}',
            readOnly: true,
            excludeSemantics: true,
            child: IgnorePointer(
              child: Center(
                child: CannonLaneCanvas(
                  key: const ValueKey('overviewCannonLanePreview'),
                  points: points,
                  onAdd: (_) {},
                  onDeletePoint: (_) {},
                  playfieldBounds: Rect.fromLTWH(
                    200,
                    184,
                    columns * 64.0,
                    rows * 76.0,
                  ),
                  rows: rows,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComboSummary extends StatelessWidget {
  const _ComboSummary({super.key, required this.data, required this.number});

  final Map<String, dynamic> data;
  final int number;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final accent = overviewConfigurationColor(context, number - 1);
    final captions = _list(data['Exclamations']).whereType<String>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: overviewInfoDecoration(accent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${l10n.cannonComboBrackets} $number',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${l10n.cannonZombiesKilled}: ${_number(data['ZombiesKilled'])}',
            style: theme.textTheme.bodySmall?.copyWith(color: accent),
          ),
          Text(
            '${l10n.cannonScoreMultiplier}: ×${_number(data['ScoreMultiplier'])}',
            style: theme.textTheme.bodySmall?.copyWith(color: accent),
          ),
          if (captions.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${l10n.cannonExclamations}: '
              '${captions.map((caption) => cannonExclamationText(caption, Localizations.localeOf(context).languageCode)).join(' / ')}',
              style: theme.textTheme.bodySmall?.copyWith(color: accent),
            ),
          ],
        ],
      ),
    );
  }
}

class _MinigameCard extends StatelessWidget {
  const _MinigameCard({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _minigameAccent(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: .1),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Padding(
          padding: EdgeInsets.symmetric(
            horizontal: (constraints.maxWidth * .06).clamp(0.0, 20.0),
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OverviewSectionHeader(icon: icon, title: title, color: accent),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Subheading extends StatelessWidget {
  const _Subheading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
  );
}

class _Facts extends StatelessWidget {
  const _Facts({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      OverviewEqualHeightWrap(spacing: 12, runSpacing: 10, children: children);
}

class _Fact extends StatelessWidget {
  const _Fact(
    this.label,
    this.value, {
    super.key,
    this.icon = Icons.tune_outlined,
    this.tone = OverviewInfoTone.quantity,
  });
  final String label;
  final Object? value;
  final IconData icon;
  final OverviewInfoTone tone;

  @override
  Widget build(BuildContext context) => OverviewInfoChip(
    icon: icon,
    label: '$label: ${_number(value)}',
    color: overviewInfoColor(context, tone),
  );
}
