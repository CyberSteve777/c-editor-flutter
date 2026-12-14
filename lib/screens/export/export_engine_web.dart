import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'package:c_editor/data/repository/level_repository.dart';
import 'package:c_editor/plugins/plugin_constants.dart';
import 'package:c_editor/screens/apk_export/apk_payload_loader.dart';
import 'package:c_editor/screens/apk_export/apk_output_name.dart';
import 'package:c_editor/screens/apk_export/apk_web_io.dart';
import 'package:c_editor/screens/apk_export/apk_web_storage.dart';
import 'package:c_editor/screens/apk_export/apk_worker_protocol.dart';

import 'export_engine_base.dart';

const _workerScript = 'apk_worker.dart.js?protocol=$apkWorkerProtocolVersion';
const _webPrefix = 'web://';

@JS('window.showSaveFilePicker')
external JSPromise<web.FileSystemFileHandle> _showSaveFilePicker(
  JSObject options,
);

bool get supportsApkTestPlatform {
  if (defaultTargetPlatform == TargetPlatform.iOS) return false;
  final navigator = web.window.navigator;
  final ua = navigator.userAgent;
  return !RegExp(r'iPhone|iPad|iPod', caseSensitive: false).hasMatch(ua) &&
      !(ua.contains('Macintosh') && navigator.maxTouchPoints > 1);
}

ExportEngine createExportEngine() => ExportEngineWeb();

/// File/OPFS references stay off the level library and network. APK I/O and
/// all CPU-heavy work require the worker; there is no main-thread fallback.
class ExportEngineWeb extends ExportEngine {
  web.File? _source;
  String? _sourceToken;
  web.File? _output;
  String? _outputName;
  String? _outputJob;
  String? _fingerprint;
  bool _bindingPatchApplied = false;
  String? _activeJob;
  web.Worker? _worker;
  Completer<ApkWorkerMessage>? _workerCompleter;
  bool _busy = false;
  bool _cancelled = false;
  bool _disposed = false;
  bool _saving = false;
  ApkOutputMode _outputMode = ApkOutputMode.browserStorage;
  web.FileSystemFileHandle? _destination;
  String? _destinationSourceToken;
  bool _savedLocally = false;
  bool _activeDirectOutput = false;
  bool _committingLocalOutput = false;
  Timer? _cancelTimer;
  final Map<String, int> _levelSizes = {};

  // Anchor downloads expose no completion event. Retain their OPFS source and
  // URL for the document lifetime, including after this screen closes. A timer
  // or screen disposal must not delete a file during a 2 GB download.
  bool _downloadRetained = false;
  String? _downloadUrl;

  @override
  bool get isPlatformSupported => supportsApkTestPlatform;
  @override
  String? get outputPath => _outputName;
  @override
  bool get bindingPatchApplied => _bindingPatchApplied;
  @override
  String? get signingFingerprint => _fingerprint;

  @override
  bool get supportsDirectFileOutput =>
      isPlatformSupported &&
      web.window.isSecureContext &&
      web.window.hasProperty('showSaveFilePicker'.toJS).toDart;
  @override
  ApkOutputMode get outputMode => _outputMode;
  @override
  set outputMode(ApkOutputMode value) {
    if (_busy) return;
    _outputMode = value == ApkOutputMode.localFile && !supportsDirectFileOutput
        ? ApkOutputMode.browserStorage
        : value;
    _destination = null;
    _destinationSourceToken = null;
  }

  @override
  bool get resultSavedLocally => _savedLocally;

