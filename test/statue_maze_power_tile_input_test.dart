import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/modules/power_tile_properties_screen.dart';
import 'package:c_editor/screens/editor/modules/statue_maze_module_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

EditableText _input(WidgetTester tester, Finder field) =>
    tester.widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );

Future<void> _typeContinuously(
  WidgetTester tester,
  Finder field,
  List<String> updates,
) async {
  await tester.ensureVisible(field);
  await tester.showKeyboard(field);
  final initial = _input(tester, field);
  for (final text in updates) {
    final value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
      composing: text.isEmpty
          ? TextRange.empty
          : TextRange(start: 0, end: text.length),
    );
    tester.testTextInput.updateEditingValue(value);
    await tester.pump(const Duration(milliseconds: 40));
    final current = _input(tester, field);
    expect(current.controller, same(initial.controller));
    expect(current.focusNode, same(initial.focusNode));
    expect(
      current.focusNode.hasFocus,
      isTrue,
      reason: 'Lost focus after $text',
    );
    expect(current.controller.value, value);
  }
}

void main() {
  testWidgets(
    'maze parameters retain edits through animation and round changes',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 1700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final module = PvzObject(
        aliases: ['Maze'],
        objClass: 'StatueMazeModuleProperties',
        objData: StatueMazeModulePropertiesData(
          setInfos: [
            StatueSetInfo(
              matrixInfos: [StatueMatrixInfo(waitDuration: 0, rotateTime: 2)],
            ),
            StatueSetInfo(displayTime: 4.75, targetNum: 9, bonusLife: 2),
          ],
        ).toJson(),
      );
      var saves = 0;
      await tester.pumpWidget(
        _app(
          StatueMazeModuleScreen(
            rtid: 'RTID(Maze@CurrentLevel)',
            levelFile: PvzLevelFile(objects: [module]),
            onChanged: () => saves++,
            onBack: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final play = find.byIcon(Icons.play_arrow);
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byIcon(Icons.pause), findsOneWidget);
      Finder parameter(String field) =>
          find.byKey(ValueKey('statueMaze$field'));
      await _typeContinuously(tester, parameter('DisplayTime'), [
        '',
        '1',
        '1.',
        '1.2',
        '1.23',
        '1.230',
      ]);
      await _typeContinuously(tester, parameter('TargetNum'), ['', '1', '12']);
      await _typeContinuously(tester, parameter('BonusLife'), ['', '2', '23']);
      expect(saves, greaterThan(0));
      StatueMazeModulePropertiesData saved() =>
          StatueMazeModulePropertiesData.fromJson(
            Map<String, dynamic>.from(module.objData as Map),
          );
      expect(saved().setInfos.first.displayTime, 1.23);
      expect(saved().setInfos.first.targetNum, 12);
      expect(saved().setInfos.first.bonusLife, 23);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final second = find.widgetWithText(AnimatedContainer, '2');
      await tester.ensureVisible(second);
      await tester.tap(second);
      await tester.pumpAndSettle();
      expect(_input(tester, parameter('DisplayTime')).controller.text, '4.75');
      expect(_input(tester, parameter('TargetNum')).controller.text, '9');
      expect(_input(tester, parameter('BonusLife')).controller.text, '2');

      await tester.tap(find.widgetWithText(AnimatedContainer, '1'));
      await tester.pumpAndSettle();
      expect(_input(tester, parameter('DisplayTime')).controller.text, '1.23');
      expect(_input(tester, parameter('TargetNum')).controller.text, '12');
      expect(_input(tester, parameter('BonusLife')).controller.text, '23');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'power tile delay preserves precision, composing and external dialog changes',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 1700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final module = PvzObject(
        aliases: ['Power'],
        objClass: 'PowerTileProperties',
        objData: PowerTilePropertiesData(
          linkedTiles: [LinkedTileData(propagationDelay: 1.5)],
        ).toJson(),
      );
      var saves = 0;
      await tester.pumpWidget(
        _app(
          PowerTilePropertiesScreen(
            rtid: 'RTID(Power@CurrentLevel)',
            levelFile: PvzLevelFile(objects: [module]),
            onChanged: () => saves++,
            onBack: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('0_0_alpha'));
      await _typeContinuously(tester, field, [
        '',
        '0',
        '0.',
        '0.1',
        '0.12',
        '0.123',
        '0.12345',
        '0.123450',
      ]);
      final controller = _input(tester, field).controller;
      double storedDelay() => PowerTilePropertiesData.fromJson(
        Map<String, dynamic>.from(module.objData as Map),
      ).linkedTiles.single.propagationDelay;
      expect(storedDelay(), 0.12345);
      expect(saves, greaterThan(0));
      final l10n = lookupAppLocalizations(const Locale('en'));

      Future<void> openCellDialog() async {
        final cell = tester
            .widgetList<GestureDetector>(find.byType(GestureDetector))
            .firstWhere((widget) => widget.onLongPress != null);
        cell.onLongPress!();
        await tester.pumpAndSettle();
      }

      Finder dialogField() => find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      );
      Future<void> confirm() async {
        await tester.tap(find.widgetWithText(FilledButton, l10n.confirm));
        await tester.pumpAndSettle();
      }

      await openCellDialog();
      expect(_input(tester, dialogField()).controller.text, '0.12345');
      await confirm();
      expect(storedDelay(), 0.12345);
      expect(_input(tester, field).controller, same(controller));

      await openCellDialog();
      await tester.enterText(dialogField(), '3.45678');
      await confirm();
      expect(storedDelay(), 3.45678);
      expect(_input(tester, field).controller, same(controller));
      expect(controller.text, '3.45678');
      expect(controller.selection.baseOffset, '3.45678'.length);

      await openCellDialog();
      expect(_input(tester, dialogField()).controller.text, '3.45678');
      await confirm();
      expect(storedDelay(), 3.45678);
      expect(controller.text, '3.45678');
      expect(tester.takeException(), isNull);
    },
  );
}
