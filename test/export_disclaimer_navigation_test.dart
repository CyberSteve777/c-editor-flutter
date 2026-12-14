import 'dart:async';

import 'package:c_editor/data/app_links.dart';
import 'package:c_editor/data/repository/world_repository.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/screens/export/export_screen.dart';
import 'package:c_editor/screens/export/export_engine.dart';
import 'package:c_editor/utils/apk_install_service.dart';
import 'package:c_editor/widgets/app_message.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/level_test_host.dart';

class _FakeExportEngine extends ExportEngine {
  _FakeExportEngine({
    this.supported = true,
    this.cancelPicker = false,
    this.storageRequirement,
  });

  final bool supported;
  final bool cancelPicker;
  final ApkStorageRequirement? storageRequirement;
  int archiveScans = 0;
  int picks = 0;

  @override
  bool get isPlatformSupported => supported;

  @override
  Future<ApkStorageRequirement?> estimateStorage({
    required String archivePath,
    required List<String> levelPaths,
  }) async => storageRequirement;

  @override
  Future<ExportEntry?> pickArchive() async {
    picks++;
    if (cancelPicker) return null;
    return const ExportEntry(
      name: 'original.apk',
      path: 'outside-library/original.apk',
      isDirectory: false,
    );
  }

  @override
  Future<bool> hasEligibleArchive(String rootPath) async {
    archiveScans++;
    return true;
  }

  @override
  Future<List<ExportEntry>> listDirectory(
    String path, {
    required bool archiveStep,
  }) async => archiveStep
      ? [
          const ExportEntry(
            name: 'original.apk',
            path: 'library/original.apk',
            isDirectory: false,
          ),
        ]
      : [
          const ExportEntry(
            name: 'example.txt',
            path: 'library/example.txt',
            isDirectory: false,
          ),
        ];

  @override
  String parentDirectory(String path) => 'library';

  @override
  Future<void> performExport({
    required String archivePath,
    required Map<String, Uint8List> rtonLevels,
    required void Function(double progress, ExportPhase phase) onProgress,
  }) => throw UnimplementedError();

  @override
  void cancelExport() {}

  @override
  void resetExportState() {}

  @override
  bool get isCancelledByUser => false;
}

class _SuccessExportEngine extends _FakeExportEngine {
  _SuccessExportEngine({
    this.savedLocally = false,
    this.bindingPatchApplied = true,
  });
  final bool savedLocally;
  @override
  final bool bindingPatchApplied;
  final backupPending = Completer<void>();
  int backups = 0;
  int restores = 0;
  int saves = 0;

  @override
  bool get resultSavedLocally => savedLocally;

  @override
  String get outputPath => '/workspace/library/signed-test.apk';
  @override
  String get signingFingerprint => 'certificate-for-generated-apk';
  @override
  Future<void> backupSigningIdentity() {
    backups++;
    return backupPending.future;
  }

  @override
  Future<void> restoreSigningIdentity() async {
    restores++;
  }

  @override
  Future<void> saveResult() async {
    saves++;
    throw StateError('Native installation must use the existing workspace APK');
  }
}

class _DirectOutputEngine extends _FakeExportEngine {
  final preparation = Completer<bool>();
  int preparations = 0;
  int builds = 0;
  int estimates = 0;
  ApkOutputMode mode = ApkOutputMode.browserStorage;
  @override
  bool get supportsDirectFileOutput => true;
  @override
  ApkOutputMode get outputMode => mode;
  @override
  set outputMode(ApkOutputMode value) => mode = value;
  @override
  Future<bool> prepareExportOutput() {
    preparations++;
    return preparation.future;
  }

  @override
  Future<ApkStorageRequirement?> estimateStorage({
    required String archivePath,
    required List<String> levelPaths,
  }) async {
    estimates++;
    return ApkStorageRequirement(
      location: mode == ApkOutputMode.localFile
          ? 'browser-local-file'
          : 'browser-opfs',
      requiredBytes: 2000000,
      availableBytes: null,
      browserRemainingQuotaBytes: mode == ApkOutputMode.browserStorage
          ? 10737418240
          : null,
      likelyStaticQuota: mode == ApkOutputMode.browserStorage ? true : null,
    );
  }

