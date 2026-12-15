import 'dart:convert';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:re_editor/re_editor.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:c_editor/data/repository/level_repository.dart';
import 'package:c_editor/data/interface_menu_config.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/unused_level_object_utils.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/escape_override.dart';
import 'package:c_editor/services/app_update_work_state.dart';
import 'package:c_editor/utils/json_syntax_highlight.dart';
import 'package:c_editor/utils/json_viewer_search.dart';
import 'package:c_editor/widgets/app_message.dart';
import 'package:c_editor/widgets/autosave.dart';
import 'package:c_editor/widgets/editor_components.dart'
    show EditorPopupMenuTile;
import 'package:c_editor/widgets/json_code_document_view.dart';
import 'package:c_editor/widgets/json_viewer_search_bar.dart';

const _fontSizeKey = 'json_viewer_font_size';
const _searchHistoryKey = 'json_viewer_search_history';
const _replaceHistoryKey = 'json_viewer_replace_history';
const _maxSearchHistory = 10;

/// Indent for on-screen JSON (view, edit, copy). Files still save with `\t`.
const _jsonIndent = '    ';
final _jsonEncoder = const JsonEncoder.withIndent(_jsonIndent);

/// Line metrics for structured object cards (raw/edit use [JsonCodeDocumentView]).
const _codeLineHeightFactor = 1.5;
const _codeFontFamily = 'monospace';
const _textHeightBehavior = TextHeightBehavior(
  applyHeightToFirstAscent: false,
  applyHeightToLastDescent: false,
);

TextStyle _codeTextStyle({required double fontSize, Color? color}) => TextStyle(
  fontFamily: _codeFontFamily,
  fontSize: fontSize,
  height: _codeLineHeightFactor,
  color: color,
  leadingDistribution: TextLeadingDistribution.even,
);

StrutStyle _codeStrutStyle(double fontSize) => StrutStyle(
  fontFamily: _codeFontFamily,
  fontSize: fontSize,
  height: _codeLineHeightFactor,
  forceStrutHeight: true,
  leadingDistribution: TextLeadingDistribution.even,
);

class _EscapeIntent extends Intent {
  const _EscapeIntent();
}

/// Cached font size for immediate apply on screen enter (before async load).
double? _cachedFontSize;

enum _JsonViewMode { rawText, structured }

TextStyle _matchStyle(
  TextStyle base,
  ColorScheme colors, {
  bool active = false,
}) => base.copyWith(
  backgroundColor: active ? colors.primary : colors.primaryContainer,
  color: active ? colors.onPrimary : colors.onPrimaryContainer,
);

/// JSON code viewer. Ported from Z-Editor-master JsonCodeViewerScreen.kt
/// Includes font size slider, edit/save, and scrollbar.
class JsonViewerScreen extends StatefulWidget {
  const JsonViewerScreen({
    super.key,
    required this.fileName,
    required this.filePath,
    required this.levelFile,
    required this.onBack,
    this.onSaved,
    this.saveLevel,
    this.menuActions,
  });

  final String fileName;
  final String filePath;
  final PvzLevelFile levelFile;
  final VoidCallback onBack;
  final VoidCallback? onSaved;
  final Future<void> Function(String filePath, PvzLevelFile levelFile)?
  saveLevel;
  final List<InterfaceMenuActionPreference>? menuActions;

  @override
  State<JsonViewerScreen> createState() => _JsonViewerScreenState();
}

class _JsonViewerScreenState extends State<JsonViewerScreen> {
  double _fontSize = _cachedFontSize ?? 12;
  final _objectScrollController = ScrollController();
  final _codeScrollController = CodeScrollController();
  late final CodeLineEditingController _codeController;
  late final CodeFindController _findController;
  bool _isEditing = false;
  String _editInitialText = '';
  bool _confirmingCancelEdit = false;
  bool _savingEdit = false;
  final _searchController = TextEditingController();
  final _replaceController = TextEditingController();
  String? _syntaxError;
  _JsonViewMode _viewMode = _JsonViewMode.rawText;
  final Map<int, bool> _expandedStates = {};
  bool Function()? _escapeHandler;

  bool _matchCase = false;
  bool _wholeWords = false;
  bool _useRegex = false;
  bool _regexError = false;
  List<String> _searchHistory = [];
  List<String> _replaceHistory = [];
  List<JsonViewerTextMatch> _matches = const [];
  int _currentMatchIndex = 0;
  final List<int?> _matchObjectIndices = [];
  final Map<int, List<JsonViewerTextMatch>> _objectMatches = {};
  double? _pinchBaseFontSize;

