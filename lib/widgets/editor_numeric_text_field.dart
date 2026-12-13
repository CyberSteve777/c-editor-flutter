import 'package:c_editor/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Parses JSON-compatible numbers independently of field constraints.
num? parseEditorNumber(String? text) {
  final value = num.tryParse(text?.trim() ?? '');
  return value != null && value.isFinite ? value : null;
}

/// Constraints report errors without replacing or discarding entered numbers.
String? validateEditorNumber(
  BuildContext context,
  String? text, {
  bool integer = false,
  num? min,
  num? max,
  bool minExclusive = false,
}) {
  final l10n =
      AppLocalizations.of(context) ??
      lookupAppLocalizations(const Locale('en'));
  final value = parseEditorNumber(text);
  if (value == null) return l10n.numericInputInvalid;
  if (integer && int.tryParse(text!.trim()) == null) {
    return l10n.numericInputIntegerInvalid;
  }
  if (min != null && (minExclusive ? value <= min : value < min)) {
    return minExclusive
        ? l10n.numericInputAbove(min.toString())
        : l10n.numericInputAtLeast(min.toString());
  }
  if (max != null && value > max) {
    return l10n.numericInputAtMost(max.toString());
  }
  return null;
}

/// Keeps the editing session alive while the parent saves each parsed number.
/// In-progress text (for example `1.` or an empty field) is retained; changes
/// from another entry or a preset still refresh the displayed value.
class EditorNumericTextField extends StatefulWidget {
  const EditorNumericTextField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.decoration,
    this.keyboardType = TextInputType.number,
    this.inputFormatters,
    this.style,
    this.validator,
  });

  final num value;
  final ValueChanged<String> onChanged;
  final InputDecoration decoration;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? style;
  final FormFieldValidator<String>? validator;

  @override
  State<EditorNumericTextField> createState() => _EditorNumericTextFieldState();
}

class _EditorNumericTextFieldState extends State<EditorNumericTextField> {
  late final TextEditingController _controller;

  String get _formattedValue {
    final text = widget.value.toString();
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formattedValue);
  }

  @override
  void didUpdateWidget(covariant EditorNumericTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value &&
        num.tryParse(_controller.text) != widget.value) {
      final text = _formattedValue;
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
  Widget build(BuildContext context) => TextFormField(
    controller: _controller,
    decoration: widget.validator == null
        ? widget.decoration
        : widget.decoration.copyWith(
            errorMaxLines: widget.decoration.errorMaxLines ?? 3,
          ),
    keyboardType: widget.keyboardType,
    inputFormatters: widget.inputFormatters,
    style: widget.style,
    autovalidateMode: widget.validator == null
        ? AutovalidateMode.disabled
        : AutovalidateMode.always,
    validator: widget.validator,
    onChanged: widget.onChanged,
  );
}
