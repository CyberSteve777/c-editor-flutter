import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/plugin_api/c_plugin_host.dart';
import 'package:c_editor/bundled_plugins/level_test_cplugin/lib/src/level_test_localizations.dart';
import 'package:c_editor/widgets/app_message.dart';
import 'package:c_editor/widgets/labeled_progress_bar.dart';
import 'package:c_editor/widgets/editor_components.dart';
import 'package:c_editor/data/level_validator.dart';
import 'package:c_editor/data/app_links.dart';
import 'package:c_editor/escape_override.dart';
import 'package:c_editor/data/repository/level_repository.dart';
import 'package:c_editor/data/repository/world_repository.dart';
import 'package:c_editor/widgets/asset_image.dart';
import 'package:c_editor/screens/export/export_engine.dart';
import 'package:c_editor/screens/export/apk_storage_summary.dart';
import 'package:c_editor/screens/export/apk_export_error_dialog.dart';
import 'package:c_editor/screens/export/patched_game_download_dialog.dart';
import 'package:c_editor/screens/apk_export/apk_level_codec.dart';
import 'package:c_editor/theme/app_theme.dart';
import 'package:c_editor/utils/apk_install_service.dart';

enum ExportStep {
  disclaimer,
  selectingArchive,
  selectingLevels,
  reviewSelection,
  proposingAssignments,
  finalCheck,
  success,
}

const _exportDisclaimerSkipKey = 'apk_test_disclaimer_v2_skip';

/// Leaf file name for display, stripping the web `web://` scheme prefix (which
/// `p.basename` leaves intact) and any directory segments.
String _exportLeafName(String path) {
  var s = path;
  const webPrefix = 'web://';
  if (s.startsWith(webPrefix)) {
    s = s.substring(webPrefix.length);
  }
  final fwd = s.lastIndexOf('/');
  if (fwd >= 0) s = s.substring(fwd + 1);
  final back = s.lastIndexOf('\\');
  if (back >= 0) s = s.substring(back + 1);
  return s;
}

class ExportScreen extends StatefulWidget {
  const ExportScreen({
    super.key,
    required this.host,
    this.engine,
    this.apkInstallService,
    this.initialStepForTesting,
  }) : assert(initialStepForTesting == null || engine != null);

  final CPluginHost host;

  @visibleForTesting
  final ExportEngine? engine;

  @visibleForTesting
  final ApkInstallService? apkInstallService;

  /// Seeds an isolated UI state without reading or building an APK in tests.
  @visibleForTesting
  final ExportStep? initialStepForTesting;

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  LevelTestLocalizations get _text =>
      LevelTestLocalizations(widget.host, context);

  String? _selectedArchivePath;
  String? _selectedArchiveName;
  final Set<String> _selectedLevelPaths = {};
  final Map<String, ({String world, int level})> _levelAssignments = {};
  ExportStep _currentStep = ExportStep.disclaimer;
  bool _doNotShowDisclaimerAgain = false;

  /// When true, the disclaimer step is bypassed entirely (the user ticked "Do
  /// not show again"), so backing out of archive selection must exit the export
  /// screen rather than returning to a disclaimer that should never show.
  bool _skipDisclaimer = false;

  /// True until SharedPreferences are read — avoids a one-frame disclaimer flash
  /// when "Do not show again" is already saved.
  bool _initializing = true;

  // State for custom file picker
  String? _rootPath;
  final List<({String name, String path})> _pathStack = [];
  List<ExportEntry> _currentPathItems = [];
  bool _isScanning = false;
  bool _isPickingInstalledArchive = false;

  late final ExportEngine _engine;
  late final ApkInstallCoordinator _apkInstaller;

  double _exportProgress = 0;
  String _exportStatus = '';
  bool _isExporting = false;
  bool _isManagingSigning = false;
  Future<ApkStorageRequirement?>? _storageEstimate;
  Object? _storageEstimateError;
  ApkStorageRequirement? _lastStorageEstimate;
  String? _lastStorageEstimatePath;
  int _storageEstimateGeneration = 0;
  ExportPhase _exportPhase = ExportPhase.creatingRton;

  bool get _isResultBusy => _isManagingSigning || _apkInstaller.isBusy;

  @override
  void initState() {
    super.initState();
    _engine = widget.engine ?? createExportEngine();
    _apkInstaller = ApkInstallCoordinator(
      service: widget.apkInstallService ?? const ApkInstallService(),
      onError: _showApkInstallError,
      onStateChanged: () {
        if (mounted) setState(() {});
      },
    );
    _currentStep = widget.initialStepForTesting ?? ExportStep.disclaimer;
    _initRootPath();
  }

  @override
  void dispose() {
    _apkInstaller.dispose();
    _engine.dispose();
    super.dispose();
  }

  String _operationError(AppLocalizations l10n, Object error) {
    if (error is ApkStorageException) {
      return apkStorageDetails(
        _text,
        ApkStorageRequirement(
          location: error.location,
          requiredBytes: error.requiredBytes,
          availableBytes: error.availableBytes,
        ),
        failure: true,
      );
    }
    if (error is ApkStorageAccessException) {
      final message = _text.exportApkStorageAccess(
        apkStorageLocation(_text, error.location),
      );
      final diagnostics = [
        if (error.reason?.trim().isNotEmpty ?? false) error.reason!.trim(),
        if (error.osErrorCode != null) 'OS ${error.osErrorCode}',
      ].join(' · ');
      return diagnostics.isEmpty
          ? message
          : '$message\n\n${_text.exportApkStorageSystemInfo(diagnostics)}';
    }
    if (error is! ApkExportException) return _text.exportApkOperationFailed;
    return switch (error.code) {
      'unsupportedApk' => _text.exportApkErrorUnsupported,
      'invalidApk' => _text.exportApkErrorInvalid,
      'missingLevelSlot' => _text.exportApkErrorMissingSlot(error.detail ?? ''),
      'storage' => _text.exportApkErrorStorage,
      'storageAccess' => _text.exportApkStorageAccess(
        apkStorageLocation(_text, error.detail ?? ''),
      ),
      'signing' => _text.exportApkErrorSigning,
      'invalidSigningBackup' => _text.exportApkErrorSigningBackup,
      'unsupportedBrowser' => _text.exportApkErrorBrowser,
      'workerVersion' => _text.exportApkErrorWorkerVersion,
      'outputExists' => _text.exportApkErrorOutputExists,
      'invalidOutputName' => _text.exportApkErrorInvalidOutputName,
      'installedAppsUnavailable' => _text.exportApkInstalledGamesUnavailable,
      'installedAppUnavailable' => _text.exportApkInstalledGameUnavailable,
      'installedAppUnreadable' => _text.exportApkInstalledGameUnreadable,
      'installedAppSplit' => _text.exportApkInstalledGameSplit,
      _ => _text.exportApkOperationFailed,
    };
  }