  @override
  void initState() {
    super.initState();
    _codeController = CodeLineEditingController.fromText(
      _rawPrettyText(),
      const CodeLineOptions(indentSize: 4),
    );
    _findController = CodeFindController(_codeController)
      ..addListener(_onCodeFindChanged);
    AppUpdateWorkTracker.instance.register(
      this,
      () => AppUpdateWorkState(
        hasUnsavedJson: _isEditing && _codeController.text != _editInitialText,
      ),
    );
    _loadFontSize();
    _loadSearchHistories();
    _pushEscapeHandler();
  }

  JsonViewerSearchOptions get _searchOptions => JsonViewerSearchOptions(
    caseSensitive: _matchCase,
    wholeWords: _wholeWords,
    regex: _useRegex,
  );

  Future<void> _loadSearchHistories() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _searchHistory = prefs.getStringList(_searchHistoryKey) ?? [];
      _replaceHistory = prefs.getStringList(_replaceHistoryKey) ?? [];
    });
  }

  Future<void> _pushHistory(
    String key,
    String value,
    List<String> current,
  ) async {
    if (value.isEmpty) return;
    final next = [
      value,
      ...current.where((e) => e != value),
    ].take(_maxSearchHistory).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, next);
    if (!mounted) return;
    setState(() {
      if (key == _searchHistoryKey) {
        _searchHistory = next;
      } else {
        _replaceHistory = next;
      }
    });
  }

  List<int> _fontSizeOptions(bool isDesktop) => isDesktop
      ? const [12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24]
      : const [6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18];

  void _setFontSize(double value) {
    _cachedFontSize = value;
    setState(() => _fontSize = value);
    _saveFontSize(value);
  }

  double _fontSizeMin(bool isDesktop) => isDesktop ? 12.0 : 6.0;

  double _fontSizeMax(bool isDesktop) => isDesktop ? 24.0 : 18.0;

  void _adjustFontSizeByStep(double step, bool isDesktop) {
    final next = (_fontSize + step).clamp(
      _fontSizeMin(isDesktop),
      _fontSizeMax(isDesktop),
    );
    if (next != _fontSize) {
      _setFontSize(next.roundToDouble());
    }
  }

  Widget _wrapWithFontSizeGestures({
    required Widget child,
    required bool isDesktop,
  }) {
    return Listener(
      onPointerSignal: (event) {
        if (event is! PointerScrollEvent) return;
        final keyboard = HardwareKeyboard.instance;
        if (!keyboard.isControlPressed && !keyboard.isMetaPressed) return;
        final step = event.scrollDelta.dy > 0 ? -1.0 : 1.0;
        _adjustFontSizeByStep(step, isDesktop);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onScaleStart: (_) => _pinchBaseFontSize = _fontSize,
        onScaleUpdate: (details) {
          final base = _pinchBaseFontSize;
          if (base == null) return;
          final next = (base * details.scale).clamp(
            _fontSizeMin(isDesktop),
            _fontSizeMax(isDesktop),
          );
          if (next.roundToDouble() != _fontSize.roundToDouble()) {
            _setFontSize(next.roundToDouble());
          }
        },
        onScaleEnd: (_) => _pinchBaseFontSize = null,
        child: child,
      ),
    );
  }

  String _rawPrettyText() => _jsonEncoder.convert(widget.levelFile.toJson());

  /// Reloads the code editor from the level (after save, discard, or when the
  /// level changed from structured mode).
  void _refreshCodeText() {
    final pretty = _rawPrettyText();
    if (_codeController.text != pretty) _codeController.text = pretty;
  }

  void _invalidateRenderedJson() {
    _jsonStringCache.clear();
    _refreshCodeText();
  }

  Future<void> _copyTextToClipboard(
    String text, {
    required String successMessage,
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    AppMessage.show(context, successMessage, icon: Icons.check_circle);
  }

  Future<void> _copyLevelJson() async {
    final l10n = AppLocalizations.of(context);
    await _copyTextToClipboard(
      _rawPrettyText(),
      successMessage: l10n?.jsonViewerCopied ?? 'JSON copied to clipboard',
    );
  }

  Future<void> _copyObjectJson(PvzObject obj) async {
    final l10n = AppLocalizations.of(context);
    await _copyTextToClipboard(
      _jsonEncoder.convert(obj.toJson()),
      successMessage: l10n?.jsonViewerCopied ?? 'JSON copied to clipboard',
    );
  }

  /// Raw reading and edit modes search through [CodeFindController]; the
  /// structured object list keeps its own match list.
  bool get _usesCodeFind => _isEditing || _viewMode == _JsonViewMode.rawText;

  int get _searchMatchCount => _usesCodeFind
      ? (_findController.value?.result?.matches.length ?? 0)
      : _matches.length;

  int get _searchMatchIndex => _usesCodeFind
      ? (_findController.value?.result?.index ?? 0)
      : _currentMatchIndex;

  void _onCodeFindChanged() {
    if (mounted) setState(() {});
  }

  void _closeCodeFind() {
    if (_findController.value == null) return;
    // Closing hands focus to the editor; keep it in the search field.
    final focused = FocusManager.instance.primaryFocus;
    _findController.close();
    focused?.requestFocus();
  }

  void _syncCodeFind() {
    final query = _searchController.text;
    final regexInvalid =
        query.isNotEmpty &&
        _useRegex &&
        buildJsonViewerSearchPattern(query, _searchOptions) == null;
    setState(() {
      _matches = const [];
      _matchObjectIndices.clear();
      _objectMatches.clear();
      _currentMatchIndex = 0;
      _regexError = regexInvalid;
    });
    if (query.isEmpty || regexInvalid) {
      _closeCodeFind();
      return;
    }

    final find = _findController;
    if (find.value == null) find.findMode();
    // Whole words has no find-controller option, so it becomes a regex.
    final regex = _useRegex || _wholeWords;
    if (find.value!.option.caseSensitive != _matchCase) {
      find.toggleCaseSensitive();
    }
    if (find.value!.option.regex != regex) find.toggleRegex();
    final pattern = _wholeWords && !_useRegex
        ? '\\b${RegExp.escape(query)}\\b'
        : query;
    if (find.findInputController.text != pattern) {
      find.findInputController.text = pattern;
    }
  }

  void _runSearch({bool reveal = true, int matchIndex = 0}) {
    if (_usesCodeFind) {
      _syncCodeFind();
      return;
    }
    _closeCodeFind();

    final query = _searchController.text;
    if (query.isEmpty) {
      setState(() {
        _matches = const [];
        _matchObjectIndices.clear();
        _objectMatches.clear();
        _currentMatchIndex = 0;
        _regexError = false;
      });
      return;
    }

    final opts = _searchOptions;
    if (_useRegex && buildJsonViewerSearchPattern(query, opts) == null) {
      setState(() {
        _matches = const [];
        _matchObjectIndices.clear();
        _objectMatches.clear();
        _currentMatchIndex = 0;
        _regexError = true;
      });
      return;
    }

    final matches = <JsonViewerTextMatch>[];
    final objectIndices = <int?>[];
    _objectMatches.clear();
    final objects = widget.levelFile.objects;
    for (var i = 0; i < objects.length; i++) {
      final json = _jsonEncoder.convert(objects[i].objData);
      final objectMatches = findJsonViewerMatches(json, query, opts);
      if (objectMatches.isNotEmpty) {
        _objectMatches[i] = objectMatches;
        matches.addAll(objectMatches);
        objectIndices.addAll(List.filled(objectMatches.length, i));
      }
    }

    final activeIndex = matches.isEmpty
        ? 0
        : matchIndex.clamp(0, matches.length - 1);
    setState(() {
      _matches = matches;
      _matchObjectIndices
        ..clear()
        ..addAll(objectIndices);
      _currentMatchIndex = activeIndex;
      _regexError = false;
    });
    if (matches.isEmpty) return;
    if (reveal) _goToMatch(activeIndex);
  }

  void _goToMatch(int index) {
    if (_matches.isEmpty) return;
    final safeIndex = index.clamp(0, _matches.length - 1);
    setState(() => _currentMatchIndex = safeIndex);
    final objectIndex = _matchObjectIndices[safeIndex];
    if (objectIndex != null) {
      setState(() => _expandedStates[objectIndex] = true);
      _scrollToLine(objectIndex);
    }
  }

  void _scrollToLine(int lineIndex) {
    if (!_objectScrollController.hasClients) return;
    final lineHeight = _fontSize * _codeLineHeightFactor;
    final target = (lineIndex * lineHeight).clamp(
      0.0,
      _objectScrollController.position.maxScrollExtent,
    );
    _objectScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void _onPreviousMatch() {
    if (_usesCodeFind) {
      _findController.previousMatch();
      return;
    }
    if (_matches.isEmpty) return;
    final next = (_currentMatchIndex - 1 + _matches.length) % _matches.length;
    _goToMatch(next);
  }

  void _onNextMatch() {
    if (_usesCodeFind) {
      _findController.nextMatch();
      return;
    }
    if (_matches.isEmpty) return;
    final next = (_currentMatchIndex + 1) % _matches.length;
    _goToMatch(next);
  }

  void _replaceCurrentMatch() {
    if (_savingEdit || !_isEditing || _searchMatchCount == 0) return;
    final replacement = _replaceController.text;
    _findController.replaceInputController.text = replacement;
    _findController.replaceMatch();
    _pushHistory(_replaceHistoryKey, replacement, _replaceHistory);
  }

  void _replaceAllMatches() {
    if (_savingEdit || !_isEditing || _searchMatchCount == 0) return;
    final replacement = _replaceController.text;
    _findController.replaceInputController.text = replacement;
    _findController.replaceAllMatches();
    _pushHistory(_replaceHistoryKey, replacement, _replaceHistory);
  }

  void _onSearchChanged(String value) {
    _runSearch();
  }

  void _commitSearchHistory() {
    _pushHistory(_searchHistoryKey, _searchController.text, _searchHistory);
  }

  Future<void> _loadFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getDouble(_fontSizeKey);
    if (saved != null && mounted) {
      final isDesktop =
          Theme.of(context).platform == TargetPlatform.windows ||
          Theme.of(context).platform == TargetPlatform.macOS ||
          Theme.of(context).platform == TargetPlatform.linux;
      final min = isDesktop ? 12.0 : 6.0;
      final max = isDesktop ? 24.0 : 18.0;
      final value = saved.clamp(min, max);
      _cachedFontSize = value;
      setState(() => _fontSize = value);
    }
  }

  Future<void> _saveFontSize(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontSizeKey, value);
  }

  void _pushEscapeHandler() {
    if (_escapeHandler != null) return;
    _escapeHandler = () {
      if (_isEditing) {
        _cancelEdit();
        return true;
      }
      widget.onBack();
      return true;
    };
    EscapeOverride.push(_escapeHandler!);
  }

  void _popEscapeHandler() {
    if (_escapeHandler == null) return;
    EscapeOverride.pop(_escapeHandler!);
    _escapeHandler = null;
  }

  @override
  void dispose() {
    AppUpdateWorkTracker.instance.unregister(this);
    _popEscapeHandler();
    _findController
      ..removeListener(_onCodeFindChanged)
      ..dispose();
    _codeController.dispose();
    _codeScrollController.dispose();
    _objectScrollController.dispose();
    _searchController.dispose();
    _replaceController.dispose();
    super.dispose();
  }

  void _startEdit() {
    _refreshCodeText();
    _editInitialText = _codeController.text;
    setState(() {
      _isEditing = true;
      _syntaxError = null;
    });
    _runSearch(reveal: false, matchIndex: _currentMatchIndex);
    _pushEscapeHandler();
  }

  Future<void> _cancelEdit() async {
    if (_confirmingCancelEdit || _savingEdit) return;
    if (_codeController.text != _editInitialText) {
      if (autosaveEnabled(context, AutosaveTarget.level)) {
        await _saveEdit();
        // Invalid JSON or a failed write leaves edit mode and its text intact.
        return;
      }
      _confirmingCancelEdit = true;
      bool? discard;
      try {
        final l10n = AppLocalizations.of(context)!;
        discard = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => EscapeClosesModal(
            child: AlertDialog(
              key: const ValueKey('jsonDiscardEditsDialog'),
              title: Text(l10n.unsavedChanges),
              content: Text(l10n.jsonDiscardEditsBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.stayInEditor),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l10n.discard),
                ),
              ],
            ),
          ),
        );
      } finally {
        _confirmingCancelEdit = false;
      }
      if (!mounted || discard != true) return;
    }
    if (!mounted) return;
    _popEscapeHandler();
    setState(() {
      _isEditing = false;
      _syntaxError = null;
    });
    // Discarded edits must not linger in the read-only view.
    _refreshCodeText();
    _runSearch(reveal: false, matchIndex: _currentMatchIndex);
  }

  Future<void> _saveEdit() async {
    if (_savingEdit || !_isEditing) return;
    setState(() => _savingEdit = true);
    try {
      await _saveEditImpl();
    } finally {
      if (mounted) setState(() => _savingEdit = false);
    }
  }

  Future<void> _saveEditImpl() async {
    final l10n = AppLocalizations.of(context);
    dynamic json;
    try {
      json = jsonDecode(_codeController.text);
    } on FormatException catch (error) {
      final offset = error.offset;
      if (offset != null) {
        final text = _codeController.text;
        final preceding = text.substring(0, offset.clamp(0, text.length));
        final line = 1 + '\n'.allMatches(preceding).length;
        final column = preceding.length - preceding.lastIndexOf('\n');
        _showEditError(
          l10n?.jsonEditSyntaxErrorAt('$line', '$column') ??
              'Invalid JSON syntax near line $line, column $column. Check commas, brackets, and double quotes, then save again.',
        );
      } else {
        _showEditError(
          l10n?.jsonEditSyntaxError ??
              'Invalid JSON syntax. Check commas, brackets, and double quotes, then save again.',
        );
      }
      return;
    }

    late final PvzLevelFile newLevel;
    try {
      // A missing objects list must not silently replace the level with an
      // empty file. Leave object-specific compatibility to the existing parser.
      if (json is! Map<String, dynamic> || json['objects'] is! List) {
        throw const FormatException('Expected a level objects list');
      }
      newLevel = PvzLevelFile.fromJson(json);
    } catch (_) {
      _showEditError(
        l10n?.jsonEditStructureError ??
            "This JSON does not match the level structure. Keep the objects list and each object's objclass and objdata fields; the version must be an integer.",
      );
      return;
    }

    try {
      await (widget.saveLevel ?? LevelRepository.saveAndExport)(
        widget.filePath,
        newLevel,
      );
      // Commit only after the file is saved, so a failed write does not change
      // the level behind the editor or discard the user's pending JSON edits.
      widget.levelFile.objects.clear();
      widget.levelFile.objects.addAll(newLevel.objects);
      widget.levelFile.version = newLevel.version;
      if (mounted) {
        _popEscapeHandler();
        setState(() {
          _isEditing = false;
          _syntaxError = null;
        });
        _invalidateRenderedJson();
        _runSearch(reveal: false, matchIndex: _currentMatchIndex);
        widget.onSaved?.call();
        final l10n = AppLocalizations.of(context);
        AppMessage.show(
          context,
          l10n?.saved ?? 'Saved',
          icon: Icons.check_circle,
        );
      }
    } catch (_) {
      _showEditError(
        l10n?.jsonEditSaveError ??
            'Could not save the file. Check workspace write permissions and free space, then try again. On the web, make sure the browser allows local storage. Your edits have been kept.',
      );
    }
  }

  void _showEditError(String message) {
    if (!mounted) return;
    setState(() => _syntaxError = message);
    AppMessage.show(
      context,
      AppLocalizations.of(context)?.saveFail ?? 'Save failed',
      icon: Icons.warning_amber_rounded,
    );
  }

  void _toggleJsonView() {
    setState(() {
      _viewMode = _viewMode == _JsonViewMode.rawText
          ? _JsonViewMode.structured
          : _JsonViewMode.rawText;
    });
    _runSearch();
  }

  String _jsonActionLabel(AppLocalizations? l10n, String id) {
    return switch (id) {
      InterfaceMenuActionIds.toggleJsonView =>
        l10n?.tooltipToggleObjectView ?? 'Toggle object/raw view',
      InterfaceMenuActionIds.copyJson =>
        l10n?.tooltipCopyJson ?? 'Copy level JSON',
      InterfaceMenuActionIds.clearUnused =>
        l10n?.tooltipClearUnused ?? 'Clear unused objects',
      InterfaceMenuActionIds.editJson => l10n?.tooltipEdit ?? 'Edit',
      _ => id,
    };
  }

  IconData _jsonActionIcon(String id) {
    return switch (id) {
      InterfaceMenuActionIds.toggleJsonView =>
        _viewMode == _JsonViewMode.structured ? Icons.list : Icons.data_object,
      InterfaceMenuActionIds.copyJson => Icons.copy,
      InterfaceMenuActionIds.clearUnused => Icons.cleaning_services,
      InterfaceMenuActionIds.editJson => Icons.edit,
      _ => Icons.more_horiz,
    };
  }

  Future<void> _handleJsonAction(String id) async {
    switch (id) {
      case InterfaceMenuActionIds.toggleJsonView:
        _toggleJsonView();
      case InterfaceMenuActionIds.copyJson:
        await _copyLevelJson();
      case InterfaceMenuActionIds.clearUnused:
        _showClearUnusedDialog();
      case InterfaceMenuActionIds.editJson:
        _startEdit();
    }
  }

  Widget _jsonToolbarAction(AppLocalizations? l10n, String id) {
    return IconButton(
      key: ValueKey('jsonToolbarAction_$id'),
      icon: Icon(_jsonActionIcon(id)),
      tooltip: _jsonActionLabel(l10n, id),
      onPressed: () => _handleJsonAction(id),
    );
  }

  PopupMenuEntry<String> _jsonOverflowAction(
    AppLocalizations? l10n,
    String id,
  ) {
    return PopupMenuItem<String>(
      key: ValueKey('jsonOverflowAction_$id'),
      value: id,
      child: EditorPopupMenuTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(_jsonActionIcon(id)),
        title: Text(_jsonActionLabel(l10n, id)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDesktop =
        theme.platform == TargetPlatform.windows ||
        theme.platform == TargetPlatform.macOS ||
        theme.platform == TargetPlatform.linux;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 600;
        final configuredActions =
            widget.menuActions ??
            defaultInterfaceMenuActions(InterfaceMenuSurface.jsonViewer);
        final toolbarActionIds = {
          if (!isNarrow)
            for (final action in configuredActions)
              if (action.placement == InterfaceMenuPlacement.toolbar) action.id,
        };
        final overflowActions = configuredActions
            .where(
              (action) =>
                  action.placement == InterfaceMenuPlacement.overflow ||
                  (action.placement == InterfaceMenuPlacement.toolbar &&
                      !toolbarActionIds.contains(action.id)),
            )
            .toList(growable: false);

        Widget child = PopScope(
          canPop: !_isEditing,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (_isEditing) {
              _cancelEdit();
            } else {
              widget.onBack();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leading: IconButton(
                icon: Icon(_isEditing ? Icons.close : Icons.arrow_back),
                tooltip: _isEditing
                    ? (l10n?.tooltipClose ?? 'Close')
                    : (l10n?.back ?? 'Back'),
                onPressed: () {
                  if (_isEditing) {
                    _cancelEdit();
                  } else {
                    widget.onBack();
                  }
                },
              ),
              title: Text(
                _isEditing
                    ? '${widget.fileName} ${l10n?.jsonViewerModeEdit ?? '(edit mode)'}'
                    : _viewMode == _JsonViewMode.structured
                    ? '${widget.fileName} ${l10n?.jsonViewerModeObjectReading ?? '(object reading mode)'}'
                    : '${widget.fileName} ${l10n?.jsonViewerModeReading ?? '(reading mode)'}',
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                JsonViewerFontSizeButton(
                  currentSize: _fontSize,
                  sizes: _fontSizeOptions(isDesktop),
                  tooltip: l10n?.jsonViewerFontSize ?? 'Font size',
                  onSelected: _setFontSize,
                ),
                if (_isEditing)
                  IconButton(
                    icon: const Icon(Icons.save),
                    tooltip: l10n?.tooltipSave ?? 'Save',
                    onPressed: _savingEdit ? null : _saveEdit,
                  )
                else ...[
                  for (final action in configuredActions)
                    if (toolbarActionIds.contains(action.id))
                      _jsonToolbarAction(l10n, action.id),
                  if (overflowActions.isNotEmpty)
                    PopupMenuButton<String>(
                      key: const ValueKey('jsonOverflowMenu'),
                      tooltip: l10n?.tooltipMore ?? 'More',
                      icon: const Icon(Icons.more_vert),
                      onSelected: _handleJsonAction,
                      itemBuilder: (context) => [
                        for (final action in overflowActions)
                          _jsonOverflowAction(l10n, action.id),
                      ],
                    ),
                ],
              ],
            ),
            body: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    JsonViewerSearchBar(
                      searchController: _searchController,
                      replaceController: _replaceController,
                      showReplace: _isEditing,
                      matchCase: _matchCase,
                      wholeWords: _wholeWords,
                      useRegex: _useRegex,
                      searchHistory: _searchHistory,
                      replaceHistory: _replaceHistory,
                      matchCount: _searchMatchCount,
                      currentMatchIndex: _searchMatchIndex,
                      regexError: _regexError,
                      onSearchChanged: _onSearchChanged,
                      onReplaceChanged: (_) => setState(() {}),
                      onMatchCaseChanged: (v) {
                        setState(() => _matchCase = v);
                        _runSearch();
                      },
                      onWholeWordsChanged: (v) {
                        setState(() => _wholeWords = v);
                        _runSearch();
                      },
                      onRegexChanged: (v) {
                        setState(() => _useRegex = v);
                        _runSearch();
                      },
                      onPreviousMatch: _onPreviousMatch,
                      onNextMatch: _onNextMatch,
                      onReplaceOne: _replaceCurrentMatch,
                      onReplaceAll: _replaceAllMatches,
                      onHistorySelected: (v) =>
                          _pushHistory(_searchHistoryKey, v, _searchHistory),
                      onReplaceHistorySelected: (v) =>
                          _pushHistory(_replaceHistoryKey, v, _replaceHistory),
                      onSearchSubmitted: _commitSearchHistory,
                    ),
                    if (_syntaxError != null)
                      Container(
                        width: double.infinity,
                        color: theme.colorScheme.error,
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          _syntaxError!,
                          style: TextStyle(
                            color: theme.colorScheme.onError,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    Expanded(
                      child: _wrapWithFontSizeGestures(
                        isDesktop: isDesktop,
                        child: _usesCodeFind
                            ? _buildCodeView()
                            : _buildObjectMode(isDesktop, l10n),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );

        if (isDesktop) {
          child = Shortcuts(
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.escape): _EscapeIntent(),
            },
            child: Actions(
              actions: {
                _EscapeIntent: CallbackAction<_EscapeIntent>(
                  onInvoke: (_) {
                    if (_isEditing) {
                      _cancelEdit();
                      return null;
                    }
                    widget.onBack();
                    return null;
                  },
                ),
              },
              child: child,
            ),
          );
        }
        return child;
      },
    );
  }

  Widget _buildCodeView() {
    return JsonCodeDocumentView(
      key: const Key('jsonCodeDocument'),
      controller: _codeController,
      scrollController: _codeScrollController,
      findController: _findController,
      fontSize: _fontSize,
      readOnly: !_isEditing || _savingEdit,
    );
  }

  final Map<int, String> _jsonStringCache = {};

  Widget _buildObjectMode(bool isDesktop, AppLocalizations? l10n) {
    final objects = widget.levelFile.objects;
    return Scrollbar(
      controller: _objectScrollController,
      thumbVisibility: true,
      trackVisibility: isDesktop,
      child: ListView.builder(
        controller: _objectScrollController,
        padding: const EdgeInsets.all(16),
        itemCount: objects.length,
        itemBuilder: (context, index) {
          final obj = objects[index];
          // Cache JSON string for performance during scroll
          final jsonContent = _jsonStringCache.putIfAbsent(
            index,
            () => _jsonEncoder.convert(obj.objData),
          );

          return _ObjectCodeCard(
            index: index,
            obj: obj,
            jsonContent: jsonContent,
            fontSize: _fontSize,
            expanded: _expandedStates[index] ?? true,
            onToggle: () {
              setState(() {
                _expandedStates[index] = !(_expandedStates[index] ?? false);
              });
            },
            onCopy: () => _copyObjectJson(obj),
            onDelete: () => _deleteObjectAtIndex(index),
            copyTooltip: l10n?.tooltipCopyObject ?? 'Copy object JSON',
            deleteTooltip: l10n?.delete ?? 'Delete',
            objectMatches: _objectMatches[index] ?? const [],
            activeMatchIndex: _activeMatchIndexForObject(index),
          );
        },
      ),
    );
  }

  void _showClearUnusedDialog() async {
    final toRemove = await UnusedLevelObjectUtils.findUnusedObjects(
      widget.levelFile,
    );
    if (!mounted) return;
    if (toRemove.isEmpty) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        AppMessage.show(
          context,
          l10n?.clearUnusedNone ?? 'No unused objects found.',
          icon: Icons.check_circle,
        );
      }
      return;
    }
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n?.clearUnusedTitle ?? 'Clear unused objects?'),
        content: Text(
          l10n?.clearUnusedMessage ??
              'This will permanently delete all unused objects from the level file, including custom zombies, their properties, and any other unreferenced data. This action cannot be undone. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n?.delete ?? 'Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      for (final obj in toRemove) {
        widget.levelFile.objects.remove(obj);
      }
      await LevelRepository.saveAndExport(widget.filePath, widget.levelFile);
      widget.onSaved?.call();
      if (mounted) {
        _invalidateRenderedJson();
        _runSearch(reveal: false, matchIndex: _currentMatchIndex);
        final msg =
            l10n?.clearUnusedDone(toRemove.length) ??
            'Removed ${toRemove.length} unused object(s).';
        AppMessage.show(context, msg, icon: Icons.check_circle);
      }
    }
  }

  void _deleteObjectAtIndex(int index) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n?.deleteObjectTitle ?? 'Delete object?'),
        content: Text(
          l10n?.deleteObjectConfirmMessage ??
              'Remove this object from the level file? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n?.delete ?? 'Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      widget.levelFile.objects.removeAt(index);
      await LevelRepository.saveAndExport(widget.filePath, widget.levelFile);
      widget.onSaved?.call();
      if (mounted) {
        _invalidateRenderedJson();
        _runSearch(reveal: false, matchIndex: _currentMatchIndex);
        AppMessage.show(
          context,
          l10n?.objectDeleted ?? 'Object deleted',
          icon: Icons.check_circle,
        );
      }
    }
  }

  int? _activeMatchIndexForObject(int objectIndex) {
    if (_matches.isEmpty || _currentMatchIndex >= _matchObjectIndices.length) {
      return null;
    }
    if (_matchObjectIndices[_currentMatchIndex] != objectIndex) return null;
    final objectMatches = _objectMatches[objectIndex];
    if (objectMatches == null) return null;
    return objectMatches.indexOf(_matches[_currentMatchIndex]);
  }
}

