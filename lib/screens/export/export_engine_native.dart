import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../plugins/plugin_constants.dart';
import '../apk_export/apk_build.dart';
import '../apk_export/apk_io.dart';
import '../apk_export/apk_native_io.dart';
import '../apk_export/apk_output_name.dart';
import '../apk_export/apk_payload_loader.dart';
import '../apk_export/apk_signing.dart';
import '../apk_export/apk_storage_native.dart';
import '../apk_export/installed_game_apk_native.dart';
import 'export_engine_base.dart';
import 'export_rsb_isolate.dart';

ExportEngine createExportEngine() => ExportEngineNative();

bool get supportsApkTestPlatform => switch (defaultTargetPlatform) {
  TargetPlatform.android ||
  TargetPlatform.windows ||
  TargetPlatform.linux ||
  TargetPlatform.macOS => true,
  _ => false,
};

// Retained for existing consumers of the old low-level RSB isolate API. The APK
// export flow below uses only nativeApkExportWorker and never these steps.
enum ExportIsolateStep { unpackRsb, unpackRsg, packRsg, packRsb }

typedef ExportIsolateStepRequest = (
  SendPort,
  ExportIsolateStep,
  String,
  String,
);
@pragma('vm:entry-point')
void exportIsolateStepEntry(ExportIsolateStepRequest request) {
  final (reply, step, input, output) = request;
  try {
    switch (step) {
      case ExportIsolateStep.unpackRsb:
        exportIsolateUnpackRsb((input, output));
      case ExportIsolateStep.unpackRsg:
        exportIsolateUnpackRsg((input, output));
      case ExportIsolateStep.packRsg:
        exportIsolatePackRsg((input, output));
      case ExportIsolateStep.packRsb:
        exportIsolatePackRsb((input, output));
    }
    reply.send(null);
  } catch (error) {
    reply.send(error.toString());
  }
}

const _identityLimit = 64 * 1024;
// POSIX advisory locks are process-wide, so two worker isolates in one app
// also need this root-isolate queue. The OS lock below covers other app instances.
Future<void> _nativeWorkerQueue = Future.value();
bool _isUnderPlugins(String path) =>
    p.split(p.normalize(path)).any(isReservedLibraryFolderName);
