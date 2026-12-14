import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/modules/railcart_properties_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _importedType = 'railcart_Custom_IMPORTED';

PvzObject _importedModule() => PvzObject(
  aliases: ['Railcarts'],
  objClass: 'RailcartProperties',
  objData: RailcartPropertiesData(
    railcartType: _importedType,
    rails: [RailData(column: 0, rowStart: 0, rowEnd: 1)],
    railcarts: [RailcartData(column: 0, row: 0)],
  ).toJson(),
);

Future<void> _pumpEditor(
  WidgetTester tester,
  PvzObject module, {
  required VoidCallback onChanged,
}) async {
  tester.view.physicalSize = const Size(1100, 1700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RailcartPropertiesScreen(
        rtid: 'RTID(Railcarts@CurrentLevel)',
        levelFile: PvzLevelFile(objects: [module]),
        onChanged: onChanged,
        onBack: () {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'unknown imported railcart type stays visible and survives edits',
    (tester) async {
      final module = _importedModule();
      var changeCount = 0;
      await _pumpEditor(tester, module, onChanged: () => changeCount++);

      final field = find.byType(DropdownButtonFormField<String>);
      expect(
        tester.widget<DropdownButtonFormField<String>>(field).initialValue,
        _importedType,
      );
      expect(find.text(_importedType).hitTestable(), findsOneWidget);
      expect((module.objData as Map)['RailcartType'], _importedType);
      expect(changeCount, 0);

      final clear = find.widgetWithText(
        FilledButton,
        lookupAppLocalizations(const Locale('en')).clearAll,
      );
      await tester.ensureVisible(clear);
      await tester.tap(clear);
      await tester.pumpAndSettle();

      expect((module.objData as Map)['Rails'], isEmpty);
      expect((module.objData as Map)['Railcarts'], isEmpty);
      expect((module.objData as Map)['RailcartType'], _importedType);
      expect(changeCount, 1);
      expect(
        tester.widget<DropdownButtonFormField<String>>(field).initialValue,
        _importedType,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('choosing a standard railcart style saves its displayed code', (
    tester,
  ) async {
    final module = _importedModule();
    var changeCount = 0;
    await _pumpEditor(tester, module, onChanged: () => changeCount++);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    final label =
        '${lookupAppLocalizations(const Locale('en')).railcartFuture} '
        '(railcart_future)';
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();

    expect((module.objData as Map)['RailcartType'], 'railcart_future');
    expect((module.objData as Map)['Rails'], hasLength(1));
    expect((module.objData as Map)['Railcarts'], hasLength(1));
    expect(changeCount, 1);
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byType(DropdownButtonFormField<String>),
          )
          .initialValue,
      'railcart_future',
    );
    expect(find.text(label).hitTestable(), findsOneWidget);
    expect(find.text(_importedType), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
