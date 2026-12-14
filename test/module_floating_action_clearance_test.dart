import 'dart:convert';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/zombie_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/l10n/resource_names.dart';
import 'package:c_editor/screens/editor/modules/rift_theme_module_screen.dart';
import 'package:c_editor/screens/editor/modules/zombie_sun_drop_module_screen.dart';
import 'package:c_editor/widgets/selection_list_confirmation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home, double scale) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: home,
);

PvzLevelFile _level(bool sunDrop, {bool empty = false}) => PvzLevelFile(
  objects: [
    PvzObject(
      aliases: ['Module'],
      objClass: sunDrop
          ? 'LevelMutatorRiftTimedSunProps'
          : 'RiftThemeDemoModuleProperties',
      objData: sunDrop
          ? RiftTimedSunModuleData(
              sunDrops: [
                if (!empty)
                  for (final id in ['mummy', 'mummy_armor1', 'mummy_armor2'])
                    RiftTimedSunData(
                      zombieTypeName: id,
                      sunDropValues: List.filled(10, 225),
                    ),
              ],
            ).toJson()
          : RiftThemeDemoModulePropertiesData(
              demoRiftThemeName: empty ? [] : ['dark', 'sun', 'gravestone'],
            ).toJson(),
    ),
  ],
);

Widget _screen(PvzLevelFile level, bool sunDrop, {VoidCallback? onChanged}) =>
    sunDrop
    ? ZombieSunDropModuleScreen(
        rtid: 'RTID(Module@CurrentLevel)',
        levelFile: level,
        onChanged: onChanged ?? () {},
        onBack: () {},
        onRequestZombieSelection: (selected) => selected(['mummy']),
      )
    : RiftThemeModuleScreen(
        rtid: 'RTID(Module@CurrentLevel)',
        levelFile: level,
        onChanged: onChanged ?? () {},
        onBack: () {},
      );

Finder _lastCard() => find
    .descendant(of: find.byType(ListView), matching: find.byType(Card))
    .last;
ScrollController _controller(WidgetTester tester) =>
    tester.widget<ListView>(find.byType(ListView)).controller!;
EdgeInsets _padding(WidgetTester tester) =>
    tester.widget<ListView>(find.byType(ListView)).padding! as EdgeInsets;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ZombieRepository().init();
    await ResourceNames.ensureLoaded();
  });

  for (final sunDrop in [true, false]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        '${sunDrop ? 'sun drops' : 'rift themes'} clear a full first viewport at scale $scale',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(380, 2000);
          addTearDown(tester.view.reset);
          var changes = 0;
          final level = _level(sunDrop);
          final before = jsonEncode(level.toJson());
          await tester.pumpWidget(
            _app(_screen(level, sunDrop, onChanged: () => changes++), scale),
          );
          await tester.pumpAndSettle();
          expect(find.byType(SelectionListConfirmation), findsOneWidget);
          expect(_padding(tester).bottom, 16);
          expect(_controller(tester).position.maxScrollExtent, 0);

          final listRect = tester.getRect(find.byType(ListView));
          final baselineHeight =
              tester.getRect(_lastCard()).bottom - listRect.top + 16;
          tester.view.physicalSize = Size(
            380,
            2000 + baselineHeight - listRect.height,
          );
          await tester.pumpAndSettle();
          final controller = _controller(tester);
          expect(controller.position.maxScrollExtent, greaterThan(0));
          expect(_padding(tester).bottom, greaterThan(16));
          controller.jumpTo(0);
          await tester.pumpAndSettle();
          await tester.drag(find.byType(ListView), const Offset(0, -500));
          await tester.pumpAndSettle();
          final button = find.byType(FloatingActionButton);
          expect(
            tester.getRect(_lastCard()).bottom,
            lessThanOrEqualTo(tester.getRect(button).top - 16 + .1),
          );
          expect(button.hitTestable(), findsOneWidget);
          expect(jsonEncode(level.toJson()), before);
          expect(changes, 0);

          final delete = find.descendant(
            of: _lastCard(),
            matching: find.byIcon(Icons.delete_outline),
          );
          await tester.tap(delete);
          await tester.pumpAndSettle();
          expect(changes, 1);
          expect(
            find.descendant(
              of: find.byType(ListView),
              matching: find.byType(Card),
            ),
            findsNWidgets(2),
          );
          expect(
            _padding(tester).bottom,
            16,
            reason: 'A shorter list must release unneeded clearance',
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('empty sun-drop list keeps an active add button', (tester) async {
    final level = _level(true, empty: true);
    await tester.pumpWidget(_app(_screen(level, true), 1));
    await tester.pumpAndSettle();
    expect(find.byType(ListView), findsNothing);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    final data = RiftTimedSunModuleData.fromJson(
      level.objects.single.objData as Map<String, dynamic>,
    );
    expect(data.sunDrops.single.zombieTypeName, 'mummy');
    expect(find.byType(ListView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