class _ObjectCodeCard extends StatelessWidget {
  const _ObjectCodeCard({
    required this.index,
    required this.obj,
    required this.jsonContent,
    required this.fontSize,
    required this.expanded,
    required this.onToggle,
    required this.onCopy,
    required this.onDelete,
    required this.copyTooltip,
    required this.deleteTooltip,
    required this.objectMatches,
    required this.activeMatchIndex,
  });

  final int index;
  final PvzObject obj;
  final String jsonContent;
  final double fontSize;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onCopy;
  final VoidCallback onDelete;
  final String copyTooltip;
  final String deleteTooltip;
  final List<JsonViewerTextMatch> objectMatches;
  final int? activeMatchIndex;

  Widget _headerActionButton({
    required Color backgroundColor,
    required Color foregroundColor,
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(6),
      child: IconButton(
        icon: Icon(icon),
        tooltip: tooltip,
        onPressed: onPressed,
        color: foregroundColor,
        iconSize: 20,
        padding: const EdgeInsets.all(6),
        constraints: const BoxConstraints(),
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isLevelDef = obj.objClass == 'LevelDefinition';
    // String processing moved out of build for performance.
    final headerBg = isDark ? const Color(0xFF2E7D32) : const Color(0xFF4CAF50);
    final deleteBtnBg = theme.colorScheme.error;
    // Light blue, tuned per theme so it stays readable on the green header.
    final copyBtnBg = isDark
        ? const Color(0xFF4FC3F7)
        : const Color(0xFF81D4FA);
    final copyBtnFg = isDark
        ? const Color(0xFF01579B)
        : const Color(0xFF0277BD);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: headerBg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isLevelDef &&
                            obj.aliases != null &&
                            obj.aliases!.isNotEmpty)
                          Text(
                            'Aliases: ${obj.aliases!.join(', ')}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        Text(
                          'ObjClass: ${obj.objClass}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _headerActionButton(
                    backgroundColor: copyBtnBg,
                    foregroundColor: copyBtnFg,
                    icon: Icons.copy,
                    tooltip: copyTooltip,
                    onPressed: onCopy,
                  ),
                  const SizedBox(width: 6),
                  _headerActionButton(
                    backgroundColor: deleteBtnBg,
                    foregroundColor: theme.colorScheme.onError,
                    icon: Icons.delete_outline,
                    tooltip: deleteTooltip,
                    onPressed: onDelete,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.all(12),
              child: _HighlightedJsonText(
                jsonContent: jsonContent,
                fontSize: fontSize,
                objectMatches: objectMatches,
                activeMatch:
                    activeMatchIndex != null &&
                        activeMatchIndex! >= 0 &&
                        activeMatchIndex! < objectMatches.length
                    ? objectMatches[activeMatchIndex!]
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _HighlightedJsonText extends StatelessWidget {
  const _HighlightedJsonText({
    required this.jsonContent,
    required this.fontSize,
    required this.objectMatches,
    required this.activeMatch,
  });

  final String jsonContent;
  final double fontSize;
  final List<JsonViewerTextMatch> objectMatches;
  final JsonViewerTextMatch? activeMatch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = _codeTextStyle(
      fontSize: fontSize,
      color: theme.colorScheme.onSurface,
    );
    final highlightStyle = objectMatches.isEmpty
        ? null
        : _matchStyle(baseStyle, theme.colorScheme);
    final activeHighlightStyle = objectMatches.isEmpty
        ? null
        : _matchStyle(baseStyle, theme.colorScheme, active: true);
    final activeIndex = activeMatch == null
        ? 0
        : objectMatches.indexOf(activeMatch!);

    return Text.rich(
      buildJsonViewerCodeSpan(
        text: jsonContent,
        baseStyle: baseStyle,
        brightness: theme.brightness,
        searchMatches: objectMatches,
        activeMatchIndex: activeIndex < 0 ? 0 : activeIndex,
        highlightStyle: highlightStyle,
        activeHighlightStyle: activeHighlightStyle,
      ),
      strutStyle: _codeStrutStyle(fontSize),
      textHeightBehavior: _textHeightBehavior,
    );
  }
}
