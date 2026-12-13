import 'dart:convert';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/events/tide_wave_event_screen.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'tide duration remains negative and reports an error on reopening',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var level = PvzLevelFile(
        objects: [
          PvzObject(
            aliases: ['Tide'],
            objClass: 'TideWaveWaveActionProps',
            objData: TideWaveWaveActionPropsData().toJson(),
          ),
        ],
      );
      Future<void> mount() async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: TideWaveEventScreen(
              rtid: 'RTID(Tide@CurrentLevel)',
              levelFile: level,
              onChanged: () {},
              onBack: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      final label = lookupAppLocalizations(const Locale('en')).tideWaveDuration;
      final field = find.descendant(
        of: find.byWidgetPredicate(
          (widget) =>
              widget is EditorResponsiveInputField && widget.label == label,
        ),
        matching: find.byType(TextFormField),
      );
      await mount();
      await tester.enterText(field, '-12.345');
      await tester.pump();
      expect(level.objects.single.objData['Duration'], -12.345);
      expect(tester.state<FormFieldState<String>>(field).errorText, isNotNull);

      await tester.pumpWidget(const SizedBox.shrink());
      level = PvzLevelFile.fromJson(
        jsonDecode(jsonEncode(level.toJson())) as Map<String, dynamic>,
      );
      await mount();
      final editable = tester.widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      expect(editable.controller.text, '-12.345');
      expect(tester.state<FormFieldState<String>>(field).errorText, isNotNull);
      expect(level.objects.single.objData['Duration'], -12.345);
      expect(tester.takeException(), isNull);
    },
  );
}