String _uniqueToken() {
  final random = Random.secure();
  final suffix = List.generate(
    8,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  return '${DateTime.now().microsecondsSinceEpoch}_$suffix';
}

Object _publicError(
  Object error, {
  String operation = 'filesystem',
  String? location,
}) {
  final context = apkDiagnosticForError(
    error,
    operation: operation,
    location: location,
  );
  if (error is ApkExportException ||
      error is ApkStorageException ||
      error is ApkStorageAccessException) {
    return withApkDiagnostics(error, context);
  }
  if (error is FileSystemException) {
    return ApkStorageAccessException(
      location: error.path ?? location ?? '',
      operation: operation,
      osErrorCode: error.osError?.errorCode,
      reason: safeApkDiagnosticText(error.osError?.message ?? error.message),
      diagnostics: context.merge(
        ApkFailureDiagnostics(
          message: safeApkDiagnosticText(
            '${error.osError?.message ?? error.message}'
            '${error.osError == null ? '' : ' (OS ${error.osError!.errorCode})'}',
          ),
        ),
      ),
    );
  }
  if (error is PlatformException) {
    return ApkStorageAccessException(
      location: location ?? '',
      operation: operation,
      reason: safeApkDiagnosticText(error.message ?? error.code),
      diagnostics: context.merge(
        ApkFailureDiagnostics(
          message: safeApkDiagnosticText(error.message ?? error.code),
        ),
      ),
    );
  }
  if (error is FormatException) {
    return ApkExportException('invalidApk', null, context);
  }
  return ApkExportException('operationFailed', null, context);
}

Map<String, Object?> _errorFields(
  Object error, {
  String operation = 'filesystem',
  String? location,
  String? stage,
  int? bytesWritten,
}) {
  final failure = withApkDiagnostics(
    _publicError(error, operation: operation, location: location),
    apkDiagnosticForError(
      error,
      stage: stage,
      operation: operation,
      location: location,
      bytesWritten: bytesWritten,
    ),
  );
  final diagnosticFields = {'diagnostics': apkDiagnosticsOf(failure)?.toJson()};
  if (failure is ApkStorageException) {
    return {
      ...diagnosticFields,
      'kind': 'space',
      'location': failure.location,
      'requiredBytes': failure.requiredBytes,
      'availableBytes': failure.availableBytes,
    };
  }
  if (failure is ApkStorageAccessException) {
    return {
      ...diagnosticFields,
      'kind': 'access',
      'location': failure.location,
      'operation': failure.operation,
      'osErrorCode': failure.osErrorCode,
      'reason': safeApkDiagnosticText(failure.reason),
    };
  }
  final exported = failure as ApkExportException;
  return {
    ...diagnosticFields,
    'kind': 'export',
    'code': exported.code,
    'detail': safeApkDiagnosticText(exported.detail),
  };
}

Object _errorFromFields(Map fields) {
  final diagnostics = fields['diagnostics'] is Map
      ? ApkFailureDiagnostics.fromJson(fields['diagnostics'] as Map)
      : null;
  return switch (fields['kind']) {
    'space' => ApkStorageException(
      location: fields['location'] as String,
      requiredBytes: fields['requiredBytes'] as int,
      availableBytes: fields['availableBytes'] as int?,
      diagnostics: diagnostics,
    ),
    'access' => ApkStorageAccessException(
      location: fields['location'] as String,
      operation: fields['operation'] as String,
      osErrorCode: fields['osErrorCode'] as int?,
      reason: fields['reason'] as String?,
      diagnostics: diagnostics,
    ),
    _ => ApkExportException(
      fields['code'] as String? ?? 'operationFailed',
      fields['detail'] as String?,
      diagnostics,
    ),
  };
}

Future<Uint8List> _readIdentityBytes(String path) async {
  final file = await File(path).open();
  try {
    final length = await file.length();
    if (length <= 0 || length > _identityLimit) {
      throw const FormatException('Invalid signing backup size');
    }
    return await file.read(length);
  } finally {
    await file.close();
  }
}

ApkSigningIdentity _parseIdentity(Uint8List bytes) {
  final value = jsonDecode(utf8.decode(bytes));
  if (value is! Map<String, dynamic>) {
    throw const FormatException('Invalid signing backup');
  }
  return ApkSigningIdentity.fromJson(value);
}

/// Called while the root isolate owns the process-wide identity lock. Keeping
/// that lock out of this worker makes cancellation release it reliably.
Future<ApkSigningIdentity> _prepareIdentity(
  String path,
  String partialPath, {
  Uint8List? restore,
  bool Function()? isCancelled,
}) async {
  final file = File(path);
  await file.parent.create(recursive: true);
  File? partial;
  try {
    checkApkCancellation(isCancelled);
    ApkSigningIdentity identity;
    if (restore != null) {
      try {
        identity = _parseIdentity(restore);
      } catch (_) {
        throw const ApkExportException('invalidSigningBackup');
      }
    } else if (await file.exists()) {
      try {
        return _parseIdentity(await _readIdentityBytes(path));
      } on FileSystemException {
        rethrow;
      } catch (_) {
        throw const ApkExportException('signing');
      }
    } else {
      try {
        identity = ApkSigningIdentity.generate();
      } catch (_) {
        throw const ApkExportException('signing');
      }
    }
    // RSA generation is synchronous. Deliver queued cancellation immediately
    // after it finishes, before persisting a generated or restored identity.
    await Future<void>.delayed(Duration.zero);
    checkApkCancellation(isCancelled);
    partial = File(partialPath);
    await partial.create(exclusive: true);
    await partial.writeAsString(jsonEncode(identity.toJson()), flush: true);
    checkApkCancellation(isCancelled);
    await partial.rename(path);
    partial = null;
    return identity;
  } finally {
    if (partial != null) {
      try {
        await partial.delete();
      } catch (_) {}
    }
  }
}

/// Production requests carry paths, byte buffers, maps and a port. A debug-only
/// test may additionally send a top-level game-code fixture callback; this entry
/// never captures a screen, engine, Completer or platform plugin instance.
@pragma('vm:entry-point')
void nativeApkExportWorker(Map<String, Object?> request) async {
  final reply = request['reply'] as SendPort;
  var cancelled = false;
  final control = ReceivePort();
  final spaceChecks = <int, Completer<Map>>{};
  var nextSpaceCheck = 0;
  final controls = control.listen((message) {
    if (message == 'cancel') {
      cancelled = true;
      for (final pending in spaceChecks.values) {
        pending.completeError(const ApkBuildCancelled());
      }
      spaceChecks.clear();
    } else if (message is Map && message['type'] == 'spaceResult') {
      spaceChecks.remove(message['id'])?.complete(message);
    }
  });
  reply.send({'type': 'control', 'port': control.sendPort});
  ApkNativeFile? source;
  ApkNativeFile? target;
  Map<String, Object?>? response;
  var operation = 'signingIdentity';
  var stage = 'preparingSigning';
  var location = request['identityPath'] as String;
  try {
    reply.send({'type': 'progress', 'value': 0.0, 'phase': 'preparingSigning'});
    await Future<void>.delayed(Duration.zero);
    final identity = await _prepareIdentity(
      request['identityPath'] as String,
      request['identityPartial'] as String,
      restore: request['restore'] as Uint8List?,
      isCancelled: () => cancelled,
    );
    reply.send({'type': 'identity', 'fingerprint': identity.certificateSha256});
    Map<String, Object> value;
    if (request['operation'] == 'build') {
      stage = 'inspectingApk';
      operation = 'openSource';
      location = request['source'] as String;
      source = await ApkNativeFile.openRead(request['source'] as String);
      operation = 'openOutput';
      location = request['target'] as String;
      target = await ApkNativeFile.create(request['target'] as String);
      final report = await buildLevelTestApk(
        source,
        target,
        levels: Map<String, Uint8List>.from(request['levels'] as Map),
        payload: ApkHookPayload.fromMessage(request['payload'] as Map),
        identity: identity,
        gameCodePatcherForTesting: kDebugMode
            ? request['gameCodePatcherForTesting']
                  as ApkGameCodePatcherForTesting?
            : null,
        isCancelled: () => cancelled,
        checkOutputSpace: (required) async {
          checkApkCancellation(() => cancelled);
          final id = nextSpaceCheck++;
          final completed = Completer<Map>();
          spaceChecks[id] = completed;
          reply.send({
            'type': 'checkSpace',
            'id': id,
            'requiredBytes': required,
          });
          final result = await completed.future;
          checkApkCancellation(() => cancelled);
          if (result['ok'] != true) throw _errorFromFields(result);
        },
        onProgress: (value, phase) {
          stage = phase;
          operation = phase;
          reply.send({'type': 'progress', 'value': value, 'phase': phase});
        },
      );
      value = {
        ...report.toJson(),
        'diagnosticBytesWritten': target.bytesWritten,
      };
    } else {
      value = {'certificateSha256': identity.certificateSha256};
    }
    response = {'type': 'result', 'value': value};
  } on ApkBuildCancelled {
    response = {'type': 'cancelled'};
  } catch (error) {
    // Expose typed errors and filesystem diagnostics, never source/key bytes.
    if (target?.failureOperation case final String failed) {
      operation = '${failed}Output';
      location = request['target'] as String;
    } else if (source?.failureOperation case final String failed) {
      operation = '${failed}Source';
      location = request['source'] as String;
    }
    response = {
      'type': 'error',
      ..._errorFields(
        error,
        operation: operation,
        location: location,
        stage: stage,
        bytesWritten: request['operation'] == 'build'
            ? target?.bytesWritten ?? 0
            : null,
      ),
    };
  } finally {
    try {
      await target?.close();
    } catch (error) {
      if (response == null || response['type'] == 'result') {
        response = {
          'type': 'error',
          ..._errorFields(
            error,
            operation: 'closeOutput',
            location: request['target'] as String?,
            stage: stage,
            bytesWritten: target?.bytesWritten,
          ),
        };
      }
    }
    try {
      await source?.close();
    } catch (error) {
      if (response == null || response['type'] == 'result') {
        response = {
          'type': 'error',
          ..._errorFields(
            error,
            operation: 'closeSource',
            location: request['source'] as String?,
            stage: stage,
            bytesWritten: target?.bytesWritten,
          ),
        };
      }
    }
    await controls.cancel();
    control.close();
  }
  reply.send(response);
}

typedef ApkNativeSpaceQuery = Future<ApkStorageSpace?> Function(String path);

class ExportEngineNative extends ExportEngine {
  ExportEngineNative({ApkNativeSpaceQuery? spaceQuery})
    : _spaceQuery = spaceQuery ?? queryApkStorageSpace,
      _gameCodePatcherForTesting = null;

  /// Keeps small IO/signing fixtures separate from real game-code validation.
  /// The callback must be a sendable top-level function, never a closure over
  /// this engine or a test binding. Normal/UI construction has no such option.
  @visibleForTesting
  ExportEngineNative.forTesting({
    required ApkGameCodePatcherForTesting gameCodePatcher,
    ApkNativeSpaceQuery? spaceQuery,
  }) : _spaceQuery = spaceQuery ?? queryApkStorageSpace,
       _gameCodePatcherForTesting = gameCodePatcher {
    if (!kDebugMode) {
      throw StateError(
        'Native APK fixture injection is only available in debug tests',
      );
    }
  }

  final ApkNativeSpaceQuery _spaceQuery;
  final ApkGameCodePatcherForTesting? _gameCodePatcherForTesting;
  bool _cancelled = false;
  bool _disposed = false;
  bool _busy = false;
  bool _identityBusy = false;
  Isolate? _activeIsolate;
  SendPort? _workerCancelPort;
  Completer<void> _cancelledSignal = Completer<void>();
  File? _partialOutput;
  String? _outputPath;
  String? _sourcePath;
  String? _fingerprint;
  bool _bindingPatchApplied = false;
  final _installedGames = const InstalledGameApkNative();
  final _installedSources = <String, InstalledGameApkSource>{};

  @override
  bool get isPlatformSupported => supportsApkTestPlatform;
  @override
  bool get canSelectInstalledGameApk =>
      defaultTargetPlatform == TargetPlatform.android;
  @override
  String? get outputPath => _outputPath;
  @override
  bool get bindingPatchApplied => _bindingPatchApplied;
  @override
  String? get signingFingerprint => _fingerprint;
  @override
  bool get isCancelledByUser => _cancelled;

  void _checkCancelled() {
    if (_cancelled || _disposed) throw const ExportCancelledException();
  }

  void _checkAvailable() {
    if (!isPlatformSupported) throw const ApkExportException('unsupportedApk');
    if (_disposed || _busy || _identityBusy) {
      throw const ApkExportException('operationFailed');
    }
  }

  @override
  void cancelExport() {
    _bindingPatchApplied = false;
    _cancelled = true;
    // Let the worker close its RAFs in finally. Killing an isolate bypasses
    // Dart finally blocks and can leave Windows file handles/locks stranded.
    _workerCancelPort?.send('cancel');
    if (!_cancelledSignal.isCompleted) _cancelledSignal.complete();
  }

  @override
  void resetExportState() {
    if (_busy || _identityBusy || _disposed) return;
    _cancelled = false;
    _cancelledSignal = Completer<void>();
  }

  @override
  void dispose() {
    _disposed = true;
    cancelExport();
    if (!_busy && !_identityBusy) unawaited(_cleanupTask());
  }

  @override
  Future<ExportEntry?> pickArchive() async {
    _checkAvailable();
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['apk'],
        allowMultiple: false,
        withData: false,
      );
      if (result == null || result.files.isEmpty) return null;
      final picked = result.files.single;
      final path = picked.path;
      // Android normally supplies a cache file. Never turn an unreadable content
      // URI into a request for an entire 2GB APK as bytes.
      if (path == null) throw const ApkExportException('storage');
      return await _readableArchive(path, picked.name);
    } catch (error) {
      throw _publicError(error);
    }
  }

  Future<ExportEntry> _readableArchive(
    String path,
    String name, {
    bool installed = false,
  }) async {
    try {
      if (path.startsWith('content:') || !await File(path).exists()) {
        throw const ApkExportException('storage');
      }
      final handle = await ApkNativeFile.openRead(path);
      await handle.close();
      return ExportEntry(name: name, path: path, isDirectory: false);
    } catch (_) {
      if (installed) throw const ApkExportException('installedAppUnreadable');
      rethrow;
    }
  }

  @override
  Future<List<InstalledGameApk>> listInstalledGameApks() async {
    if (!canSelectInstalledGameApk) return const [];
    _checkAvailable();
    final apps = await _installedGames.list();
    _checkAvailable();
    return apps;
  }

  @override
  Future<ExportEntry?> selectInstalledGameApk(String packageName) async {
    if (!canSelectInstalledGameApk) return null;
    _checkAvailable();
    final source = await _installedGames.select(packageName);
    final entry = await _readableArchive(
      source.path,
      source.displayName,
      installed: true,
    );
    _checkAvailable();
    _installedSources[entry.path] = source;
    return entry;
  }

  /// The game may have updated or been removed since the picker was shown.
  /// Resolve the package again rather than reusing a stale installation path.
  Future<String> _refreshInstalledSource(String path) async {
    final previous = _installedSources[path];
    if (previous == null) return path;
    final source = await _installedGames.select(previous.app.packageName);
    await _readableArchive(source.path, source.displayName, installed: true);
    _installedSources[path] = source;
    _installedSources[source.path] = source;
    return source.path;
  }

  String _sourceName(String path) =>
      _installedSources[path]?.displayName ?? p.basename(path);

  @override
  Future<bool> hasEligibleArchive(String rootPath) async {
    final pending = <Directory>[Directory(rootPath)];
    if (!await pending.first.exists()) return false;
    while (pending.isNotEmpty) {
      await for (final entity in pending.removeLast().list(
        followLinks: false,
      )) {
        if (_isUnderPlugins(entity.path)) continue;
        if (entity is Directory) pending.add(entity);
        if (entity is File &&
            p.extension(entity.path).toLowerCase() == '.apk') {
          return true;
        }
      }
    }
    return false;
  }

  @override
  Future<List<ExportEntry>> listDirectory(
    String path, {
    required bool archiveStep,
  }) async {
    if (_isUnderPlugins(path)) return [];
    try {
      final entries = <ExportEntry>[];
      await for (final item in Directory(path).list(followLinks: false)) {
        final name = p.basename(item.path);
        if (isReservedLibraryFolderName(name)) continue;
        if (item is File) {
          final ext = p.extension(name).toLowerCase();
          if (archiveStep
              ? ext != '.apk'
              : !['.json', '.rton', '.hujson'].contains(ext)) {
            continue;
          }
        } else if (item is! Directory) {
          continue;
        }
        entries.add(
          ExportEntry(
            name: name,
            path: item.path,
            isDirectory: item is Directory,
          ),
        );
      }
      entries.sort(
        (a, b) => a.isDirectory != b.isDirectory
            ? (a.isDirectory ? -1 : 1)
            : a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return entries;
    } catch (error) {
      throw _publicError(error);
    }
  }

  @override
  String parentDirectory(String path) => p.dirname(path);

  Future<String> _identityPath() async => p.join(
    (await getApplicationSupportDirectory()).path,
    'level_testing_apk',
    'identity.json',
  );

  Future<String> _libraryPath() async {
    final preferences = await SharedPreferences.getInstance();
    final path = preferences.getString('folder_path');
    if (path == null || path.isEmpty || !await Directory(path).exists()) {
      throw ApkStorageAccessException(
        location: path ?? '',
        operation: 'openLibrary',
        reason: 'Level library directory is unavailable',
      );
    }
    return p.normalize(p.absolute(path));
  }

  Future<ApkStorageSpace?> _querySpace(String location) async {
    try {
      return await _spaceQuery(location);
    } catch (_) {
      return null;
    }
  }

  Future<ApkStorageSpace?> _requireSpace(
    String location,
    int requiredBytes,
  ) async {
    final space = await _querySpace(location);
    if (space != null && space.availableBytes < requiredBytes) {
      throw ApkStorageException(
        location: location,
        requiredBytes: requiredBytes,
        availableBytes: space.availableBytes,
        diagnostics: ApkFailureDiagnostics(
          location: location,
          requiredBytes: requiredBytes,
          previousAvailableBytes: space.availableBytes,
          availableBytes: space.availableBytes,
          storageSample: 'preflight',
        ),
      );
    }
    return space;
  }

  Future<Object> _storageFailure(
    Object error, {
    required String location,
    required String operation,
    required int requiredBytes,
    String? stage,
    int? previousAvailableBytes,
    int? bytesWritten,
  }) async {
    final failure = _publicError(
      error,
      operation: operation,
      location: location,
    );
    final existing = apkDiagnosticsOf(failure);
    // Signing storage can be on a different volume from the chosen library.
    // _runWorker sampled it after releasing its own temporary files already.
    if (existing?.storageSample == 'after_cleanup' &&
        failure is ApkStorageAccessException &&
        failure.operation == 'signingIdentity') {
      return failure;
    }
    final diagnosticLocation = failure is ApkStorageException
        ? failure.location
        : location;
    final space = await _querySpace(diagnosticLocation);
    // Capacity here belongs to a fresh attempt, after task-owned partial files
    // have been removed. Never fall back to the old reading as if it were new.
    final fields = <String, Object?>{
      ...apkDiagnosticForError(
        error,
        stage: stage,
        operation: operation,
        location: diagnosticLocation,
        bytesWritten: bytesWritten,
      ).toJson(),
      ...?existing?.toJson(),
      'location': diagnosticLocation,
      'requiredBytes': failure is ApkStorageException
          ? failure.requiredBytes
          : requiredBytes > 0
          ? requiredBytes
          : null,
      if (existing?.previousAvailableBytes == null &&
          previousAvailableBytes != null &&
          diagnosticLocation == location)
        'previousAvailableBytes': previousAvailableBytes,
      'availableBytes': space?.availableBytes,
      'storageSample': 'after_cleanup',
    };
    final diagnostics = ApkFailureDiagnostics.fromJson(fields);
    Object result = failure;
    if (failure is ApkStorageException) {
      result = ApkStorageException(
        location: failure.location,
        requiredBytes: failure.requiredBytes,
        availableBytes: space?.availableBytes,
        diagnostics: diagnostics,
      );
    } else if (failure is ApkStorageAccessException &&
        isApkNoSpaceError(failure.osErrorCode, isWindows: Platform.isWindows)) {
      result = ApkStorageException(
        location: location,
        requiredBytes: requiredBytes,
        availableBytes: space?.availableBytes,
        diagnostics: diagnostics,
      );
    }
    // The fresh sample must replace stale capacity even when the public error
    // is an access/compatibility failure. Keep the worker's specific context.
    return switch (result) {
      ApkExportException() => ApkExportException(
        result.code,
        result.detail,
        diagnostics,
      ),
      ApkStorageAccessException() => ApkStorageAccessException(
        location: result.location,
        operation: result.operation,
        osErrorCode: result.osErrorCode,
        reason: result.reason,
        diagnostics: diagnostics,
      ),
      _ => result,
    };
  }

  @override
  Future<ApkStorageRequirement?> estimateStorage({
    required String archivePath,
    List<String> levelPaths = const [],
  }) async {
    _checkAvailable();
    var location = archivePath;
    try {
      archivePath = await _refreshInstalledSource(archivePath);
      final library = await _libraryPath();
      var levels = 0;
      for (final path in levelPaths) {
        location = path;
        levels += await File(path).length();
      }
      location = archivePath;
      final required = estimateApkOutputBytes(
        await File(archivePath).length(),
        levels,
      );
      final space = await _querySpace(library);
      return ApkStorageRequirement(
        location: library,
        requiredBytes: required,
        availableBytes: space?.availableBytes,
      );
    } catch (error) {
      throw _publicError(
        error,
        operation: 'estimateStorage',
        location: location,
      );
    }
  }

  Future<Map<Object?, Object?>> _runWorker(
    Map<String, Object?> request, {
    void Function(double, ExportPhase)? onProgress,
    Future<void> Function(int requiredBytes)? checkOutputSpace,
  }) async {
    final release = Completer<void>();
    final previous = _nativeWorkerQueue;
    _nativeWorkerQueue = previous.then((_) => release.future);
    try {
      await Future.any<void>([
        previous,
        _cancelledSignal.future.then(
          (_) => throw const ExportCancelledException(),
        ),
      ]);
      _checkCancelled();
      return await _runWorkerUnlocked(
        request,
        onProgress: onProgress,
        checkOutputSpace: checkOutputSpace,
      );
    } catch (error) {
      if (error is ApkStorageAccessException &&
          error.operation == 'signingIdentity') {
        throw await _storageFailure(
          error,
          location: p.dirname(request['identityPath'] as String),
          operation: 'signingIdentity',
          requiredBytes: _identityLimit,
        );
      }
      rethrow;
    } finally {
      release.complete();
    }
  }

  Future<Map<Object?, Object?>> _runWorkerUnlocked(
    Map<String, Object?> request, {
    void Function(double, ExportPhase)? onProgress,
    Future<void> Function(int requiredBytes)? checkOutputSpace,
  }) async {
    _checkCancelled();
    final partialIdentity = File(
      '${request['identityPath']}.${_uniqueToken()}.partial',
    );
    final port = ReceivePort();
    final done = Completer<Map<Object?, Object?>>();
    final subscription = port.listen((message) {
      if (done.isCompleted) return;
      if (message is! Map) {
        done.completeError(
          _cancelled || _disposed
              ? const ExportCancelledException()
              : const ApkExportException('operationFailed'),
        );
        return;
      }
      switch (message['type']) {
        case 'control':
          _workerCancelPort = message['port'] as SendPort;
          if (_cancelled || _disposed) _workerCancelPort!.send('cancel');
        case 'progress':
          final phases = ExportPhase.values.where(
            (phase) => phase.name == message['phase'],
          );
          onProgress?.call(
            (message['value'] as num).toDouble() * 0.96,
            phases.isEmpty ? ExportPhase.finalizing : phases.first,
          );
        case 'identity':
          _fingerprint = message['fingerprint'] as String;
        case 'result':
          done.complete(message['value'] as Map);
        case 'error':
          done.completeError(_errorFromFields(message));
        case 'checkSpace':
          final worker = _workerCancelPort;
          unawaited(() async {
            try {
              await checkOutputSpace?.call(message['requiredBytes'] as int);
              worker?.send({
                'type': 'spaceResult',
                'id': message['id'],
                'ok': true,
              });
            } catch (error) {
              worker?.send({
                'type': 'spaceResult',
                'id': message['id'],
                'ok': false,
                ..._errorFields(error),
              });
            }
          }());
        case 'cancelled':
          done.completeError(const ExportCancelledException());
      }
    });
    Isolate? isolate;
    RandomAccessFile? identityLock;
    var locked = false;
    try {
      final identityFile = File(request['identityPath'] as String);
      await _requireSpace(identityFile.parent.path, _identityLimit);
      await identityFile.parent.create(recursive: true);
      identityLock = await File(
        '${identityFile.path}.lock',
      ).open(mode: FileMode.append);
      while (!locked) {
        _checkCancelled();
        try {
          await identityLock.lock(FileLock.exclusive);
          locked = true;
        } on FileSystemException catch (error) {
          if (![11, 32, 33, 35].contains(error.osError?.errorCode)) rethrow;
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }
      _checkCancelled();
      isolate = await Isolate.spawn(
        nativeApkExportWorker,
        <String, Object?>{
          ...request,
          'reply': port.sendPort,
          'identityPartial': partialIdentity.path,
        },
        onError: port.sendPort,
        onExit: port.sendPort,
        errorsAreFatal: true,
      );
      _activeIsolate = isolate;
      // Await the worker's completion even after cancellation: its response is
      // sent only after all source/target handles and control ports are closed.
      final result = await done.future;
      _checkCancelled();
      return result;
    } catch (error) {
      _checkCancelled();
      throw _publicError(
        error,
        operation: 'signingIdentity',
        location: request['identityPath'] as String,
      );
    } finally {
      if (identical(_activeIsolate, isolate)) {
        _activeIsolate = null;
        _workerCancelPort = null;
      }
      await subscription.cancel();
      port.close();
      if (locked) {
        try {
          await identityLock?.unlock();
        } catch (_) {}
      }
      await identityLock?.close();
      try {
        if (await partialIdentity.exists()) await partialIdentity.delete();
      } catch (_) {}
    }
  }

  Future<({File output, File partial})> _reserveApkOutput(
    String directory,
    String sourceName,
  ) async {
    final occupied = <String>[
      await for (final entity in Directory(directory).list(followLinks: false))
        p.basename(entity.path),
    ];
    while (true) {
      _checkCancelled();
      final name = nextApkTestOutputName(sourceName, occupied);
      final output = File(p.join(directory, name));
      final partial = File('${output.path}.partial');
      occupied.add(name);
      if (await FileSystemEntity.type(output.path, followLinks: false) !=
              FileSystemEntityType.notFound ||
          await FileSystemEntity.type(partial.path, followLinks: false) !=
              FileSystemEntityType.notFound) {
        continue;
      }
      try {
        await partial.create(exclusive: true);
      } on FileSystemException catch (error) {
        // A second process may have reserved this name since the listing.
        final existsCodes = Platform.isWindows ? const {80, 183} : const {17};
        if (existsCodes.contains(error.osError?.errorCode)) continue;
        rethrow;
      }
      if (await FileSystemEntity.type(output.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
        await partial.delete();
        continue;
      }
      return (output: output, partial: partial);
    }
  }

  @override
  Future<void> performExport({
    required String archivePath,
    required Map<String, Uint8List> rtonLevels,
    required void Function(double progress, ExportPhase phase) onProgress,
  }) async {
    _checkAvailable();
    _busy = true;
    _outputPath = null;
    _bindingPatchApplied = false;
    var location = archivePath;
    var operation = 'openLibrary';
    var stage = 'preparingExport';
    var requiredBytes = 0;
    var bytesWritten = 0;
    int? previousAvailableBytes;
    try {
      _checkCancelled();
      archivePath = await _refreshInstalledSource(archivePath);
      _checkCancelled();
      final libraryPath = await _libraryPath();
      location = libraryPath;
      operation = 'openSource';
      if (archivePath.startsWith('content:') ||
          !await File(archivePath).exists()) {
        throw ApkStorageAccessException(
          location: archivePath,
          operation: operation,
          reason: 'Selected APK is not a readable local file',
        );
      }
      requiredBytes = estimateApkOutputBytes(
        await File(archivePath).length(),
        rtonLevels.values.fold<int>(0, (sum, level) => sum + level.length),
      );
      operation = 'checkOutputSpace';
      previousAvailableBytes = (await _requireSpace(
        libraryPath,
        requiredBytes,
      ))?.availableBytes;
      _sourcePath = p.normalize(p.absolute(archivePath));
      operation = 'reserveOutput';
      final reservation = await _reserveApkOutput(
        libraryPath,
        _sourceName(archivePath),
      );
      var finalFile = reservation.output;
      var partial = reservation.partial;
      _partialOutput = partial;
      if (p.equals(finalFile.absolute.path, _sourcePath!)) {
        throw ApkStorageAccessException(
          location: finalFile.path,
          operation: 'reserveOutput',
          reason: 'The source APK cannot be replaced',
        );
      }
      // Build on the destination volume: one APK-sized allocation, followed by
      // a same-directory rename. Never stage a multi-GB APK in system TEMP.
      _checkCancelled();
      operation = 'loadPayload';
      final payload = await loadApkHookPayload();
      final identityPath = await _identityPath();
      _checkCancelled();
      final message = await _runWorker(
        {
          'operation': 'build',
          'source': archivePath,
          'target': partial.path,
          'identityPath': identityPath,
          'levels': Map<String, Uint8List>.from(rtonLevels),
          'payload': payload.toMessage(),
          if (_gameCodePatcherForTesting != null)
            'gameCodePatcherForTesting': _gameCodePatcherForTesting,
        },
        onProgress: (value, phase) {
          stage = phase.name;
          onProgress(value, phase);
        },
        checkOutputSpace: (required) async {
          requiredBytes = required;
          _checkCancelled();
          final space = await _requireSpace(libraryPath, required);
          previousAvailableBytes =
              space?.availableBytes ?? previousAvailableBytes;
        },
      );
      bytesWritten = message['diagnosticBytesWritten'] as int? ?? 0;
      final report = ApkBuildReport.fromJson(message);
      _fingerprint = report.certificateSha256;
      _checkCancelled();
      stage = 'finalizing';
      onProgress(0.97, ExportPhase.finalizing);
      operation = 'verifyOutput';
      if (await partial.length() != report.bytes || report.bytes <= 0) {
        throw const ApkExportException('invalidApk');
      }
      _checkCancelled();
      operation = 'commitOutput';
      // A file may have been placed here while the APK was being built.
      // Keep it and commit our completed partial under the next free number.
      while (await FileSystemEntity.type(finalFile.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
        final next = await _reserveApkOutput(
          libraryPath,
          _sourceName(archivePath),
        );
        try {
          await partial.rename(next.partial.path);
        } catch (_) {
          try {
            await next.partial.delete();
          } catch (_) {}
          rethrow;
        }
        partial = next.partial;
        finalFile = next.output;
        _partialOutput = partial;
        _checkCancelled();
      }
      await partial.rename(finalFile.path);
      _partialOutput = null;
      _outputPath = finalFile.path;
      _bindingPatchApplied =
          !_disposed && !_cancelled && report.bindingPatchApplied;
      onProgress(1, ExportPhase.finalizing);
    } on ExportCancelledException {
      _bindingPatchApplied = false;
      rethrow;
    } catch (error) {
      _bindingPatchApplied = false;
      // Report space available for a fresh attempt, after our partial is gone.
      await _cleanupTask();
      throw await _storageFailure(
        error,
        location: location,
        operation: operation,
        requiredBytes: requiredBytes,
        stage: stage,
        previousAvailableBytes: previousAvailableBytes,
        bytesWritten: bytesWritten,
      );
    } finally {
      await _cleanupTask();
      _busy = false;
    }
  }

  Future<void> _streamCopy(
    File source,
    File target, {
    bool cancellable = false,
  }) async {
    final sink = target.openWrite();
    try {
      await sink.addStream(
        source.openRead().map((chunk) {
          if (cancellable) _checkCancelled();
          return chunk;
        }),
      );
      await sink.flush();
    } finally {
      await sink.close();
    }
  }

  Future<void> _cleanupTask() async {
    final partial = _partialOutput;
    _partialOutput = null;
    // Only this task's reserved partial is owned here. Completed APKs and
    // existing directory contents are never recursively deleted.
    for (var attempt = 0; attempt < 4; attempt++) {
      var retry = false;
      try {
        if (partial != null && await partial.exists()) await partial.delete();
      } catch (_) {
        retry = true;
      }
      if (!retry) return;
      await Future<void>.delayed(Duration(milliseconds: 100 * (attempt + 1)));
    }
  }

  @override
  Future<void> saveResult() async {
    _checkAvailable();
    final output = _outputPath;
    if (output == null) throw const ApkExportException('storage');
    resetExportState();
    _busy = true;
    var location = output;
    var operation = 'saveOutput';
    var requiredBytes = 0;
    try {
      if (!await File(output).exists()) {
        throw const ApkExportException('storage');
      }
      if (Platform.isAndroid) {
        location = (await getTemporaryDirectory()).path;
        requiredBytes = await File(output).length() + apkStorageHeadroomBytes;
        operation = 'shareOutput';
        await _requireSpace(location, requiredBytes);
        await Share.shareXFiles([
          XFile(output, mimeType: 'application/vnd.android.package-archive'),
        ]);
      } else {
        final selected = await FilePicker.saveFile(
          fileName: p.basename(output),
          type: FileType.custom,
          allowedExtensions: ['apk'],
        );
        if (selected == null ||
            p.equals(p.absolute(selected), p.absolute(output))) {
          return;
        }
        if (_sourcePath != null &&
            p.equals(p.absolute(selected), _sourcePath!)) {
          throw ApkStorageAccessException(
            location: selected,
            operation: operation,
            reason: 'The source APK cannot be replaced',
          );
        }
        location = p.dirname(p.absolute(selected));
        requiredBytes = await File(output).length() + apkStorageHeadroomBytes;
        await _requireSpace(location, requiredBytes);
        final partial = File('$selected.${_uniqueToken()}.partial');
        operation = 'reserveSaveOutput';
        await partial.create(exclusive: true);
        _partialOutput = partial;
        operation = 'copySavedOutput';
        await _streamCopy(File(output), partial, cancellable: true);
        _checkCancelled();
        operation = 'commitSavedOutput';
        await partial.rename(selected);
        _partialOutput = null;
      }
    } on ExportCancelledException {
      rethrow;
    } catch (error) {
      await _cleanupTask();
      throw await _storageFailure(
        error,
        location: location,
        operation: operation,
        requiredBytes: requiredBytes,
      );
    } finally {
      await _cleanupTask();
      _busy = false;
    }
  }

  @override
  Future<void> backupSigningIdentity() async {
    _checkAvailable();
    resetExportState();
    _identityBusy = true;
    var location = '';
    File? partial;
    try {
      final identityPath = await _identityPath();
      location = p.dirname(identityPath);
      await _runWorker({'operation': 'identity', 'identityPath': identityPath});
      final bytes = await _readIdentityBytes(identityPath);
      final selected = await FilePicker.saveFile(
        fileName: 'c_editor_signing_${_fingerprint!.substring(0, 12)}.apkkey',
        type: FileType.custom,
        allowedExtensions: ['apkkey'],
        bytes: Platform.isAndroid ? bytes : null,
      );
      if (selected == null || Platform.isAndroid) return;
      _checkCancelled();
      if (p.equals(p.absolute(selected), p.absolute(identityPath))) {
        throw const ApkExportException('storage');
      }
      location = p.dirname(p.absolute(selected));
      await _requireSpace(location, _identityLimit);
      final reserved = File('$selected.${_uniqueToken()}.partial');
      await reserved.create(exclusive: true);
      partial = reserved;
      await reserved.writeAsBytes(bytes, flush: true);
      _checkCancelled();
      await reserved.rename(selected);
      partial = null;
    } on ExportCancelledException {
      rethrow;
    } catch (error) {
      if (partial != null) {
        try {
          await partial.delete();
        } catch (_) {}
        partial = null;
      }
      throw await _storageFailure(
        error,
        location: location,
        operation: 'backupSigningIdentity',
        requiredBytes: _identityLimit,
      );
    } finally {
      if (partial != null) {
        try {
          await partial.delete();
        } catch (_) {}
      }
      _identityBusy = false;
    }
  }

  @override
  Future<void> restoreSigningIdentity() async {
    _checkAvailable();
    resetExportState();
    _identityBusy = true;
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['apkkey'],
        allowMultiple: false,
        withData: false,
      );
      if (result == null || result.files.isEmpty) return;
      final path = result.files.single.path;
      if (path == null || path.startsWith('content:')) {
        throw const ApkExportException('storage');
      }
      Uint8List bytes;
      try {
        bytes = await _readIdentityBytes(path);
      } on FormatException {
        throw const ApkExportException('invalidSigningBackup');
      }
      await _runWorker({
        'operation': 'restore',
        'identityPath': await _identityPath(),
        'restore': bytes,
      });
    } on ExportCancelledException {
      rethrow;
    } catch (error) {
      throw _publicError(error);
    } finally {
      _identityBusy = false;
    }
  }
}
