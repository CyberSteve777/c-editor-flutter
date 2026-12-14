import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../export/export_engine_base.dart' show ApkExportException;
import 'apk_dex_apklib.dart';
import 'apk_io.dart';
import 'apk_manifest.dart';
import 'apk_native_binding_patch.dart';
import 'apk_rsb.dart';
import 'apk_signing.dart';
import 'apk_storage.dart';
import 'apk_zip.dart';

/// The small, publicly redistributable compatibility payload. Never a key.
class ApkHookPayload {
  const ApkHookPayload({
    required this.dex,
    required this.arm32,
    required this.arm64,
    required this.originalCertificate,
  });
  final Uint8List dex;
  final Uint8List arm32;
  final Uint8List arm64;
  final Uint8List originalCertificate;

  Map<String, Object> toMessage() => {
    'dex': dex,
    'arm32': arm32,
    'arm64': arm64,
    'originalCertificate': originalCertificate,
  };
  factory ApkHookPayload.fromMessage(Map<Object?, Object?> value) =>
      ApkHookPayload(
        dex: value['dex'] as Uint8List,
        arm32: value['arm32'] as Uint8List,
        arm64: value['arm64'] as Uint8List,
        originalCertificate: value['originalCertificate'] as Uint8List,
      );
}

class ApkBuildReport {
  const ApkBuildReport({
    required this.packageName,
    required this.versionName,
    required this.versionCode,
    required this.certificateSha256,
    required this.replacedSlots,
    required this.bytes,
    this.bindingPatchApplied = true,
  });
  final String packageName;
  final String versionName;
  final int versionCode;
  final String certificateSha256;
  final List<String> replacedSlots;
  final int bytes;
  final bool bindingPatchApplied;

  Map<String, Object> toJson() => {
    'packageName': packageName,
    'versionName': versionName,
    'versionCode': versionCode,
    'certificateSha256': certificateSha256,
    'replacedSlots': replacedSlots,
    'bytes': bytes,
    'bindingPatchApplied': bindingPatchApplied,
  };
  factory ApkBuildReport.fromJson(Map<Object?, Object?> value) =>
      ApkBuildReport(
        packageName: value['packageName'] as String,
        versionName: value['versionName'] as String,
        versionCode: value['versionCode'] as int,
        certificateSha256: value['certificateSha256'] as String,
        replacedSlots: (value['replacedSlots'] as List).cast<String>(),
        bytes: value['bytes'] as int,
        bindingPatchApplied: value['bindingPatchApplied'] as bool? ?? true,
      );
}

const _dynamicLimit = 256 * 1024 * 1024;

/// Only small synthetic ZIP/signing regressions inject this seam. All engines
/// omit it, so real exports always verify the selected game's code and apply
/// the optional binding patch only when every native/loader target is proven.
typedef ApkGameCodePatcherForTesting =
    Future<Map<String, Uint8List>> Function(
      ApkZipArchive archive,
      ApkCancellationCheck? isCancelled,
    );

