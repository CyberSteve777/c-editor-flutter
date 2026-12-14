import 'dart:typed_data';

import 'package:c_editor/screens/apk_export/apk_native_binding_patch.dart';
import 'package:c_editor/screens/export/export_engine_base.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apk_native_locator_smoke.dart' show checkBindingLocatorSmoke;

// Valid minimal ELF metadata, unrelated to any game binary or supported SHA.
Uint8List _unknownElf() {
  final bytes = Uint8List(256);
  final v = ByteData.sublistView(bytes);
  bytes.setRange(0, 7, [0x7f, 0x45, 0x4c, 0x46, 2, 1, 1]);
  void u16(int p, int value) => v.setUint16(p, value, Endian.little);
  void u32(int p, int value) => v.setUint32(p, value, Endian.little);
  u16(16, 3);
  u16(18, 183);
  u32(20, 1);
  u32(32, 64);
  u16(52, 64);
  u16(54, 56);
  u16(56, 2);
  u32(64, 1);
  u32(68, 5);
  u32(96, bytes.length);
  u32(104, bytes.length);
  u32(120, 4);
  u32(128, 176);
  u32(152, 36);
  u32(160, 36);
  u32(176, 4);
  u32(180, 20);
  u32(184, 3);
  bytes.setRange(188, 192, [0x47, 0x4e, 0x55, 0]);
  bytes.fillRange(192, 212, 0x11);
  // An attractive short pattern must never make an unrelated ELF supported.
  bytes.setRange(224, 228, [0x4a, 0xac, 0x8e, 0x52]);
  return bytes;
}

Matcher _code(String code) =>
    isA<ApkExportException>().having((e) => e.code, 'code', code);

void main() {
  test('type-linked registration survives shifted builds on both ABIs', () {
    checkBindingLocatorSmoke();
  });
  test(
    'unknown ELF with a patch pattern is rejected without changing input',
    () {
      final source = _unknownElf();
      final before = Uint8List.fromList(source);
      expect(
        () => patchApkNativeBindingLibrary(source, abi: 'arm64-v8a'),
        throwsA(_code('unsupportedApk')),
      );
      expect(source, orderedEquals(before));
    },
  );
  test(
    'ABI mismatch is rejected rather than treating another ABI as a match',
    () {
      final source = _unknownElf();
      expect(
        () => patchApkNativeBindingLibrary(source, abi: 'armeabi-v7a'),
        throwsA(_code('unsupportedApk')),
      );
    },
  );
  test(
    'truncated ELF and out-of-bounds notes are invalid and never mutated',
    () {
      final source = _unknownElf();
      ByteData.sublistView(source).setUint32(180, 0xfffffffc, Endian.little);
      final before = Uint8List.fromList(source);
      for (final bad in [
        Uint8List(0),
        Uint8List.fromList([0x7f, 0x45]),
        source,
      ]) {
        expect(
          () => patchApkNativeBindingLibrary(bad, abi: 'arm64-v8a'),
          throwsA(_code('invalidApk')),
        );
      }
      expect(source, orderedEquals(before));
    },
  );
}
