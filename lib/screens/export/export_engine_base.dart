import 'dart:typed_data';

import '../apk_export/apk_diagnostics.dart';
import '../apk_export/apk_storage.dart';
export '../apk_export/apk_diagnostics.dart';
export '../apk_export/apk_storage.dart';

/// A filesystem entry surfaced by an [ExportEngine], independent of the
/// underlying platform (`dart:io` on native, OPFS on web).
class ExportEntry {
  const ExportEntry({
    required this.name,
    required this.path,
    required this.isDirectory,
  });

  final String name;
  final String path;
  final bool isDirectory;
}

/// Public package metadata only; installed game data is never accessed.
class InstalledGameApk {
  const InstalledGameApk({
    required this.label,
    required this.packageName,
    required this.versionName,
    required this.versionCode,
    required this.isSplit,
    this.iconPng,
  });

  final String label;
  final String packageName;
  final String versionName;
  final int versionCode;
  final bool isSplit;
  final Uint8List? iconPng;
}

/// Thrown by [ExportEngine.performExport] when the user cancels the run via
/// [ExportEngine.cancelExport]. The UI treats this as a cancellation rather than
/// an error.
class ExportCancelledException implements Exception {
  const ExportCancelledException();

  @override
  String toString() => 'ExportCancelledException';
}

/// Progress phases reported during an export run, mapped to localized strings
/// by the UI.
enum ExportPhase {
  creatingRton,
  unpackingRsb,
  unpackingRsg,
  injecting,
  repackingRsg,
  repackingRsb,
  finalizing,
  inspectingApk,
  preparingSigning,
  writingApk,
  signing,
  verifyingApk,
}

enum ApkOutputMode { browserStorage, localFile }

/// Platform-specific backend for local APK selection, level browsing, and
/// building a separately signed Android level-testing APK.
abstract class ExportEngine {
  /// Whether APK creation is available on this device (IPA is unsupported).
  bool get isPlatformSupported => true;

  bool get supportsDirectFileOutput => false;
  ApkOutputMode get outputMode => ApkOutputMode.browserStorage;
  set outputMode(ApkOutputMode value) {}

  /// Invoked directly by the Generate button, before asynchronous encoding.
  /// A browser picker requires this user activation. False means cancelled.
  Future<bool> prepareExportOutput() async => true;

  /// True only when the completed Web result was committed to a local file.
  bool get resultSavedLocally => false;

  /// Selects an APK without importing it into the level library.
  Future<ExportEntry?> pickArchive() async => null;

  /// Android can use the public APK of an installed Chinese PvZ2 game.
  bool get canSelectInstalledGameApk => false;

  Future<List<InstalledGameApk>> listInstalledGameApks() async => const [];

  /// Re-resolves the package and rejects split or unreadable installations.
  Future<ExportEntry?> selectInstalledGameApk(String packageName) async => null;

  /// Preview required space and browser allowance. Unknown disk capacity stays
  /// unknown; reported browser quota is kept separate from physical free space.
  Future<ApkStorageRequirement?> estimateStorage({
    required String archivePath,
    required List<String> levelPaths,
  }) async => null;

  /// Name/path of the separately generated APK. The source is never replaced.
  String? get outputPath => null;

  /// Whether the completed APK includes the verified native binding patch.
  /// False results retain the game's original library-loading/update flow.
  bool get bindingPatchApplied => true;

  /// Public fingerprint of the locally persisted test-signing certificate.
  String? get signingFingerprint => null;

  /// Saves/downloads/shares the completed APK through a user action.
  Future<void> saveResult() async {}

  /// Explicit user-controlled backup/restore of the local signing identity.
  Future<void> backupSigningIdentity() async {}
  Future<void> restoreSigningIdentity() async {}

  /// Releases active work and temporary input handles when the screen closes.
  void dispose() => cancelExport();

  /// Legacy discovery API; APK selection now uses [pickArchive].
  Future<bool> hasEligibleArchive(String rootPath);

  /// Lists directories plus eligible files under [path]. When [archiveStep] is
  /// true only APK files are returned; otherwise JSON/RTON/HUJSON levels.
  Future<List<ExportEntry>> listDirectory(
    String path, {
    required bool archiveStep,
  });

  /// Returns the parent directory path for [path] in this engine's scheme.
  String parentDirectory(String path);