  Future<void> _showOperationError(
    AppLocalizations l10n,
    Object error, {
    String? fallback,
    bool buildFailure = false,
    ApkFailureDiagnostics? diagnosticFallback,
  }) async {
    final storageFailure = error is ApkStorageException;
    final accessFailure =
        error is ApkStorageAccessException ||
        (error is ApkExportException && error.code == 'storageAccess');
    final message =
        error is ApkExportException &&
            error.code == 'operationFailed' &&
            fallback != null
        ? fallback
        : error is ApkStorageException ||
              error is ApkStorageAccessException ||
              error is ApkExportException
        ? _operationError(l10n, error)
        : fallback ?? _operationError(l10n, error);
    {
      final diagnostics =
          apkDiagnosticForError(error, stage: diagnosticFallback?.stage)
              .merge(switch (error) {
                ApkStorageException() => ApkFailureDiagnostics(
                  location: error.location,
                  requiredBytes: error.requiredBytes,
                  availableBytes: error.availableBytes,
                ),
                ApkStorageAccessException() => ApkFailureDiagnostics(
                  location: error.location,
                  operation: error.operation,
                ),
                _ => const ApkFailureDiagnostics(),
              })
              .merge(diagnosticFallback ?? const ApkFailureDiagnostics());
      final storage =
          storageFailure ||
          accessFailure ||
          (error is ApkExportException && error.code == 'storage');
      final knownShortage =
          storageFailure &&
          diagnostics.requiredBytes != null &&
          diagnostics.availableBytes != null &&
          diagnostics.availableBytes! < diagnostics.requiredBytes!;
      await showDialog<void>(
        context: context,
        builder: (_) => ApkExportErrorDialog(
          host: widget.host,
          title: buildFailure
              ? _text.exportApkFailureTitle
              : storageFailure && knownShortage
              ? _text.exportApkStorageTitle
              : accessFailure
              ? _text.exportApkStorageAccessTitle
              : _text.exportApkActionFailureTitle,
          message: storage
              ? knownShortage
                    ? _text.exportApkStorageShortageBody
                    : buildFailure
                    ? _text.exportApkStorageFailureBody
                    : fallback ?? _text.exportApkErrorStorage
              : message,
          diagnostics: diagnostics,
          filesPreserved: buildFailure,
        ),
      );
      if (mounted && _currentStep == ExportStep.finalCheck) {
        setState(_refreshStorageEstimate);
      }
    }
  }

  void _refreshStorageEstimate() {
    _storageEstimateError = null;
    final archivePath = _selectedArchivePath ?? '';
    final generation = ++_storageEstimateGeneration;
    _storageEstimate = () async {
      try {
        final estimate = await _engine.estimateStorage(
          archivePath: archivePath,
          levelPaths: _selectedLevelPaths.toList(growable: false),
        );
        if (generation == _storageEstimateGeneration && estimate != null) {
          _lastStorageEstimate = estimate;
          _lastStorageEstimatePath = archivePath;
        }
        return estimate;
      } catch (error) {
        if (generation == _storageEstimateGeneration) {
          _storageEstimateError = error;
        }
        return null;
      }
    }();
  }

  Future<void> _initRootPath() async {
    if (!_engine.isPlatformSupported) {
      setState(() => _initializing = false);
      return;
    }
    await WorldRepository.init();
    final prefs = await SharedPreferences.getInstance();
    // APK testing has a separate consent version: the old RSB preference is
    // deliberately ignored so existing users see the new signing/save risks.
    final skipDisclaimer = prefs.getBool(_exportDisclaimerSkipKey) ?? false;
    if (!mounted) return;
    setState(() {
      _rootPath = kIsWeb ? 'web://' : prefs.getString('folder_path');
      _doNotShowDisclaimerAgain = skipDisclaimer;
      _skipDisclaimer = skipDisclaimer;
      if (skipDisclaimer && widget.initialStepForTesting == null) {
        _currentStep = ExportStep.selectingArchive;
      }
      _initializing = false;
      if (_currentStep == ExportStep.finalCheck) _refreshStorageEstimate();
    });
  }

