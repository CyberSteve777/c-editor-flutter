import 'dart:math' as math;

import 'package:c_editor/data/cannon_minigame_data.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

Map<String, dynamic> _map(dynamic value) => value is Map<String, dynamic>
    ? value
    : value is Map
    ? value.cast<String, dynamic>()
    : <String, dynamic>{};
List<dynamic> _list(dynamic value) => value is List ? value : <dynamic>[];
num _number(dynamic value, [num fallback = 0]) =>
    value is num ? value : fallback;
int? _colorChannelValue(String text) {
  if (!RegExp(r'^\d+$').hasMatch(text)) return null;
  final value = int.tryParse(text);
  return value != null && value >= 0 && value <= 255 ? value : null;
}

/// Edits one kill threshold without discarding future/unknown combo fields.
class CannonComboEditor extends StatefulWidget {
  const CannonComboEditor({
    super.key,
    required this.data,
    required this.index,
    required this.onChanged,
    required this.onDelete,
  });

  final Map<String, dynamic> data;
  final int index;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  @override
  State<CannonComboEditor> createState() => _CannonComboEditorState();
}

class _CannonComboEditorState extends State<CannonComboEditor> {
  List<dynamic> get _captions => _list(widget.data['Exclamations']);
  int _colorPickerRevision = 0;

  String _caption(String value) => cannonExclamationText(
    value,
    Localizations.localeOf(context).languageCode,
  );

  void _changed() {
    widget.onChanged();
    if (mounted) setState(() {});
  }

  Widget _numeric(
    Map<String, dynamic> target,
    String field,
    String label, {
    bool integer = false,
    num? min,
    num? max,
    VoidCallback? onEdited,
  }) => EditorResponsiveInputField(
    label: '$label ($field)',
    decoration: const InputDecoration(
      border: OutlineInputBorder(),
      errorMaxLines: 3,
    ),
    builder: (context, decoration) => EditorNumericTextField(
      key: ValueKey('cannonCombo${widget.index}$field'),
      value: _number(target[field]),
      decoration: decoration,
      keyboardType: TextInputType.numberWithOptions(decimal: !integer),
      validator: (text) => validateEditorNumber(
        context,
        text,
        integer: integer,
        min: min,
        max: max,
      ),
      onChanged: (text) {
        final value = parseEditorNumber(text);
        if (value == null) return;
        target[field] = value;
        onEdited?.call();
        _changed();
      },
    ),
  );

  Color _color(Map<String, dynamic> value) => Color.fromARGB(
    255,
    _number(value['mRed'], 255).clamp(0, 255).toInt(),
    _number(value['mGreen'], 255).clamp(0, 255).toInt(),
    _number(value['mBlue'], 255).clamp(0, 255).toInt(),
  );