  /// Builds a new APK from [archivePath] with [rtonLevels] injected.
  /// The source is read-only. [onProgress] is called with a
  /// 0..1 fraction and the current [ExportPhase].
  Future<void> performExport({
    required String archivePath,
    required Map<String, Uint8List> rtonLevels,
    required void Function(double progress, ExportPhase phase) onProgress,
  });

  /// Requests cancellation of an in-flight [performExport]. On success the
  /// pending [performExport] future completes with an [ExportCancelledException]
  /// and the target archive is left untouched. Safe to call when nothing is
  /// running.
  void cancelExport();

  /// Clears any pending cancellation state before a new export run starts.
  ///
  /// The UI calls this at the very beginning of an export (before the level
  /// encoding stage), so a cancellation requested while the pipeline is not
  /// running yet still applies to the run about to start instead of being
  /// silently dropped.
  void resetExportState() {}

  /// True while a cancellation request is pending for this engine. The UI
  /// polls it during stages it runs on its own (e.g. level RTON encoding)
  /// to abort as early as possible.
  bool get isCancelledByUser => false;
}

/// User-facing failure categories; private key data never appears in details.
class ApkExportException implements Exception {
  const ApkExportException(this.code, [this.detail, this.diagnostics]);
  final String code;
  final String? detail;
  final ApkFailureDiagnostics? diagnostics;

  @override
  String toString() =>
      'ApkExportException($code${detail == null ? '' : ': $detail'})';
}

ApkFailureDiagnostics? apkDiagnosticsOf(Object error) => switch (error) {
  ApkExportException() => error.diagnostics,
  ApkStorageException() => error.diagnostics,
  ApkStorageAccessException() => error.diagnostics,
  _ => null,
};

/// Preserve the failure category while adding context from outer layers.
Object withApkDiagnostics(Object error, ApkFailureDiagnostics fallback) {
  final diagnostics = apkDiagnosticsOf(error)?.merge(fallback) ?? fallback;
  return switch (error) {
    ApkExportException() => ApkExportException(
      error.code,
      error.detail,
      diagnostics,
    ),
    ApkStorageException() => ApkStorageException(
      location: error.location,
      requiredBytes: error.requiredBytes,
      availableBytes: error.availableBytes,
      diagnostics: diagnostics,
    ),
    ApkStorageAccessException() => ApkStorageAccessException(
      location: error.location,
      operation: error.operation,
      osErrorCode: error.osErrorCode,
      reason: error.reason,
      diagnostics: diagnostics,
    ),
    _ => ApkExportException('operationFailed', null, diagnostics),
  };
}

/// Read selected exception fields, never arbitrary toString()/source/stack.
/// Signing parser errors deliberately omit messages because they can include
/// private JSON values. Filesystem/DOM adapters may add their safe OS reason.
ApkFailureDiagnostics apkDiagnosticForError(
  Object error, {
  String? stage,
  String? operation,
  String? location,
  int? bytesWritten,
}) {
  final signing = RegExp(
    'sign|identity|backup|restore',
    caseSensitive: false,
  ).hasMatch('${stage ?? ''} ${operation ?? ''}');
  final message = switch (error) {
    ApkExportException()
        when error.code != 'signing' && error.code != 'invalidSigningBackup' =>
      error.detail,
    ApkStorageAccessException() => [
      if (error.reason != null) error.reason!,
      if (error.osErrorCode != null) 'OS ${error.osErrorCode}',
    ].join(' · '),
    FormatException() when !signing => error.message,
    StateError() when !signing => error.message,
    _ => null,
  };
  final fallback = ApkFailureDiagnostics(
    stage: stage,
    operation: operation,
    location: location,
    bytesWritten: bytesWritten,
    // dart2js -O2 minifies runtimeType names. Keep diagnostic categories stable
    // in the deployed worker rather than reporting e.g. `minified:h`.
    errorType: switch (error) {
      ApkExportException() => 'ApkExportException',
      ApkStorageException() => 'ApkStorageException',
      ApkStorageAccessException() => 'ApkStorageAccessException',
      FormatException() => 'FormatException',
      StateError() => 'StateError',
      RangeError() => 'RangeError',
      ArgumentError() => 'ArgumentError',
      UnsupportedError() => 'UnsupportedError',
      TypeError() => 'TypeError',
      _ => error.runtimeType.toString(),
    },
    message: safeApkDiagnosticText(message),
  );
  return apkDiagnosticsOf(error)?.merge(fallback) ?? fallback;
}
