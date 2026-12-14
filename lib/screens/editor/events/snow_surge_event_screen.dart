import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/snow_surge_event_data.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';

class SnowSurgeEventScreen extends StatefulWidget {
  const SnowSurgeEventScreen({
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
  State<SnowSurgeEventScreen> createState() => _SnowSurgeEventScreenState();
}

class _SnowSurgeEventScreenState extends State<SnowSurgeEventScreen> {
  late final PvzObject _event;
  late final SnowSurgeEventData _data;
  late final TextEditingController _startDelay;
  late final TextEditingController _moveSpeed;
  late final TextEditingController _endColumn;
  late String _alias;

  int get _maxEndColumn =>
      LevelParser.isDeepSeaLawnFromFile(widget.levelFile) ? 8 : 7;

  @override
  void initState() {
    super.initState();
    _alias = aliasFromRtid(widget.rtid);
    final existing = widget.levelFile.objects.firstWhereOrNull(
      (object) => object.aliases?.contains(_alias) == true,
    );
    _event =
        existing ??
        PvzObject(
          aliases: [_alias],
          objClass: SnowSurgeEventData.objClass,
          objData: SnowSurgeEventData().toJson(),
        );
    if (existing == null) widget.levelFile.objects.add(_event);
    final json = Map<String, dynamic>.from(_event.objData as Map);
    _data = SnowSurgeEventData.fromJson(json);
    // Show imported invalid values as entered so validation can explain them;
    // in particular, do not round a fractional column to an integer on screen.
    _startDelay = TextEditingController(
      text: json['StartDelay']?.toString() ?? _data.startDelay.toString(),
    );
    _moveSpeed = TextEditingController(
      text: json['MoveSpeed']?.toString() ?? _data.moveSpeed.toString(),
    );
    _endColumn = TextEditingController(
      text:
          json[SnowSurgeEventData.endColumnKey]?.toString() ??
          _data.endColumn.toString(),
    );
  }

  @override
  void dispose() {
    _startDelay.dispose();
    _moveSpeed.dispose();
    _endColumn.dispose();
    super.dispose();
  }

  void _sync() {
    _event.objData = _data.toJson();
    widget.onChanged();
  }

  void _rename(String newAlias) {
    renameLevelObjectAlias(
      levelFile: widget.levelFile,
      oldAlias: _alias,
      newAlias: newAlias,
      onChanged: widget.onChanged,
    );
    setState(() => _alias = newAlias);
  }

  Widget _numberField({
    required String field,
    required String label,
    required TextEditingController controller,
    required bool Function(String) isValid,
    required String error,
    required ValueChanged<num> onParsed,
    bool integer = false,
  }) => EditorResponsiveInputField(
    label: label,
    decoration: const InputDecoration(
      border: OutlineInputBorder(),
      errorMaxLines: 3,
    ),
    builder: (context, decoration) => TextFormField(
      key: ValueKey('snow-surge-$field'),
      controller: controller,
      decoration: decoration,
      keyboardType: TextInputType.numberWithOptions(decimal: !integer),
      autovalidateMode: AutovalidateMode.always,
      validator: (value) => isValid(value ?? '') ? null : error,
      onChanged: (value) {
        final number = parseEditorNumber(value);
        if (number == null) return;
        onParsed(number);
        _sync();
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = l10n.eventTitle_SnowSurge;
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
          objClass: SnowSurgeEventData.objClass,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.tooltipAboutEvent,
            onPressed: () => showEditorHelpDialog(
              context,
              title: title,
              isEvent: true,
              sections: [
                HelpSectionData(
                  title: l10n.overview,
                  body: l10n.eventHelpSnowSurgeBody,
                ),
                HelpSectionData(
                  title: l10n.eventHelpSnowSurgeParametersTitle,
                  body: l10n.eventHelpSnowSurgeParameters,
                ),
              ],
            ),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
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
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _numberField(
                        field: 'StartDelay',
                        label: l10n.snowSurgeStartDelayLabel,
                        controller: _startDelay,
                        isValid: (text) {
                          final n = double.tryParse(text);
                          return n != null && n.isFinite && n >= 0;
                        },
                        error: l10n.snowSurgeStartDelayError,
                        onParsed: (value) => _data.startDelay = value,
                      ),
                      const SizedBox(height: 16),
                      _numberField(
                        field: 'MoveSpeed',
                        label: l10n.snowSurgeMoveSpeedLabel,
                        controller: _moveSpeed,
                        isValid: (text) {
                          final n = double.tryParse(text);
                          return n != null && n.isFinite && n > 0;
                        },
                        error: l10n.snowSurgeMoveSpeedError,
                        onParsed: (value) => _data.moveSpeed = value,
                      ),
                      const SizedBox(height: 16),
                      _numberField(
                        field: 'EndColumn',
                        label: l10n.snowSurgeEndColumnLabel,
                        controller: _endColumn,
                        integer: true,
                        isValid: (text) {
                          final n = int.tryParse(text);
                          return n != null && n >= 0 && n <= _maxEndColumn;
                        },
                        error: l10n.snowSurgeEndColumnError(_maxEndColumn),
                        onParsed: (value) => _data.endColumn = value,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
