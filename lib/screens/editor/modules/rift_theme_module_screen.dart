import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/rift_theme_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/screens/select/rift_theme_selection_screen.dart';
import 'package:c_editor/theme/app_theme.dart'
    show pvzPurpleDark, pvzPurpleLight, purpleHeaderColor;
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';
import 'package:c_editor/widgets/rift_theme_widgets.dart';
import 'package:c_editor/widgets/selection_list_confirmation.dart';

/// Custom rift theme list module (`RiftThemeDemoModuleProperties`).
class RiftThemeModuleScreen extends StatefulWidget {
  const RiftThemeModuleScreen({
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
  State<RiftThemeModuleScreen> createState() => _RiftThemeModuleScreenState();
}

class _RiftThemeModuleScreenState extends State<RiftThemeModuleScreen> {
  static const _objClass = 'RiftThemeDemoModuleProperties';
  late String _alias;

  late PvzObject _moduleObj;
  late RiftThemeDemoModulePropertiesData _data;
  final _scrollController = ScrollController(keepScrollOffset: false);

  @override
  void initState() {
    super.initState();
    _alias = aliasFromRtid(widget.rtid);
    _loadData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
        objClass: _objClass,
        objData: RiftThemeDemoModulePropertiesData().toJson(),
      );
      widget.levelFile.objects.add(_moduleObj);
    }
    try {
      _data = RiftThemeDemoModulePropertiesData.fromJson(
        Map<String, dynamic>.from(_moduleObj.objData as Map),
      );
    } catch (_) {
      _data = RiftThemeDemoModulePropertiesData();
    }
  }

  void _sync() {
    _moduleObj.objData = _data.toJson();
    widget.onChanged();
    setState(() {});
  }

  void _removeTheme(int index) {
    final themes = List<String>.from(_data.demoRiftThemeName)..removeAt(index);
    _data = RiftThemeDemoModulePropertiesData(demoRiftThemeName: themes);
    _sync();
  }

  Future<void> _openThemeSelection(AppLocalizations? l10n) async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? pvzPurpleDark : pvzPurpleLight;

    final result = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(
        builder: (_) => RiftThemeSelectionScreen(
          stateBucketId:
              'level:${identityHashCode(widget.levelFile)}:rift-theme',
          initialSelectedIds: _data.demoRiftThemeName,
          accentColor: accentColor,
          onThemesConfirmed: (ids) => Navigator.pop(context, ids),
          onBack: () => Navigator.pop(context),
        ),
      ),
    );

    if (result != null && mounted) {
      _data = RiftThemeDemoModulePropertiesData(demoRiftThemeName: result);
      _sync();
    }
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
    final accentColor = isDark ? pvzPurpleDark : pvzPurpleLight;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n?.back ?? 'Back',
          onPressed: widget.onBack,
        ),
        backgroundColor: purpleHeaderColor(theme.brightness),
        foregroundColor: theme.colorScheme.surface,
        title: buildEditorObjectAppBarTitle(
          context: context,
          localizedName: resolveModuleTitleByObjClass(context, _objClass),
          isEvent: false,
          objClass: _objClass,
          foregroundColor: theme.colorScheme.surface,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n?.tooltipAboutModule ?? 'About this module',
            onPressed: () => showEditorHelpDialog(
              context,
              isEvent: false,
              title: l10n?.riftThemeHelpTitle ?? 'Rift theme module',
              themeColor: accentColor,
              sections: [
                HelpSectionData(
                  title: l10n?.overview ?? 'Overview',
                  body: l10n?.riftThemeHelpOverview ?? '',
                ),
                HelpSectionData(
                  title: l10n?.riftThemeHelpUsage ?? 'Usage',
                  body: l10n?.riftThemeHelpUsageBody ?? '',
                ),
                HelpSectionData(
                  title: l10n?.riftThemeHelpUnique ?? 'Unique themes',
                  body: l10n?.riftThemeHelpUniqueBody ?? '',
                ),
              ],
            ),
          ),
        ],
      ),
      body: SelectionListConfirmation(
        controller: _scrollController,
        itemCount: _data.demoRiftThemeName.length,
        builder: (context, listPadding, lastItemKey) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: ModuleAliasInputField(
                rtid: widget.rtid,
                alias: _alias,
                levelFile: widget.levelFile,
                onAliasChanged: _handleAliasChanged,
                onChanged: widget.onChanged,
                accentColor: accentColor,
              ),
            ),
            Expanded(
              child: _data.demoRiftThemeName.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n?.riftThemeEmpty ??
                              'No themes selected. Tap the button below to choose themes.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: listPadding,
                      itemCount: _data.demoRiftThemeName.length,
                      itemBuilder: (context, index) {
                        final id = _data.demoRiftThemeName[index];
                        final nameKey = RiftThemeRepository.nameKey(id);
                        final name = ResourceNames.lookup(context, nameKey);
                        final displayName = name != nameKey ? name : id;
                        final isUnknown = !RiftThemeRepository.isKnown(id);
                        return Card(
                          key: index == _data.demoRiftThemeName.length - 1
                              ? lastItemKey
                              : null,
                          margin: const EdgeInsets.only(bottom: 8),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onLongPress: () =>
                                showRiftThemeDetailsDialog(context, id),
                            onSecondaryTap: () =>
                                showRiftThemeDetailsDialog(context, id),
                            borderRadius: BorderRadius.circular(12),
                            child: ListTile(
                              minTileHeight: 72,
                              leading: SizedBox(
                                width: 76,
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      child: Text(
                                        '${index + 1}.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                          fontWeight: FontWeight.normal,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    RiftThemeIcon(themeId: id, size: 42),
                                  ],
                                ),
                              ),
                              title: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    id,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: isUnknown
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          editorWarningIcon,
                                          color: editorWarningBannerForeground(
                                            theme.brightness,
                                          ),
                                          size: 20,
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                          ),
                                          tooltip: l10n?.delete ?? 'Delete',
                                          onPressed: () => _removeTheme(index),
                                        ),
                                      ],
                                    )
                                  : IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      tooltip: l10n?.delete ?? 'Delete',
                                      onPressed: () => _removeTheme(index),
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        confirmation: FloatingActionButton(
          onPressed: () => _openThemeSelection(l10n),
          backgroundColor: accentColor,
          foregroundColor: theme.colorScheme.surface,
          tooltip: l10n?.riftThemeSelectThemes ?? 'Select themes',
          child: const Icon(Icons.edit),
        ),
      ),
    );
  }
}