/// Shared VM/JS pipeline. The source is read-only; only [output] is changed.
Future<ApkBuildReport> buildLevelTestApk(
  ApkReader source,
  ApkFile output, {
  required Map<String, Uint8List> levels,
  required ApkHookPayload payload,
  required ApkSigningIdentity identity,
  ApkProgress? onProgress,
  ApkCancellationCheck? isCancelled,
  Future<void> Function(int requiredBytes)? checkOutputSpace,
  ApkGameCodePatcherForTesting? gameCodePatcherForTesting,
}) async {
  void progress(double value, String phase) {
    checkApkCancellation(isCancelled);
    onProgress?.call(value, phase);
  }

  progress(0, 'inspectingApk');
  if (levels.isEmpty) throw const ApkExportException('missingLevelSlot');
  final archive = await ApkZipArchive.open(source);
  if (!archive.contains('AndroidManifest.xml') ||
      !archive.contains('assets/dynamic.rsb.smf')) {
    throw const ApkExportException(
      'unsupportedApk',
      'Missing AndroidManifest.xml or assets/dynamic.rsb.smf',
    );
  }
  final manifestBytes = await archive.readEntry(
    'AndroidManifest.xml',
    maxBytes: 4 * 1024 * 1024,
  );
  final manifest = ApkManifest.parse(manifestBytes);
  if (!manifest.packageName.startsWith('com.popcap.pvz2cthd') ||
      manifest.minSdk < 24 ||
      manifest.extractNativeLibs == false) {
    throw ApkExportException(
      'unsupportedApk',
      'Unsupported manifest: package=${manifest.packageName}, '
          'minSdk=${manifest.minSdk}, '
          'extractNativeLibs=${manifest.extractNativeLibs}',
    );
  }
  // Confirm that the supplied original certificate is present in the original
  // signing material before installing a certificate-specific query adapter.
  // This is a compatibility check, not a claim of authenticating the source.
  if (manifest.applicationName != hookedTestApplication &&
      !await _containsOriginalCertificate(
        archive,
        source,
        payload.originalCertificate,
      )) {
    throw const ApkExportException(
      'unsupportedApk',
      'Original game certificate not found in APK signing material',
    );
  }
  final originalApplication = await _verifyApplicationEntry(
    archive,
    manifest.applicationName,
    isCancelled,
  );
  final dexName = await _hookDexName(archive, isCancelled);
  final supportedAbis = <String, Uint8List>{
    if (archive.contains('lib/armeabi-v7a/libSrc.so'))
      'lib/armeabi-v7a/libSignatureHook.so': payload.arm32,
    if (archive.contains('lib/arm64-v8a/libSrc.so'))
      'lib/arm64-v8a/libSignatureHook.so': payload.arm64,
  };
  if (supportedAbis.isEmpty) {
    throw const ApkExportException(
      'unsupportedApk',
      'Missing lib/armeabi-v7a/libSrc.so and lib/arm64-v8a/libSrc.so',
    );
  }
  final gameCode = gameCodePatcherForTesting == null
      ? await _patchSelectedGameCode(archive, isCancelled)
      : _GameCodePatch(
          await gameCodePatcherForTesting(archive, isCancelled),
          bindingPatchApplied: true,
        );
  checkApkCancellation(isCancelled);
  progress(0.06, 'unpackingRsb');
  final dynamic = await _patchDynamic(archive, levels, (value, phase) {
    progress(0.06 + value * 0.4, phase);
  });
  final replacements = <String, Uint8List>{
    'AndroidManifest.xml': manifest.withTestingApplication(
      expectedApplication: originalApplication,
    ),
    'assets/dynamic.rsb.smf': dynamic,
    'assets/dynamic.rsb.tag.smf': Uint8List.fromList(
      ascii.encode(md5.convert(dynamic).toString().toUpperCase()),
    ),
    dexName: payload.dex,
    ...supportedAbis,
    ...gameCode.replacements,
  };
  final expected = {
    for (final entry in replacements.entries)
      entry.key: sha256.convert(entry.value).toString(),
  };
  if (checkOutputSpace != null) {
    final previousSizes = {
      for (final entry in archive.entries) entry.name: entry.compressedSize,
    };
    final requiredBytes = estimatePatchedApkOutputBytes(await source.length(), [
      for (final entry in replacements.entries)
        (previousSizes[entry.key] ?? 0, entry.value.length),
    ]);
    await checkOutputSpace(requiredBytes);
    checkApkCancellation(isCancelled);
  }
  progress(0.46, 'writingApk');
  await archive.rewrite(
    output,
    replacements,
    onProgress: (value, _) => progress(0.46 + value * 0.29, 'writingApk'),
    isCancelled: isCancelled,
  );
  progress(0.75, 'signing');
  await signApkV2(
    output,
    identity,
    onProgress: (value, _) => progress(0.75 + value * 0.22, 'signing'),
    isCancelled: isCancelled,
  );
  await output.flush();
  progress(0.97, 'verifyingApk');
  final finalArchive = await ApkZipArchive.open(output);
  for (final entry in expected.entries) {
    checkApkCancellation(isCancelled);
    final bytes = await finalArchive.readEntry(
      entry.key,
      maxBytes: _dynamicLimit,
    );
    if (sha256.convert(bytes).toString() != entry.value) {
      throw const ApkExportException('signing');
    }
  }
  final finalManifest = ApkManifest.parse(
    await finalArchive.readEntry('AndroidManifest.xml'),
  );
  if (finalManifest.applicationName != hookedTestApplication ||
      finalManifest.packageName != manifest.packageName) {
    throw const ApkExportException('signing');
  }
  progress(1, 'verifyingApk');
  return ApkBuildReport(
    packageName: manifest.packageName,
    versionName: manifest.versionName,
    versionCode: manifest.versionCode,
    certificateSha256: identity.certificateSha256,
    replacedSlots: levels.keys.toList(growable: false),
    bytes: await output.length(),
    bindingPatchApplied: gameCode.bindingPatchApplied,
  );
}

