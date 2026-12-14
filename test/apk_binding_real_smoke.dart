// Opt-in, read-only source verification. Supply one or more original APK paths.
// Add --loader-only to check every DEX without loading the native libraries.
// Add --check-build to run production code compatibility checks and stop before
// resource rebuilding or output writes. The ephemeral identity stays in memory.
// --check-resources also rebuilds a level slot in memory and stops before APK
// writing; its owned marker payload tests the container, not a playable level.
// No game fixture is embedded, and no ELF, DEX or APK output is written.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:c_editor/screens/apk_export/apk_dex_apklib.dart';
import 'package:c_editor/screens/apk_export/apk_build.dart';
import 'package:c_editor/screens/apk_export/apk_io.dart';
import 'package:c_editor/screens/apk_export/apk_native_binding_patch.dart';
import 'package:c_editor/screens/apk_export/apk_native_io.dart';
import 'package:c_editor/screens/apk_export/apk_signing.dart';
import 'package:c_editor/screens/apk_export/apk_zip.dart';
import 'package:crypto/crypto.dart';

void _check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

class _CompatibilityVerified implements Exception {
  const _CompatibilityVerified();
}

class _NoApkOutput implements ApkFile {
  @override
  Future<void> close() async {}
  @override
  Future<void> flush() async => throw StateError('Unexpected output flush');
  @override
  Future<int> length() async => throw StateError('Unexpected output length');
  @override
  Future<Uint8List> read(int offset, int count) async =>
      throw StateError('Unexpected output read');
  @override
  Future<void> truncate(int length) async =>
      throw StateError('Unexpected output truncate');
  @override
  Future<void> write(int offset, Uint8List bytes) async =>
      throw StateError('Unexpected output write');
}

Future<void> _checkBuildCompatibility(
  ApkReader source, {
  bool rebuildResources = false,
}) async {
  const root = 'lib/bundled_plugins/level_test_cplugin/assets/payload';
  final payload = ApkHookPayload(
    dex: await File('$root/hook.dex').readAsBytes(),
    arm32: await File('$root/armeabi-v7a/libSignatureHook.so').readAsBytes(),
    arm64: await File('$root/arm64-v8a/libSignatureHook.so').readAsBytes(),
    originalCertificate: await File(
      '$root/original_certificate.der',
    ).readAsBytes(),
  );
  var verified = false;
  try {
    await buildLevelTestApk(
      source,
      _NoApkOutput(),
      levels: {
        'egypt1.rton': rebuildResources
            ? Uint8List.fromList(ascii.encode('C-Editor resource-write probe'))
            : Uint8List(0),
      },
      payload: payload,
      identity: ApkSigningIdentity.generate(),
      onProgress: (progress, phase) {
        if (phase == (rebuildResources ? 'writingApk' : 'unpackingRsb')) {
          throw const _CompatibilityVerified();
        }
      },
    );
  } on _CompatibilityVerified {
    verified = true;
  }
  _check(verified, 'Production manifest, certificate, native and DEX checks');
}

