@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:c_editor/screens/apk_export/apk_build.dart';
import 'package:c_editor/screens/apk_export/apk_dex_apklib.dart';
import 'package:c_editor/screens/apk_export/apk_io.dart';
import 'package:c_editor/screens/apk_export/apk_rsb.dart';
import 'package:c_editor/screens/apk_export/apk_signing.dart';
import 'package:c_editor/screens/apk_export/apk_zip.dart';
import 'package:c_editor/screens/export/export_engine_base.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apk_core_smoke.dart' show MemoryApk, FixtureEntry, zip, put32;
import '../apk_native_locator_smoke.dart' show bindingLocatorFixture;
import 'apk_export_dex_apklib_test.dart' show ownedLibraryLoaderFixture;

Matcher _error(String code) =>
    isA<ApkExportException>().having((e) => e.code, 'code', code);

Uint8List _unknownElf({bool is64 = true}) {
  final bytes = Uint8List(256);
  final data = ByteData.sublistView(bytes);
  void u16(int at, int value) => data.setUint16(at, value, Endian.little);
  void u32(int at, int value) => data.setUint32(at, value, Endian.little);
  bytes.setRange(0, 7, [0x7f, 0x45, 0x4c, 0x46, is64 ? 2 : 1, 1, 1]);
  u16(16, 3);
  u16(18, is64 ? 183 : 40);
  u32(20, 1);
  if (is64) {
    u32(32, 64);
    u16(52, 64);
    u16(54, 56);
    u16(56, 1);
    u32(64, 1);
    u32(68, 5);
    u32(96, bytes.length);
    u32(104, bytes.length);
  } else {
    u32(28, 52);
    u16(40, 52);
    u16(42, 32);
    u16(44, 1);
    u32(52, 1);
    u32(68, bytes.length);
    u32(72, bytes.length);
    u32(76, 5);
  }
  return bytes;
}