/// The payload retains TwApplication initialization. Additional API 24+ channel
/// wrappers may be removed only after their complete lifecycle bodies and
/// absence of explicit external type dependencies have been checked.
Future<String> _verifyApplicationEntry(
  ApkZipArchive archive,
  String applicationName,
  ApkCancellationCheck? isCancelled,
) async {
  if (applicationName == originalTestApplication ||
      applicationName == hookedTestApplication) {
    return applicationName;
  }
  final dexEntries = archive.entries
      .where((entry) => RegExp(r'^classes(\d*)\.dex$').hasMatch(entry.name))
      .toList(growable: false);
  final classes = <String, ApkApplicationClassInspection>{};
  Future<ApkApplicationClassInspection> findClass(String name) async {
    if (classes.containsKey(name)) return classes[name]!;
    ApkApplicationClassInspection? found;
    for (final entry in dexEntries) {
      checkApkCancellation(isCancelled);
      final inspected = inspectApkApplicationWrapper(
        await archive.readEntry(entry.name, maxBytes: 32 * 1024 * 1024),
        applicationName: name,
      );
      if (inspected == null) continue;
      if (found != null) {
        throw ApkExportException(
          'unsupportedApk',
          'Duplicate Application definition: $name',
        );
      }
      found = inspected;
    }
    if (found == null) {
      throw ApkExportException(
        'unsupportedApk',
        'Missing Application definition: $name',
      );
    }
    classes[name] = found;
    return found;
  }

  final wrappers = <String>{};
  var current = applicationName;
  while (current != originalTestApplication) {
    if (current.isEmpty || wrappers.length >= 16 || !wrappers.add(current)) {
      throw const ApkExportException(
        'unsupportedApk',
        'Invalid Application inheritance chain',
      );
    }
    final inspected = await findClass(current);
    if (!inspected.isTransparent || inspected.superClassName == null) {
      throw ApkExportException(
        'unsupportedApk',
        'Unsupported Application initializer: $current '
            '(${inspected.rejectionReason ?? 'unknown superclass'})',
      );
    }
    current = inspected.superClassName!;
  }
  // A superclass reference alone does not establish that the base is present.
  await findClass(originalTestApplication);
  for (final entry in dexEntries) {
    checkApkCancellation(isCancelled);
    if (hasApkApplicationWrapperDependencies(
      await archive.readEntry(entry.name, maxBytes: 32 * 1024 * 1024),
      applicationNames: wrappers,
    )) {
      throw const ApkExportException(
        'unsupportedApk',
        'Application wrapper has external type dependencies',
      );
    }
  }
  return applicationName;
}

class _GameCodePatch {
  const _GameCodePatch(this.replacements, {required this.bindingPatchApplied});

  final Map<String, Uint8List> replacements;
  final bool bindingPatchApplied;
}