  @override
  Future<void> performExport({
    required String archivePath,
    required Map<String, Uint8List> rtonLevels,
    required void Function(double, ExportPhase) onProgress,
  }) async {
    builds++;
  }
}

class _SuccessInstallService extends ApkInstallService {
  bool permission = true;
  Completer<bool>? pendingPermission;
  Completer<void>? pendingInstaller;
  int permissionChecks = 0;
  int settingsOpened = 0;
  final opened = <({String path, String root, bool choose, String title})>[];

  @override
  bool get isSupported => true;

  @override
  Future<bool> hasInstallPermission() async {
    permissionChecks++;
    return pendingPermission == null
        ? permission
        : await pendingPermission!.future;
  }

  @override
  Future<void> openPermissionSettings() async => settingsOpened++;

  @override
  Future<void> openInstaller({
    required String path,
    required String workspaceRoot,
    required bool chooseInstaller,
    required String chooserTitle,
  }) async {
    opened.add((
      path: path,
      root: workspaceRoot,
      choose: chooseInstaller,
      title: chooserTitle,
    ));
    if (pendingInstaller != null) await pendingInstaller!.future;
  }
}

void main() {
  setUpAll(() async {
    await loadLevelTestAssets();
    await AppLinks.load();
  });

  test('testing package progress has a dedicated localized title', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final zh = lookupAppLocalizations(const Locale('zh'));

    expect(en.exportProgressTitle, 'Exporting files…');
    expect(levelTestL10n().exportPackageProgressTitle, 'Building test APK…');
    expect(zh.exportProgressTitle, '正在导出关卡…');
    expect(levelTestL10n('zh').exportPackageProgressTitle, '正在生成测试安装包…');
  });

  test('Moon Base is available for twenty-four level slots', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await WorldRepository.init();
    final moon = WorldRepository.findByCodename('moon');
    expect(moon, isNotNull);
    expect(moon!.levelCount, 24);
    expect(moon.iconAsset, 'Stage_Moon.webp');
  });

  Future<void> pumpAsyncFrames(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void expectMatchingDownloadAction(
    WidgetTester tester,
    Finder download,
    Finder primaryAction,
  ) {
    expect(
      find.descendant(
        of: download,
        matching: find.byIcon(Icons.download_outlined),
      ),
      findsOneWidget,
    );
    final icon = find.descendant(
      of: download,
      matching: find.byIcon(Icons.download_outlined),
    );
    expect(
      tester.widget<Icon>(icon).size,
      MediaQuery.textScalerOf(tester.element(download)).scale(24),
    );
    expect(
      tester.getCenter(icon).dy,
      closeTo(
        tester
            .getCenter(
              find.descendant(of: download, matching: find.byType(Text)),
            )
            .dy,
        0.01,
      ),
    );
    final downloadStyle = tester.widget<TextButton>(download).style!;
    final primaryStyle = tester.widget<TextButton>(primaryAction).style!;
    final theme = Theme.of(tester.element(download));
    final textStyle = downloadStyle.textStyle!.resolve({})!;
    expect(textStyle, primaryStyle.textStyle!.resolve({}));
    expect(textStyle.fontSize, theme.textTheme.titleMedium!.fontSize);
    expect(textStyle.fontWeight, FontWeight.bold);
    expect(
      downloadStyle.foregroundColor!.resolve({}),
      primaryStyle.foregroundColor!.resolve({}),
    );
    expect(
      downloadStyle.foregroundColor!.resolve({}),
      theme.colorScheme.primary,
    );
  }

  Future<void> pumpSuccess(
    WidgetTester tester,
    _SuccessExportEngine engine, {
    ApkInstallService? installer,
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    addTearDown(AppMessage.hide);
    SharedPreferences.setMockInitialValues({
      'folder_path': '/workspace/library',
    });
    await tester.binding.setSurfaceSize(const Size(1000, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ExportScreen(
                    host: createLevelTestHost(),
                    engine: engine,
                    apkInstallService: installer,
                    initialStepForTesting: ExportStep.success,
                  ),
                ),
              ),
              child: const Text('OPEN SUCCESS'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN SUCCESS'));
    await pumpAsyncFrames(tester);
  }

  Future<void> returnFromInstallSettings(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'local output selection precedes level reads and cancellation returns to final check',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'folder_path': 'library',
        'apk_test_disclaimer_v2_skip': true,
      });
      final engine = _DirectOutputEngine();
      final text = levelTestL10n();
      await tester.binding.setSurfaceSize(const Size(1000, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ExportScreen(host: createLevelTestHost(), engine: engine),
        ),
      );
      await pumpAsyncFrames(tester);
      await tester.tap(find.byKey(const ValueKey('exportPickApkButton')));
      await pumpAsyncFrames(tester);
      await tester.tap(find.text('example.txt'));
      await tester.pump();
      await tester.tap(find.text(text.exportProceed));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text.exportBegin));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text.exportFinish));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text.exportProceed).last);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('exportOutputModeSelector')),
        findsOneWidget,
      );
      final previousEstimates = engine.estimates;
      await tester.tap(find.byKey(const ValueKey('exportOutputLocalFile')));
      await tester.pumpAndSettle();
      expect(engine.outputMode, ApkOutputMode.localFile);
      expect(engine.estimates, greaterThan(previousEstimates));
      expect(find.text(text.exportApkOutputLocalNotice), findsOneWidget);
      expect(
        find.textContaining(text.exportApkStorageBrowserRemaining),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('exportStartButton')));
      await tester.pump();
      expect(engine.preparations, 1);
      await tester.pump(const Duration(milliseconds: 300));
      expect(engine.builds, 0);
      expect(find.byKey(const ValueKey('exportApkErrorDialog')), findsNothing);
      engine.preparation.complete(false);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('exportStartButton')), findsOneWidget);
      expect(engine.builds, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a locally saved result uses saved copy and no download action', (
    tester,
  ) async {
    final engine = _SuccessExportEngine(savedLocally: true);
    await pumpSuccess(tester, engine);
    expect(
      find.text(
        levelTestL10n().exportApkLocalSuccessMessage(engine.outputPath),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('exportSaveApkButton')), findsNothing);
    expect(find.byKey(const ValueKey('exportWebDownloadNotice')), findsNothing);
    expect(
      find.byKey(const ValueKey('exportBindingPatchWarning')),
      findsNothing,
    );
    expect(engine.saves, 0);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['en', 'zh', 'ru']) {
    for (final savedLocally in [false, true]) {
      testWidgets(
        '$language ${savedLocally ? 'local' : 'workspace'} success reports an unapplied binding patch without claiming a bypass',
        (tester) async {
          final engine = _SuccessExportEngine(
            savedLocally: savedLocally,
            bindingPatchApplied: false,
          );
          await pumpSuccess(tester, engine, locale: Locale(language));
          final text = levelTestL10n(language);
          expect(find.text(text.exportSuccessTitle), findsOneWidget);
          expect(
            find.byKey(const ValueKey('exportBindingPatchWarning')),
            findsOneWidget,
          );
          expect(
            find.text(text.exportApkBindingNotAppliedWarning),
            findsOneWidget,
          );
          expect(
            find.text(
              savedLocally
                  ? text.exportApkLocalSuccessMessage(
                      engine.outputPath,
                      bindingPatchApplied: false,
                    )
                  : text.exportSuccessMessage(
                      engine.outputPath,
                      bindingPatchApplied: false,
                    ),
            ),
            findsOneWidget,
          );
          expect(
            find.textContaining(text.exportApkBindingAppliedNotice),
            findsNothing,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'success installs the workspace APK directly and keeps backup and exit busy-safe',
    (tester) async {
      final engine = _SuccessExportEngine();
      final installer = _SuccessInstallService()
        ..pendingInstaller = Completer<void>();
      final l10n = levelTestL10n();
      final appL10n = lookupAppLocalizations(const Locale('en'));
      await pumpSuccess(tester, engine, installer: installer);
      expect(find.text(l10n.exportSuccessTitle), findsOneWidget);
      expect(
        find.text(l10n.exportSuccessMessage(engine.outputPath)),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('exportBindingPatchWarning')),
        findsNothing,
      );
      expect(find.text(l10n.exportApkInstallResult), findsOneWidget);
      expect(find.text(l10n.exportExitScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('exportSaveApkButton')), findsNothing);
      expect(
        find.byKey(const ValueKey('exportWebDownloadNotice')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('exportSigningMenu')), findsNothing);
      expect(find.text(l10n.exportApkRestoreSigning), findsNothing);
      expect(find.textContaining(engine.signingFingerprint), findsNothing);
      expect(find.textContaining('SHA-256'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('exportBackupSigningButton')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.exportApkBackupSigning),
      );
      await tester.pumpAndSettle();
      expect(engine.backups, 1);
      expect(
        tester
            .widget<TextButton>(
              find.byKey(const ValueKey('exportExitScreenButton')),
            )
            .onPressed,
        isNull,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ExportScreen), findsOneWidget);
      engine.backupPending.complete();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('exportInstallApkButton')));
      await tester.pumpAndSettle();
      expect(installer.permissionChecks, 1);
      expect(installer.settingsOpened, 0);
      expect(installer.opened.single, (
        path: engine.outputPath,
        root: '/workspace/library',
        choose: false,
        title: appL10n.workspaceApkChooseInstaller,
      ));
      expect(engine.saves, 0);
      expect(
        tester
            .widget<OutlinedButton>(
              find.byKey(const ValueKey('exportBackupSigningButton')),
            )
            .onPressed,
        isNull,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ExportScreen), findsOneWidget);
      installer.pendingInstaller!.complete();
      await tester.pumpAndSettle();
      expect(engine.restores, 0);
      expect(find.textContaining(engine.signingFingerprint), findsNothing);
      expect(find.textContaining('SHA-256'), findsNothing);
      expect(engine.saves, 0);
      await tester.tap(find.byKey(const ValueKey('exportExitScreenButton')));
      await tester.pumpAndSettle();
      expect(find.byType(ExportScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  for (final allowedAfterSettings in [true, false]) {
    testWidgets(
      'success permission return ${allowedAfterSettings ? 'installs once' : 'does not retry a denial'}',
      (tester) async {
        final engine = _SuccessExportEngine();
        final installer = _SuccessInstallService()..permission = false;
        await pumpSuccess(tester, engine, installer: installer);
        await tester.tap(find.byKey(const ValueKey('exportInstallApkButton')));
        await tester.pumpAndSettle();
        expect(installer.permissionChecks, 1);
        expect(installer.settingsOpened, 1);
        expect(installer.opened, isEmpty);
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('exportInstallApkButton')),
              )
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<OutlinedButton>(
                find.byKey(const ValueKey('exportBackupSigningButton')),
              )
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<TextButton>(
                find.byKey(const ValueKey('exportExitScreenButton')),
              )
              .onPressed,
          isNull,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(ExportScreen), findsOneWidget);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(installer.permissionChecks, 1);

        installer.permission = allowedAfterSettings;
        await returnFromInstallSettings(tester);
        expect(installer.permissionChecks, 2);
        expect(installer.opened, hasLength(allowedAfterSettings ? 1 : 0));
        expect(
          AppMessage.controller.message,
          allowedAfterSettings
              ? isNull
              : lookupAppLocalizations(
                  const Locale('en'),
                ).workspaceApkInstallPermissionDenied,
        );
        await returnFromInstallSettings(tester);
        expect(installer.permissionChecks, 2);
        expect(installer.settingsOpened, 1);
        expect(installer.opened, hasLength(allowedAfterSettings ? 1 : 0));
        expect(engine.saves, 0);
        expect(
          tester
              .widget<TextButton>(
                find.byKey(const ValueKey('exportExitScreenButton')),
              )
              .onPressed,
          isNotNull,
        );
        AppMessage.hide();
        await tester.tap(find.byKey(const ValueKey('exportExitScreenButton')));
        await tester.pumpAndSettle();
        expect(find.byType(ExportScreen), findsNothing);
        expect(tester.takeException(), isNull);
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  }

  testWidgets(
    'other native platforms keep backup and exit without save or install',
    (tester) async {
      final engine = _SuccessExportEngine();
      await pumpSuccess(tester, engine);
      expect(
        find.byKey(const ValueKey('exportInstallApkButton')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('exportSaveApkButton')), findsNothing);
      expect(
        find.byKey(const ValueKey('exportWebDownloadNotice')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('exportBackupSigningButton')),
        findsOneWidget,
      );
      expect(find.text(levelTestL10n().exportExitScreen), findsOneWidget);
      expect(engine.saves, 0);
      await tester.tap(find.byKey(const ValueKey('exportExitScreenButton')));
      await tester.pumpAndSettle();
      expect(find.byType(ExportScreen), findsNothing);
      expect(engine.saves, 0);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'disposing a pending success install cancels its permission continuation',
    (tester) async {
      final engine = _SuccessExportEngine();
      final installer = _SuccessInstallService()..permission = false;
      await pumpSuccess(tester, engine, installer: installer);
      await tester.tap(find.byKey(const ValueKey('exportInstallApkButton')));
      await tester.pumpAndSettle();
      final permission = Completer<bool>();
      installer.pendingPermission = permission;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(installer.permissionChecks, 2);
      await tester.pumpWidget(const SizedBox.shrink());
      permission.complete(true);
      await tester.pumpAndSettle();
      await returnFromInstallSettings(tester);
      expect(installer.opened, isEmpty);
      expect(installer.settingsOpened, 1);
      expect(engine.saves, 0);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  for (final size in [const Size(1000, 1000), const Size(640, 260)]) {
    testWidgets('download entry preserves disclaimer consent at $size', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'folder_path': 'library'});
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final engine = _FakeExportEngine();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: ExportScreen(host: createLevelTestHost(), engine: engine),
        ),
      );
      await pumpAsyncFrames(tester);
      final download = find.byKey(
        const ValueKey('exportDisclaimerDownloadButton'),
      );
      final proceed = find.byKey(
        const ValueKey('exportDisclaimerProceedButton'),
      );
      await tester.ensureVisible(download);
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(download).dx,
        lessThan(tester.getCenter(proceed).dx),
      );
      expect(tester.getCenter(download).dy, tester.getCenter(proceed).dy);
      expectMatchingDownloadAction(tester, download, proceed);
      await tester.tap(download);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('patchedGameDownloadDialog')),
        findsOneWidget,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('apk_test_disclaimer_v2_skip'), isNot(true));
      expect(engine.picks, 0);
      await tester.tap(find.byKey(const ValueKey('patchedGameDownloadClose')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('exportPickApkButton')), findsNothing);
      expect(proceed, findsOneWidget);
      expect(find.text(levelTestL10n().exportDisclaimerBody), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'back exits export after choosing not to show the disclaimer again',
    (tester) async {
      SharedPreferences.setMockInitialValues({'folder_path': 'library'});
      await tester.binding.setSurfaceSize(const Size(1000, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExportScreen(
                      host: createLevelTestHost(),
                      engine: _FakeExportEngine(),
                    ),
                  ),
                ),
                child: const Text('Open export'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open export'));
      await pumpAsyncFrames(tester);
      expect(find.text(levelTestL10n().exportDisclaimerTitle), findsOneWidget);
      expect(
        find.byKey(const ValueKey('exportDisclaimerInfoButton')),
        findsNothing,
      );

      await tester.tap(
        find.text(levelTestL10n().exportDisclaimerDoNotShowAgain),
      );
      await tester.pump();
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
      await tester.tap(find.text(levelTestL10n().exportProceed));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await pumpAsyncFrames(tester);
      final prefsAfterProceed = await SharedPreferences.getInstance();
      expect(prefsAfterProceed.getBool('apk_test_disclaimer_v2_skip'), isTrue);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(levelTestL10n().exportDisclaimerTitle), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('exportDisclaimerInfoButton')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('exportDisclaimerDialog')),
        findsOneWidget,
      );
      expect(find.text(levelTestL10n().exportDisclaimerTitle), findsOneWidget);
      expect(find.text(levelTestL10n().exportDisclaimerBody), findsOneWidget);
      final disclaimerTitle = tester.widget<Text>(
        find.byKey(const ValueKey('exportDisclaimerDialogTitle')),
      );
      expect(disclaimerTitle.style?.fontWeight, FontWeight.bold);
      final download = find.byKey(
        const ValueKey('exportDisclaimerDialogDownloadButton'),
      );
      final confirm = find.byKey(
        const ValueKey('exportDisclaimerDialogConfirmButton'),
      );
      expect(
        tester.getCenter(download).dx,
        lessThan(tester.getCenter(confirm).dx),
      );
      expect(tester.getCenter(download).dy, tester.getCenter(confirm).dy);
      expectMatchingDownloadAction(tester, download, confirm);
      await tester.tap(download);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('patchedGameDownloadDialog')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('patchedGameDownloadClose')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('exportDisclaimerDialog')),
        findsOneWidget,
      );
      expect(find.text(levelTestL10n().exportDisclaimerBody), findsOneWidget);
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await pumpAsyncFrames(tester);
      expect(find.text('Open export'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('apk_test_disclaimer_v2_skip'), isTrue);
    },
  );

  testWidgets('level distribution stacks controls on narrow screens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'folder_path': 'library',
      'apk_test_disclaimer_v2_skip': true,
    });
    await tester.binding.setSurfaceSize(const Size(360, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: ExportScreen(
          host: createLevelTestHost(),
          engine: _FakeExportEngine(
            storageRequirement: const ApkStorageRequirement(
              location: 'Output',
              requiredBytes: 2000000,
              availableBytes: 5000000,
            ),
          ),
        ),
      ),
    );
    await pumpAsyncFrames(tester);

    final initialProceedButton = find.byKey(
      const ValueKey('exportPickApkButton'),
    );
    expect(initialProceedButton, findsOneWidget);
    expect(
      tester.getTopRight(initialProceedButton).dx,
      lessThanOrEqualTo(
        tester.view.physicalSize.width / tester.view.devicePixelRatio,
      ),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('exportPickApkButton')));
    await pumpAsyncFrames(tester);

    await tester.tap(find.text('example.txt'));
    await tester.pump();
    await tester.tap(find.text(levelTestL10n().exportProceed));
    await tester.pumpAndSettle();
    await tester.tap(find.text(levelTestL10n().exportBegin));
    await tester.pumpAndSettle();

    expect(
      find.text(levelTestL10n().exportDifficultyReplacementNotice),
      findsOneWidget,
    );
    final worldField = find.byKey(const ValueKey('exportWorldField'));
    final worldIcon = find.byKey(const ValueKey('exportWorldIcon'));
    final levelField = find.byKey(const ValueKey('exportLevelNumberField'));
    final levelStepper = find.byKey(const ValueKey('exportLevelStepper'));
    final worldLabel = find.text(levelTestL10n().exportWorld);
    final levelLabel = find.text(levelTestL10n().exportLevelNumber);
    final distributionFileName = find.text('example.txt');
    expect(worldField, findsOneWidget);
    expect(worldIcon, findsOneWidget);
    expect(levelField, findsOneWidget);
    expect(levelStepper, findsOneWidget);
    expect(worldLabel, findsOneWidget);
    expect(levelLabel, findsOneWidget);
    expect(tester.widget<Text>(distributionFileName).maxLines, 2);
    expect(
      tester.getCenter(worldIcon).dx,
      closeTo(tester.getCenter(worldField).dx, 1),
    );
    expect(
      tester.getBottomLeft(worldLabel).dy,
      lessThan(tester.getTopLeft(worldField).dy),
    );
    expect(
      tester.getBottomLeft(levelLabel).dy,
      lessThan(tester.getTopLeft(levelField).dy),
    );
    expect(
      tester.getBottomLeft(worldField).dy,
      lessThan(tester.getTopLeft(levelField).dy),
    );
    expect(tester.getTopRight(worldField).dx, lessThanOrEqualTo(360));
    expect(tester.getTopRight(levelField).dx, lessThanOrEqualTo(360));
    expect(
      tester.getTopLeft(levelStepper).dy,
      tester.getTopLeft(levelField).dy,
    );
    expect(
      tester.getBottomLeft(levelStepper).dy,
      tester.getBottomLeft(levelField).dy,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(levelTestL10n().exportFinish));
    await tester.pumpAndSettle();
    await tester.tap(find.text(levelTestL10n().exportProceed).last);
    await tester.pumpAndSettle();

    final finalCheckCard = find.byKey(
      const ValueKey('exportFinalCheckLevelCard-0'),
    );
    expect(finalCheckCard, findsOneWidget);
    expect(
      find.text(levelTestL10n().exportTargetArchive('original.apk')),
      findsOneWidget,
    );
    expect(find.textContaining('original.apk'), findsOneWidget);
    expect(find.text('original.apk'), findsNothing);
    expect(
      find.descendant(
        of: finalCheckCard,
        matching: find.text(levelTestL10n().exportAssignmentProposalTitle),
      ),
      findsOneWidget,
    );
    final storageCard = find.byKey(const ValueKey('exportApkStorageSummary'));
    expect(storageCard, findsOneWidget);
    final storageSurface = tester.getRect(
      find.descendant(of: storageCard, matching: find.byType(Material)).first,
    );
    final levelSurface = tester.getRect(
      find
          .descendant(of: finalCheckCard, matching: find.byType(Material))
          .first,
    );
    expect(storageSurface.left, closeTo(levelSurface.left, 0.01));
    expect(storageSurface.right, closeTo(levelSurface.right, 0.01));
    expect(find.byIcon(Icons.refresh), findsNothing);
    final sourceName = find.descendant(
      of: finalCheckCard,
      matching: find.text('example.txt'),
    );
    expect(sourceName, findsOneWidget);
    expect(tester.widget<Text>(sourceName).maxLines, 2);
    expect(tester.getSize(finalCheckCard).width, greaterThan(100));
    expect(tester.getTopRight(finalCheckCard).dx, lessThanOrEqualTo(360));
    expect(tester.takeException(), isNull);
  });

  testWidgets('legacy RSB consent does not skip the APK disclaimer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'folder_path': 'library',
      'export_disclaimer_skip': true,
    });
    final engine = _FakeExportEngine();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ExportScreen(host: createLevelTestHost(), engine: engine),
      ),
    );
    await pumpAsyncFrames(tester);
    final l10n = levelTestL10n();
    expect(find.text(l10n.exportDisclaimerTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('exportPickApkButton')), findsNothing);
    expect(engine.archiveScans, 0);
    expect(engine.picks, 0);
    await tester.tap(
      find.byKey(const ValueKey('exportDisclaimerProceedButton')),
    );
    await pumpAsyncFrames(tester);
    expect(find.byKey(const ValueKey('exportPickApkButton')), findsOneWidget);
    expect(engine.archiveScans, 0);
  });

  testWidgets('APK picker cancellation keeps the source selection step', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'folder_path': 'library',
      'apk_test_disclaimer_v2_skip': true,
    });
    final engine = _FakeExportEngine(cancelPicker: true);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ExportScreen(host: createLevelTestHost(), engine: engine),
      ),
    );
    await pumpAsyncFrames(tester);
    await tester.tap(find.byKey(const ValueKey('exportPickApkButton')));
    await pumpAsyncFrames(tester);
    expect(engine.picks, 1);
    expect(engine.archiveScans, 0);
    expect(find.byKey(const ValueKey('exportPickApkButton')), findsOneWidget);
    expect(find.text('example.txt'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unsupported engine shows the iOS explanation without a picker', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'apk_test_disclaimer_v2_skip': true,
    });
    final engine = _FakeExportEngine(supported: false);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ExportScreen(host: createLevelTestHost(), engine: engine),
      ),
    );
    await pumpAsyncFrames(tester);
    expect(find.byKey(const ValueKey('exportApkUnsupported')), findsOneWidget);
    expect(find.byKey(const ValueKey('exportPickApkButton')), findsNothing);
    expect(engine.picks, 0);
    expect(tester.takeException(), isNull);
  });
}