void main() {
  late ApkHookPayload payload;
  late ApkSigningIdentity identity;
  final level = Uint8List.fromList([0x10, 0, 9, 7]);

  setUpAll(() async {
    identity = ApkSigningIdentity.generate();
    payload = ApkHookPayload(
      dex: await File(
        'lib/bundled_plugins/level_test_cplugin/assets/payload/hook.dex',
      ).readAsBytes(),
      arm32: Uint8List.fromList([3, 2]),
      arm64: Uint8List.fromList([6, 4]),
      originalCertificate: Uint8List(0),
    );
  });

  MemoryApk source(Map<String, Uint8List> libraries, Uint8List loader) =>
      MemoryApk(
        zip([
          FixtureEntry('AndroidManifest.xml', base64Decode(_manifest)),
          FixtureEntry('classes.dex', loader),
          FixtureEntry('assets/dynamic.rsb.smf', _dynamicFixture()),
          FixtureEntry(
            'assets/unchanged.bin',
            Uint8List.fromList([5, 4, 3, 2, 1]),
          ),
          for (final entry in libraries.entries)
            FixtureEntry('lib/${entry.key}/libSrc.so', entry.value),
        ]),
      );

  Future<ApkBuildReport> build(
    MemoryApk input,
    MemoryApk output, {
    bool Function()? isCancelled,
  }) => buildLevelTestApk(
    input,
    output,
    levels: {'egypt1.rton': level},
    payload: payload,
    identity: identity,
    isCancelled: isCancelled,
  );

  test('all proven ABIs and loader report an applied binding patch', () async {
    final libraries = {
      'arm64-v8a': bindingLocatorFixture(),
      'armeabi-v7a': bindingLocatorFixture(is64: false),
    };
    final loader = ownedLibraryLoaderFixture();
    final input = source(libraries, loader);
    final before = Uint8List.fromList(input.bytes);
    final output = MemoryApk();
    final report = await build(input, output);
    expect(report.bindingPatchApplied, isTrue);
    expect(
      ApkBuildReport.fromJson(report.toJson()).bindingPatchApplied,
      isTrue,
    );
    final archive = await ApkZipArchive.open(output);
    for (final entry in libraries.entries) {
      expect(
        await archive.readEntry('lib/${entry.key}/libSrc.so'),
        isNot(orderedEquals(entry.value)),
      );
    }
    expect(
      inspectApkLibraryLoaderDex(
        await archive.readEntry('classes.dex'),
      ).alreadyPatched,
      isTrue,
    );
    expect(input.bytes, orderedEquals(before));
  });

  test('one unknown ABI discards every native change and loader pin', () async {
    final libraries = {
      'arm64-v8a': bindingLocatorFixture(),
      'armeabi-v7a': _unknownElf(is64: false),
    };
    final loader = ownedLibraryLoaderFixture();
    final input = source(libraries, loader);
    final before = Uint8List.fromList(input.bytes);
    final output = MemoryApk();
    final report = await build(input, output);
    expect(report.bindingPatchApplied, isFalse);
    expect(
      ApkBuildReport.fromJson(report.toJson()).bindingPatchApplied,
      isFalse,
    );
    expect(report.replacedSlots, ['egypt1.rton']);
    expect(report.bytes, output.bytes.length);
    final archive = await ApkZipArchive.open(output);
    for (final entry in libraries.entries) {
      expect(
        await archive.readEntry('lib/${entry.key}/libSrc.so'),
        orderedEquals(entry.value),
      );
    }
    expect(await archive.readEntry('classes.dex'), orderedEquals(loader));
    expect(
      inspectApkLibraryLoaderDex(
        await archive.readEntry('classes.dex'),
      ).alreadyPatched,
      isFalse,
    );
    expect(await archive.readEntry('assets/unchanged.bin'), [5, 4, 3, 2, 1]);
    final dynamic = await archive.readEntry('assets/dynamic.rsb.smf');
    expect(inspectApkDynamic(dynamic).levelNames, contains('EGYPT1.RTON'));
    expect(dynamic.sublist(8192, 8192 + level.length), orderedEquals(level));
    expect(dynamic, isNot(orderedEquals(_dynamicFixture())));
    expect(input.bytes, orderedEquals(before));
  });

  test(
    'unrecognized loader discards otherwise verified native patches',
    () async {
      final native = bindingLocatorFixture();
      final loader = ownedLibraryLoaderFixture(unknownSelectorBody: true);
      final output = MemoryApk();
      final report = await build(source({'arm64-v8a': native}, loader), output);
      expect(report.bindingPatchApplied, isFalse);
      final archive = await ApkZipArchive.open(output);
      expect(
        await archive.readEntry('lib/arm64-v8a/libSrc.so'),
        orderedEquals(native),
      );
      expect(await archive.readEntry('classes.dex'), orderedEquals(loader));
    },
  );

  test(
    'already-pinned sources cannot silently claim an unpinned fallback',
    () async {
      final output = MemoryApk();
      await expectLater(
        build(
          source({
            'arm64-v8a': _unknownElf(),
          }, ownedLibraryLoaderFixture(patched: true)),
          output,
        ),
        throwsA(_error('unsupportedApk')),
      );
      expect(output.bytes, isEmpty);
    },
  );

  test(
    'an unrecognized already-pinned selector cannot enter normal fallback',
    () async {
      final loader = ownedLibraryLoaderFixture(
        patched: true,
        unknownSelectorBody: true,
      );
      final info = inspectApkLibraryLoaderDex(loader);
      expect(info.isSupported, isFalse);
      expect(info.alreadyPatched, isFalse);
      expect(info.selectorAlreadyPinned, isTrue);
      final output = MemoryApk();
      await expectLater(
        build(source({'arm64-v8a': bindingLocatorFixture()}, loader), output),
        throwsA(_error('unsupportedApk')),
      );
      expect(output.bytes, isEmpty);
    },
  );

  test(
    'a corrupt second ABI remains fatal after an unknown first ABI',
    () async {
      final output = MemoryApk();
      await expectLater(
        build(
          source({
            'arm64-v8a': _unknownElf(),
            'armeabi-v7a': Uint8List.fromList([1, 2, 3]),
          }, ownedLibraryLoaderFixture()),
          output,
        ),
        throwsA(_error('invalidApk')),
      );
      expect(output.bytes, isEmpty);
    },
  );

  test(
    'ABI mismatch is not treated as optional target incompatibility',
    () async {
      final output = MemoryApk();
      await expectLater(
        build(
          source({'armeabi-v7a': _unknownElf()}, ownedLibraryLoaderFixture()),
          output,
        ),
        throwsA(_error('unsupportedApk')),
      );
      expect(output.bytes, isEmpty);
    },
  );

  test('malformed DEX still fails when the native target is unknown', () async {
    final badLoader = ownedLibraryLoaderFixture()..last ^= 1;
    final output = MemoryApk();
    await expectLater(
      build(source({'arm64-v8a': _unknownElf()}, badLoader), output),
      throwsA(_error('invalidApk')),
    );
    expect(output.bytes, isEmpty);
  });

  test(
    'cancellation after an unknown ABI is never converted to fallback',
    () async {
      final output = MemoryApk();
      var checks = 0;
      await expectLater(
        build(
          source({
            'arm64-v8a': _unknownElf(),
            'armeabi-v7a': _unknownElf(is64: false),
          }, ownedLibraryLoaderFixture()),
          output,
          isCancelled: () => ++checks >= 4,
        ),
        throwsA(isA<ApkBuildCancelled>()),
      );
      expect(checks, greaterThanOrEqualTo(4));
      expect(output.bytes, isEmpty);
    },
  );

  test(
    'reports from older verified workers keep the legacy applied default',
    () {
      final report = ApkBuildReport(
        packageName: 'com.popcap.pvz2cthd.test',
        versionName: '4.3.2',
        versionCode: 1925,
        certificateSha256: 'test',
        replacedSlots: const ['egypt1.rton'],
        bytes: 1,
      );
      final legacy = Map<Object?, Object?>.from(report.toJson())
        ..remove('bindingPatchApplied');
      expect(ApkBuildReport.fromJson(legacy).bindingPatchApplied, isTrue);
      expect(
        ApkBuildReport.fromJson({
          ...legacy,
          'bindingPatchApplied': false,
        }).bindingPatchApplied,
        isFalse,
      );
    },
  );
}