Future<_GameCodePatch> _patchSelectedGameCode(
  ApkZipArchive archive,
  ApkCancellationCheck? isCancelled,
) async {
  final replacements = <String, Uint8List>{};
  final nativeName = RegExp(r'^lib/([^/]+)/libSrc\.so$');
  var nativeCount = 0;
  var canApply = true;
  String? knownVersion;
  for (final entry in archive.entries) {
    final match = nativeName.firstMatch(entry.name);
    if (match == null) continue;
    checkApkCancellation(isCancelled);
    nativeCount++;
    final bytes = await archive.readEntry(entry.name, maxBytes: _dynamicLimit);
    try {
      final result = patchApkNativeBindingLibrary(bytes, abi: match[1]!);
      // Structural matches prove the patch target, not the game's version.
      // Retain the mixed-version check when exact legacy profiles do know it.
      if (result.version != 'structural') {
        if (knownVersion != null && knownVersion != result.version) {
          throw const ApkExportException(
            'unsupportedApk',
            'Mixed native versions',
          );
        }
        knownVersion = result.version;
      }
      if (canApply) replacements[entry.name] = result.bytes;
    } on ApkNativeBindingUnsupportedException {
      // Keep validating every other ABI. An unrecognized target is optional;
      // a corrupt ELF, wrong ABI, cancellation or I/O error is still fatal.
      canApply = false;
      replacements.clear();
    }
  }
  if (nativeCount == 0) {
    throw const ApkExportException(
      'unsupportedApk',
      'Missing game native library',
    );
  }
  var loaderCount = 0;
  var loaderAlreadyPinned = false;
  for (final entry in archive.entries) {
    if (!RegExp(r'^classes(\d*)\.dex$').hasMatch(entry.name)) continue;
    checkApkCancellation(isCancelled);
    final bytes = await archive.readEntry(
      entry.name,
      maxBytes: 32 * 1024 * 1024,
    );
    final info = inspectApkLibraryLoaderDex(bytes);
    loaderAlreadyPinned |= info.selectorAlreadyPinned || info.alreadyPatched;
    if (!info.hasTarget) continue;
    loaderCount += info.targetMethodCount;
    // Channel SDK changes may relocate the DEX without changing the verified
    // loader logic. Native build compatibility is checked independently above.
    if (!info.isSupported || loaderCount != 1) {
      canApply = false;
      replacements.clear();
    }
    if (canApply) {
      replacements[entry.name] = patchApkLibraryLoaderDex(bytes);
    }
  }
  if (loaderCount != 1) {
    canApply = false;
  }
  if (!canApply && loaderAlreadyPinned) {
    throw const ApkExportException(
      'unsupportedApk',
      'Cannot preserve normal game updates: the selected APK already pins '
          'libSrc.so, but its binding patch cannot be verified',
    );
  }
  checkApkCancellation(isCancelled);
  // Native changes and APK-only loader selection are one optional operation.
  // Never pin normal hot updates when any ABI or loader could not be patched.
  return _GameCodePatch(
    canApply ? replacements : const {},
    bindingPatchApplied: canApply,
  );
}

Future<Uint8List> _patchDynamic(
  ApkZipArchive archive,
  Map<String, Uint8List> levels,
  ApkProgress progress,
) async {
  final original = await archive.readEntry(
    'assets/dynamic.rsb.smf',
    maxBytes: _dynamicLimit,
  );
  final info = inspectApkDynamic(original);
  final available = info.levelNames.map((name) => name.toUpperCase()).toSet();
  for (final name in levels.keys) {
    final slot = name.replaceAll('\\', '/').split('/').last.toUpperCase();
    if (!available.contains(slot)) {
      throw ApkExportException('missingLevelSlot', slot);
    }
  }
  return patchApkDynamic(
    original,
    levels,
    onProgress: (value, _) => progress(
      value,
      value < 0.1
          ? 'unpackingRsg'
          : value < 0.4
          ? 'injecting'
          : 'repackingRsg',
    ),
  );
}

bool _hasBytes(Uint8List bytes, Uint8List needle) {
  if (needle.isEmpty) return false;
  var from = 0;
  while (from < bytes.length) {
    final at = bytes.indexOf(needle.first, from);
    if (at < 0 || at + needle.length > bytes.length) return false;
    var equal = true;
    for (var i = 1; i < needle.length; i++) {
      if (bytes[at + i] != needle[i]) {
        equal = false;
        break;
      }
    }
    if (equal) return true;
    from = at + 1;
  }
  return false;
}