  @override
  Future<bool> prepareExportOutput() async {
    _destination = null;
    _destinationSourceToken = null;
    if (_outputMode != ApkOutputMode.localFile) return true;
    _startOperation();
    try {
      // Call the picker before the first await, while the click still carries
      // transient activation. Encoding levels must happen after this returns.
      final selection = _showSaveFilePicker(
        {
              'suggestedName': apkTestOutputName(_source?.name ?? 'game.apk'),
              'types': [
                {
                  'description': 'Android APK',
                  'accept': {
                    'application/vnd.android.package-archive': ['.apk'],
                  },
                },
              ],
            }.jsify()
            as JSObject,
      );
      final sourceToken = _sourceToken;
      final destination = await selection.toDart;
      if (!destination.name.toLowerCase().endsWith('.apk')) {
        throw ApkExportException('invalidOutputName');
      }
      final existing = await destination.getFile().toDart;
      // Only an empty/new destination is accepted. This also protects a
      // source selected through <input>, whose filesystem handle is unknown.
      if (existing.size != 0) {
        throw ApkExportException(
          'outputExists',
          null,
          ApkFailureDiagnostics(
            stage: 'chooseOutput',
            operation: 'checkDestination',
            location: destination.name,
            outputMode: 'localFile',
          ),
        );
      }
      if (_disposed || _cancelled || sourceToken != _sourceToken) return false;
      _destination = destination;
      _destinationSourceToken = sourceToken;
      return true;
    } catch (error) {
      if (_isAbortError(error)) return false;
      if (error is ApkExportException) rethrow;
      throw withApkDiagnostics(
        error,
        apkWebErrorDiagnostics(error).merge(
          apkDiagnosticForError(
            error,
            stage: 'chooseOutput',
            operation: 'selectDestination',
            location: 'browser-local-file',
          ),
        ),
      );
    } finally {
      _busy = false;
    }
  }

  void _startOperation() {
    if (_disposed || _busy) throw const ApkExportException('operationFailed');
    if (!isPlatformSupported) throw const ApkExportException('unsupportedApk');
    if (!web.window.isSecureContext ||
        !web.window.hasProperty('Worker'.toJS).toDart ||
        !web.window.navigator.hasProperty('storage'.toJS).toDart ||
        !web.window.navigator.storage.hasProperty('getDirectory'.toJS).toDart) {
      throw const ApkExportException('unsupportedBrowser');
    }
    _busy = true;
  }

  String _newJob() =>
      'job_${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 30)}';

  @override
  Future<ExportEntry?> pickArchive() async {
    _startOperation();
    try {
      final file = await _pickFile('.apk');
      if (file == null || _disposed) return null;
      if (!file.name.toLowerCase().endsWith('.apk') || file.size == 0) {
        throw const ApkExportException('invalidApk');
      }
      _source = file;
      _destination = null;
      _destinationSourceToken = null;
      final token = 'apk-blob://${_newJob()}';
      _sourceToken = token;
      return ExportEntry(name: file.name, path: token, isDirectory: false);
    } on ApkExportException {
      rethrow;
    } catch (_) {
      throw const ApkExportException('operationFailed');
    } finally {
      _busy = false;
    }
  }

  @override
  Future<bool> hasEligibleArchive(String rootPath) async => _source != null;

  @override
  Future<List<ExportEntry>> listDirectory(
    String path, {
    required bool archiveStep,
  }) async {
    if (archiveStep) return const [];
    final items = await LevelRepository.getDirectoryContents(path);
    for (final item in items) {
      if (!item.isDirectory) _levelSizes[item.path] = item.size;
    }
    return [
      for (final item in items)
        if (item.isDirectory
            ? !isReservedLibraryFolderName(item.name)
            : _isLevel(item.name))
          ExportEntry(
            name: item.name,
            path: item.path,
            isDirectory: item.isDirectory,
          ),
    ];
  }

  bool _isLevel(String name) {
    final lower = name.toLowerCase();
    return lower.endsWith('.json') ||
        lower.endsWith('.rton') ||
        lower.endsWith('.hujson');
  }

  @override
  String parentDirectory(String path) {
    if (!path.startsWith(_webPrefix)) return _webPrefix;
    final index = path.lastIndexOf('/');
    return index < _webPrefix.length ? _webPrefix : path.substring(0, index);
  }

  @override
  Future<ApkStorageRequirement?> estimateStorage({
    required String archivePath,
    required List<String> levelPaths,
  }) async {
    final source = _source;
    if (source == null || archivePath != _sourceToken) return null;
    var total = 0;
    for (final path in levelPaths) {
      var size = _levelSizes[path];
      if (size == null) {
        try {
          final items = await LevelRepository.getDirectoryContents(
            parentDirectory(path),
          );
          for (final item in items) {
            if (!item.isDirectory) _levelSizes[item.path] = item.size;
          }
          size = _levelSizes[path];
        } catch (_) {
          throw ApkStorageAccessException(location: path, operation: 'read');
        }
      }
      if (size == null) {
        throw ApkStorageAccessException(location: path, operation: 'read');
      }
      total += size;
    }
    if (_outputMode == ApkOutputMode.localFile) {
      return ApkStorageRequirement(
        location: 'browser-local-file',
        requiredBytes: estimateApkOutputBytes(source.size, total),
        availableBytes: null,
      );
    }
    return estimateApkWebStorage(
      web.window.navigator.storage,
      sourceBytes: source.size,
      totalLevelBytes: total,
    );
  }

