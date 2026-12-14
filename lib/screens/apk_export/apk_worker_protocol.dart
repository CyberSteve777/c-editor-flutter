import 'dart:convert';
import 'dart:js_interop';

import 'apk_diagnostics.dart';

import 'package:web/web.dart' as web;

// Require workers that report whether the optional binding patch was applied.
// This also changes the worker URL so immutable cached v2 scripts are bypassed.
const apkWorkerProtocolVersion = 3;

/// The source File is structured-cloned as a Blob reference, never converted
/// into an ArrayBuffer. Only the small hook payload and selected levels travel
/// as typed arrays. Identity JSON is returned solely for explicit backup.
extension type ApkWorkerRequest._(JSObject _) implements JSObject {
  external factory ApkWorkerRequest({
    required String operation,
    required String jobId,
    web.File? source,
    web.FileSystemFileHandle? destination,
    JSArray<JSString>? levelPaths,
    JSArray<JSUint8Array>? levelBuffers,
    JSUint8Array? dex,
    JSUint8Array? arm32,
    JSUint8Array? arm64,
    JSUint8Array? originalCertificate,
    String? signingBackup,
  });

  external String get operation;
  external String get jobId;
  external web.File? get source;
  external web.FileSystemFileHandle? get destination;
  external JSArray<JSString>? get levelPaths;
  external JSArray<JSUint8Array>? get levelBuffers;
  external JSUint8Array? get dex;
  external JSUint8Array? get arm32;
  external JSUint8Array? get arm64;
  external JSUint8Array? get originalCertificate;
  external String? get signingBackup;
}

extension type ApkWorkerMessage._(JSObject _) implements JSObject {
  external factory ApkWorkerMessage({
    required String kind,
    int? protocolVersion,
    double? value,
    String? phase,
    String? errorCode,
    String? detail,
    String? diagnosticJson,
    web.File? output,
    bool? savedLocally,
    String? outputName,
    String? reportJson,
    String? fingerprint,
    String? signingBackup,
    String? storageLocation,
    String? storageOperation,
    int? requiredBytes,
    int? availableBytes,
  });

  external String get kind;
  external int? get protocolVersion;
  external double? get value;
  external String? get phase;
  external String? get errorCode;
  external String? get detail;
  external String? get diagnosticJson;
  external web.File? get output;
  external bool? get savedLocally;
  external String? get outputName;
  external String? get reportJson;
  external String? get fingerprint;
  external String? get signingBackup;
  external String? get storageLocation;
  external String? get storageOperation;
  external int? get requiredBytes;
  external int? get availableBytes;
}

/// Malformed diagnostics must not hide the original worker error category.
ApkFailureDiagnostics? decodeApkWorkerDiagnostics(String? value) {
  if (value == null || value.length > 16 * 1024) return null;
  try {
    final fields = jsonDecode(value);
    return fields is Map ? ApkFailureDiagnostics.fromJson(fields) : null;
  } catch (_) {
    return null;
  }
}