Uint8List _dynamicFixture() {
  final rsb = Uint8List(12288);
  put32(rsb, 0, 0x72736231);
  put32(rsb, 4, 4);
  put32(rsb, 40, 1);
  put32(rsb, 44, 128);
  put32(rsb, 48, 204);
  put32(rsb, 72, 1);
  put32(rsb, 76, 512);
  put32(rsb, 80, 136);
  rsb.setRange(128, 136, ascii.encode('Packages'));
  put32(rsb, 256, 4096);
  put32(rsb, 260, 8192);
  final poolName = ascii.encode('Packages_AutoPool');
  rsb.setRange(512, 512 + poolName.length, poolName);
  put32(rsb, 640, 8192);
  final rsg = Uint8List.sublistView(rsb, 4096);
  put32(rsg, 0, 0x72736770);
  put32(rsg, 4, 4);
  put32(rsg, 20, 4096);
  put32(rsg, 24, 4096);
  put32(rsg, 28, 4096);
  put32(rsg, 32, 4096);
  put32(rsg, 40, 8192);
  put32(rsg, 76, 92);
  var at = 92;
  for (final unit in r'PACKAGES\LEVELS\EGYPT1.RTON'.codeUnits) {
    put32(rsg, at, unit);
    at += 4;
  }
  at += 4;
  put32(rsg, at + 8, 3);
  at += 12;
  put32(rsg, 72, at - 92);
  rsg.setRange(4096, 4099, [0x10, 0, 1]);
  return rsb;
}

// Synthetic HookApplication AXML: only metadata, no game assets or private data.
const _manifest =
    'AwAIAAADAAABABwAFAIAAA0AAAAAAAAAAAAAAFAAAAAAAAAAAAAAABQAAAAmAAAAWgAAAHQAAACCAAAA'
    'nAAAALAAAADOAAAA6AAAAPQAAABGAQAAngEAAAgAbQBhAG4AaQBmAGUAcwB0AAAABwBwAGEAYwBrAGEA'
    'ZwBlAAAAGABjAG8AbQAuAHAAbwBwAGMAYQBwAC4AcAB2AHoAMgBjAHQAaABkAC4AdABlAHMAdAAAAAsA'
    'dgBlAHIAcwBpAG8AbgBOAGEAbQBlAAAABQA0AC4AMwAuADAAAAALAHYAZQByAHMAaQBvAG4AQwBvAGQA'
    'ZQAAAAgAdQBzAGUAcwAtAHMAZABrAAAADQBtAGkAbgBTAGQAawBWAGUAcgBzAGkAbwBuAAAACwBhAHAA'
    'cABsAGkAYwBhAHQAaQBvAG4AAAAEAG4AYQBtAGUAAAAnAGMAbwBtAC4AdABhAGwAawB3AGUAYgAuAHMA'
    'ZQBjAHUAcgBpAHQAeQBwAGEAeQAuAEgAbwBvAGsAQQBwAHAAbABpAGMAYQB0AGkAbwBuAAAAKgBoAHQA'
    'dABwADoALwAvAHMAYwBoAGUAbQBhAHMALgBhAG4AZAByAG8AaQBkAC4AYwBvAG0ALwBhAHAAawAvAHIA'
    'ZQBzAC8AYQBuAGQAcgBvAGkAZAAAABEAZQB4AHQAcgBhAGMAdABOAGEAdABpAHYAZQBMAGkAYgBzAAAA'
    'AgEQAGAAAAABAAAA//////////8AAAAAFAAUAAMAAAAAAAAA/////wEAAAACAAAACAAAAwIAAAALAAAA'
    'AwAAAAQAAAAIAAADBAAAAAsAAAAFAAAA/////wgAABB2BwAAAgEQADgAAAABAAAA//////////8GAAAA'
    'FAAUAAEAAAAAAAAACwAAAAcAAAD/////CAAAEBgAAAACARAATAAAAAEAAAD//////////wgAAAAUABQA'
    'AgAAAAAAAAALAAAACQAAAAoAAAAIAAADCgAAAAsAAAAMAAAA/////wgAABL/////';