  @override
  Future<void> performExport({
    required String archivePath,
    required Map<String, Uint8List> rtonLevels,
    required void Function(double progress, ExportPhase phase) onProgress,
  }) async {
    _startOperation();
    _bindingPatchApplied = false;
    final job = _newJob();
    _activeJob = job;
    final direct = _outputMode == ApkOutputMode.localFile;
    final destination = direct && _destinationSourceToken == _sourceToken
        ? _destination
        : null;
    _destination = null;
    _destinationSourceToken = null;
    _activeDirectOutput = direct;
    var stage = 'inspectingApk';
    var operation = 'validateSource';
    ApkStorageRequirement? lastStorage;
    try {
      if (_cancelled) throw const ExportCancelledException();
      final source = _source;
      if (source == null || archivePath != _sourceToken) {
        throw const ApkExportException('invalidApk');
      }
      if (direct && destination == null) {
        throw const ApkExportException(
          'operationFailed',
          'No output file was selected',
        );
      }
      operation = 'checkOutputSpace';
      final storage = direct
          ? ApkStorageRequirement(
              location: destination!.name,
              requiredBytes: estimateApkOutputBytes(
                source.size,
                rtonLevels.values.fold<int>(
                  0,
                  (sum, bytes) => sum + bytes.length,
                ),
              ),
              availableBytes: null,
            )
          : await estimateApkWebStorage(
              web.window.navigator.storage,
              sourceBytes: source.size,
              totalLevelBytes: rtonLevels.values.fold(
                0,
                (sum, bytes) => sum + bytes.length,
              ),
            );
      lastStorage = storage;
      requireApkWebSpace(storage);
      operation = 'loadPayload';
      final payload = await loadApkHookPayload();
      if (_cancelled || _disposed) throw const ExportCancelledException();
      final paths = <JSString>[];
      final buffers = <JSUint8Array>[];
      for (final entry in rtonLevels.entries) {
        paths.add(entry.key.toJS);
        buffers.add(entry.value.toJS);
      }
      final message = await _runWorker(
        ApkWorkerRequest(
          operation: 'build',
          jobId: job,
          source: source,
          levelPaths: paths.toJS,
          levelBuffers: buffers.toJS,
          dex: payload.dex.toJS,
          arm32: payload.arm32.toJS,
          arm64: payload.arm64.toJS,
          originalCertificate: payload.originalCertificate.toJS,
          destination: destination,
        ),
        onProgress: (value, phase) {
          stage = phase.name;
          operation = phase.name;
          onProgress(value, phase);
        },
      );
      final savedLocally = message.savedLocally == true;
      if (!savedLocally && (_cancelled || _disposed)) {
        throw const ExportCancelledException();
      }
      stage = 'finalizing';
      operation = 'receiveOutput';
      final result = message.output;
      final outputName = message.outputName;
      final report = jsonDecode(message.reportJson ?? 'null');
      final validReport =
          report is Map &&
          report['bytes'] is int &&
          report['bytes'] > 0 &&
          report['bindingPatchApplied'] is bool;
      if (savedLocally != direct ||
          !validReport ||
          (!savedLocally && (result == null || result.size == 0)) ||
          outputName == null ||
          outputName.isEmpty ||
          !outputName.toLowerCase().endsWith('.apk') ||
          (savedLocally && outputName != destination?.name)) {
        throw const ApkExportException('operationFailed');
      }
      operation = 'discardPreviousOutput';
      await _discardOutput();
      if (!savedLocally && (_cancelled || _disposed)) {
        throw const ExportCancelledException();
      }
      _output = result;
      _outputJob = savedLocally ? null : job;
      _outputName = outputName;
      _fingerprint = message.fingerprint;
      _savedLocally = savedLocally;
      _bindingPatchApplied =
          !_disposed && (report['bindingPatchApplied'] as bool);
      if (savedLocally) _cancelled = false;
    } on ExportCancelledException {
      _bindingPatchApplied = false;
      if (!direct) await removeApkWebJob(web.window.navigator.storage, job);
      rethrow;
    } catch (error) {
      _bindingPatchApplied = false;
      if (!direct) await removeApkWebJob(web.window.navigator.storage, job);
      final diagnostic =
          apkDiagnosticForError(
            error,
            stage: stage,
            operation: operation,
            location: direct
                ? destination?.name ?? 'browser-local-file'
                : apkWebStorageLocation,
          ).merge(
            ApkFailureDiagnostics(
              requiredBytes: lastStorage?.requiredBytes,
              previousAvailableBytes: lastStorage?.availableBytes,
              previousBrowserRemainingQuotaBytes:
                  lastStorage?.browserRemainingQuotaBytes,
              likelyStaticQuota: lastStorage?.likelyStaticQuota,
              outputMode: direct ? 'localFile' : 'browserStorage',
              // A preflight snapshot is not a measurement at the time of failure.
            ),
          );
      throw withApkDiagnostics(error, diagnostic);
    } finally {
      _activeJob = null;
      _activeDirectOutput = false;
      _committingLocalOutput = false;
      _busy = false;
    }
  }

