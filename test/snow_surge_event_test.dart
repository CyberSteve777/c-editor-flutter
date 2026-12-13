import 'dart:convert';

import 'package:c_editor/data/level_parser.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/data/registry/event_registry.dart';
import 'package:c_editor/data/registry/object_order_registry.dart';
import 'package:c_editor/data/snow_surge_event_data.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/events/snow_surge_event_screen.dart';
import 'package:c_editor/screens/select/event_selection_screen.dart';
import 'package:c_editor/widgets/editor_object_alias.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _alias = 'SnowSurge';
const _rtid = 'RTID(SnowSurge@CurrentLevel)';

// Official UNCHARTED_CHRISTMAS_202612_N_9 event parameters.
Map<String, dynamic> _officialData() => {
  'StartDelay': 0.0,
  'WarningDuration': 5.0,
  'MoveSpeed': 3.0,
  SnowSurgeEventData.endColumnKey: 1,
  'ResourceGroupNames': ['SnowSurgeEffectsGroup'],
};

Map<String, dynamic> _importedData() => {
  ..._officialData(),
  'WarningDuration': 7.25,
  'ResourceGroupNames': ['SnowSurgeEffectsGroup', 'FutureEffects'],
  'FutureSetting': {
    'Enabled': true,
    'Values': [1, 2],
  },
};

PvzObject _event([Map<String, dynamic>? data]) => PvzObject(
  aliases: [_alias],
  objClass: SnowSurgeEventData.objClass,
  objData: data ?? _importedData(),
);

PvzLevelFile _level({PvzObject? event, bool deepSea = false}) => PvzLevelFile(
  objects: [
    PvzObject(
      aliases: ['LevelDefinition'],
      objClass: 'LevelDefinition',
      objData: LevelDefinitionData(
        stageModule: 'RTID(TestStage@CurrentLevel)',
      ).toJson(),
    ),
    PvzObject(
      aliases: ['TestStage'],
      objClass: deepSea ? 'DeepseaStageProperties' : 'StageModuleProperties',
      objData: {},
    ),
    ?event,
  ],
);

Widget _screen(PvzLevelFile level, {VoidCallback? onChanged}) =>
    SnowSurgeEventScreen(
      rtid: _rtid,
      levelFile: level,
      onChanged: onChanged ?? () {},
      onBack: () {},
    );

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  String locale = 'en',
  Size size = const Size(1100, 1200),
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: screen,
    ),
  );
  await tester.pumpAndSettle();
}

Finder _field(String field) => find.byKey(ValueKey('snow-surge-$field'));