Future<void> main(List<String> args) async {
  final loaderOnly = args.contains('--loader-only');
  final checkResources = args.contains('--check-resources');
  final checkBuild = args.contains('--check-build') || checkResources;
  final paths = args
      .where(
        (arg) =>
            arg != '--loader-only' &&
            arg != '--check-build' &&
            arg != '--check-resources',
      )
      .toList();
  if (paths.isEmpty) throw ArgumentError('Supply original APK paths');
  final results = <Map<String, Object?>>[];
  for (final path in paths) {
    final before = await File(path).stat();
    final source = await ApkNativeFile.openRead(path);
    try {
      final archive = await ApkZipArchive.open(source);
      for (final abi
          in loaderOnly ? <String>[] : ['arm64-v8a', 'armeabi-v7a']) {
        final name = 'lib/$abi/libSrc.so';
        if (!archive.contains(name)) continue;
        final bytes = await archive.readEntry(
          name,
          maxBytes: 256 * 1024 * 1024,
        );
        final originalHash = sha256.convert(bytes).toString();
        final result = patchApkNativeBindingLibrary(bytes, abi: abi);
        _check(!result.alreadyPatched, 'Expected original selected library');
        _check(
          !identical(bytes, result.bytes),
          'Patcher returns independent bytes',
        );
        _check(
          sha256.convert(bytes).toString() == originalHash,
          'Input untouched',
        );
        final differences = <int>[];
        for (var p = 0; p < bytes.length; p++) {
          if (bytes[p] != result.bytes[p]) differences.add(p);
        }
        _check(
          bytes.length == result.bytes.length && differences.length == 3,
          'Only three bytes of the one verified instruction change',
        );
        _check(
          differences.last - differences.first < 4,
          'One four-byte instruction',
        );
        final second = patchApkNativeBindingLibrary(result.bytes, abi: abi);
        _check(
          second.alreadyPatched && !identical(second.bytes, result.bytes),
          'Exact previous output is accepted without aliasing',
        );
        final patchedHash = sha256.convert(result.bytes).toString();
        _check(
          sha256.convert(second.bytes).toString() == patchedHash,
          'Idempotent',
        );
        final unknown = Uint8List.fromList(bytes)..last ^= 1;
        final unknownHash = sha256.convert(unknown).toString();
        final relocated = patchApkNativeBindingLibrary(unknown, abi: abi);
        _check(
          relocated.profileName.startsWith('structural/') &&
              sha256.convert(unknown).toString() == unknownHash,
          'An unrelated file change preserves the proved target and input',
        );
        results.add({
          'apk': File(path).uri.pathSegments.last,
          'entry': name,
          'profile': result.profileName,
          'sourceSha256': originalHash,
          'patchedSha256': patchedHash,
          'bytes': bytes.length,
          'changedBytes': differences.length,
          'diffOffsets': differences,
          'repeatedPatchAccepted': true,
          'changedHashStructurallyVerified': true,
          'inputUnchanged': true,
        });
      }
      var targetCount = 0;
      for (final entry in archive.entries) {
        if (!RegExp(r'^classes(\d*)\.dex$').hasMatch(entry.name)) continue;
        final dex = await archive.readEntry(
          entry.name,
          maxBytes: 32 * 1024 * 1024,
        );
        final info = inspectApkLibraryLoaderDex(dex);
        targetCount += info.targetMethodCount;
        if (!info.hasTarget) continue;
        _check(
          info.isSupported && !info.alreadyPatched && targetCount == 1,
          'One structurally supported original loader DEX',
        );
        final inputSha = sha256.convert(dex).toString();
        final patched = patchApkLibraryLoaderDex(dex);
        final second = patchApkLibraryLoaderDex(patched);
        _check(
          sha256.convert(dex).toString() == inputSha,
          'DEX input unchanged',
        );
        _check(patched.length == dex.length, 'DEX layout size unchanged');
        _check(
          inspectApkLibraryLoaderDex(patched).alreadyPatched,
          'Patched DEX recognized',
        );
        _check(
          sha256.convert(patched).toString() ==
              sha256.convert(second).toString(),
          'DEX reinjection idempotent',
        );
        final instructionChanges = <int>[];
        for (var p = 32; p < dex.length; p++) {
          if (dex[p] != patched[p]) instructionChanges.add(p);
        }
        _check(
          instructionChanges.length == 4 &&
              instructionChanges.last - instructionChanges.first == 3,
          'Only the four-byte method prefix changes outside header digests',
        );
        final prefix = instructionChanges.first;
        _check(
          [
            0x12,
            0x10,
            0x0f,
            0,
          ].indexed.every((entry) => patched[prefix + entry.$1] == entry.$2),
          'Verified method returns true',
        );
        results.add({
          'apk': File(path).uri.pathSegments.last,
          'entry': entry.name,
          'profile': info.profileName,
          'version': info.version,
          'sourceSha256': inputSha,
          'patchedSha256': sha256.convert(patched).toString(),
          'bytes': dex.length,
          'inputUnchanged': true,
          'repeatedPatchAccepted': true,
          'changedInstructionBytes': instructionChanges.length,
        });
      }
      _check(targetCount == 1, 'Exactly one loader across all DEX files');
      if (checkBuild) {
        await _checkBuildCompatibility(
          source,
          rebuildResources: checkResources,
        );
        results.add({
          'apk': File(path).uri.pathSegments.last,
          'productionCodeCompatibility': true,
          if (checkResources) 'productionResourceCompatibility': true,
          'outputWrites': 0,
        });
      }
    } finally {
      await source.close();
    }
    final after = await File(path).stat();
    _check(
      before.size == after.size && before.modified == after.modified,
      'Source APK metadata unchanged',
    );
  }
  stdout.writeln(
    const JsonEncoder.withIndent('  ').convert({
      'mode':
          'Pure Dart; bounded ZIP reads; no game execution or output binaries',
      'passed': results.length,
      'results': results,
    }),
  );
}
