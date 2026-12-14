import 'dart:convert';
import 'dart:io';

import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/editor/others/custom_fish_properties_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _officialSwordfishProperties() {
  final reference =
      jsonDecode(
            File('assets/reference/PropertySheets.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final object = (reference['objects'] as List).cast<Map>().firstWhere(
    (object) => (object['aliases'] as List? ?? []).contains('SwordfishDefault'),
  );
  return Map<String, dynamic>.from(object['objdata'] as Map);
}

PvzLevelFile _level(Map<String, dynamic> properties) => PvzLevelFile(
  objects: [
    PvzObject(
      aliases: ['custom_fish'],
      objClass: 'CreatureType',
      objData: {
        'TypeName': 'swordfish',
        'Properties': 'RTID(custom_fish_props@CurrentLevel)',
      },
    ),
    PvzObject(
      aliases: ['custom_fish_props'],
      objClass: 'FishSwordfishPropertySheet',
      objData: properties,
    ),
  ],
);

Map<String, dynamic> _properties(PvzLevelFile level) =>
    level.objects.last.objData as Map<String, dynamic>;

PvzLevelFile _roundTrip(PvzLevelFile level) => PvzLevelFile.fromJson(
  jsonDecode(jsonEncode(level.toJson())) as Map<String, dynamic>,
);

Finder _input(String path) => find.descendant(
  of: find.byKey(ValueKey(path)),
  matching: find.byType(TextField),
);

Future<void> _pumpEditor(WidgetTester tester, PvzLevelFile level) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CustomFishPropertiesScreen(
        key: ObjectKey(level),
        rtid: 'RTID(custom_fish@CurrentLevel)',
        levelFile: level,
        onChanged: () {},
        onBack: () {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('official fish speed ranges survive editing and reopening', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final properties = _officialSwordfishProperties();
    (properties['Speed'] as Map)['UnknownRangeData'] = {
      'keep': [1, 2],
    };
    properties['UnknownProperty'] = {'preserve': true};
    final level = _level(properties);
    final expected = jsonDecode(jsonEncode(properties)) as Map<String, dynamic>;
    await _pumpEditor(tester, level);

    for (final property in ['Speed', 'ScareSpeed']) {
      expect(find.byKey(ValueKey(property)), findsNothing);
      for (final bound in ['Min', 'Max']) {
        final input = _input('$property.$bound');
        expect(input, findsOneWidget);
        expect(
          double.parse(tester.widget<TextField>(input).controller!.text),
          (expected[property] as Map)[bound],
        );
      }
    }

    for (final (property, bound, value) in [
      ('Speed', 'Min', 1.75),
      ('Speed', 'Max', 2.25),
      ('ScareSpeed', 'Min', 5.25),
      ('ScareSpeed', 'Max', 5.75),
    ]) {
      await tester.enterText(_input('$property.$bound'), '$value');
      await tester.pump();
      (expected[property] as Map)[bound] = value;
      // Editing one bound preserves the other bound and every unrelated field.
      expect(_properties(level), expected);
    }

    final reopened = _roundTrip(level);
    await _pumpEditor(tester, reopened);
    expect(_properties(reopened), expected);
    for (final property in ['Speed', 'ScareSpeed']) {
      expect(_properties(reopened)[property], isA<Map>());
      for (final bound in ['Min', 'Max']) {
        expect(
          double.parse(
            tester
                .widget<TextField>(_input('$property.$bound'))
                .controller!
                .text,
          ),
          (expected[property] as Map)[bound],
        );
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('imported scalar speeds remain scalars', (tester) async {
    final level = _level({'Speed': 2.5, 'ScareSpeed': 3.5, 'Damage': 50});
    await _pumpEditor(tester, level);
    expect(_input('Speed.Min'), findsNothing);
    expect(_input('ScareSpeed.Max'), findsNothing);
    await tester.enterText(_input('Speed'), '4.5');
    await tester.pump();
    await tester.enterText(_input('ScareSpeed'), '5.5');
    await tester.pump();
    final reopened = _roundTrip(level);
    await _pumpEditor(tester, reopened);
    expect(_properties(reopened), {
      'Speed': 4.5,
      'ScareSpeed': 5.5,
      'Damage': 50,
    });
    expect(_input('Speed'), findsOneWidget);
    expect(_input('ScareSpeed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unrecognized imported speed shapes are preserved', (
    tester,
  ) async {
    final level = _level({
      'Speed': {
        'Custom': [1, 2],
      },
      'ScareSpeed': ['custom', 4],
      'Damage': 50,
    });
    final expected = jsonDecode(jsonEncode(_properties(level))) as Map;
    await _pumpEditor(tester, level);
    for (final path in [
      'Speed',
      'Speed.Min',
      'Speed.Max',
      'ScareSpeed',
      'ScareSpeed.Min',
      'ScareSpeed.Max',
    ]) {
      expect(_input(path), findsNothing);
    }
    await tester.enterText(_input('Damage'), '75');
    await tester.pump();
    expected['Damage'] = 75.0;
    expect(_properties(_roundTrip(level)), expected);
    expect(tester.takeException(), isNull);
  });
}