Future<bool> _containsOriginalCertificate(
  ApkZipArchive archive,
  ApkReader source,
  Uint8List certificate,
) async {
  if (certificate.isEmpty) return false;
  for (final entry in archive.entries) {
    if (entry.name.toUpperCase().startsWith('META-INF/') &&
        entry.name.toUpperCase().endsWith('.RSA')) {
      if (_hasBytes(
        await archive.readEntry(entry.name, maxBytes: 4 * 1024 * 1024),
        certificate,
      )) {
        return true;
      }
    }
  }
  final layout = await readApkZipLayout(source);
  final length = layout.centralDirectoryOffset - layout.signingBlockOffset;
  if (length <= 0 || length > 4 * 1024 * 1024) return false;
  return _hasBytes(
    await readApkExact(source, layout.signingBlockOffset, length),
    certificate,
  );
}

Future<String> _hookDexName(
  ApkZipArchive archive,
  ApkCancellationCheck? cancelled,
) async {
  final pattern = RegExp(r'^classes(\d*)\.dex$');
  final dexEntries = <ApkZipEntry>[];
  var maximum = 0;
  for (final entry in archive.entries) {
    final match = pattern.firstMatch(entry.name);
    if (match == null) continue;
    final suffix = match[1]!;
    final number = suffix.isEmpty ? 1 : int.tryParse(suffix);
    if (number == null ||
        number < 1 ||
        entry.name != (number == 1 ? 'classes.dex' : 'classes$number.dex')) {
      throw const ApkExportException('unsupportedApk');
    }
    dexEntries.add(entry);
    if (number > maximum) maximum = number;
  }
  // ART stops reading at the first absent classesN.dex. A gap would leave a
  // wrapper appended after the maximum number invisible to the class loader.
  if (dexEntries.isEmpty || maximum != dexEntries.length) {
    throw const ApkExportException('unsupportedApk');
  }
  String? existing;
  for (final entry in dexEntries) {
    checkApkCancellation(cancelled);
    final bytes = await archive.readEntry(
      entry.name,
      maxBytes: 32 * 1024 * 1024,
    );
    final count = _dexHookClassCount(bytes);
    if (count > 0) {
      // Only replace a DEX containing our one wrapper; never drop other classes.
      if (existing != null ||
          count != 1 ||
          ByteData.sublistView(bytes).getUint32(96, Endian.little) != 1) {
        throw const ApkExportException('unsupportedApk');
      }
      existing = entry.name;
    }
  }
  return existing ?? 'classes${maximum + 1}.dex';
}

int _dexHookClassCount(Uint8List bytes) {
  if (bytes.length < 112 ||
      ascii.decode(bytes.sublist(0, 4), allowInvalid: true) != 'dex\n') {
    throw const ApkExportException('invalidApk');
  }
  final view = ByteData.sublistView(bytes);
  int u32(int at) => view.getUint32(at, Endian.little);
  final stringCount = u32(56), stringStart = u32(60);
  final typeCount = u32(64), typeStart = u32(68);
  final classCount = u32(96), classStart = u32(100);
  if (stringStart + stringCount * 4 > bytes.length ||
      typeStart + typeCount * 4 > bytes.length ||
      classStart + classCount * 32 > bytes.length) {
    throw const ApkExportException('invalidApk');
  }
  final target = ascii.encode('Lcom/talkweb/securitypay/HookApplication;');
  final stringIds = <int>{};
  for (var i = 0; i < stringCount; i++) {
    var p = u32(stringStart + i * 4);
    if (p >= bytes.length) throw const ApkExportException('invalidApk');
    var lengthBytes = 0;
    while (p < bytes.length && bytes[p++] & 128 != 0) {
      if (++lengthBytes > 4) throw const ApkExportException('invalidApk');
    }
    if (p + target.length >= bytes.length || bytes[p + target.length] != 0) {
      continue;
    }
    var equal = true;
    for (var j = 0; j < target.length; j++) {
      if (bytes[p + j] != target[j]) {
        equal = false;
        break;
      }
    }
    if (equal) stringIds.add(i);
  }
  final types = <int>{};
  for (var i = 0; i < typeCount; i++) {
    if (stringIds.contains(u32(typeStart + i * 4))) types.add(i);
  }
  var found = 0;
  for (var i = 0; i < classCount; i++) {
    if (types.contains(u32(classStart + i * 32))) found++;
  }
  return found;
}
