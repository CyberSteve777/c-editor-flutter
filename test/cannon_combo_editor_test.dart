import 'dart:convert';

import 'package:c_editor/data/cannon_minigame_data.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/theme/app_theme.dart';
import 'package:c_editor/widgets/cannon_combo_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _combo() => {
  'ZombiesKilled': 3,
  'ScoreMultiplier': 2,
  'AudioCue': 'Play_CrazyDave_Short',
  'MessageColor': {
    'mAlpha': 255,
    'mRed': 220,
    'mGreen': 255,
    'mBlue': 220,
    'FutureColor': true,
  },
  'Exclamations': [cannonExclamationOptions.first.value],
  'FutureCombo': {'keep': 3},
};

Future<void> _pump(
  WidgetTester tester,
  Map<String, dynamic> combo, {
  ThemeData? theme,
  Size size = const Size(1000, 1400),
  String locale = 'en',
  double scale = 1,
  VoidCallback? onChanged,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? lightTheme,
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: CannonComboEditor(
            data: combo,
            index: 0,
            onChanged: onChanged ?? () {},
            onDelete: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _openCaptions(WidgetTester tester) async {
  final add = find.byKey(const ValueKey('cannonAddExclamation0'));
  await _show(tester, add);
  await tester.tap(add);
  await tester.pumpAndSettle();
}

Future<void> _openCustom(WidgetTester tester) async {
  await _openCaptions(tester);
  final choices = find.byKey(const ValueKey('cannonExclamationChoices'));
  final custom = find.byKey(const ValueKey('cannonCustomExclamation'));
  await tester.scrollUntilVisible(
    custom,
    250,
    scrollable: find.descendant(of: choices, matching: find.byType(Scrollable)),
  );
  await tester.tap(custom);
  await tester.pumpAndSettle();
}

Finder _confirmButton() => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.byType(FilledButton),
);

Finder _input(String field) => find.byKey(ValueKey('cannonCombo0$field'));

String _inputText(WidgetTester tester, String field) => tester
    .widget<EditableText>(
      find.descendant(of: _input(field), matching: find.byType(EditableText)),
    )
    .controller
    .text;

double _contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
}

void main() {
  testWidgets('color picker follows RGB inputs without exposing alpha', (
    tester,
  ) async {
    await _pump(tester, _combo());
    final choose = find.byKey(const ValueKey('cannonChooseColor0'));
    final blue = find.byKey(const ValueKey('cannonCombo0mBlue'));
    expect(
      tester.getTopLeft(choose).dy,
      greaterThan(tester.getBottomLeft(blue).dy),
    );
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      find.descendant(of: choose, matching: find.text(l10n.cannonChooseColor)),
      findsOneWidget,
    );
    expect(find.text(l10n.cannonDeleteCombo), findsOneWidget);
    expect(_input('mAlpha'), findsNothing);
  });

  testWidgets(
    'color picker applies and cancels RGB drafts without losing metadata',
    (tester) async {
      final combo = _combo();
      var changes = 0;
      await _pump(tester, combo, onChanged: () => changes++);
      final choose = find.byKey(const ValueKey('cannonChooseColor0'));
      await _show(tester, choose);
      await tester.tap(choose);
      await tester.pumpAndSettle();
      expect(
        tester.widget<ColorPicker>(find.byType(ColorPicker)).enableAlpha,
        isFalse,
      );
      final hex = find.descendant(
        of: find.byType(ColorPicker),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(hex);
      await tester.enterText(hex, '112233');
      await tester.pump();
      expect((combo['MessageColor'] as Map)['mRed'], 220);
      expect(changes, 0);
      await tester.tap(_confirmButton());
      await tester.pumpAndSettle();
      expect(combo['MessageColor'], {
        'mAlpha': 255,
        'mRed': 17,
        'mGreen': 34,
        'mBlue': 51,
        'FutureColor': true,
      });
      expect(changes, 1);
      final preview = tester.widget<Container>(
        find.byKey(const ValueKey('cannonColorPreview0')),
      );
      expect((preview.child as Text).style!.color, const Color(0xFF112233));
      expect(_inputText(tester, 'mRed'), '17');
      await _show(tester, choose);
      await tester.tap(choose);
      await tester.pumpAndSettle();
      await tester.ensureVisible(hex);
      await tester.enterText(hex, '445566');
      await tester.tap(
        find.text(lookupAppLocalizations(const Locale('en')).cancel),
      );
      await tester.pumpAndSettle();
      expect((combo['MessageColor'] as Map)['mRed'], 17);
      expect(changes, 1);
      expect(combo['FutureCombo'], {'keep': 3});
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'an out-of-range RGB value persists through other edits and reopening',
    (tester) async {
      final combo = _combo();
      await _pump(tester, combo);
      final red = _input('mRed');
      final error = lookupAppLocalizations(
        const Locale('en'),
      ).cannonColorValueInvalid;
      await _show(tester, red);
      for (final text in ['3', '34', '345']) {
        await tester.enterText(red, text);
        await tester.pump();
      }
      expect(_inputText(tester, 'mRed'), '345');
      expect((combo['MessageColor'] as Map)['mRed'], 345);
      expect(find.text(error), findsOneWidget);

      await tester.enterText(_input('ScoreMultiplier'), '4');
      await tester.pump();
      expect(combo['ScoreMultiplier'], 4);
      expect(_inputText(tester, 'mRed'), '345');
      expect((combo['MessageColor'] as Map)['mRed'], 345);
      expect(find.text(error), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, combo);
      expect(_inputText(tester, 'mRed'), '345');
      expect(find.text(error), findsOneWidget);
      final choose = find.byKey(const ValueKey('cannonChooseColor0'));
      await _show(tester, choose);
      await tester.tap(choose);
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(lookupAppLocalizations(const Locale('en')).cancel),
      );
      await tester.pumpAndSettle();
      expect((combo['MessageColor'] as Map)['mRed'], 345);
      expect(_inputText(tester, 'mRed'), '345');
      expect(find.text(error), findsOneWidget);

      // An empty intermediate draft cannot be stored as a JSON number. A
      // deliberate picker confirmation refreshes it even when the RGB value
      // matches the currently saved number.
      await tester.enterText(red, '34');
      await tester.pump();
      await tester.enterText(red, '');
      await tester.pump();
      expect(find.text(error), findsOneWidget);
      await _show(tester, choose);
      await tester.tap(choose);
      await tester.pumpAndSettle();
      await tester.tap(_confirmButton());
      await tester.pumpAndSettle();
      expect(_inputText(tester, 'mRed'), '34');
      expect(find.text(error), findsNothing);
      expect((combo['MessageColor'] as Map)['FutureColor'], isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in ['zh', 'en', 'ru']) {
    testWidgets(
      'RGB channels validate integers and accept both bounds in $locale',
      (tester) async {
        final combo = _combo();
        await _pump(tester, combo, locale: locale);
        final error = lookupAppLocalizations(
          Locale(locale),
        ).cannonColorValueInvalid;
        for (final channel in ['mRed', 'mGreen', 'mBlue']) {
          final input = _input(channel);
          await _show(tester, input);
          for (final invalid in ['345', '-1', '12.5']) {
            await tester.enterText(input, invalid);
            await tester.pump();
            expect(_inputText(tester, channel), invalid);
            expect(find.text(error), findsOneWidget);
            expect((combo['MessageColor'] as Map)[channel], num.parse(invalid));
          }
          await tester.enterText(input, '');
          await tester.pump();
          expect(_inputText(tester, channel), '');
          expect(find.text(error), findsOneWidget);
          expect((combo['MessageColor'] as Map)[channel], 12.5);
          for (final boundary in [0, 255]) {
            await tester.enterText(input, boundary.toString());
            await tester.pump();
            expect((combo['MessageColor'] as Map)[channel], boundary);
            expect(find.text(error), findsNothing);
          }
        }
        expect((combo['MessageColor'] as Map)['mAlpha'], 255);
        expect((combo['MessageColor'] as Map)['FutureColor'], isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'imported alpha and invalid RGB survive opening and unrelated edits',
    (tester) async {
      final combo = _combo();
      combo['MessageColor'] = {
        'mAlpha': 128,
        'mRed': 345,
        'mGreen': -1,
        'mBlue': 64,
        'FutureColor': true,
      };
      final original = jsonEncode(combo);
      var changes = 0;
      await _pump(tester, combo, onChanged: () => changes++);
      expect(jsonEncode(combo), original);
      expect(changes, 0);
      expect(_input('mAlpha'), findsNothing);
      expect(_inputText(tester, 'mRed'), '345');
      expect(_inputText(tester, 'mGreen'), '-1');
      final preview = tester.widget<Container>(
        find.byKey(const ValueKey('cannonColorPreview0')),
      );
      expect((preview.child as Text).style!.color, const Color(0xFFFF0040));

      await tester.enterText(_input('ScoreMultiplier'), '4');
      await tester.pump();
      expect(combo['MessageColor'], {
        'mAlpha': 128,
        'mRed': 345,
        'mGreen': -1,
        'mBlue': 64,
        'FutureColor': true,
      });
      await tester.enterText(_input('mBlue'), '200');
      await tester.pump();
      expect(combo['MessageColor'], {
        'mAlpha': 128,
        'mRed': 345,
        'mGreen': -1,
        'mBlue': 200,
        'FutureColor': true,
      });
      expect(combo['FutureCombo'], {'keep': 3});

      // Reopening reads the exact saved channels; merely leaving the editor
      // must not clamp imported JSON values to the preview's display range.
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, combo);
      expect(_inputText(tester, 'mRed'), '345');
      expect(_inputText(tester, 'mGreen'), '-1');
      expect((combo['MessageColor'] as Map)['mAlpha'], 128);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'choosing RGB preserves an imported alpha that has no editor control',
    (tester) async {
      final combo = _combo();
      (combo['MessageColor'] as Map)['mAlpha'] = 128;
      await _pump(tester, combo);
      final choose = find.byKey(const ValueKey('cannonChooseColor0'));
      await _show(tester, choose);
      await tester.tap(choose);
      await tester.pumpAndSettle();
      final picker = tester.widget<ColorPicker>(find.byType(ColorPicker));
      expect(picker.enableAlpha, isFalse);
      final hex = find.descendant(
        of: find.byType(ColorPicker),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(hex);
      await tester.enterText(hex, '8040FF');
      await tester.tap(_confirmButton());
      await tester.pumpAndSettle();
      expect(combo['MessageColor'], {
        'mAlpha': 128,
        'mRed': 128,
        'mGreen': 64,
        'mBlue': 255,
        'FutureColor': true,
      });
      final preview = tester.widget<Container>(
        find.byKey(const ValueKey('cannonColorPreview0')),
      );
      expect((preview.child as Text).style!.color, const Color(0xFF8040FF));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('color edits supply the default alpha only when it is absent', (
    tester,
  ) async {
    for (final usePicker in [false, true]) {
      final combo = _combo();
      (combo['MessageColor'] as Map).remove('mAlpha');
      await _pump(tester, combo);
      expect((combo['MessageColor'] as Map).containsKey('mAlpha'), isFalse);
      if (usePicker) {
        final choose = find.byKey(const ValueKey('cannonChooseColor0'));
        await _show(tester, choose);
        await tester.tap(choose);
        await tester.pumpAndSettle();
        await tester.tap(_confirmButton());
        await tester.pumpAndSettle();
      } else {
        await tester.enterText(_input('mRed'), '128');
        await tester.pump();
      }
      expect((combo['MessageColor'] as Map)['mAlpha'], 255);
      expect((combo['MessageColor'] as Map)['FutureColor'], isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'caption preview uses gentle neutrals and preserves fill without a halo in $brightness',
      (tester) async {
        final theme = brightness == Brightness.light ? lightTheme : darkTheme;
        final canvasesByRgb = <int, List<Color>>{};
        for (final color in [
          Colors.black,
          Colors.white,
          const Color(0xFF000064),
          const Color(0xFFDCFFDC),
          const Color(0xFF808080),
          const Color(0xFFA080A0),
          for (var gray = 0; gray <= 255; gray += 16)
            Color.fromARGB(255, gray, gray, gray),
          const Color(0x80DCFFDC),
          const Color(0x80808080),
          const Color(0x00000000),
        ]) {
          final combo = _combo();
          final argb = color.toARGB32();
          combo['MessageColor'] = {
            'mAlpha': (argb >> 24) & 255,
            'mRed': (argb >> 16) & 255,
            'mGreen': (argb >> 8) & 255,
            'mBlue': argb & 255,
          };
          final original = jsonEncode(combo);
          await _pump(tester, combo, theme: theme);
          final preview = tester.widget<Container>(
            find.byKey(const ValueKey('cannonColorPreview0')),
          );
          final decoration = preview.decoration! as BoxDecoration;
          final text = preview.child! as Text;
          final paintedCanvas = tester.widget<CustomPaint>(
            find
                .ancestor(
                  of: find.byKey(const ValueKey('cannonColorPreview0')),
                  matching: find.byType(CustomPaint),
                )
                .first,
          );
          final canvasColor =
              (paintedCanvas.painter as dynamic).background as Color;
          final checkerColor =
              (paintedCanvas.painter as dynamic).checker as Color;
          expect(decoration.color, isNull);
          final opaque = color.withValues(alpha: 1);
          expect(text.style!.color, opaque);
          expect(text.style!.shadows, isNull);
          expect(canvasColor.r, canvasColor.g);
          expect(canvasColor.g, canvasColor.b);
          expect(checkerColor.r, checkerColor.g);
          expect(checkerColor.g, checkerColor.b);
          expect(canvasColor.computeLuminance(), greaterThan(.04));
          expect(
            (canvasColor.r - checkerColor.r).abs(),
            lessThanOrEqualTo(8 / 255 + .001),
          );
          expect(_contrast(opaque, canvasColor), greaterThanOrEqualTo(3));
          expect(_contrast(opaque, checkerColor), greaterThanOrEqualTo(3));
          if (color.toARGB32() == 0xFFDCFFDC &&
              brightness == Brightness.light) {
            expect(canvasColor.computeLuminance(), greaterThan(.2));
            expect(canvasColor.computeLuminance(), lessThan(.4));
          }
          final rgb = argb & 0xFFFFFF;
          final canvas = [canvasColor, checkerColor];
          if (canvasesByRgb.containsKey(rgb)) {
            expect(canvas, canvasesByRgb[rgb]);
          } else {
            canvasesByRgb[rgb] = canvas;
          }
          expect(jsonEncode(combo), original);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );
  }

  testWidgets('default pale green preview adapts gently to the app theme', (
    tester,
  ) async {
    final backgrounds = <Color>[];
    for (final theme in [lightTheme, darkTheme]) {
      await _pump(tester, _combo(), theme: theme);
      final painter =
          tester
                  .widget<CustomPaint>(
                    find
                        .ancestor(
                          of: find.byKey(const ValueKey('cannonColorPreview0')),
                          matching: find.byType(CustomPaint),
                        )
                        .first,
                  )
                  .painter
              as dynamic;
      backgrounds.add(painter.background as Color);
    }
    expect(backgrounds.first, isNot(backgrounds.last));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'caption choices separate rows, mark added captions and provide only one onward entry',
    (tester) async {
      final combo = _combo();
      await _pump(tester, combo);
      await _openCaptions(tester);
      final first = find.byKey(
        ValueKey('cannonExclamation${cannonExclamationOptions.first.value}'),
      );
      final second = find.byKey(
        ValueKey('cannonExclamation${cannonExclamationOptions[1].value}'),
      );
      final selected = tester.widget<ListTile>(first);
      expect(selected.enabled, isFalse);
      expect(selected.onTap, isNull);
      expect((selected.trailing! as Icon).icon, Icons.check_circle_outline);
      expect(tester.widget<ListTile>(second).trailing, isNull);
      expect(find.byType(Divider), findsWidgets);
      expect(
        tester
            .widgetList<Divider>(find.byType(Divider))
            .every((divider) => divider.color == Colors.black),
        isTrue,
      );
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(combo['Exclamations'], [cannonExclamationOptions.first.value]);
      expect(
        find.byKey(const ValueKey('cannonExclamationChoices')),
        findsOneWidget,
      );
      await tester.tap(second);
      await tester.pumpAndSettle();
      expect(combo['Exclamations'], [
        cannonExclamationOptions.first.value,
        cannonExclamationOptions[1].value,
      ]);
      await _openCaptions(tester);
      final custom = find.byKey(const ValueKey('cannonCustomExclamation'));
      await tester.scrollUntilVisible(
        custom,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        (tester.widget<ListTile>(custom).trailing! as Icon).icon,
        Icons.chevron_right,
      );
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'custom captions reject duplicates and Chinese while preserving valid text',
    (tester) async {
      final combo = _combo();
      (combo['Exclamations'] as List).add('Well played!');
      await _pump(tester, combo, locale: 'zh');
      final l10n = lookupAppLocalizations(const Locale('zh'));
      await _openCustom(tester);
      final input = find.byKey(const ValueKey('cannonCustomExclamationInput'));
      await tester.enterText(input, 'Well played!');
      await tester.tap(_confirmButton());
      await tester.pump();
      expect(find.text(l10n.cannonExclamationAlreadyAdded), findsOneWidget);
      expect((combo['Exclamations'] as List).length, 2);
      await tester.enterText(input, '中文');
      await tester.tap(_confirmButton());
      await tester.pump();
      expect(find.text(l10n.cannonNoChineseInput), findsWidgets);
      await tester.enterText(input, 'Another caption!');
      await tester.tap(_confirmButton());
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 350));
      expect((combo['Exclamations'] as List).last, 'Another caption!');
      expect((combo['Exclamations'] as List).length, 3);
      expect(combo['FutureCombo'], {'keep': 3});
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'caption deletion immediately removes only the selected caption',
    (tester) async {
      final combo = _combo();
      (combo['Exclamations'] as List).add('Well played!');
      var changes = 0;
      await _pump(tester, combo, onChanged: () => changes++);
      final remove = find.byKey(const ValueKey('cannonDeleteCaption0_0'));
      await _show(tester, remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(combo['Exclamations'], ['Well played!']);
      expect(changes, 1);
      expect(combo['FutureCombo'], {'keep': 3});
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in ['zh', 'en', 'ru']) {
    testWidgets(
      'large-text narrow $locale color picker and captions remain usable',
      (tester) async {
        final combo = _combo();
        await _pump(
          tester,
          combo,
          size: const Size(360, 880),
          locale: locale,
          scale: 1.8,
        );
        final choose = find.byKey(const ValueKey('cannonChooseColor0'));
        await _show(tester, choose);
        await tester.tap(choose);
        await tester.pumpAndSettle();
        expect(find.byType(ColorPicker), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(
          find.text(lookupAppLocalizations(Locale(locale)).cancel),
        );
        await tester.pumpAndSettle();
        await _openCaptions(tester);
        expect(
          find.byKey(const ValueKey('cannonExclamationChoices')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