  Future<ApkWorkerMessage> _runWorker(
    ApkWorkerRequest request, {
    void Function(double progress, ExportPhase phase)? onProgress,
  }) async {
    final completer = Completer<ApkWorkerMessage>();
    _workerCompleter = completer;
    web.Worker? worker;
    Timer? startup;
    var stage = 'workerStartup';
    void fail(
      String code, {
      String operation = 'workerProtocol',
      String? errorType,
      String? message,
    }) {
      if (!completer.isCompleted) {
        completer.completeError(
          ApkExportException(
            code,
            null,
            ApkFailureDiagnostics(
              stage: stage,
              operation: operation,
              errorType: errorType,
              message: safeApkDiagnosticText(message),
              location: request.destination?.name ?? apkWebStorageLocation,
              outputMode: request.destination == null
                  ? 'browserStorage'
                  : 'localFile',
            ),
          ),
        );
      }
    }

    try {
      final url = Uri.parse(web.document.baseURI).resolve(_workerScript);
      worker = web.Worker(url.toString().toJS);
      _worker = worker;
      final runningWorker = worker;
      startup = Timer(
        const Duration(seconds: 30),
        () => fail(
          'operationFailed',
          operation: 'workerStartup',
          errorType: 'WorkerTimeout',
          message: 'APK worker did not become ready within 30 seconds',
        ),
      );
      worker.onerror = ((web.Event event) {
        String? message;
        try {
          message = (event as web.ErrorEvent).message;
        } catch (_) {}
        fail(
          'operationFailed',
          operation: 'workerExecution',
          errorType: 'WorkerError',
          message: message,
        );
      }).toJS;
      worker.onmessageerror = ((web.MessageEvent _) => fail(
        'operationFailed',
        operation: 'workerMessage',
        errorType: 'DataCloneError',
        message: 'Unable to decode the APK worker message',
      )).toJS;
      worker.onmessage = ((web.MessageEvent event) {
        if (completer.isCompleted) return;
        try {
          final message = event.data as ApkWorkerMessage;
          switch (message.kind) {
            case 'ready':
              startup?.cancel();
              if (message.protocolVersion != apkWorkerProtocolVersion) {
                fail(
                  'workerVersion',
                  operation: 'workerStartup',
                  errorType: 'WorkerProtocolMismatch',
                  message: 'APK Worker protocol mismatch; refresh the editor',
                );
              } else if (_cancelled && request.operation == 'build') {
                completer.completeError(const ExportCancelledException());
              } else {
                runningWorker.postMessage(request);
              }
            case 'progress':
              final phase = ExportPhase.values
                  .where((p) => p.name == message.phase)
                  .firstOrNull;
              if (phase != null) {
                stage = phase.name;
                onProgress?.call(message.value ?? 0, phase);
              }
            case 'commitReady':
              if (request.operation != 'build' || request.destination == null) {
                fail('operationFailed', operation: 'commitProtocol');
              } else if (_cancelled || _disposed) {
                runningWorker.postMessage(
                  ApkWorkerRequest(operation: 'cancel', jobId: request.jobId),
                );
              } else {
                // From this point atomic close may commit the completed APK.
                // Do not terminate the worker or report cancellation during it.
                _committingLocalOutput = true;
                _cancelTimer?.cancel();
                _cancelTimer = null;
                stage = 'finalizing';
                onProgress?.call(0.99, ExportPhase.finalizing);
                runningWorker.postMessage(
                  ApkWorkerRequest(operation: 'commit', jobId: request.jobId),
                );
              }
            case 'done':
              completer.complete(message);
            case 'error':
              final diagnostics = decodeApkWorkerDiagnostics(
                message.diagnosticJson,
              );
              if (message.errorCode == 'cancelled') {
                completer.completeError(const ExportCancelledException());
              } else if (message.errorCode == 'storageSpace' &&
                  message.requiredBytes != null) {
                completer.completeError(
                  ApkStorageException(
                    location: message.storageLocation ?? apkWebStorageLocation,
                    requiredBytes: message.requiredBytes!,
                    availableBytes: message.availableBytes,
                    diagnostics: diagnostics,
                  ),
                );
              } else if (message.errorCode == 'storageAccess') {
                completer.completeError(
                  ApkStorageAccessException(
                    location: message.storageLocation ?? apkWebStorageLocation,
                    operation: message.storageOperation ?? 'write',
                    diagnostics: diagnostics,
                  ),
                );
              } else {
                completer.completeError(
                  ApkExportException(
                    message.errorCode ?? 'operationFailed',
                    message.errorCode == 'missingLevelSlot'
                        ? message.detail
                        : null,
                    diagnostics,
                  ),
                );
              }
            default:
              fail('operationFailed');
          }
        } catch (_) {
          fail('operationFailed');
        }
      }).toJS;
      return await completer.future;
    } on ExportCancelledException {
      rethrow;
    } on ApkExportException {
      rethrow;
    } on ApkStorageException {
      rethrow;
    } on ApkStorageAccessException {
      rethrow;
    } catch (error) {
      throw withApkDiagnostics(
        error,
        apkWebErrorDiagnostics(error).merge(
          apkDiagnosticForError(
            error,
            stage: stage,
            operation: 'workerStartup',
            location: apkWebStorageLocation,
          ),
        ),
      );
    } finally {
      startup?.cancel();
      _cancelTimer?.cancel();
      _cancelTimer = null;
      _committingLocalOutput = false;
      worker?.terminate();
      if (identical(_worker, worker)) _worker = null;
      if (identical(_workerCompleter, completer)) _workerCompleter = null;
    }
  }

