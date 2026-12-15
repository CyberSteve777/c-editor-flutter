import 'package:c_editor/bloc/editor/editor_cubit.dart';
import 'package:c_editor/data/interface_menu_config.dart';
import 'package:c_editor/data/pvz_models.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/plugins/active_editor_session.dart';
import 'package:c_editor/screens/editor/json_viewer_screen.dart';
import 'package:c_editor/services/app_update_work_state.dart';
import 'package:c_editor/widgets/json_code_document_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => ActiveEditorSession.instance.clear());
  tearDown(() => ActiveEditorSession.instance.clear());

  test('work state separates unsaved edits from an active preview export', () {
    expect(const AppUpdateWorkState().hasUnsavedWork, isFalse);
    expect(
      const AppUpdateWorkState(hasUnsavedLevel: true).hasUnsavedWork,
      isTrue,
    );
    expect(
      const AppUpdateWorkState(hasUnsavedJson: true).hasUnsavedWork,
      isTrue,
    );
    expect(
      const AppUpdateWorkState(hasUnsavedPreview: true).hasUnsavedWork,
      isTrue,
    );
    expect(
      const AppUpdateWorkState(isExportingPreview: true).hasUnsavedWork,
      isFalse,
    );
  });

  test('tracker reads current sources lazily, merges them and unregisters', () {
    final tracker = AppUpdateWorkTracker();
    final jsonOwner = Object();
    final previewOwner = Object();
    var hasJsonEdits = false;
    var isExporting = false;
    var reads = 0;
    tracker.register(jsonOwner, () {
      reads++;
      return AppUpdateWorkState(hasUnsavedJson: hasJsonEdits);
    });
    tracker.register(
      previewOwner,
      () => AppUpdateWorkState(
        hasUnsavedPreview: true,
        isExportingPreview: isExporting,
      ),
    );
    expect(reads, 0);
    expect(tracker.current.hasUnsavedJson, isFalse);
    expect(reads, 1);
    hasJsonEdits = true;
    isExporting = true;
    final current = tracker.current;
    expect(current.hasUnsavedJson, isTrue);
    expect(current.hasUnsavedPreview, isTrue);
    expect(current.isExportingPreview, isTrue);
    expect(reads, 2);
    tracker.unregister(jsonOwner);
    expect(tracker.current.hasUnsavedJson, isFalse);
    expect(reads, 2);
    tracker.register(previewOwner, () => const AppUpdateWorkState());
    expect(tracker.current.hasUnsavedWork, isFalse);
    expect(tracker.current.isExportingPreview, isFalse);
    tracker.unregister(previewOwner);
  });

  test(
    'tracker includes the current editor dirty state and ignores closed editors',
    () async {
      final tracker = AppUpdateWorkTracker();
      final cubit = EditorCubit(fileName: 'state.json', filePath: 'state.json');
      addTearDown(() async {
        ActiveEditorSession.instance.clearIf(cubit);
        if (!cubit.isClosed) await cubit.close();
      });
      final level = PvzLevelFile(
        objects: [
          PvzObject(
            aliases: ['LevelDefinition'],
            objClass: 'LevelDefinition',
            objData: {'Description': 'saved'},
          ),
        ],
      );
      cubit.applyLevelFile(level, markDirty: false);
      ActiveEditorSession.instance.bind(cubit);
      expect(tracker.current.hasUnsavedLevel, isFalse);
      (level.objects.first.objData as Map)['Description'] = 'edited';
      cubit.markDirty();
      expect(tracker.current.hasUnsavedLevel, isTrue);
      cubit.onJsonViewerSaved();
      expect(tracker.current.hasUnsavedLevel, isFalse);
      await cubit.close();
      expect(tracker.current.hasUnsavedLevel, isFalse);
    },
  );

  testWidgets('JSON draft includes invalid edits and unregisters on dispose', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 900);
    addTearDown(tester.view.reset);
    final tracker = AppUpdateWorkTracker.instance;
    final level = PvzLevelFile(
      objects: [
        PvzObject(
          aliases: ['UpdateDraft'],
          objClass: 'TestClass',
          objData: {'Value': 'update draft'},
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: JsonViewerScreen(
          fileName: 'draft.json',
          filePath: 'draft.json',
          levelFile: level,
          onBack: () {},
          saveLevel: (_, _) async {},
          menuActions:
              defaultInterfaceMenuActions(InterfaceMenuSurface.jsonViewer)
                  .map(
                    (action) => action.copyWith(
                      placement: InterfaceMenuPlacement.toolbar,
                    ),
                  )
                  .toList(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tracker.current.hasUnsavedJson, isFalse);
    await tester.tap(find.byKey(const ValueKey('jsonToolbarAction_edit')));
    await tester.pumpAndSettle();
    expect(tracker.current.hasUnsavedJson, isFalse);
    final codeController = tester
        .widget<JsonCodeDocumentView>(
          find.byKey(const Key('jsonCodeDocument')),
        )
        .controller;
    expect(codeController.text, contains('update draft'));
    final initial = codeController.text;
    codeController.text = '{ incomplete JSON';
    await tester.pump();
    expect(tracker.current.hasUnsavedJson, isTrue);
    await tester.pumpAndSettle();
    codeController.text = initial;
    await tester.pump();
    expect(tracker.current.hasUnsavedJson, isFalse);
    codeController.text = '{ another incomplete draft';
    await tester.pump();
    expect(tracker.current.hasUnsavedJson, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(tracker.current.hasUnsavedJson, isFalse);
    expect(tester.takeException(), isNull);
  });
}
