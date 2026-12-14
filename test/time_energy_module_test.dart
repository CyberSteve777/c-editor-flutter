import 'dart:convert';
import 'dart:io';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/repository/reference_repository.dart';
import 'package:c_editor/data/time_energy_module_data.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/modules/time_energy_module_screen.dart';
import 'package:c_editor/widgets/editor_filled_button.dart';
import 'package:c_editor/widgets/portal_type_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

// The complete TimeEnergy object from PVZ1_S26_13_H.json (Memory Lane).
Map<String, dynamic> _sample() =>
    jsonDecode(File('test/fixtures/time_energy_module.json').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> _sampleData() =>
    Map<String, dynamic>.from(_sample()['objdata'] as Map);

class _Fixture {
  _Fixture({String rtid = timeEnergyDefaultRtid, Map<String, dynamic>? data}) {
    definition = LevelDefinitionData(modules: [rtid]);
    level = PvzLevelFile(
      objects: [
        PvzObject(
          aliases: ['LevelDefinition'],
          objClass: 'LevelDefinition',
          objData: definition.toJson(),
        ),
        if (data != null)
          PvzObject(
            aliases: ['TimeEnergy'],
            objClass: timeEnergyModuleClass,
            objData: data,
          ),
      ],
    );
  }

  _Fixture.reopen(PvzLevelFile previous) {
    level = PvzLevelFile.fromJson(
      jsonDecode(jsonEncode(previous.toJson())) as Map<String, dynamic>,
    );
    definition = LevelDefinitionData.fromJson(
      Map<String, dynamic>.from(level.objects.first.objData as Map),
    );
  }

  late final PvzLevelFile level;
  late final LevelDefinitionData definition;
  int changes = 0;
  PvzObject get object => level.objects.firstWhere(
    (object) => object.objClass == timeEnergyModuleClass,
  );
  Map get data => object.objData as Map;
  List get triggers => data['TimeEnergyTriggers'] as List;
}

Future<void> _pump(
  WidgetTester tester,
  _Fixture fixture, {
  String locale = 'en',
  Size size = const Size(1400, 3000),
  double textScale = 1,
  bool recreateOnModeToggle = true,
  TargetPlatform? platform,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: platform),
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: StatefulBuilder(
        builder: (context, setState) => TimeEnergyModuleScreen(
          key: recreateOnModeToggle
              ? ValueKey(fixture.definition.modules.single)
              : const ValueKey('timeEnergyStablePage'),
          rtid: fixture.definition.modules.single,
          levelFile: fixture.level,
          levelDef: fixture.definition,
          onChanged: () => fixture.changes++,
          onBack: () {},
          onModeToggled: recreateOnModeToggle ? (_) => setState(() {}) : null,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String value) async {
  final field = find.byKey(ValueKey(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
  final editable = tester.widget<EditableText>(
    find.descendant(of: field, matching: find.byType(EditableText)),
  );
  expect(editable.focusNode.hasFocus, isTrue);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ReferenceRepository.init);

  test(
    'real Memory Lane data round-trips without normalization or mutation',
    () {
      final original = _sampleData();
      final encoded = TimeEnergyModuleData.fromJson(original).toJson();
      expect(encoded, original);
      expect(encoded['TimeEnergyTriggers'], hasLength(3));
      expect(
        (encoded['TimeEnergyTriggers'] as List).last['BlackHoleProperty'],
        contains('BlackholeAnim'),
      );
      (encoded['TimeEnergyTriggers'] as List).clear();
      expect(original['TimeEnergyTriggers'], hasLength(3));
      // Missing optional trigger lists must remain missing.
      expect(
        TimeEnergyModuleData.fromJson({'TimeEnergyValueMax': 360.0}).toJson(),
        {'TimeEnergyValueMax': 360.0},
      );
    },
  );

  test('built-in alias variants clone their exact reference defaults', () {
    for (final alias in [
      'TimeEnergy',
      'TimeEnergy1',
      'TimeEnergy2',
      'TimeEnergy3',
      'TimeEnergy4',
      'TimeEnergy5',
    ]) {
      final reference = ReferenceRepository.instance.objectForAlias(alias)!;
      final data = timeEnergyDefaultData(alias: alias);
      expect(data, reference.objData);
      expect(identical(data, reference.objData), isFalse);
      if (data['TimeEnergyTriggers'] is List) {
        (data['TimeEnergyTriggers'] as List).clear();
        expect(timeEnergyDefaultData(alias: alias), reference.objData);
      }
    }
    final defaults = timeEnergyDefaultData();
    final triggers = defaults['TimeEnergyTriggers'] as List;
    for (final type in timeEnergyTriggerTypes) {
      expect(
        TimeEnergyTriggerData.create(type).toJson(),
        triggers.firstWhere((item) => item['TriggerType'] == type),
      );
    }
  });

  test(
    'edited trigger maps keep unknown fields, old animation keys and positions',
    () {
      final raw = _sampleData();
      raw['FutureModule'] = {'Preserve': true};
      final rawTriggers = raw['TimeEnergyTriggers'] as List;
      rawTriggers.first['FutureTrigger'] = [1, 2];
      rawTriggers.first['TriggerRange']['FutureRange'] = 'keep';
      final property = rawTriggers[1]['PortalProperty'] as Map;
      property['PortalType'] = 'future_portal_type';
      property['FuturePortal'] = {
        'Flags': [true],
      };
      (property['PortalPos'] as List).add({
        'x': 12,
        'y': -2,
        'FuturePosition': 99,
      });
      final data = TimeEnergyModuleData.fromJson(raw);
      data.maxValue = 360.5;
      data.triggers.first.cooldown = 7.25;
      data.triggers.first.setRange(0.1, 0.3);
      data.triggers[1].togglePortalPosition(1, 2);
      data.triggers.last.dragColumns = 3;
      data.triggers.last.blackholeAnimation = 'FUTURE_ANIMATION';
      final output = data.toJson();
      final items = output['TimeEnergyTriggers'] as List;
      expect(output['FutureModule'], raw['FutureModule']);
      expect(output['TimeEnergyValueMax'], 360.5);
      expect(items.first['FutureTrigger'], [1, 2]);
      expect(items.first['TriggerRange']['FutureRange'], 'keep');
      expect(items[1]['PortalProperty']['PortalType'], 'future_portal_type');
      expect(
        items[1]['PortalProperty']['FuturePortal'],
        property['FuturePortal'],
      );
      expect(
        items[1]['PortalProperty']['PortalPos'],
        contains(equals({'x': 12, 'y': -2, 'FuturePosition': 99})),
      );
      expect(
        items.last['BlackHoleProperty']['BlackholeAnim'],
        'FUTURE_ANIMATION',
      );
      expect(items.last['BlackHoleProperty'], isNot(contains('BlackHoleAnim')));
      expect(
        (rawTriggers.last['BlackHoleProperty'] as Map)['BlackholeAnim'],
        timeEnergyBlackholeAnimation,
      );
      final unknown = TimeEnergyTriggerData.fromJson({
        'TriggerType': 'future_trigger',
        'FutureProperty': {
          'List': [9],
        },
      });
      expect(unknown.toJson(), {
        'TriggerType': 'future_trigger',
        'FutureProperty': {
          'List': [9],
        },
      });
    },
  );

  testWidgets(
    'opening the actual sample writes no defaults or autocorrection',
    (tester) async {
      final fixture = _Fixture(
        rtid: 'RTID(TimeEnergy@CurrentLevel)',
        data: _sampleData(),
      );
      final before = jsonEncode(fixture.level.toJson());
      await _pump(tester, fixture);
      expect(fixture.changes, 0);
      expect(jsonEncode(fixture.level.toJson()), before);
      expect(
        find.byKey(const ValueKey('timeEnergy0_cooldown')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final platform in [TargetPlatform.windows, TargetPlatform.android]) {
    testWidgets(
      'reorder guidance matches the handle interaction on $platform',
      (tester) async {
        final fixture = _Fixture(
          rtid: 'RTID(TimeEnergy@CurrentLevel)',
          data: _sampleData(),
        );
        await _pump(tester, fixture, platform: platform);
        final l10n = lookupAppLocalizations(const Locale('en'));
        final desktop = platform == TargetPlatform.windows;
        expect(
          find.text(
            desktop
                ? l10n.presetPlantListReorderHintDesktop
                : l10n.presetPlantListReorderHint,
          ),
          findsOneWidget,
        );
        final handle = tester.widget(
          find.byKey(const ValueKey('timeEnergyDragHandle_0')),
        );
        expect(
          handle.runtimeType,
          desktop
              ? ReorderableDragStartListener
              : ReorderableDelayedDragStartListener,
        );
        expect(fixture.changes, 0);
      },
    );
  }

  testWidgets(
    'custom toggle clones selected defaults and restores them without ghost objects',
    (tester) async {
      final fixture = _Fixture(rtid: 'RTID(TimeEnergy1@LevelModules)');
      await _pump(tester, fixture);
      expect(fixture.level.objects, hasLength(1));
      expect(fixture.changes, 0);
      await tester.tap(find.byKey(const ValueKey('timeEnergyCustomSwitch')));
      await tester.pumpAndSettle();
      expect(
        fixture.definition.modules.single,
        'RTID(TimeEnergy1@CurrentLevel)',
      );
      expect(fixture.data, timeEnergyDefaultData(alias: 'TimeEnergy1'));
      await _enter(tester, 'timeEnergyValueMax', '360.0');
      await _enter(tester, 'timeEnergyValueMax', '360.01');
      expect(fixture.data['TimeEnergyValueMax'], 360.01);
      final reopened = _Fixture.reopen(fixture.level);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, reopened);
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const ValueKey('timeEnergyValueMax')),
            )
            .controller!
            .text,
        '360.01',
      );
      await tester.tap(find.byKey(const ValueKey('timeEnergyCustomSwitch')));
      await tester.pumpAndSettle();
      expect(
        reopened.definition.modules.single,
        'RTID(TimeEnergy1@LevelModules)',
      );
      expect(
        reopened.level.objects.where(
          (object) => object.objClass == timeEnergyModuleClass,
        ),
        isEmpty,
      );
      await tester.tap(find.byKey(const ValueKey('timeEnergyCustomSwitch')));
      await tester.pumpAndSettle();
      expect(reopened.data, timeEnergyDefaultData(alias: 'TimeEnergy1'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'switching modes in place keeps the page state and emits every persisted change',
    (tester) async {
      final fixture = _Fixture(rtid: 'RTID(TimeEnergy1@LevelModules)');
      await _pump(tester, fixture, recreateOnModeToggle: false);
      final page = find.byType(TimeEnergyModuleScreen);
      final originalState = tester.state(page);
      expect(tester.widget<TimeEnergyModuleScreen>(page).onModeToggled, isNull);
      expect(fixture.changes, 0);

      Future<void> toggle() async {
        final control = find.byKey(const ValueKey('timeEnergyCustomSwitch'));
        await tester.ensureVisible(control);
        await tester.pumpAndSettle();
        await tester.tap(control);
        await tester.pumpAndSettle();
        expect(tester.state(page), same(originalState));
        expect(
          (fixture.level.objects.first.objData as Map)['Modules'],
          fixture.definition.modules,
        );
      }

      await toggle();
      expect(
        fixture.definition.modules.single,
        'RTID(TimeEnergy1@CurrentLevel)',
      );
      expect(fixture.data, timeEnergyDefaultData(alias: 'TimeEnergy1'));
      expect(fixture.changes, 1);
      await _enter(tester, 'timeEnergyValueMax', '360.0');
      await _enter(tester, 'timeEnergyValueMax', '360.01');
      expect(tester.state(page), same(originalState));
      expect(fixture.data['TimeEnergyValueMax'], 360.01);
      expect(fixture.changes, 3);

      await toggle();
      expect(
        fixture.definition.modules.single,
        'RTID(TimeEnergy1@LevelModules)',
      );
      expect(
        fixture.level.objects.where(
          (object) => object.objClass == timeEnergyModuleClass,
        ),
        isEmpty,
      );
      expect(fixture.changes, 4);
      await toggle();
      expect(
        fixture.definition.modules.single,
        'RTID(TimeEnergy1@CurrentLevel)',
      );
      expect(
        fixture.level.objects.where(
          (object) => object.objClass == timeEnergyModuleClass,
        ),
        hasLength(1),
      );
      expect(fixture.data, timeEnergyDefaultData(alias: 'TimeEnergy1'));
      expect(fixture.changes, 5);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ranges validate both endpoints and editing retains focus and unknown fields',
    (tester) async {
      final data = _sampleData();
      (data['TimeEnergyTriggers'] as List)
              .first['TriggerRange']['FutureRange'] =
          17;
      data['TimeEnergyValueMax'] = 360.0;
      final fixture = _Fixture(
        rtid: 'RTID(TimeEnergy@CurrentLevel)',
        data: data,
      );
      await _pump(tester, fixture);
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const ValueKey('timeEnergyValueMax')),
            )
            .controller!
            .text,
        '360.0',
      );
      await _enter(tester, 'timeEnergyValueMax', '360.01');
      expect(fixture.data['TimeEnergyValueMax'], 360.01);
      await _enter(tester, 'timeEnergy0_rangeMin', '1.2');
      expect(fixture.triggers.first['TriggerRange']['Min'], 1.2);
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l10n.timeEnergyRangeError), findsOneWidget);
      await _enter(tester, 'timeEnergy0_rangeMin', '0.75');
      expect(fixture.triggers.first['TriggerRange']['Min'], 0.75);
      await _enter(tester, 'timeEnergy0_rangeMax', '0.70');
      expect(fixture.triggers.first['TriggerRange']['Max'], 0.70);
      await _enter(tester, 'timeEnergy0_rangeMin', '0.6');
      expect(fixture.triggers.first['TriggerRange'], {
        'Min': 0.6,
        'Max': 0.70,
        'FutureRange': 17,
      });
      await _enter(tester, 'timeEnergy0_cooldown', '4.5');
      expect(fixture.triggers.first['Cooldown'], 4.5);
      expect(find.text(l10n.timeEnergyRangeError), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'invalid finite energy values and fractional drag counts survive JSON reopen',
    (tester) async {
      final data = _sampleData();
      data['FutureModule'] = {'keep': true};
      final fixture = _Fixture(
        rtid: 'RTID(TimeEnergy@CurrentLevel)',
        data: data,
      );
      await _pump(tester, fixture);
      const inputs = {
        'timeEnergyValueMax': '0',
        'timeEnergy0_cooldown': '-3.25',
        'timeEnergy0_rangeMin': '1.2',
        'timeEnergy0_rangeMax': '-0.4',
        'timeEnergy2_dragColumns': '2.5',
      };
      for (final entry in inputs.entries) {
        await _enter(tester, entry.key, entry.value);
        expect(
          tester
              .state<FormFieldState<String>>(find.byKey(ValueKey(entry.key)))
              .errorText,
          isNotNull,
          reason: entry.key,
        );
      }
      expect(fixture.data['TimeEnergyValueMax'], 0);
      expect(fixture.triggers.first['Cooldown'], -3.25);
      expect(fixture.triggers.first['TriggerRange'], {'Min': 1.2, 'Max': -0.4});
      expect(
        fixture.triggers.last['BlackHoleProperty']['ColNumsPlantIsDrag'],
        2.5,
      );
      expect(fixture.data['FutureModule'], {'keep': true});

      final reopened = _Fixture.reopen(fixture.level);
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, reopened);
      for (final entry in inputs.entries) {
        final field = find.byKey(ValueKey(entry.key));
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextFormField>(field).controller!.text,
          entry.value,
          reason: entry.key,
        );
        expect(
          tester.state<FormFieldState<String>>(field).errorText,
          isNotNull,
          reason: entry.key,
        );
      }
      expect(reopened.data, fixture.data);
      expect(reopened.changes, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'priority order, portal coordinates and old black-hole animation survive save and reopen',
    (tester) async {
      final data = _sampleData();
      final triggerData = data['TimeEnergyTriggers'] as List;
      triggerData[2]['BlackHoleProperty']['BlackholeAnim'] = 'OTHER_BLACK_HOLE';
      triggerData[1]['PortalProperty']['PortalType'] = 'unknown_portal_42';
      (triggerData[1]['PortalProperty']['PortalPos'] as List).add({
        'x': 12,
        'y': -2,
        'Extra': 'kept',
      });
      final fixture = _Fixture(
        rtid: 'RTID(TimeEnergy@CurrentLevel)',
        data: data,
      );
      await _pump(tester, fixture);
      expect(find.text('unknown_portal_42'), findsOneWidget);
      expect(find.text('x: 12, y: -2'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('timeEnergy1_portalCell_0_1')),
      );
      await tester.pumpAndSettle();
      var positions =
          fixture.triggers[1]['PortalProperty']['PortalPos'] as List;
      expect(positions, hasLength(4));
      expect(positions, contains(equals({'x': 12, 'y': -2, 'Extra': 'kept'})));
      expect(positions, contains(equals({'x': 0, 'y': 1})));
      await _enter(tester, 'timeEnergy2_dragColumns', '3');
      expect(
        find.byKey(const ValueKey('timeEnergy2_blackholeAnimation')),
        findsNothing,
      );
      final list = tester.widget<ReorderableListView>(
        find.byKey(const ValueKey('timeEnergyTriggerList')),
      );
      list.onReorderItem!(0, 2);
      await tester.pumpAndSettle();
      expect(fixture.triggers.map((trigger) => trigger['TriggerType']), [
        'portal',
        'blackhole',
        'wormhole',
      ]);
      final saved = _Fixture.reopen(fixture.level);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, saved);
      expect(saved.triggers, fixture.triggers);
      expect(
        saved.triggers[0]['PortalProperty']['PortalType'],
        'unknown_portal_42',
      );
      expect(saved.triggers[1]['BlackHoleProperty'], {
        'ColNumsPlantIsDrag': 3,
        'BlackholeAnim': 'OTHER_BLACK_HOLE',
      });
      positions = saved.triggers[0]['PortalProperty']['PortalPos'] as List;
      expect(positions, contains(equals({'x': 12, 'y': -2, 'Extra': 'kept'})));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('new special-event types can be added and removed', (
    tester,
  ) async {
    final fixture = _Fixture(
      rtid: 'RTID(TimeEnergy@CurrentLevel)',
      data: {'TimeEnergyValueMax': 300, 'TimeEnergyTriggers': []},
    );
    await _pump(tester, fixture);
    final addButton = find.byKey(const ValueKey('timeEnergyAddTrigger'));
    expect(tester.widget(addButton), isA<EditorFilledButton>());
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('timeEnergyTriggerDialog')),
      findsOneWidget,
    );
    expect(find.byType(PopupMenuItem<String>), findsNothing);
    await tester.tap(
      find.text(lookupAppLocalizations(const Locale('en')).cancel),
    );
    await tester.pumpAndSettle();
    expect(fixture.triggers, isEmpty);
    expect(fixture.changes, 0);
    for (final type in timeEnergyTriggerTypes) {
      final add = find.byKey(const ValueKey('timeEnergyAddTrigger'));
      await tester.scrollUntilVisible(
        add,
        250,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('timeEnergyTriggerList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('timeEnergyAdd_$type')));
      await tester.pumpAndSettle();
    }
    expect(
      fixture.triggers.map((trigger) => trigger['TriggerType']),
      timeEnergyTriggerTypes,
    );
    final delete = find.byKey(const ValueKey('timeEnergyDelete_0'));
    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(fixture.triggers.map((trigger) => trigger['TriggerType']), [
      'portal',
      'blackhole',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'portal candidates use selection checks and the shared list-style picker',
    (tester) async {
      final portal = (_sampleData()['TimeEnergyTriggers'] as List)[1];
      final fixture = _Fixture(
        rtid: 'RTID(TimeEnergy@CurrentLevel)',
        data: {
          'TimeEnergyValueMax': 500,
          'TimeEnergyTriggers': [portal],
        },
      );
      await _pump(tester, fixture);
      final field = find.byKey(const ValueKey('timeEnergy0_portalType'));
      final selector = tester.widget<PortalTypeSingleSelectField>(field);
      expect(selector.useListPicker, isTrue);
      expect(selector.catalog, PortalTypeCatalog.regular);
      expect(
        find.descendant(
          of: field,
          matching: find.byIcon(Icons.add_circle_outline),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: field, matching: find.byIcon(Icons.chevron_right)),
        findsOneWidget,
      );
      final candidate = find.byKey(
        const ValueKey('timeEnergy0_portalCell_6_4'),
      );
      final check = find.descendant(
        of: candidate,
        matching: find.byIcon(Icons.check),
      );
      expect(check, findsOneWidget);
      expect(tester.widget<Icon>(check).color, Colors.white);
      final background = tester.widget<Container>(
        find.descendant(of: candidate, matching: find.byType(Container)).first,
      );
      expect(
        (background.decoration! as BoxDecoration).color,
        const Color(0xFF2E7D32),
      );
      // Selected cells must fill the square, rather than shrinking to the
      // check icon's capped height and exposing bands above and below it.
      final cellSize = tester.getSize(candidate);
      expect(cellSize.height, closeTo(cellSize.width, 0.01));
      expect(tester.getSize(find.byWidget(background)), cellSize);
      await tester.tap(candidate);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: candidate, matching: find.byIcon(Icons.check)),
        findsNothing,
      );
      expect(fixture.triggers.single['PortalProperty']['PortalPos'], [
        {'x': 6, 'y': 0},
      ]);

      await tester.tap(
        find.descendant(of: field, matching: find.byIcon(Icons.chevron_right)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PortalTypeSelectionScreen), findsOneWidget);
      expect(
        tester
            .widget<PortalTypeChooserGrid>(find.byType(PortalTypeChooserGrid))
            .listStyle,
        isTrue,
      );
      final egypt = find.byKey(const ValueKey('portalTypeChoice_egypt'));
      expect(tester.getSize(egypt).width, greaterThan(1000));
      expect(
        find.descendant(of: egypt, matching: find.byIcon(Icons.info_outline)),
        findsOneWidget,
      );
      await tester.tap(egypt);
      await tester.pumpAndSettle();
      expect(fixture.triggers.single['PortalProperty']['PortalType'], 'egypt');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('built-in parameters also expose the energy trajectory', (
    tester,
  ) async {
    final fixture = _Fixture(rtid: 'RTID(TimeEnergy1@LevelModules)');
    await _pump(tester, fixture);
    final entry = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey('timeEnergyTrajectory')),
    );
    expect(entry.onPressed, isNotNull);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('timeEnergyTrajectory')),
        matching: find.text(
          lookupAppLocalizations(const Locale('en')).viewTimeEnergyTrajectory,
        ),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('timeEnergyAddTrigger')), findsNothing);
    expect(fixture.level.objects, hasLength(1));
    expect(fixture.changes, 0);
  });

  for (final locale in ['zh', 'en', 'ru']) {
    testWidgets('special-event dialog wraps on narrow large-text $locale', (
      tester,
    ) async {
      final fixture = _Fixture(
        rtid: 'RTID(TimeEnergy@CurrentLevel)',
        data: {'TimeEnergyValueMax': 300, 'TimeEnergyTriggers': []},
      );
      await _pump(
        tester,
        fixture,
        locale: locale,
        size: const Size(360, 900),
        textScale: 1.6,
      );
      final add = find.byKey(const ValueKey('timeEnergyAddTrigger'));
      await tester.scrollUntilVisible(
        add,
        250,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('timeEnergyTriggerList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      for (final type in timeEnergyTriggerTypes) {
        expect(find.byKey(ValueKey('timeEnergyAdd_$type')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('timeEnergyAdd_portal')));
      await tester.pumpAndSettle();
      expect(fixture.triggers.single['TriggerType'], 'portal');
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'narrow large-text help includes all four complete sections $locale',
      (tester) async {
        final fixture = _Fixture(
          rtid: 'RTID(TimeEnergy@CurrentLevel)',
          data: _sampleData(),
        );
        await _pump(
          tester,
          fixture,
          locale: locale,
          size: const Size(360, 1100),
          textScale: 1.6,
        );
        await tester.tap(find.byIcon(Icons.help_outline));
        await tester.pumpAndSettle();
        expect(
          find.text(
            {
              'zh': '时空能量模块说明',
              'en': 'Spacetime Energy module',
              'ru': 'Модуль «Энергия разлома»',
            }[locale]!,
          ),
          findsOneWidget,
        );
        final l10n = lookupAppLocalizations(Locale(locale));
        for (final text in [
          l10n.timeEnergyHelpOverview,
          l10n.timeEnergyHelpParameters,
          l10n.timeEnergyHelpEndCondition,
          l10n.timeEnergyHelpTips,
        ]) {
          final paragraph = find.text(text);
          expect(paragraph, findsOneWidget);
          expect(tester.widget<Text>(paragraph).maxLines, isNull);
          expect(
            (paragraph.evaluate().single.renderObject as RenderParagraph)
                .didExceedMaxLines,
            isFalse,
          );
        }
        expect(tester.takeException(), isNull);
        expect(fixture.changes, 0);
      },
    );
  }
}