Future<void> _enter(WidgetTester tester, String field, String text) async {
  await tester.ensureVisible(_field(field));
  await tester.enterText(_field(field), text);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('official snow surge schema round-trips without changing its class', () {
    expect(SnowSurgeEventData.objClass, 'ChristmasSnowSurgeWaveActionProps');
    expect(SnowSurgeEventData.endColumnKey, 'EndColumn');
    final event = _event(_officialData());
    final original = jsonEncode(event.toJson());
    final data = SnowSurgeEventData.fromJson(event.objData);
    expect(data.startDelay, 0);
    expect(data.moveSpeed, 3);
    expect(data.endColumn, 1);
    event.objData = data.toJson();
    expect(jsonEncode(event.toJson()), original);
  });

  test('editing three parameters retains hidden and unknown imported data', () {
    final source = _importedData();
    final original = jsonEncode(source);
    final data = SnowSurgeEventData.fromJson(source)
      ..startDelay = 1.5
      ..moveSpeed = 2.75
      ..endColumn = 4;
    expect(data.toJson(), {
      ...source,
      'StartDelay': 1.5,
      'MoveSpeed': 2.75,
      SnowSurgeEventData.endColumnKey: 4,
    });
    expect(jsonEncode(source), original);

    // Neither importing nor exporting gives another owner mutable nested data.
    ((source['FutureSetting'] as Map)['Values'] as List).add(3);
    final exported = data.toJson();
    expect((exported['FutureSetting'] as Map)['Values'], [1, 2]);
    ((exported['FutureSetting'] as Map)['Values'] as List).add(4);
    (exported['ResourceGroupNames'] as List).clear();
    expect((data.toJson()['FutureSetting'] as Map)['Values'], [1, 2]);
    expect(data.toJson()['ResourceGroupNames'], [
      'SnowSurgeEffectsGroup',
      'FutureEffects',
    ]);
  });

  test('reading imported defaults does not fill omitted JSON fields', () {
    final source = <String, dynamic>{'MoveSpeed': 2, 'FutureSetting': true};
    final data = SnowSurgeEventData.fromJson(source);
    expect(data.startDelay, 0);
    expect(data.endColumn, 0);
    expect(data.moveSpeed, 2);
    expect(data.toJson(), source);
    data.startDelay = 0.5;
    expect(data.toJson(), {...source, 'StartDelay': 0.5});
  });

  test('snow surge follows pumpkin house in both event orders', () {
    final events = EventRegistry.getAll();
    final pumpkin = events.indexWhere(
      (event) => event.defaultObjClass == 'PumpkinHouseActionProps',
    );
    expect(pumpkin, greaterThanOrEqualTo(0));
    final metadata = events[pumpkin + 1];
    expect(metadata.defaultObjClass, SnowSurgeEventData.objClass);
    expect(metadata.category, EventCategory.environmental);
    expect(metadata.titleKey, 'eventTitle_SnowSurge');
    expect(metadata.descriptionKey, 'eventDesc_SnowSurge');
    expect(metadata.initialDataFactory(), isA<SnowSurgeEventData>());
    expect(
      ObjectOrderRegistry.getPriority(SnowSurgeEventData.objClass),
      ObjectOrderRegistry.getPriority('PumpkinHouseActionProps') + 1,
    );
    for (final deepSea in [false, true]) {
      final level = _level(deepSea: deepSea);
      expect(
        LevelParser.isWaveEventAvailable(
          SnowSurgeEventData.objClass,
          LevelParser.parseLevel(level).levelDef,
          level,
        ),
        isTrue,
      );
    }
  });

  for (final locale in ['zh', 'en', 'ru']) {
    testWidgets(
      'picker finds localized snow surge and its engine class in $locale',
      (tester) async {
        final l10n = lookupAppLocalizations(Locale(locale));
        EventMetadata? selected;
        await _pump(
          tester,
          EventSelectionScreen(
            waveIndex: 1,
            levelFile: _level(),
            onEventSelected: (event) => selected = event,
            onBack: () {},
          ),
          locale: locale,
        );
        final search = find.byType(TextField).first;
        await tester.enterText(search, l10n.eventTitle_SnowSurge);
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Text && widget.data == l10n.eventTitle_SnowSurge,
          ),
          findsOneWidget,
        );
        await tester.enterText(search, SnowSurgeEventData.objClass);
        await tester.pumpAndSettle();
        await _tap(tester, find.text(l10n.eventCategoryEnvironmental));
        expect(find.text(l10n.eventDesc_SnowSurge), findsOneWidget);
        await _tap(tester, find.text(l10n.eventTitle_SnowSurge));
        expect(selected?.defaultObjClass, SnowSurgeEventData.objClass);
        final data = selected!.initialDataFactory() as SnowSurgeEventData;
        expect(data.toJson(), SnowSurgeEventData().toJson());
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'three localized parameters retain invalid numbers in $locale',
      (tester) async {
        final event = _event();
        final original = jsonEncode(event.toJson());
        var changes = 0;
        final l10n = lookupAppLocalizations(Locale(locale));
        await _pump(
          tester,
          _screen(_level(event: event), onChanged: () => changes++),
          locale: locale,
        );
        expect(find.byType(EditorAliasInputField), findsOneWidget);
        expect(find.byType(TextFormField), findsNWidgets(3));
        expect(find.text(l10n.snowSurgeStartDelayLabel), findsOneWidget);
        expect(find.text(l10n.snowSurgeMoveSpeedLabel), findsOneWidget);
        expect(find.text(l10n.snowSurgeEndColumnLabel), findsOneWidget);
        expect(find.textContaining('WarningDuration'), findsNothing);
        expect(find.textContaining('ResourceGroupNames'), findsNothing);
        expect(changes, 0);
        expect(jsonEncode(event.toJson()), original);
        final expected = _importedData();
        var expectedChanges = 0;

        for (final (field, invalidValues, error) in [
          (
            'StartDelay',
            ['', '-1', 'NaN', 'Infinity'],
            l10n.snowSurgeStartDelayError,
          ),
          (
            'MoveSpeed',
            ['0', '-0.5', 'abc', 'NaN', 'Infinity'],
            l10n.snowSurgeMoveSpeedError,
          ),
          ('EndColumn', ['-1', '1.5', '8'], l10n.snowSurgeEndColumnError(7)),
        ]) {
          for (final value in invalidValues) {
            await _enter(tester, field, value);
            expect(
              find.descendant(of: _field(field), matching: find.text(error)),
              findsOneWidget,
              reason: '$field: $value',
            );
            final parsed = num.tryParse(value);
            if (parsed != null && parsed.isFinite) {
              expected[field] = parsed;
              expectedChanges++;
            }
            expect(changes, expectedChanges, reason: '$field: $value');
            expect(event.objData, expected);
          }
        }
        final saved = PvzObject.fromJson(
          jsonDecode(jsonEncode(event.toJson())) as Map<String, dynamic>,
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await _pump(tester, _screen(_level(event: saved)), locale: locale);
        for (final (field, value) in [
          ('StartDelay', '-1'),
          ('MoveSpeed', '-0.5'),
          ('EndColumn', '8'),
        ]) {
          expect(
            tester.widget<TextFormField>(_field(field)).controller!.text,
            value,
          );
        }
        expect(saved.objData, expected);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'continuous edits retain focus and save only the edited parameters',
    (tester) async {
      final event = _event();
      final original = _importedData();
      final level = _level(event: event);
      var changes = 0;
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) =>
              _screen(level, onChanged: () => setState(() => changes++)),
        ),
      );
      for (final (field, inputs) in [
        ('StartDelay', ['1', '12', '12.5']),
        ('MoveSpeed', ['2', '2.5', '2.75']),
        ('EndColumn', ['0', '7']),
      ]) {
        final editable = find.descendant(
          of: _field(field),
          matching: find.byType(EditableText),
        );
        final controller = tester.widget<EditableText>(editable).controller;
        for (final value in inputs) {
          await _enter(tester, field, value);
          final widget = tester.widget<EditableText>(editable);
          expect(widget.controller, same(controller));
          expect(widget.controller.text, value);
          expect(widget.controller.selection.baseOffset, value.length);
          expect(widget.focusNode.hasFocus, isTrue);
        }
      }
      expect(event.objData, {
        ...original,
        'StartDelay': 12.5,
        'MoveSpeed': 2.75,
        SnowSurgeEventData.endColumnKey: 7,
      });
      expect(changes, 8);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('opening and editing a partial import preserves omitted fields', (
    tester,
  ) async {
    final event = _event({'MoveSpeed': 3, 'FutureSetting': true});
    var changes = 0;
    await _pump(
      tester,
      _screen(_level(event: event), onChanged: () => changes++),
    );
    expect(event.objData, {'MoveSpeed': 3, 'FutureSetting': true});
    expect(changes, 0);
    await _enter(tester, 'StartDelay', '0');
    expect(event.objData, {
      'MoveSpeed': 3,
      'FutureSetting': true,
      'StartDelay': 0.0,
    });
    expect(changes, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a fractional end column is saved and reopened without rounding',
    (tester) async {
      final event = _event();
      await _pump(tester, _screen(_level(event: event)));
      await _enter(tester, 'EndColumn', '3.5');
      expect(event.objData[SnowSurgeEventData.endColumnKey], 3.5);
      final saved = _event(
        jsonDecode(jsonEncode(event.objData)) as Map<String, dynamic>,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, _screen(_level(event: saved)));
      expect(
        tester.widget<TextFormField>(_field('EndColumn')).controller!.text,
        '3.5',
      );
      expect(
        find.text(
          lookupAppLocalizations(const Locale('en')).snowSurgeEndColumnError(7),
        ),
        findsOneWidget,
      );
      expect(saved.objData, event.objData);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'deep sea allows end column 8 and warns without dropping the last column',
    (tester) async {
      final event = _event();
      await _pump(tester, _screen(_level(event: event, deepSea: true)));
      await _enter(tester, 'EndColumn', '8');
      expect(event.objData[SnowSurgeEventData.endColumnKey], 8);
      await _enter(tester, 'EndColumn', '9');
      expect(
        find.text(
          lookupAppLocalizations(const Locale('en')).snowSurgeEndColumnError(8),
        ),
        findsOneWidget,
      );
      expect(event.objData[SnowSurgeEventData.endColumnKey], 9);
      final saved = _event(
        jsonDecode(jsonEncode(event.objData)) as Map<String, dynamic>,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, _screen(_level(event: saved, deepSea: true)));
      expect(
        tester.widget<TextFormField>(_field('EndColumn')).controller!.text,
        '9',
      );
      expect(
        find.text(
          lookupAppLocalizations(const Locale('en')).snowSurgeEndColumnError(8),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'renaming updates wave references and keeps event data editable',
    (tester) async {
      final event = _event();
      final original = jsonEncode(event.objData);
      final waves = PvzObject(
        aliases: ['WaveManager'],
        objClass: 'WaveManagerProperties',
        objData: {
          'Waves': [
            [_rtid],
          ],
        },
      );
      final level = _level(event: event)..objects.add(waves);
      await _pump(tester, _screen(level));
      final alias = find.descendant(
        of: find.byType(EditorAliasInputField),
        matching: find.byType(TextField),
      );
      await tester.enterText(alias, 'RenamedSnowSurge');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(const Locale('en'));
      await _tap(tester, find.widgetWithText(FilledButton, l10n.confirm));
      expect(event.aliases, ['RenamedSnowSurge']);
      expect(waves.objData['Waves'], [
        ['RTID(RenamedSnowSurge@CurrentLevel)'],
      ]);
      expect(jsonEncode(event.objData), original);
      await _enter(tester, 'MoveSpeed', '4.5');
      expect(event.objData, {..._importedData(), 'MoveSpeed': 4.5});
      expect(tester.takeException(), isNull);
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'narrow $brightness editor and two help sections fit large text',
      (tester) async {
        final event = _event();
        final original = jsonEncode(event.toJson());
        final l10n = lookupAppLocalizations(const Locale('ru'));
        await _pump(
          tester,
          _screen(_level(event: event)),
          locale: 'ru',
          size: const Size(320, 850),
          textScale: 2,
          brightness: brightness,
        );
        for (final field in ['StartDelay', 'MoveSpeed', 'EndColumn']) {
          await tester.ensureVisible(_field(field));
          await tester.pumpAndSettle();
          final rect = tester.getRect(_field(field));
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(320));
          expect(tester.takeException(), isNull);
        }
        await _tap(tester, find.byTooltip(l10n.tooltipAboutEvent));
        expect(find.text('• ${l10n.overview}'), findsOneWidget);
        expect(
          find.text('• ${l10n.eventHelpSnowSurgeParametersTitle}'),
          findsOneWidget,
        );
        expect(find.text(l10n.eventHelpSnowSurgeBody), findsOneWidget);
        expect(find.text(l10n.eventHelpSnowSurgeParameters), findsOneWidget);
        final scroll = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Scrollable),
        );
        await tester.drag(scroll, const Offset(0, -10000));
        await tester.pumpAndSettle();
        final position = tester.state<ScrollableState>(scroll).position;
        expect(position.maxScrollExtent, greaterThan(0));
        expect(position.pixels, closeTo(position.maxScrollExtent, 1));
        expect(
          find
              .text(l10n.eventHelpSnowSurgeParameters)
              .hitTestable(at: const Alignment(0, 0.99)),
          findsOneWidget,
        );
        expect(jsonEncode(event.toJson()), original);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
