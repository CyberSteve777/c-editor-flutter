import 'package:c_editor/data/app_links.dart';
import 'package:c_editor/escape_override.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/export/patched_game_download_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// Test actual launcher dispatch without opening a browser.
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'support/level_test_host.dart';

const _huggingFace =
    'https://huggingface.co/datasets/cybersteve777/pvz2c-recrafted';
const _baidu = 'https://pan.baidu.com/s/1aIn-pU12WT8l-js7661BEA?pwd=bnly';

class _Launcher extends UrlLauncherPlatform {
  final calls = <(String, LaunchOptions)>[];
  bool opens = true;
  bool throws = false;

  @override
  get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    calls.add((url, options));
    if (throws) throw PlatformException(code: 'no_browser');
    return opens;
  }
}

void main() {
  late AppLinks links;
  late UrlLauncherPlatform previousLauncher;
  late _Launcher launcher;

  setUpAll(() async {
    await loadLevelTestAssets();
    links = await AppLinks.load();
  });
  setUp(() {
    previousLauncher = UrlLauncherPlatform.instance;
    launcher = _Launcher();
    UrlLauncherPlatform.instance = launcher;
  });
  tearDown(() => UrlLauncherPlatform.instance = previousLauncher);

  Future<void> pumpDialog(
    WidgetTester tester, {
    String locale = 'en',
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => EscapeClosesModal(
                  child: PatchedGameDownloadDialog(
                    host: createLevelTestHost(),
                    links: links,
                  ),
                ),
              ),
              child: const Text('Open downloads'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open downloads'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'both configured mirrors launch externally in Chinese and keep dialog open',
    (tester) async {
      expect(links.patchedGameHuggingFace, _huggingFace);
      expect(links.patchedGameBaidu, _baidu);
      await pumpDialog(tester, locale: 'zh');

      for (final (key, url) in [
        ('patchedGameDownloadHuggingFace', _huggingFace),
        ('patchedGameDownloadBaidu', _baidu),
      ]) {
        await tester.ensureVisible(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
        expect(launcher.calls.last.$1, url);
        expect(
          launcher.calls.last.$2.mode,
          PreferredLaunchMode.externalApplication,
        );
        expect(
          find.byKey(const ValueKey('patchedGameDownloadDialog')),
          findsOneWidget,
        );
      }
      expect(launcher.calls, hasLength(2));
      await tester.tap(find.byKey(const ValueKey('patchedGameDownloadClose')));
      await tester.pumpAndSettle();
      expect(find.byType(PatchedGameDownloadDialog), findsNothing);
      expect(find.text('Open downloads'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final throws in [false, true]) {
    testWidgets('failed launch (throws=$throws) offers a copyable URL', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      launcher
        ..opens = false
        ..throws = throws;
      await pumpDialog(tester);
      await tester.ensureVisible(
        find.byKey(const ValueKey('patchedGameDownloadHuggingFace')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('patchedGameDownloadHuggingFace')),
      );
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l10n.externalLinkFailedAdvice), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is SelectableText && widget.data == _huggingFace,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.copy));
      await tester.pumpAndSettle();
      expect(copied, _huggingFace);
      final errorDialog = find.byWidgetPredicate(
        (widget) => widget is AlertDialog && widget.key == null,
      );
      await tester.tap(
        find
            .descendant(of: errorDialog, matching: find.byType(TextButton))
            .last,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.externalLinkFailedAdvice), findsNothing);
      expect(
        find.byKey(const ValueKey('patchedGameDownloadDialog')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final locale in ['zh', 'en', 'ru']) {
    testWidgets(
      '$locale download dialog fits a narrow screen with large text',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 740));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await pumpDialog(tester, locale: locale, textScale: 2);
        final text = levelTestL10n(locale);
        expect(find.text(text.exportPatchedGameDownload), findsOneWidget);
        expect(find.text(text.exportPatchedGameBody), findsOneWidget);
        if (locale != 'zh') {
          expect(text.exportPatchedGameDownload, contains('Recrafted'));
          expect(text.exportPatchedGameBody, contains('Recrafted'));
        }
        expect(
          find.byKey(const ValueKey('patchedGameDownloadBaidu')),
          locale == 'zh' ? findsOneWidget : findsNothing,
        );
        final dialog = tester.getRect(
          find.byKey(const ValueKey('patchedGameDownloadDialog')),
        );
        expect(dialog.left, greaterThanOrEqualTo(0));
        expect(dialog.right, lessThanOrEqualTo(360));
        for (final key in [
          'patchedGameDownloadHuggingFace',
          if (locale == 'zh') 'patchedGameDownloadBaidu',
        ]) {
          final button = find.byKey(ValueKey(key));
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          expect(tester.getRect(button).left, greaterThanOrEqualTo(0));
          expect(tester.getRect(button).right, lessThanOrEqualTo(360));
        }
        final downloadLinks = find.byKey(
          const ValueKey('patchedGameDownloadLinks'),
        );
        expect(
          tester.getTopLeft(downloadLinks).dy -
              tester.getBottomLeft(find.text(text.exportPatchedGameBody)).dy,
          greaterThanOrEqualTo(24 - 0.01),
        );
        await tester.tap(
          find.byKey(const ValueKey('patchedGameDownloadClose')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(PatchedGameDownloadDialog), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
