import 'dart:convert';

import 'package:c_editor/data/pvz_models/DropShipAppearWaveData.dart';
import 'package:c_editor/data/pvz_models/HeianWindWaveWindInfoData.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/widgets/editor_numeric_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('negative wave indices survive model JSON round trips', () {
    expect(
      DropShipAppearWaveData.fromJson({'Wave': -12}).toJson()['Wave'],
      -12,
    );
    expect(
      HeianWindWaveWindInfoData.fromJson({
        'WaveNumber': -12,
      }).toJson()['WaveNumber'],
      -12,
    );
  });

  testWidgets('numeric validation preserves saved values after remounting', (
    tester,
  ) async {
    num saved = 0;
    Widget page() => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, update) => EditorNumericTextField(
            value: saved,
            decoration: const InputDecoration(),
            validator: (text) => validateEditorNumber(
              context,
              text,
              integer: true,
              min: 0,
              max: 255,
            ),
            onChanged: (text) {
              final value = parseEditorNumber(text);
              if (value != null) update(() => saved = value);
            },
          ),
        ),
      ),
    );

    for (final text in ['345', '-12', '12.5', '1e100']) {
      await tester.pumpWidget(page());
      await tester.enterText(find.byType(TextFormField), text);
      await tester.pump();
      expect(saved, num.parse(text));
      expect(
        tester
            .state<FormFieldState<String>>(find.byType(TextFormField))
            .hasError,
        isTrue,
      );
      final json = jsonDecode(jsonEncode({'number': saved})) as Map;
      await tester.pumpWidget(const SizedBox.shrink());
      saved = json['number'] as num;
      await tester.pumpWidget(page());
      await tester.pump();
      expect(
        num.parse(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
        ),
        saved,
      );
      expect(
        tester
            .state<FormFieldState<String>>(find.byType(TextFormField))
            .hasError,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
