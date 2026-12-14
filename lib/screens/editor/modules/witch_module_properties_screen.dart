import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/rtid_parser.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/theme/app_theme.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';

/// Witch module editor (`WitchModuleProperties`). Default uses LevelModules.
class WitchModulePropertiesScreen extends StatefulWidget {
  const WitchModulePropertiesScreen({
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
  final void Function(String newRtid)? onModeToggled;

  @override
  State<WitchModulePropertiesScreen> createState() =>
      _WitchModulePropertiesScreenState();
}

class _WitchModulePropertiesScreenState
    extends State<WitchModulePropertiesScreen> {
  static const _defaultAlias = 'WitchModule';
  static const _objClass = 'WitchModuleProperties';
  late String _alias;

  late WitchModulePropertiesData _data;
  late TextEditingController _spawnIntervalCtrl;

  bool get _isCustomMode {
    final info = RtidParser.parse(widget.rtid);
    return info?.source == 'CurrentLevel';
  }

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
      try {
        _data = WitchModulePropertiesData.fromJson(
          Map<String, dynamic>.from(existing.objData as Map),
        );
      } catch (_) {
        _data = WitchModulePropertiesData();
      }
    } else {
      _data = WitchModulePropertiesData();
    }
    _spawnIntervalCtrl = TextEditingController(
      text: '${_data.witchSpawnInterval}',
    );
  }

  void _sync() {
    final obj = widget.levelFile.objects.firstWhereOrNull(
      (o) => o.aliases?.contains(_alias) == true,
    );
    if (obj != null) {
      obj.objData = _data.toJson();
    }
    widget.onChanged();
    setState(() {});
  }

  void _onToggleMode(bool enableCustom) {
    if (enableCustom) {
      final newRtid = enableToggleableModuleCustomLevel(
        levelFile: widget.levelFile,
        levelDef: widget.levelDef,
        currentRtid: widget.rtid,
        currentAlias: _alias,
        defaultAlias: _defaultAlias,
        objClass: _objClass,
        objData: _data.toJson(),
      );
      widget.onChanged();
      widget.onModeToggled?.call(newRtid);
      return;
    }

    final newRtid = revertToggleableModuleToLevelModules(
      levelFile: widget.levelFile,
      levelDef: widget.levelDef,
      currentRtid: widget.rtid,
      currentAlias: _alias,
      defaultAlias: _defaultAlias,
      onAliasUpdated: () => setState(() => _alias = _defaultAlias),
    );
    widget.onChanged();
    setState(() => _alias = _defaultAlias);
    widget.onModeToggled?.call(newRtid);
  }

  @override
  void dispose() {
    _spawnIntervalCtrl.dispose();
    super.dispose();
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
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeColor = isDark ? pvzPurpleDark : pvzPurpleLight;
    final isCustom = _isCustomMode;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: buildEditorObjectAppBarTitle(
          context: context,
          localizedName: resolveModuleTitleByObjClass(context, _objClass),
          isEvent: false,
          objClass: _objClass,
          foregroundColor: theme.colorScheme.onPrimary,
        ),
        backgroundColor: purpleHeaderColor(theme.brightness),
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => showEditorHelpDialog(
              context,
              isEvent: false,
              title: l10n?.witchModuleHelpTitle ?? 'Witch module',
              themeColor: themeColor,
              sections: [
                HelpSectionData(
                  title: l10n?.overview ?? 'Overview',
                  body:
                      l10n?.witchModuleHelpIntro ??
                      'Configures the pumpkin witch intro animation and subtitles.',
                ),
                HelpSectionData(
                  title: l10n?.witchModuleHelpParams ?? 'Parameters',
                  body:
                      l10n?.witchModuleHelpParamsBody ??
                      'By default uses LevelModules. Enable custom mode to edit locally.',
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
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
              accentColor: themeColor,
              requiresCustomLocal: true,
              customLocalEnabled: isCustom,
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: EditorResponsiveActionRow(
                  scaleBreakpointWithText: true,
                  content: Row(
                    children: [
                      Icon(Icons.auto_fix_high, color: themeColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.customLocalParams ??
                                  'Custom local parameters',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: themeColor,
                              ),
                            ),
                            Text(
                              isCustom
                                  ? (l10n?.currentModeLocal ??
                                        'Current: local (@CurrentLevel)')
                                  : (l10n?.currentModeSystem ??
                                        'Current: system default (@LevelModules)'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  action: Theme(
                    data: theme.copyWith(
                      switchTheme: SwitchThemeData(
                        thumbColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? themeColor
                              : null,
                        ),
                        trackColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? themeColor.withValues(alpha: 0.5)
                              : null,
                        ),
                      ),
                    ),
                    child: Switch(value: isCustom, onChanged: _onToggleMode),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isCustom
                  ? Card(
                      key: const ValueKey('params'),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.paramAdjust ?? 'Parameter adjust',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: themeColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            EditorResponsiveInputField(
                              label:
                                  l10n?.witchModuleSpawnInterval ??
                                  'Witch spawn interval (WitchSpawnInterval)',
                              builder: (context, decoration) => TextFormField(
                                autovalidateMode: AutovalidateMode.always,
                                validator: (text) =>
                                    validateEditorNumber(context, text, min: 0),

                                controller: _spawnIntervalCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: decoration,
                                onChanged: (v) {
                                  final n = double.tryParse(v);
                                  if (n != null && n.isFinite) {
                                    _data.witchSpawnInterval = n;
                                    _sync();
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty')),
            ),
          ],
        ),
      ),
    );
  }
}