  Future<void> _chooseColor() async {
    final l10n = AppLocalizations.of(context)!;
    var pending = _color(_map(widget.data['MessageColor']));
    final pickerWidth = math.max(
      140.0,
      math.min(340.0, MediaQuery.sizeOf(context).width - 96),
    );
    final chosen = await showDialog<Color>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: ValueKey('cannonColorDialog${widget.index}'),
        scrollable: true,
        insetPadding: const EdgeInsets.all(24),
        title: Text(l10n.cannonChooseColor),
        content: SizedBox(
          width: pickerWidth,
          child: ColorPicker(
            pickerColor: pending,
            portraitOnly: true,
            colorPickerWidth: pickerWidth,
            enableAlpha: false,
            hexInputBar: true,
            labelTypes: const [],
            onColorChanged: (color) => pending = color,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, pending),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (!mounted || chosen == null) return;
    final argb = chosen.toARGB32();
    final previous = _map(widget.data['MessageColor']);
    widget.data['MessageColor'] = {
      ...previous,
      'mAlpha': previous.containsKey('mAlpha') ? previous['mAlpha'] : 255,
      'mRed': (argb >> 16) & 255,
      'mGreen': (argb >> 8) & 255,
      'mBlue': argb & 255,
    };
    _colorPickerRevision++;
    _changed();
  }

  Future<String?> _customExclamation() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    String? error;
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(l10n.manualInput),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const ValueKey('cannonCustomExclamationInput'),
                controller: controller,
                onChanged: (_) {
                  if (error != null) update(() => error = null);
                },
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  errorText: error,
                ),
              ),
              if (error == null)
                EditorFieldHint(
                  '${l10n.customInputHint}\n${l10n.cannonNoChineseInput}',
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final text = controller.text;
                if (RegExp(r'[\u3400-\u9fff\uf900-\ufaff]').hasMatch(text)) {
                  update(() => error = l10n.cannonNoChineseInput);
                } else if (_captions.contains(text)) {
                  update(() => error = l10n.cannonExclamationAlreadyAdded);
                } else {
                  Navigator.pop(dialogContext, text);
                }
              },
              child: Text(l10n.add),
            ),
          ],
        ),
      ),
    );
    // Keep the input controller alive until the closing route finishes painting.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    controller.dispose();
    return value;
  }

  Future<void> _pickExclamation() async {
    final l10n = AppLocalizations.of(context)!;
    final selected = _captions.toSet();
    final value = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * .75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.cannonExclamations,
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close),
                    tooltip: l10n.close,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                key: const ValueKey('cannonExclamationChoices'),
                itemCount: cannonExclamationOptions.length + 1,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  thickness: 1,
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.black
                      : Theme.of(context).colorScheme.outline,
                ),
                itemBuilder: (context, index) {
                  if (index == cannonExclamationOptions.length) {
                    return ListTile(
                      key: const ValueKey('cannonCustomExclamation'),
                      leading: const Icon(Icons.edit),
                      title: Text(l10n.manualInput),
                      subtitle: Text(
                        '${l10n.customInputHint}\n${l10n.cannonNoChineseInput}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pop(sheetContext, '__custom__'),
                    );
                  }
                  final option = cannonExclamationOptions[index];
                  final added = selected.contains(option.value);
                  return ListTile(
                    key: ValueKey('cannonExclamation${option.value}'),
                    enabled: !added,
                    title: Text(
                      option.textForLocale(
                        Localizations.localeOf(context).languageCode,
                      ),
                    ),
                    subtitle: Text(option.value),
                    trailing: added
                        ? Icon(
                            Icons.check_circle_outline,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: added
                        ? null
                        : () => Navigator.pop(sheetContext, option.value),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || value == null) return;
    final text = value == '__custom__' ? await _customExclamation() : value;
    if (!mounted || text == null || _captions.contains(text)) return;
    widget.data['Exclamations'] = [..._captions, text];
    _changed();
  }

  void _deleteCaption(int index) {
    if (index >= _captions.length) return;
    widget.data['Exclamations'] = [..._captions]..removeAt(index);
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorData = _map(widget.data['MessageColor']);
    final color = _color(colorData);
    final previewCanvas = _CaptionPreviewCanvas.forColor(
      color,
      theme.brightness,
    );
    final captions = _captions;
    return Card(
      key: ObjectKey(widget.data),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              '${l10n.cannonComboBrackets} ${widget.index + 1}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            _numeric(
              widget.data,
              'ZombiesKilled',
              l10n.cannonZombiesKilled,
              integer: true,
              min: 0,
            ),
            _numeric(
              widget.data,
              'ScoreMultiplier',
              l10n.cannonScoreMultiplier,
              min: 0,
            ),
            _ComboTextField(
              key: ValueKey('cannonCombo${widget.index}AudioCue'),
              value: widget.data['AudioCue']?.toString() ?? '',
              label: '${l10n.cannonAudioCue} (AudioCue)',
              onChanged: (value) {
                widget.data['AudioCue'] = value;
                _changed();
              },
            ),
            Text(
              '${l10n.cannonMessageColor} (MessageColor)',
              style: theme.textTheme.titleSmall,
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomPaint(
                painter: _TransparencyPainter(
                  background: previewCanvas.background,
                  checker: previewCanvas.checker,
                ),
                child: Container(
                  key: ValueKey('cannonColorPreview${widget.index}'),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.outline),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    captions.isEmpty
                        ? l10n.cannonColorPreview
                        : _caption(captions.first.toString()),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 480
                    ? 3
                    : constraints.maxWidth >= 280
                    ? 2
                    : 1;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final channel in ['mRed', 'mGreen', 'mBlue'])
                      SizedBox(
                        width:
                            (constraints.maxWidth - (columns - 1) * 12) /
                            columns,
                        child: _ColorChannelField(
                          key: ValueKey('cannonCombo${widget.index}$channel'),
                          value: _number(colorData[channel], 255),
                          pickerRevision: _colorPickerRevision,
                          label:
                              '${switch (channel) {
                                'mRed' => l10n.cannonColorRed,
                                'mGreen' => l10n.cannonColorGreen,
                                _ => l10n.cannonColorBlue,
                              }} ($channel)',
                          onChanged: (value) {
                            colorData[channel] = value;
                            colorData.putIfAbsent('mAlpha', () => 255);
                            widget.data['MessageColor'] = colorData;
                            _changed();
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
            OutlinedButton.icon(
              key: ValueKey('cannonChooseColor${widget.index}'),
              onPressed: _chooseColor,
              icon: const Icon(Icons.palette_outlined),
              label: Text(l10n.cannonChooseColor),
            ),
            Text(
              '${l10n.cannonExclamations} (Exclamations)',
              style: theme.textTheme.titleSmall,
            ),
            for (var caption = 0; caption < captions.length; caption++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(_caption(captions[caption].toString())),
                subtitle: Text(captions[caption].toString()),
                trailing: IconButton(
                  key: ValueKey('cannonDeleteCaption${widget.index}_$caption'),
                  tooltip: l10n.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteCaption(caption),
                ),
              ),
            OutlinedButton.icon(
              key: ValueKey('cannonAddExclamation${widget.index}'),
              onPressed: _pickExclamation,
              icon: const Icon(Icons.add),
              label: Text(l10n.cannonAddExclamation),
            ),
            TextButton.icon(
              key: ValueKey('cannonDeleteCombo${widget.index}'),
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.cannonDeleteCombo),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorChannelField extends StatefulWidget {
  const _ColorChannelField({
    super.key,
    required this.value,
    required this.pickerRevision,
    required this.label,
    required this.onChanged,
  });

  final num value;
  final int pickerRevision;
  final String label;
  final ValueChanged<num> onChanged;

  @override
  State<_ColorChannelField> createState() => _ColorChannelFieldState();
}

class _ColorChannelFieldState extends State<_ColorChannelField> {
  late final _controller = TextEditingController(text: widget.value.toString());

  @override
  void didUpdateWidget(covariant _ColorChannelField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.value != oldWidget.value &&
            num.tryParse(_controller.text) != widget.value) ||
        widget.pickerRevision != oldWidget.pickerRevision) {
      final text = widget.value.toString();
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorResponsiveInputField(
    label: widget.label,
    decoration: const InputDecoration(
      border: OutlineInputBorder(),
      errorMaxLines: 3,
    ),
    builder: (context, decoration) => TextFormField(
      controller: _controller,
      decoration: decoration,
      keyboardType: TextInputType.number,
      autovalidateMode: AutovalidateMode.always,
      validator: (text) => _colorChannelValue(text ?? '') == null
          ? AppLocalizations.of(context)!.cannonColorValueInvalid
          : null,
      onChanged: (text) {
        final value = num.tryParse(text);
        if (value != null && value.isFinite) widget.onChanged(value);
      },
    ),
  );
}

class _ComboTextField extends StatefulWidget {
  const _ComboTextField({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
  });
  final String value;
  final String label;
  final ValueChanged<String> onChanged;
  @override
  State<_ComboTextField> createState() => _ComboTextFieldState();
}

class _ComboTextFieldState extends State<_ComboTextField> {
  late final _controller = TextEditingController(text: widget.value);
  @override
  void didUpdateWidget(covariant _ComboTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && _controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorResponsiveInputField(
    label: widget.label,
    decoration: const InputDecoration(border: OutlineInputBorder()),
    builder: (context, decoration) => TextField(
      controller: _controller,
      decoration: decoration,
      onChanged: widget.onChanged,
    ),
  );
}

class _CaptionPreviewCanvas {
  const _CaptionPreviewCanvas(this.background, this.checker);

  final Color background;
  final Color checker;

  factory _CaptionPreviewCanvas.forColor(Color caption, Brightness brightness) {
    // Choose the canvas from RGB. A 20px bold caption is large text.
    final rgb = caption.withValues(alpha: 1);
    final lightCanvas = rgb.computeLuminance() <= .28;
    final darkTheme = brightness == Brightness.dark;
    var gray = lightCanvas ? (darkTheme ? 216 : 244) : (darkTheme ? 112 : 140);
    Color shade(int value) => Color.fromARGB(255, value, value, value);
    double contrast(Color background) {
      final first = rgb.computeLuminance();
      final second = background.computeLuminance();
      return (math.max(first, second) + .05) / (math.min(first, second) + .05);
    }

    // Start with a theme-appropriate neutral and make only the adjustment
    // needed for legibility. Pale captions use middle gray, not a black panel.
    // Intermediate RGB values also need this check; two fixed swatches alone
    // cannot keep every caption readable without adding a text outline.
    while (gray > 0 && gray < 255) {
      final checker = math.min(255, gray + 8);
      if (math.min(contrast(shade(gray)), contrast(shade(checker))) >= 3) break;
      gray += lightCanvas ? 1 : -1;
    }
    return _CaptionPreviewCanvas(shade(gray), shade(math.min(255, gray + 8)));
  }
}

class _TransparencyPainter extends CustomPainter {
  const _TransparencyPainter({required this.background, required this.checker});
  final Color background;
  final Color checker;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 12.0;
    final first = Paint()..color = background;
    final second = Paint()..color = checker;
    canvas.drawRect(Offset.zero & size, first);
    for (var y = 0.0; y < size.height; y += step) {
      for (var x = 0.0; x < size.width; x += step) {
        if ((x / step + y / step).round().isEven) {
          canvas.drawRect(Rect.fromLTWH(x, y, step, step), second);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TransparencyPainter oldDelegate) =>
      oldDelegate.background != background || oldDelegate.checker != checker;
}
