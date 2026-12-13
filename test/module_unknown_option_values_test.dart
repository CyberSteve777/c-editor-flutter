import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/modules/power_tile_properties_screen.dart';
import 'package:c_editor/screens/editor/modules/tunnel_defend_module_screen.dart';
import 'package:c_editor/widgets/responsive_switch_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1100, 1700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets(
    'unknown power tile groups remain editable without substitution',
    (tester) async {
      _setViewport(tester);
      const importedGroup = 'Future_GROUP';
      final module = PvzObject(
        aliases: ['Power'],
        objClass: 'PowerTileProperties',
        objData: PowerTilePropertiesData(
          linkedTiles: [LinkedTileData(group: importedGroup)],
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

      Future<void> openCellDialog() async {
        tester
            .widgetList<GestureDetector>(find.byType(GestureDetector))
            .firstWhere((widget) => widget.onLongPress != null)
            .onLongPress!();
        await tester.pumpAndSettle();
      }

      final l10n = lookupAppLocalizations(const Locale('en'));
      Future<void> confirm() async {
        await tester.tap(find.widgetWithText(FilledButton, l10n.confirm));
        await tester.pumpAndSettle();
      }

      await openCellDialog();
      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<DropdownButton<String?>>(
              find.byType(DropdownButton<String?>),
            )
            .value,
        importedGroup,
      );
      expect(find.text(importedGroup).hitTestable(), findsOneWidget);
      expect(saves, 0);
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        ),
        '2.75',
      );
      await confirm();

      final stored = (module.objData as Map)['LinkedTiles'] as List;
      expect(stored.single['Group'], importedGroup);
      expect(stored.single['PropagationDelay'], 2.75);
      expect(saves, 1);

      await openCellDialog();
      await tester.tap(find.byType(DropdownButton<String?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beta (Red)').last);
      await tester.pumpAndSettle();
      await confirm();

      final updated = (module.objData as Map)['LinkedTiles'] as List;
      expect(updated.single['Group'], 'beta');
      expect(updated.single['PropagationDelay'], 2.75);
      expect(saves, 2);
      expect(tester.takeException(), isNull);
    },
  );

  test('tunnel tile style values round-trip without normalization', () {
    for (final value in <num>[1, 2, 3, 99, -4, 4.5]) {
      final data = TunnelDefendModuleData.fromJson({'BrickMapIndex': value});
      expect(data.brickMapIndex, value);
      expect(data.toJson()['BrickMapIndex'], value);
    }
    expect(TunnelDefendModuleData.fromJson({}).brickMapIndex, 1);
  });

  for (final alias in ['Tunnel', 'SouDaCheTunnelDefendDefault']) {
    for (final importedStyle in <num>[99, 4.5]) {
      testWidgets(
        '$alias preserves imported tile style $importedStyle until selection',
        (tester) async {
          _setViewport(tester);
          final module = PvzObject(
            aliases: [alias],
            objClass: 'TunnelDefendModuleProperties',
            objData: TunnelDefendModuleData(
              brickMapIndex: importedStyle,
            ).toJson(),
          );
          var saves = 0;
          await tester.pumpWidget(
            _app(
              TunnelDefendModuleScreen(
                rtid: 'RTID($alias@CurrentLevel)',
                levelFile: PvzLevelFile(objects: [module]),
                onChanged: () => saves++,
                onBack: () {},
              ),
            ),
          );
          await tester.pumpAndSettle();
          final stylePicker = find.byType(DropdownButton<num>);
          expect(
            tester.widget<DropdownButton<num>>(stylePicker).value,
            importedStyle,
          );
          expect(find.text('$importedStyle').hitTestable(), findsOneWidget);
          expect((module.objData as Map)['BrickMapIndex'], importedStyle);
          expect(saves, 0);

          final l10n = lookupAppLocalizations(const Locale('en'));
          final reportErrorSwitch = find.descendant(
            of: find.widgetWithText(
              ResponsiveSwitchTile,
              l10n.sodPlantingPromptTitle,
            ),
            matching: find.byType(Switch),
          );
          expect(tester.widget<Switch>(reportErrorSwitch).value, isTrue);
          await tester.ensureVisible(reportErrorSwitch);
          await tester.tap(reportErrorSwitch);
          await tester.pumpAndSettle();
          expect(tester.widget<Switch>(reportErrorSwitch).value, isFalse);
          expect((module.objData as Map)['reportError'], isFalse);
          expect((module.objData as Map)['BrickMapIndex'], importedStyle);
          expect(saves, 1);

          for (final (value, label) in [
            (2, l10n.tunnelDefendTileStylePart2),
            (1, l10n.tunnelDefendTileStylePart1),
          ]) {
            await tester.ensureVisible(stylePicker);
            await tester.tap(stylePicker);
            await tester.pumpAndSettle();
            await tester.tap(find.text(label).last);
            await tester.pumpAndSettle();
            expect((module.objData as Map)['BrickMapIndex'], value);
            expect(
              tester.widget<DropdownButton<num>>(stylePicker).value,
              value,
            );
          }
          expect(saves, 3);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