  @override
  Future<void> saveResult() async {
    _startOperation();
    _saving = true;
    try {
      final file = _output;
      final name = _outputName;
      if (file == null || name == null) {
        throw const ApkExportException('operationFailed');
      }
      if (web.window.hasProperty('showSaveFilePicker'.toJS).toDart) {
        var destination = name;
        try {
          final handle = await _showSaveFilePicker(
            {
                  'suggestedName': name,
                  'types': [
                    {
                      'description': 'Android APK',
                      'accept': {
                        'application/vnd.android.package-archive': ['.apk'],
                      },
                    },
                  ],
                }.jsify()
                as JSObject,
          ).toDart;
          destination = handle.name;
          final target = await handle.createWritable().toDart;
          // Browser-native stream transfer; pipeTo closes the destination.
          await file.stream().pipeTo(target).toDart;
        } catch (error) {
          if (_isAbortError(error)) return;
          final diagnostics = apkWebErrorDiagnostics(error).merge(
            ApkFailureDiagnostics(
              stage: 'finalizing',
              operation: 'save',
              location: destination,
              requiredBytes: file.size,
            ),
          );
          if (isApkWebQuotaError(error)) {
            throw ApkExportException('storage', null, diagnostics);
          }
          throw ApkStorageAccessException(
            location: destination,
            operation: 'save',
            diagnostics: diagnostics,
          );
        }
      } else {
        _downloadUrl ??= web.URL.createObjectURL(file);
        _downloadRetained = true;
        _download(_downloadUrl!, name);
      }
    } on ApkExportException {
      rethrow;
    } on ApkStorageException {
      rethrow;
    } on ApkStorageAccessException {
      rethrow;
    } catch (_) {
      throw const ApkExportException('storage');
    } finally {
      _saving = false;
      _busy = false;
      if (_disposed) await _discardOutput();
    }
  }