  Future<void> _onDisclaimerProceed() async {
    final skipDisclaimer = _doNotShowDisclaimerAgain;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_exportDisclaimerSkipKey, skipDisclaimer);
    if (!mounted) return;
    setState(() {
      _skipDisclaimer = skipDisclaimer;
      _currentStep = ExportStep.selectingArchive;
    });
  }

  Future<void> _pickArchive() async {
    if (_isScanning || _isPickingInstalledArchive) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isScanning = true);
    try {
      final selected = await _engine.pickArchive();
      if (!mounted || selected == null) return;
      _acceptArchive(selected, l10n);
    } catch (e) {
      debugPrint('APK selection failed: $e');
      if (mounted) {
        setState(() => _isScanning = false);
        await _showOperationError(
          l10n,
          e,
          diagnosticFallback: const ApkFailureDiagnostics(
            stage: 'selectingApk',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _pickInstalledArchive() async {
    if (_isScanning ||
        _isPickingInstalledArchive ||
        !_engine.canSelectInstalledGameApk) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isPickingInstalledArchive = true);
    try {
      final packageName = await showDialog<String>(
        context: context,
        builder: (_) => _InstalledGameApkPicker(
          host: widget.host,
          loadGames: _engine.listInstalledGameApks,
        ),
      );
      if (!mounted || packageName == null) return;
      setState(() => _isScanning = true);
      final selected = await _engine.selectInstalledGameApk(packageName);
      if (!mounted || selected == null) return;
      _acceptArchive(selected, l10n);
    } catch (error) {
      debugPrint('Installed APK selection failed: $error');
      if (mounted) {
        setState(() {
          _isScanning = false;
          _isPickingInstalledArchive = false;
        });
        await _showOperationError(
          l10n,
          error,
          fallback: _text.exportApkInstalledGameUnreadable,
          diagnosticFallback: const ApkFailureDiagnostics(
            stage: 'selectingInstalledApk',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _isPickingInstalledArchive = false;
        });
      }
    }
  }

  void _acceptArchive(ExportEntry selected, AppLocalizations l10n) {
    if (!selected.name.toLowerCase().endsWith('.apk')) {
      AppMessage.show(
        context,
        _text.exportApkInvalidSelection,
        icon: Icons.error_outline,
      );
      return;
    }
    setState(() {
      _selectedArchivePath = selected.path;
      _selectedArchiveName = selected.name;
    });
    _switchToLevelSelection();
  }

  Future<void> _runSigningAction({required bool restore}) async {
    if (_isResultBusy ||
        _isExporting ||
        (restore && _currentStep == ExportStep.success)) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (!restore) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(_text.exportApkBackupSigning),
          content: Text(_text.exportApkSigningBackupNotice),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(_text.exportApkBackupSigning),
            ),
          ],
        ),
      );
      if (!mounted || proceed != true) return;
    }
    setState(() => _isManagingSigning = true);
    try {
      if (restore) {
        await _engine.restoreSigningIdentity();
      } else {
        await _engine.backupSigningIdentity();
      }
    } catch (e) {
      debugPrint('Signing identity operation failed: $e');
      if (mounted) {
        setState(() => _isManagingSigning = false);
        await _showOperationError(
          l10n,
          e,
          fallback: _text.exportApkSigningOperationFailed,
          diagnosticFallback: ApkFailureDiagnostics(
            stage: restore ? 'restoringSigning' : 'backingUpSigning',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isManagingSigning = false);
    }
  }

  Future<void> _saveResult() async {
    if (_isResultBusy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isManagingSigning = true);
    try {
      await _engine.saveResult();
    } catch (e) {
      debugPrint('Saving APK failed: $e');
      if (mounted) {
        setState(() => _isManagingSigning = false);
        await _showOperationError(
          l10n,
          e,
          fallback: _text.exportApkSaveFailed,
          diagnosticFallback: const ApkFailureDiagnostics(stage: 'savingApk'),
        );
      }
    } finally {
      if (mounted) setState(() => _isManagingSigning = false);
    }
  }

  void _showApkInstallError(String code) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final message = switch (code) {
      'apkInstallPermissionRequired' ||
      'apkInstallPermissionDenied' => l10n.workspaceApkInstallPermissionDenied,
      'apkInstallSettingsUnavailable' =>
        l10n.workspaceApkInstallSettingsUnavailable,
      'apkInstallerUnavailable' => l10n.workspaceApkInstallerUnavailable,
      'apkInstallFileUnavailable' => l10n.workspaceApkInstallFileUnavailable,
      'apkInstallOutsideWorkspace' => l10n.workspaceApkInstallOutsideWorkspace,
      'apkInstallInvalidFile' => l10n.workspaceApkInstallInvalidFile,
      _ => l10n.workspaceApkInstallFailed,
    };
    AppMessage.show(context, message, icon: Icons.error_outline);
  }

  Future<void> _installResult() async {
    if (_isResultBusy || _isExporting || !_apkInstaller.service.isSupported) {
      return;
    }
    final output = _engine.outputPath;
    final root = _rootPath;
    if (output == null || output.isEmpty) {
      _showApkInstallError('apkInstallFileUnavailable');
      return;
    }
    if (root == null || root.isEmpty || root.startsWith('web://')) {
      _showApkInstallError('apkInstallOutsideWorkspace');
      return;
    }
    await _apkInstaller.install(
      path: output,
      workspaceRoot: root,
      chooseInstaller: false,
      chooserTitle: AppLocalizations.of(context)!.workspaceApkChooseInstaller,
    );
  }

  Future<void> _loadDirectory(String path) async {
    try {
      final filtered = await _engine.listDirectory(
        path,
        archiveStep: _currentStep == ExportStep.selectingArchive,
      );

      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _currentPathItems = filtered;
          if (_pathStack.isEmpty || _pathStack.last.path != path) {
            _pathStack.add((name: _dirDisplayName(path, l10n), path: path));
          }
        });
      }
    } catch (e) {
      debugPrint("Load directory failed: $e");
    }
  }

  /// Breadcrumb label for a directory. The web library root is the virtual
  /// `web://` path, which is meaningless to users — show a localized "Root"
  /// label instead of the raw scheme.
  String _dirDisplayName(String path, AppLocalizations l10n) {
    if (path == _rootPath && path.startsWith('web://')) {
      return _text.rootFolder;
    }
    final base = _exportLeafName(path);
    return base.isEmpty ? _text.rootFolder : base;
  }

  void _navigateBack() {
    if (_pathStack.length > 1) {
      setState(() {
        _pathStack.removeLast();
        _loadDirectory(_pathStack.last.path);
      });
    } else if (_skipDisclaimer) {
      // Disclaimer is bypassed — leave the export screen instead of exposing it.
      Navigator.of(context).pop();
    } else {
      setState(() {
        _pathStack.clear();
        _currentStep = ExportStep.disclaimer;
      });
    }
  }

  void _breadcrumbTap(int index) {
    if (index < _pathStack.length - 1) {
      final target = _pathStack[index];
      setState(() {
        _pathStack.removeRange(index + 1, _pathStack.length);
        _loadDirectory(target.path);
      });
    }
  }

  void _switchToLevelSelection() {
    final root = _rootPath;
    if (root == null || root.isEmpty) {
      AppMessage.show(
        context,
        _text.exportApkLibraryRequired,
        icon: Icons.error_outline,
      );
      return;
    }
    setState(() {
      _currentStep = ExportStep.selectingLevels;
      _pathStack.clear();
    });
    _loadDirectory(root);
  }

  Future<void> _validateAndFinishExport() async {
    final total = _selectedLevelPaths.length;
    int current = 0;
    bool unreadableLevel = false;

    // Use a ValueNotifier to update the progress dialog
    final progressNotifier = ValueNotifier<double>(0);

    // Show progress dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(_text.exportPackageProgressTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<double>(
              valueListenable: progressNotifier,
              builder: (context, value, child) =>
                  LabeledProgressBar(value: value),
            ),
          ],
        ),
      ),
    );

    final allIssues = <String, List<ValidationIssue>>{};

    try {
      for (final path in _selectedLevelPaths) {
        current++;
        progressNotifier.value = current / total;

        final lowerPath = path.toLowerCase();
        final isJson =
            lowerPath.endsWith('.json') || lowerPath.endsWith('.hujson');
        final isRton = lowerPath.endsWith('.rton');

        if (!isJson && !isRton) continue;

        try {
          final levelFile = await LevelRepository.loadLevelFromPath(path);
          if (levelFile == null) {
            unreadableLevel = true;
            break;
          }

          if (mounted) {
            final issues = LevelValidator.validate(context, levelFile);
            if (issues.isNotEmpty) {
              allIssues[_exportLeafName(path)] = issues;
            }
          }
        } catch (e) {
          debugPrint("Validation failed for $path: $e");
          unreadableLevel = true;
          break;
        }
      }
    } catch (e) {
      debugPrint("Global validation process failed: $e");
      unreadableLevel = true;
    } finally {
      if (mounted) {
        Navigator.of(context).pop(); // Close progress dialog
      }
    }

    if (!mounted) return;
    if (unreadableLevel) {
      AppMessage.show(
        context,
        _text.exportApkOperationFailed,
        icon: Icons.error_outline,
      );
      return;
    }

    if (allIssues.isNotEmpty) {
      final action = await _showValidationIssuesDialog(allIssues);
      if (action == 'proceed' || action == 'close') {
        setState(() {
          _currentStep = ExportStep.reviewSelection;
        });
      }
      return;
    }

    setState(() {
      _currentStep = ExportStep.reviewSelection;
    });
  }

  void _initializeAssignments() {
    _levelAssignments.clear();
    final worlds = WorldRepository.allWorlds;
    int worldIdx = 0;
    int levelIdx = 1;

    for (final path in _selectedLevelPaths) {
      if (worldIdx >= worlds.length) {
        // Fallback or stop if too many levels selected?
        // Just repeat last world if necessary, user will have to fix duplicates anyway
        final world = worlds.last;
        _levelAssignments[path] = (world: world.codename, level: 1);
        continue;
      }

      final world = worlds[worldIdx];
      _levelAssignments[path] = (world: world.codename, level: levelIdx);

      levelIdx++;
      if (levelIdx > world.levelCount) {
        levelIdx = 1;
        worldIdx++;
      }
    }
  }

  Future<String?> _showValidationIssuesDialog(
    Map<String, List<ValidationIssue>> allIssues,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.conflictTitle_ModuleLogic),
        content: SizedBox(
          width: 600,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    _text.validationReviewRequest,
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
                ...allIssues.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                      ...entry.value.map((issue) {
                        if (issue.isError) {
                          return Card(
                            color: Theme.of(context).colorScheme.errorContainer,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.error,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onErrorContainer,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          issue.title,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onErrorContainer,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    issue.message,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onErrorContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        } else {
                          return EditorWarningBanner(
                            title: issue.title,
                            message: issue.message,
                            margin: const EdgeInsets.only(bottom: 8),
                            children: issue.bulletPoints
                                .map(
                                  (bp) => Text(
                                    '• $bp',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: editorWarningBannerForeground(
                                        Theme.of(context).brightness,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        }
                      }),
                      const Divider(),
                    ],
                  );
                }),
                Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                  child: Text(
                    _text.validationRecommendation,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('reselect'),
            child: Text(_text.reselectFiles),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('close'),
            child: Text(l10n.close),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('proceed'),
            child: Text(
              l10n.proceed,
              style: const TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (_isExporting || _isResultBusy || _isScanning) return false;
    if (_currentStep == ExportStep.disclaimer) {
      return true;
    }

    if (_currentStep == ExportStep.selectingArchive &&
        _selectedArchivePath != null) {
      setState(() => _selectedArchivePath = null);
      return false;
    }

    if (_currentStep == ExportStep.selectingLevels &&
        _selectedLevelPaths.isNotEmpty) {
      setState(() => _selectedLevelPaths.clear());
      return false;
    }

    if (_currentStep == ExportStep.reviewSelection) {
      setState(() {
        _currentStep = ExportStep.selectingLevels;
      });
      return false;
    }

    if (_currentStep == ExportStep.proposingAssignments) {
      setState(() {
        _currentStep = ExportStep.reviewSelection;
        _levelAssignments.clear();
      });
      return false;
    }

    if (_currentStep == ExportStep.finalCheck) {
      setState(() {
        _currentStep = ExportStep.proposingAssignments;
      });
      return false;
    }

    // If we are in selecting step, back button should navigate folders
    if (_currentStep == ExportStep.selectingArchive ||
        _currentStep == ExportStep.selectingLevels) {
      if (_pathStack.length > 1) {
        _navigateBack();
        return false;
      } else if (_currentStep == ExportStep.selectingLevels) {
        // From root of level selection, go back to archive selection
        setState(() {
          _currentStep = ExportStep.selectingArchive;
          _selectedArchivePath = null;
          _selectedArchiveName = null;
          _pathStack.clear();
        });
        return false;
      } else if (_skipDisclaimer) {
        // Disclaimer is bypassed — allow the export screen to close.
        return true;
      } else {
        // From root of archive selection, go back to disclaimer
        _navigateBack();
        return false;
      }
    }

    return true;
  }

  Future<void> _handleClose() async {
    if (_isExporting || _isResultBusy || _isScanning) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_text.cancelExportTitle),
        content: Text(_text.cancelExportMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.confirm,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _showPatchedGameDownloadDialog(
    BuildContext dialogContext,
  ) async {
    final links = await AppLinks.load();
    if (!dialogContext.mounted) return;
    await showDialog<void>(
      context: dialogContext,
      builder: (_) => EscapeClosesModal(
        child: PatchedGameDownloadDialog(host: widget.host, links: links),
      ),
    );
  }

  ButtonStyle _disclaimerActionStyle(BuildContext actionContext) {
    final theme = Theme.of(actionContext);
    return TextButton.styleFrom(
      foregroundColor: theme.colorScheme.primary,
      textStyle: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildPatchedGameDownloadButton(
    BuildContext actionContext, {
    required Key key,
  }) => TextButton.icon(
    key: key,
    style: _disclaimerActionStyle(actionContext),
    onPressed: () => _showPatchedGameDownloadDialog(actionContext),
    icon: Icon(
      Icons.download_outlined,
      size: MediaQuery.textScalerOf(actionContext).scale(24),
    ),
    label: Text(_text.exportPatchedGameDownload),
  );

  Future<void> _showDisclaimerDialog() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('exportDisclaimerDialog'),
        title: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: Theme.of(dialogContext).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _text.exportDisclaimerTitle,
                key: const ValueKey('exportDisclaimerDialogTitle'),
                style: Theme.of(
                  dialogContext,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            child: Text(
              _text.exportDisclaimerBody,
              style: Theme.of(
                dialogContext,
              ).textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
          ),
        ),
        actions: [
          _buildPatchedGameDownloadButton(
            dialogContext,
            key: const ValueKey('exportDisclaimerDialogDownloadButton'),
          ),
          TextButton(
            key: const ValueKey('exportDisclaimerDialogConfirmButton'),
            style: _disclaimerActionStyle(dialogContext),
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(MaterialLocalizations.of(dialogContext).okButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final shouldPop = await _onWillPop();
        if (shouldPop && mounted) {
          nav.pop();
        }
      },
      child: Scaffold(
        appBar: _currentStep == ExportStep.success
            ? null
            : AppBar(
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.exportLevels,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (_currentStep != ExportStep.disclaimer) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        key: const ValueKey('exportDisclaimerInfoButton'),
                        visualDensity: VisualDensity.compact,
                        tooltip: _text.exportDisclaimerTitle,
                        onPressed: _showDisclaimerDialog,
                        icon: const Icon(Icons.info_outline),
                      ),
                    ],
                  ],
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _isExporting || _isResultBusy || _isScanning
                      ? null
                      : () async {
                          if (_currentStep == ExportStep.disclaimer) {
                            Navigator.of(context).pop();
                          } else {
                            final nav = Navigator.of(context);
                            final shouldPop = await _onWillPop();
                            if (shouldPop && mounted) {
                              nav.pop();
                            }
                          }
                        },
                ),
                actions: _isExporting || !_engine.isPlatformSupported
                    ? null
                    : [
                        PopupMenuButton<bool>(
                          key: const ValueKey('exportSigningMenu'),
                          enabled: !_isResultBusy,
                          onSelected: (restore) =>
                              _runSigningAction(restore: restore),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: false,
                              child: Text(_text.exportApkBackupSigning),
                            ),
                            if (_currentStep != ExportStep.success)
                              PopupMenuItem(
                                value: true,
                                child: Text(_text.exportApkRestoreSigning),
                              ),
                          ],
                        ),
                        if (_currentStep != ExportStep.disclaimer)
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: _isResultBusy || _isScanning
                                ? null
                                : _handleClose,
                            tooltip: l10n.cancel,
                          ),
                      ],
              ),
        body: _initializing
            ? const Center(child: CircularProgressIndicator())
            : _buildStepContent(l10n, theme),
      ),
    );
  }

  Widget _buildStepContent(AppLocalizations l10n, ThemeData theme) {
    if (!_engine.isPlatformSupported) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              _text.levelTestPackageUnavailable,
              key: const ValueKey('exportApkUnsupported'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    if (_currentStep == ExportStep.selectingArchive) {
      return _buildArchivePicker(l10n, theme);
    }
    if (_isExporting) {
      return _buildExportProgress(l10n, theme);
    }
    if (_currentStep == ExportStep.disclaimer) {
      return _buildDisclaimer(l10n, theme);
    }

    if (_currentStep == ExportStep.reviewSelection) {
      return _buildReviewSelection(l10n, theme);
    }

    if (_currentStep == ExportStep.proposingAssignments) {
      return _buildAssignmentProposal(l10n, theme);
    }

    if (_currentStep == ExportStep.finalCheck) {
      return _buildFinalCheck(l10n, theme);
    }

    if (_currentStep == ExportStep.success) {
      return _buildSuccessStep(theme);
    }

    final String stepTitle = _currentStep == ExportStep.selectingArchive
        ? _text.exportSelectFile
        : _text.exportSelectLevels;

    return Column(
      children: [
        const SizedBox(height: 16),
        Text(
          stepTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        _ExportBreadcrumbBar(
          pathStack: _pathStack,
          onBreadcrumbClick: _breadcrumbTap,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_currentPathItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _text.exportNoFilesFound,
                    textAlign: TextAlign.center,
                  ),
                ),
              if (_pathStack.length > 1)
                _ExportFileItemRow(
                  name: l10n.returnUp,
                  isDir: true,
                  isBack: true,
                  onTap: _navigateBack,
                ),
              ..._currentPathItems.map((item) {
                final isDir = item.isDirectory;
                final fullPath = item.path;
                final fileName = item.name;

                String displayName = fileName;
                String? extension;

                if (!isDir) {
                  if (fileName.toLowerCase().endsWith('.json')) {
                    displayName = fileName.substring(
                      0,
                      fileName.length - '.json'.length,
                    );
                    extension = '.json';
                  } else if (fileName.toLowerCase().endsWith('.rton')) {
                    displayName = fileName.substring(
                      0,
                      fileName.length - '.rton'.length,
                    );
                    extension = '.rton';
                  }
                }

                final bool isSelected =
                    _currentStep == ExportStep.selectingArchive
                    ? _selectedArchivePath == fullPath
                    : _selectedLevelPaths.contains(fullPath);

                return _ExportFileItemRow(
                  name: displayName,
                  isDir: isDir,
                  isSelected: isSelected,
                  extension: extension,
                  onTap: () {
                    if (isDir) {
                      _loadDirectory(fullPath);
                    } else {
                      setState(() {
                        if (_currentStep == ExportStep.selectingArchive) {
                          if (isSelected) {
                            _selectedArchivePath = null;
                          } else {
                            _selectedArchivePath = fullPath;
                          }
                        } else {
                          if (isSelected) {
                            _selectedLevelPaths.remove(fullPath);
                          } else {
                            _selectedLevelPaths.add(fullPath);
                          }
                        }
                      });
                    }
                  },
                );
              }),
            ],
          ),
        ),
        if (_isScanning) ...[
          const SizedBox(height: 16),
          const Center(child: CircularProgressIndicator()),
        ],
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton(
                    key: const ValueKey('exportProceedButton'),
                    onPressed: _isScanning || _selectedLevelPaths.isEmpty
                        ? null
                        : _validateAndFinishExport,
                    child: Text(
                      l10n.proceed,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: _isScanning
                            ? null
                            : ((_currentStep == ExportStep.selectingArchive &&
                                          _selectedArchivePath != null) ||
                                      (_currentStep ==
                                              ExportStep.selectingLevels &&
                                          _selectedLevelPaths.isNotEmpty)
                                  ? Colors.green
                                  : theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildArchivePicker(AppLocalizations l10n, ThemeData theme) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.android, size: 72, color: theme.colorScheme.primary),
              const SizedBox(height: 24),
              Text(
                _text.exportSelectFile,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(_text.exportApkPickerBody, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const ValueKey('exportPickApkButton'),
                onPressed: _isScanning || _isPickingInstalledArchive
                    ? null
                    : _pickArchive,
                icon: _isScanning
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.folder_open),
                label: Text(_text.exportApkChooseFile),
              ),
              if (_engine.canSelectInstalledGameApk) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const ValueKey('exportPickInstalledGameButton'),
                  onPressed: _isScanning || _isPickingInstalledArchive
                      ? null
                      : _pickInstalledArchive,
                  icon: const Icon(Icons.apps),
                  label: Text(_text.exportApkChooseInstalledGame),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportProgress(AppLocalizations l10n, ThemeData theme) {
    final green = theme.brightness == Brightness.dark
        ? pvzGreenLight
        : pvzGreenDark;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _text.exportPackageProgressTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            LabeledProgressBar(value: _exportProgress),
            const SizedBox(height: 16),
            Text(_exportStatus),
            const SizedBox(height: 12),
            Text(
              _text.exportPackageProgressNotice,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
              onPressed: _handleExportCancel,
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }

  /// Cancels an in-flight export after confirmation. Works even while the pack
  /// is running because the heavy pipeline runs off the UI thread (a Web Worker
  /// on web, `compute` isolates on native).
  Future<void> _handleExportCancel() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_text.cancelExportTitle),
        content: Text(_text.cancelExportMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.back),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.confirm,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _engine.cancelExport();
    }
  }

  Widget _buildReviewSelection(AppLocalizations l10n, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    children: [
                      Text(
                        _text.exportAssignmentProposalTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        _text.exportAssignmentProposalBody,
                        textAlign: TextAlign.left,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.6,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      ..._selectedLevelPaths.map(
                        (path) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(
                              Icons.description,
                              color: Colors.blue,
                            ),
                            title: Text(_exportLeafName(path)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 16, bottom: 16),
              child: TextButton(
                onPressed: () {
                  _initializeAssignments();
                  setState(() {
                    _currentStep = ExportStep.proposingAssignments;
                  });
                },
                child: Text(
                  _text.exportBegin,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentProposal(AppLocalizations l10n, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    children: [
                      Text(
                        _text.exportAssignmentProposalTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Text(
                          _text.exportDifficultyReplacementNotice,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ..._selectedLevelPaths.map((path) {
                        final assignment = _levelAssignments[path];
                        return _WorldDistributionRow(
                          host: widget.host,
                          fileName: _exportLeafName(path),
                          assignment: assignment,
                          onCheckDuplicate: (newAssignment) {
                            return _levelAssignments.values.any(
                              (a) =>
                                  a.world == newAssignment.world &&
                                  a.level == newAssignment.level,
                            );
                          },
                          onChanged: (newAssignment) {
                            setState(() {
                              if (newAssignment == null) {
                                _levelAssignments.remove(path);
                              } else {
                                _levelAssignments[path] = newAssignment;
                              }
                            });
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 16, bottom: 16),
              child: FilledButton(
                onPressed: _finishAssignments,
                child: Text(
                  _text.exportFinish,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finishAssignments() async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // 1. Check if all levels have assignments
    if (_levelAssignments.length < _selectedLevelPaths.length) {
      AppMessage.show(context, _text.exportAssignmentIncomplete);
      return;
    }

    // 3. Confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_text.exportConfirmationTitle),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_text.exportConfirmationBody),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: _selectedLevelPaths.map((path) {
                      final assignment = _levelAssignments[path]!;
                      final worldInfo = WorldRepository.findByCodename(
                        assignment.world,
                      );
                      final destination =
                          '→ ${worldInfo?.nameGetter(l10n) ?? assignment.world} ${_text.exportLevelShort(assignment.level)}';
                      Widget buildWorldIcon() => ClipOval(
                        child: AssetImageWidget(
                          assetPath: worldInfo!.getIconPath(),
                          width: 24,
                          height: 24,
                        ),
                      );

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth < 420) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (worldInfo != null) ...[
                                        buildWorldIcon(),
                                        const SizedBox(width: 8),
                                      ],
                                      Expanded(
                                        child: Text(
                                          _exportLeafName(path),
                                          style: const TextStyle(fontSize: 13),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: worldInfo == null ? 0 : 32,
                                    ),
                                    child: Text(
                                      destination,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ],
                              );
                            }

                            return Row(
                              children: [
                                if (worldInfo != null) ...[
                                  buildWorldIcon(),
                                  const SizedBox(width: 8),
                                ],
                                Expanded(
                                  child: Text(
                                    _exportLeafName(path),
                                    style: const TextStyle(fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    destination,
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.back),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(_text.exportProceed),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _currentStep = ExportStep.finalCheck;
        _refreshStorageEstimate();
      });
    }
  }

  /// The archive path shown to the user: relative to the library root and with
  /// the web `web://` scheme stripped. Falls back to the leaf file name.
  String _relativeArchiveDisplayPath() {
    final full = _selectedArchiveName ?? _selectedArchivePath;
    if (full == null || full.isEmpty) return '';
    var rel = full;
    final root = _rootPath;
    if (root != null && root.isNotEmpty && rel.startsWith(root)) {
      rel = rel.substring(root.length);
    }
    const webPrefix = 'web://';
    if (rel.startsWith(webPrefix)) rel = rel.substring(webPrefix.length);
    while (rel.startsWith('/') || rel.startsWith('\\')) {
      rel = rel.substring(1);
    }
    return rel.isEmpty ? _exportLeafName(full) : rel;
  }

  Widget _buildFinalCheck(AppLocalizations l10n, ThemeData theme) {
    final String archiveName = _selectedArchivePath != null
        ? (_selectedArchiveName ?? _exportLeafName(_selectedArchivePath!))
        : '';
    final String relativeArchivePath = _relativeArchiveDisplayPath();

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        return Padding(
          padding: EdgeInsets.all(compact ? 16 : 24),
          child: Column(
            children: [
              Text(
                _text.exportFinalCheckTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _text.exportFinalCheckBody,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              if (_selectedArchivePath != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.inventory_2_outlined, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _text.exportTargetArchive(archiveName),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            if (relativeArchivePath.isNotEmpty &&
                                relativeArchivePath != archiveName)
                              Text(
                                relativeArchivePath,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: _selectedLevelPaths.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_engine.supportsDirectFileOutput)
                            _buildOutputModeSelector(),
                          _buildStorageEstimate(l10n),
                        ],
                      );
                    }
                    final levelIndex = index - 1;
                    final path = _selectedLevelPaths.elementAt(levelIndex);
                    final assignment = _levelAssignments[path]!;
                    final worldInfo = WorldRepository.findByCodename(
                      assignment.world,
                    );
                    final exportedName =
                        '${assignment.world}${assignment.level}.rton';

                    final worldIcon = worldInfo != null
                        ? ClipOval(
                            child: AssetImageWidget(
                              assetPath: worldInfo.getIconPath(),
                              width: 40,
                              height: 40,
                            ),
                          )
                        : const Icon(Icons.help_outline);
                    final sourceAndTarget = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _exportLeafName(path),
                          maxLines: compact ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '→ $exportedName',
                          maxLines: compact ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                    final assignmentLabel = Text(
                      '${worldInfo?.nameGetter(l10n) ?? assignment.world} ${_text.exportLevelShort(assignment.level)}',
                      style: theme.textTheme.bodySmall,
                      softWrap: true,
                    );

                    return Card(
                      key: ValueKey('exportFinalCheckLevelCard-$levelIndex'),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (levelIndex == 0)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                              child: Text(
                                _text.exportAssignmentProposalTitle,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (compact)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      worldIcon,
                                      const SizedBox(width: 12),
                                      Expanded(child: sourceAndTarget),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 52),
                                    child: assignmentLabel,
                                  ),
                                ],
                              ),
                            )
                          else
                            ListTile(
                              leading: worldIcon,
                              title: sourceAndTarget,
                              trailing: assignmentLabel,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.bottomRight,
                child: SizedBox(
                  width: compact ? double.infinity : null,
                  child: FilledButton.icon(
                    key: const ValueKey('exportStartButton'),
                    onPressed: _isExporting ? null : _performExport,
                    icon: _isExporting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.file_upload),
                    label: Text(_text.exportStart),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStorageEstimate(AppLocalizations l10n) {
    return FutureBuilder<ApkStorageRequirement?>(
      future: _storageEstimate,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_text.exportApkStorageEstimateLoading),
          );
        }
        if (snapshot.hasData) {
          return ApkStorageSummary(host: widget.host, space: snapshot.data!);
        }
        final error = _storageEstimateError;
        final message =
            error != null &&
                (error is ApkStorageAccessException ||
                    error is ApkStorageException)
            ? _operationError(l10n, error)
            : _text.exportApkStorageEstimateUnavailable;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, key: const ValueKey('exportApkStorageUnknown')),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOutputModeSelector() {
    return Card(
      key: const ValueKey('exportOutputModeSelector'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _text.exportApkOutputModeTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            RadioGroup<ApkOutputMode>(
              groupValue: _engine.outputMode,
              onChanged: (mode) {
                if (_isExporting) return;
                if (mode == null) return;
                setState(() {
                  _engine.outputMode = mode;
                  _lastStorageEstimate = null;
                  _lastStorageEstimatePath = null;
                  _refreshStorageEstimate();
                });
              },
              child: Column(
                children: [
                  RadioListTile<ApkOutputMode>(
                    key: const ValueKey('exportOutputBrowserStorage'),
                    value: ApkOutputMode.browserStorage,
                    contentPadding: EdgeInsets.zero,
                    title: Text(_text.exportApkOutputBrowser),
                  ),
                  RadioListTile<ApkOutputMode>(
                    key: const ValueKey('exportOutputLocalFile'),
                    value: ApkOutputMode.localFile,
                    contentPadding: EdgeInsets.zero,
                    title: Text(_text.exportApkOutputLocal),
                  ),
                ],
              ),
            ),
            if (_engine.outputMode == ApkOutputMode.localFile) ...[
              const SizedBox(height: 8),
              Text(_text.exportApkOutputLocalNotice),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessStep(ThemeData theme) {
    final output = _engine.outputPath ?? '';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 80,
              ),
              const SizedBox(height: 24),
              Text(
                _text.exportSuccessTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (!_engine.bindingPatchApplied) ...[
                Semantics(
                  liveRegion: true,
                  child: Container(
                    key: const ValueKey('exportBindingPatchWarning'),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _text.exportApkBindingNotAppliedWarning,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onTertiaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                _engine.resultSavedLocally
                    ? _text.exportApkLocalSuccessMessage(
                        output,
                        bindingPatchApplied: _engine.bindingPatchApplied,
                      )
                    : _text.exportSuccessMessage(
                        output,
                        bindingPatchApplied: _engine.bindingPatchApplied,
                      ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              if (kIsWeb && !_engine.resultSavedLocally) ...[
                const SizedBox(height: 12),
                Text(
                  _text.exportApkWebDownloadNotice,
                  key: const ValueKey('exportWebDownloadNotice'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  if (_apkInstaller.service.isSupported)
                    FilledButton.icon(
                      key: const ValueKey('exportInstallApkButton'),
                      onPressed: _isResultBusy ? null : _installResult,
                      icon: const Icon(Icons.install_mobile),
                      label: Text(_text.exportApkInstallResult),
                    )
                  else if (kIsWeb && !_engine.resultSavedLocally)
                    FilledButton.icon(
                      key: const ValueKey('exportSaveApkButton'),
                      onPressed: _isResultBusy ? null : _saveResult,
                      icon: const Icon(Icons.download),
                      label: Text(_text.exportApkSaveResult),
                    ),
                  OutlinedButton.icon(
                    key: const ValueKey('exportBackupSigningButton'),
                    onPressed: _isResultBusy
                        ? null
                        : () => _runSigningAction(restore: false),
                    icon: const Icon(Icons.key),
                    label: Text(_text.exportApkBackupSigning),
                  ),
                  TextButton(
                    key: const ValueKey('exportExitScreenButton'),
                    onPressed: _isResultBusy
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(_text.exportExitScreen),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _phaseStatus(AppLocalizations l10n, ExportPhase phase) {
    switch (phase) {
      case ExportPhase.inspectingApk:
        return _text.exportApkStatusInspecting;
      case ExportPhase.preparingSigning:
        return _text.exportApkStatusPreparingSigning;
      case ExportPhase.writingApk:
        return _text.exportApkStatusWriting;
      case ExportPhase.signing:
        return _text.exportApkStatusSigning;
      case ExportPhase.verifyingApk:
        return _text.exportApkStatusVerifying;
      case ExportPhase.creatingRton:
        return _text.exportStatusCreatingRton;
      case ExportPhase.unpackingRsb:
        return _text.exportStatusUnpackingRsb;
      case ExportPhase.unpackingRsg:
        return _text.exportStatusUnpackingRsg;
      case ExportPhase.injecting:
        return _text.exportStatusInjecting;
      case ExportPhase.repackingRsg:
        return _text.exportStatusRepackingRsg;
      case ExportPhase.repackingRsb:
        return _text.exportStatusRepackingRsb;
      case ExportPhase.finalizing:
        return _text.exportStatusFinalizing;
    }
  }

  Future<void> _performExport() async {
    if (_selectedArchivePath == null) return;
    final l10n = AppLocalizations.of(context)!;

    // Clear stale cancellation state before anything starts: a Cancel tap
    // during the encoding stage below must not be lost (or, worse, dropped
    // by the engine when the pipeline itself begins).
    _engine.resetExportState();

    setState(() {
      _isExporting = true;
      _exportProgress = 0;
      _exportStatus = _text.exportPackageProgressTitle;
      _exportPhase = ExportPhase.creatingRton;
    });

    final String archivePath = _selectedArchivePath!;

    try {
      // Browser destination selection requires the original button click's
      // activation, so it precedes every asynchronous encoding/read operation.
      if (!await _engine.prepareExportOutput()) {
        if (mounted) setState(() => _isExporting = false);
        return;
      }
      if (!mounted) return;
      if (_engine.isCancelledByUser) throw const ExportCancelledException();
      // 1. Encode the selected levels as encrypted RTON. The heavy Rijndael
      // pass runs in a background isolate per level, so the editor stays
      // responsive and the Cancel button keeps working.
      setState(() {
        _exportProgress = 0.02;
        _exportStatus = _text.exportStatusCreatingRton;
      });

      final Map<String, Uint8List> rtonLevels = {};
      final assignmentCount = _levelAssignments.length;
      var encodedCount = 0;

      for (final entry in _levelAssignments.entries) {
        if (_engine.isCancelledByUser) {
          throw const ExportCancelledException();
        }
        final srcPath = entry.key;
        final assignment = entry.value;
        final exportedName = '${assignment.world}${assignment.level}.rton';

        final levelBytes = await LevelRepository.readLibraryFileBytes(srcPath);
        if (levelBytes == null) {
          throw ApkStorageAccessException(
            location: srcPath,
            operation: 'readLevel',
            reason: 'Selected level file could not be read',
          );
        }

        final rtonBytes = await compute(encodeApkTestLevel, (
          srcPath,
          levelBytes,
        ));
        rtonLevels[exportedName] = rtonBytes;

        encodedCount++;
        if (mounted) {
          setState(() {
            _exportProgress =
                0.02 + 0.13 * encodedCount / math.max(1, assignmentCount);
            _exportStatus = _text.exportStatusCreatingRton;
          });
        }
      }

      if (_engine.isCancelledByUser) throw const ExportCancelledException();
      // 2. Build and sign a separate APK through the platform backend.
      await _engine.performExport(
        archivePath: archivePath,
        rtonLevels: rtonLevels,
        onProgress: (progress, phase) {
          if (!mounted) return;
          setState(() {
            _exportProgress = 0.15 + 0.85 * progress;
            _exportStatus = _phaseStatus(l10n, phase);
            _exportPhase = phase;
          });
        },
      );

      if (mounted) {
        setState(() {
          _exportProgress = 1.0;
          _isExporting = false;
          _currentStep = ExportStep.success;
        });
      }
    } on ExportCancelledException {
      if (mounted) {
        setState(() {
          _isExporting = false;
          _currentStep = ExportStep.finalCheck;
          _refreshStorageEstimate();
        });
        AppMessage.show(
          context,
          _text.exportCancelled,
          icon: Icons.info_outline,
        );
      }
    } catch (e) {
      debugPrint("Export failed: $e");
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
        // Keep the pre-build reading distinct from the engine's current
        // reading; refreshing here would overwrite the last known capacity.
        final previous = _lastStorageEstimatePath == archivePath
            ? _lastStorageEstimate
            : null;
        await _showOperationError(
          l10n,
          e,
          buildFailure: true,
          diagnosticFallback: ApkFailureDiagnostics(
            stage: _exportPhase.name,
            location: previous?.location,
            requiredBytes: previous?.requiredBytes,
            previousAvailableBytes: previous?.availableBytes,
            previousBrowserRemainingQuotaBytes:
                previous?.browserRemainingQuotaBytes,
            likelyStaticQuota: previous?.likelyStaticQuota,
            outputMode: kIsWeb || _engine.supportsDirectFileOutput
                ? _engine.outputMode.name
                : null,
          ),
        );
      }
    }
  }

  Widget _buildDisclaimer(AppLocalizations l10n, ThemeData theme) {
    final content = Column(
      children: [
        Text(
          _text.exportDisclaimerTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          _text.exportDisclaimerBody,
          textAlign: TextAlign.left,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.6,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerLeft,
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _doNotShowDisclaimerAgain,
            onChanged: _isScanning
                ? null
                : (value) {
                    setState(() => _doNotShowDisclaimerAgain = value ?? false);
                  },
            title: Text(_text.exportDisclaimerDoNotShowAgain),
          ),
        ),
      ],
    );

    final proceedButton = TextButton(
      key: const ValueKey('exportDisclaimerProceedButton'),
      style: _disclaimerActionStyle(context),
      onPressed: _onDisclaimerProceed,
      child: Text(l10n.proceed),
    );

    final actions = Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildPatchedGameDownloadButton(
          context,
          key: const ValueKey('exportDisclaimerDownloadButton'),
        ),
        proceedButton,
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final tight = constraints.maxHeight < 220;
        if (tight) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  children: [
                    content,
                    const SizedBox(height: 16),
                    Align(alignment: Alignment.centerRight, child: actions),
                  ],
                ),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1000),
                      child: content,
                    ),
                  ),
                ),
              ),
              Align(alignment: Alignment.centerRight, child: actions),
            ],
          ),
        );
      },
    );
  }
}

class _InstalledGameApkPicker extends StatefulWidget {
  const _InstalledGameApkPicker({required this.host, required this.loadGames});

  final CPluginHost host;
  final Future<List<InstalledGameApk>> Function() loadGames;

  @override
  State<_InstalledGameApkPicker> createState() =>
      _InstalledGameApkPickerState();
}

class _InstalledGameApkPickerState extends State<_InstalledGameApkPicker> {
  LevelTestLocalizations get _text =>
      LevelTestLocalizations(widget.host, context);

  List<InstalledGameApk> _games = const [];
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final games = await widget.loadGames();
      if (!mounted) return;
      setState(() => _games = games);
    } catch (error) {
      debugPrint('Installed game list failed: $error');
      if (!mounted) return;
      setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildGames(AppLocalizations l10n) {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              _text.exportApkInstalledGamesLoading,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    if (_loadFailed || _games.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Text(
            _loadFailed
                ? _text.exportApkInstalledGamesUnavailable
                : _text.exportApkInstalledGamesEmpty,
            key: const ValueKey('exportInstalledGamesStatus'),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.separated(
      itemCount: _games.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final game = _games[index];
        final version = game.versionName.isEmpty
            ? '${game.versionCode}'
            : game.versionName;
        return ListTile(
          key: ValueKey('exportInstalledGame:${game.packageName}'),
          enabled: !game.isSplit,
          leading: SizedBox(
            width: 40,
            height: 40,
            child: game.iconPng == null
                ? const Icon(Icons.android)
                : Image.memory(
                    game.iconPng!,
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                    cacheWidth: 128,
                    cacheHeight: 128,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const Icon(Icons.android),
                  ),
          ),
          title: Text(game.label),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_text.exportApkInstalledGameVersion(version)),
              Text(game.packageName),
              if (game.isSplit) Text(_text.exportApkInstalledGameSplit),
            ],
          ),
          trailing: game.isSplit ? null : const Icon(Icons.chevron_right),
          onTap: game.isSplit
              ? null
              : () => Navigator.of(context).pop(game.packageName),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      key: const ValueKey('exportInstalledGamesDialog'),
      title: Text(_text.exportApkInstalledGamesTitle),
      content: SizedBox(
        width: 560,
        height: math.min(MediaQuery.sizeOf(context).height * 0.55, 440.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_text.exportApkInstalledGamesNotice),
            const SizedBox(height: 16),
            Expanded(child: _buildGames(l10n)),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          key: const ValueKey('exportInstalledGamesRefreshButton'),
          onPressed: _loading ? null : _refresh,
          icon: const Icon(Icons.refresh),
          label: Text(l10n.refresh),
        ),
        TextButton(
          key: const ValueKey('exportInstalledGamesCancelButton'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

class _WorldDistributionRow extends StatefulWidget {
  const _WorldDistributionRow({
    required this.host,
    required this.fileName,
    required this.assignment,
    required this.onChanged,
    required this.onCheckDuplicate,
  });

  final CPluginHost host;
  final String fileName;
  final ({String world, int level})? assignment;
  final ValueChanged<({String world, int level})?> onChanged;
  final bool Function(({String world, int level}) assignment) onCheckDuplicate;

  @override
  State<_WorldDistributionRow> createState() => _WorldDistributionRowState();
}

class _WorldDistributionRowState extends State<_WorldDistributionRow> {
  LevelTestLocalizations get _text =>
      LevelTestLocalizations(widget.host, context);

  late TextEditingController _levelController;

  @override
  void initState() {
    super.initState();
    _levelController = TextEditingController(
      text: widget.assignment?.level.toString() ?? '1',
    );
  }

  @override
  void didUpdateWidget(_WorldDistributionRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.assignment?.level != oldWidget.assignment?.level) {
      final newText = widget.assignment?.level.toString() ?? '1';
      if (_levelController.text != newText) {
        _levelController.text = newText;
      }
    }
  }

  @override
  void dispose() {
    _levelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final worlds = WorldRepository.allWorlds;
    final currentWorld = worlds
        .where((w) => w.codename == widget.assignment?.world)
        .firstOrNull;

    final worldIcon = KeyedSubtree(
      key: const ValueKey('exportWorldIcon'),
      child: ClipOval(
        child: Container(
          width: 48,
          height: 48,
          color: theme.colorScheme.surfaceContainerHighest,
          child: currentWorld != null
              ? AssetImageWidget(
                  assetPath: currentWorld.getIconPath(),
                  width: 48,
                  height: 48,
                )
              : const Icon(Icons.help_outline),
        ),
      ),
    );
    Widget buildWorldField(InputDecoration decoration) =>
        DropdownButtonFormField<String>(
          isExpanded: true,
          decoration: decoration,
          initialValue: widget.assignment?.world,
          items: worlds.map((w) {
            return DropdownMenuItem(
              value: w.codename,
              child: Text(w.nameGetter(l10n), overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              final newAssignment = (
                world: val,
                level: widget.assignment?.level ?? 1,
              );
              if (widget.onCheckDuplicate(newAssignment)) {
                AppMessage.show(
                  context,
                  _text.exportDuplicateAssignment(
                    WorldRepository.findByCodename(val)?.nameGetter(l10n) ??
                        val,
                    newAssignment.level,
                  ),
                );
              } else {
                widget.onChanged(newAssignment);
              }
            }
          },
        );
    final worldDecoration = editorInputDecoration(context).copyWith(
      labelText: _text.exportWorld,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
    final narrowWorldDecoration = editorInputDecoration(context).copyWith(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
    void handleLevelChanged(String val) {
      final num = int.tryParse(val) ?? 1;
      if (currentWorld == null) return;

      final clamped = num.clamp(1, currentWorld.levelCount);
      final newAssignment = (
        world: widget.assignment?.world ?? worlds.first.codename,
        level: clamped,
      );

      if (widget.onCheckDuplicate(newAssignment)) {
        AppMessage.show(
          context,
          _text.exportDuplicateAssignment(
            currentWorld.nameGetter(l10n),
            clamped,
          ),
        );
        _levelController.text = widget.assignment?.level.toString() ?? '1';
      } else {
        widget.onChanged(newAssignment);
      }
    }

    Widget buildLevelTextField(InputDecoration decoration) => TextFormField(
      controller: _levelController,
      decoration: decoration,
      keyboardType: TextInputType.number,
      onChanged: handleLevelChanged,
    );

    final levelDecoration = editorInputDecoration(context).copyWith(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
    final levelField = EditorResponsiveInputField(
      label: _text.exportLevelNumber,
      decoration: levelDecoration,
      builder: (context, decoration) => buildLevelTextField(decoration),
    );
    final levelStepper = Theme(
      data: theme.copyWith(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_drop_up),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 24),
            onPressed: () {
              if (currentWorld != null) {
                final currentLevel = widget.assignment?.level ?? 1;
                if (currentLevel < currentWorld.levelCount) {
                  final newAssignment = (
                    world: widget.assignment!.world,
                    level: currentLevel + 1,
                  );
                  if (widget.onCheckDuplicate(newAssignment)) {
                    AppMessage.show(
                      context,
                      _text.exportDuplicateAssignment(
                        currentWorld.nameGetter(l10n),
                        newAssignment.level,
                      ),
                    );
                  } else {
                    widget.onChanged(newAssignment);
                  }
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.arrow_drop_down),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 24),
            onPressed: () {
              if (currentWorld != null) {
                final currentLevel = widget.assignment?.level ?? 1;
                if (currentLevel > 1) {
                  final newAssignment = (
                    world: widget.assignment!.world,
                    level: currentLevel - 1,
                  );
                  if (widget.onCheckDuplicate(newAssignment)) {
                    AppMessage.show(
                      context,
                      _text.exportDuplicateAssignment(
                        currentWorld.nameGetter(l10n),
                        newAssignment.level,
                      ),
                    );
                  } else {
                    widget.onChanged(newAssignment);
                  }
                }
              }
            },
          ),
        ],
      ),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.fileName,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 520) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(child: worldIcon),
                      const SizedBox(height: 12),
                      Text(
                        _text.exportWorld,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      KeyedSubtree(
                        key: const ValueKey('exportWorldField'),
                        child: buildWorldField(narrowWorldDecoration),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _text.exportLevelNumber,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: SizedBox(
                              key: const ValueKey('exportLevelNumberField'),
                              height: 56,
                              child: buildLevelTextField(levelDecoration),
                            ),
                          ),
                          const SizedBox(width: 4),
                          SizedBox(
                            key: const ValueKey('exportLevelStepper'),
                            height: 56,
                            child: levelStepper,
                          ),
                        ],
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    worldIcon,
                    const SizedBox(width: 12),
                    Expanded(
                      child: KeyedSubtree(
                        key: const ValueKey('exportWorldField'),
                        child: buildWorldField(worldDecoration),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      key: const ValueKey('exportLevelNumberField'),
                      width: 160,
                      child: levelField,
                    ),
                    const SizedBox(width: 4),
                    levelStepper,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ExportBreadcrumbBar extends StatelessWidget {
  const _ExportBreadcrumbBar({
    required this.pathStack,
    required this.onBreadcrumbClick,
  });

  final List<({String name, String path})> pathStack;
  final void Function(int index) onBreadcrumbClick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      child: Row(
        children: [
          for (int i = 0; i < pathStack.length; i++) ...[
            InkWell(
              onTap: i < pathStack.length - 1
                  ? () => onBreadcrumbClick(i)
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: i == pathStack.length - 1
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (i == 0) ...[
                      Icon(
                        Icons.folder_open,
                        size: 16,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      pathStack[i].name,
                      style: TextStyle(
                        fontWeight: i == pathStack.length - 1
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < pathStack.length - 1) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_ios,
                size: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
            ],
          ],
        ],
      ),
    );
  }
}

class _ExportFileItemRow extends StatelessWidget {
  const _ExportFileItemRow({
    required this.name,
    required this.isDir,
    required this.onTap,
    this.isBack = false,
    this.isSelected = false,
    this.extension,
  });

  final String name;
  final bool isDir;
  final VoidCallback onTap;
  final bool isBack;
  final bool isSelected;
  final String? extension;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isResourceFile =
        !isDir &&
        (name.toLowerCase().endsWith('.smf') ||
            (extension?.toLowerCase().endsWith('.smf') ?? false));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isSelected ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(color: theme.colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  isBack
                      ? Icons.arrow_back
                      : (isDir
                            ? Icons.folder
                            : (isResourceFile
                                  ? Icons.inventory_2_outlined
                                  : Icons.description)),
                  size: isBack ? 30 : 36,
                  color: isBack
                      ? const Color(0xFFFFC107)
                      : (isDir
                            ? const Color(0xFFFFC107)
                            : (isResourceFile
                                  ? Colors.blueGrey
                                  : theme.colorScheme.primary)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (extension != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        extension!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: theme.colorScheme.primary)
              else if (isDir && !isBack)
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