  @override
  Future<void> backupSigningIdentity() async {
    _startOperation();
    try {
      final result = await _runWorker(
        ApkWorkerRequest(operation: 'backup', jobId: _newJob()),
      );
      final text = result.signingBackup;
      if (text == null || text.length > maxApkSigningBackupBytes) {
        throw const ApkExportException('invalidSigningBackup');
      }
      _fingerprint = result.fingerprint;
      final blob = web.Blob(
        [text.toJS].toJS,
        web.BlobPropertyBag(type: 'application/json'),
      );
      final url = web.URL.createObjectURL(blob);
      _download(url, 'pvz2-level-test-signing.apkkey');
      // Small in-memory Blob, independent of OPFS; keep its URL until document
      // teardown rather than race browser download startup with revocation.
    } on ApkExportException {
      rethrow;
    } on ApkStorageException {
      rethrow;
    } on ApkStorageAccessException {
      rethrow;
    } catch (_) {
      throw const ApkExportException('storage');
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> restoreSigningIdentity() async {
    _startOperation();
    try {
      final file = await _pickFile('.apkkey');
      if (file == null || _disposed) return;
      if (!file.name.toLowerCase().endsWith('.apkkey') ||
          file.size == 0 ||
          file.size > maxApkSigningBackupBytes) {
        throw const ApkExportException('invalidSigningBackup');
      }
      String text;
      try {
        text = (await file.text().toDart).toDart;
      } catch (_) {
        throw ApkStorageAccessException(location: file.name, operation: 'read');
      }
      final result = await _runWorker(
        ApkWorkerRequest(
          operation: 'restore',
          jobId: _newJob(),
          signingBackup: text,
        ),
      );
      _fingerprint = result.fingerprint;
    } on ApkExportException {
      rethrow;
    } on ApkStorageException {
      rethrow;
    } on ApkStorageAccessException {
      rethrow;
    } catch (_) {
      throw const ApkExportException('invalidSigningBackup');
    } finally {
      _busy = false;
    }
  }

  @override
  void resetExportState() => _cancelled = false;
  @override
  bool get isCancelledByUser => _cancelled;

  @override
  void cancelExport() {
    if (_activeDirectOutput && _committingLocalOutput) return;
    _bindingPatchApplied = false;
    _cancelled = true;
    if (_activeDirectOutput && _worker != null && _activeJob != null) {
      _worker!.postMessage(
        ApkWorkerRequest(operation: 'cancel', jobId: _activeJob!),
      );
      _cancelTimer ??= Timer(const Duration(seconds: 10), () {
        _worker?.terminate();
        _worker = null;
        final pending = _workerCompleter;
        if (pending != null && !pending.isCompleted) {
          pending.completeError(const ExportCancelledException());
        }
      });
      return;
    }
    _worker?.terminate();
    _worker = null;
    final pending = _workerCompleter;
    _workerCompleter = null;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(const ExportCancelledException());
    }
    final job = _activeJob;
    if (job != null) {
      unawaited(removeApkWebJob(web.window.navigator.storage, job));
    }
  }

  Future<void> _discardOutput() async {
    final job = _outputJob;
    if (!_downloadRetained && job != null) {
      await removeApkWebJob(web.window.navigator.storage, job);
    }
    _output = null;
    _outputName = null;
    _outputJob = null;
    _downloadUrl = null;
    _downloadRetained = false;
    _savedLocally = false;
    _bindingPatchApplied = false;
  }

  @override
  void dispose() {
    _disposed = true;
    cancelExport();
    _source = null;
    _sourceToken = null;
    _destination = null;
    _destinationSourceToken = null;
    if (!_saving) unawaited(_discardOutput());
  }
}

bool _isAbortError(Object error) {
  try {
    return (error as JSObject).getProperty<JSString>('name'.toJS).toDart ==
        'AbortError';
  } catch (_) {
    return false;
  }
}

void _download(String url, String name) {
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = name;
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
}

Future<web.File?> _pickFile(String accept) async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept;
  input.style.display = 'none';
  final result = Completer<web.File?>();
  void finish() {
    if (result.isCompleted) return;
    final files = input.files;
    result.complete(files == null || files.length == 0 ? null : files.item(0));
  }

  final onChange = ((web.Event _) => finish()).toJS;
  final onCancel = ((web.Event _) => finish()).toJS;
  input.addEventListener('change', onChange);
  input.addEventListener('cancel', onCancel);
  web.document.body?.append(input);
  try {
    input.click();
    return await result.future;
  } finally {
    input.removeEventListener('change', onChange);
    input.removeEventListener('cancel', onCancel);
    input.remove();
  }
}
