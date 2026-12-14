// Shared synthetic ELF checks, runnable by both `dart run` and dart2js/Node.
// No game library or executable fixture is written or embedded.
import 'dart:typed_data';

import 'package:c_editor/screens/apk_export/apk_native_binding_patch.dart';

Uint8List _hex(String value) => Uint8List.fromList([
  for (var i = 0; i < value.length; i += 2)
    int.parse(value.substring(i, i + 2), radix: 16),
]);

/// A tiny independent reflection-registration model, not a redistributable ELF.
Uint8List bindingLocatorFixture({
  bool is64 = true,
  int imageBase = 0x10000,
  int shift = 0,
  bool patched = false,
  bool useAdrp = false,
}) {
  final bytes = Uint8List(0x1000 + shift);
  final view = ByteData.sublistView(bytes);
  void u16(int at, int value) => view.setUint16(at, value, Endian.little);
  void u32(int at, int value) => view.setUint32(at, value, Endian.little);
  void u64(int at, int value) {
    u32(at, value & 0xffffffff);
    u32(at + 4, value ~/ 0x100000000);
  }

  bytes.setRange(0, 7, [0x7f, 0x45, 0x4c, 0x46, is64 ? 2 : 1, 1, 1]);
  u16(16, 3);
  u16(18, is64 ? 183 : 40);
  u32(20, 1);
  final header = is64 ? 64 : 52, stride = is64 ? 56 : 32;
  if (is64) {
    u64(32, header);
    u16(52, header);
    u16(54, stride);
    u16(56, 2);
  } else {
    u32(28, header);
    u16(40, header);
    u16(42, stride);
    u16(44, 2);
  }
  void program(int at, int type, int offset, int size, int flags) {
    u32(at, type);
    if (is64) {
      u32(at + 4, flags);
      u64(at + 8, offset);
      u64(at + 16, imageBase + offset);
      u64(at + 32, size);
      u64(at + 40, size);
    } else {
      u32(at + 4, offset);
      u32(at + 8, imageBase + offset);
      u32(at + 16, size);
      u32(at + 20, size);
      u32(at + 24, flags);
    }
  }

  program(header, 1, 0, bytes.length, 5);
  const table = 0x180;
  final caller = 0x500 + shift, field = 0x600 + shift;
  final name = 0x300 + shift;
  bytes.setRange(name, name + 23, [...'S2C_ICloud_LoginResult'.codeUnits, 0]);
  final starts = [caller, field, 0x800 + shift];
  if (is64) {
    program(header + stride, 0x6474e550, table, 36, 4);
    u32(table, 0x3b031b01);
    u32(table + 8, starts.length);
    for (var i = 0; i < starts.length; i++) {
      u32(table + 12 + i * 8, (starts[i] - table) & 0xffffffff);
    }
    int adr(int at, int target, int reg) {
      final relative = (target - at) & 0x1fffff;
      return 0x10000000 | ((relative & 3) << 29) | ((relative >> 2) << 5) | reg;
    }

    if (useAdrp) {
      final pc = imageBase + caller;
      final target = imageBase + name;
      final pages = ((target ~/ 4096) - (pc ~/ 4096)) & 0x1fffff;
      u32(caller, 0x90000009 | ((pages & 3) << 29) | ((pages >> 2) << 5));
      u32(caller + 4, 0x91000129 | ((target & 4095) << 10));
    } else {
      u32(caller, 0xd503201f);
      u32(caller + 4, adr(caller + 4, name, 9));
    }
    const nameCopy = [
      0x52800588, // MOV w8, #44: two times the 22-byte string length.
      0x39005fff, // STRB wzr, [sp, #23]: terminating zero.
      0x3dc00120, // LDR q0, [x9]: first sixteen name bytes.
      0xf840e129, // LDUR x9, [x9, #14]: overlapping last eight bytes.
      0x390003e8, // STRB w8, [sp]: short-string header.
      0x3c8013e0, // STUR q0, [sp, #1].
      0xf800f3e9, // STUR x9, [sp, #15].
      0xf9400008, // LDR x8, [x0]: registry vtable.
      0xf9400d08, // LDR x8, [x8, #24]: registration method.
    ];
    for (final instruction in nameCopy.indexed) {
      u32(caller + 8 + instruction.$1 * 4, instruction.$2);
    }
    u32(caller + 44, 0xd503201f);
    u32(caller + 48, adr(caller + 48, field, 2));
    u32(caller + 52, 0x910003e1);
    u32(caller + 56, 0x52801003);
    u32(caller + 60, 0x2a1f03e4);
    u32(caller + 64, 0xd63f0100);
    final context = _hex(
      '4aac8e520b0180522a0da072e8830039281540f9eb230039ea1302b8e00314aa'
      '610080522200805200013fd6880240f9e40300aa082d40f9e2830091e00314aa'
      'e10313aa8315805200013fd6',
    );
    bytes.setRange(field + 64, field + 64 + context.length, context);
  } else {
    program(header + stride, 0x70000001, table, 24, 4);
    for (var i = 0; i < starts.length; i++) {
      u32(table + i * 8, (starts[i] - table - i * 8) & 0x7fffffff);
      u32(table + i * 8 + 4, 1);
    }
    u16(caller, 0x491f); // LDR r1, [PC, #124]
    u16(caller + 2, 0x230e); // String copy's 14-byte overlap stride.
    u16(caller + 4, 0x4a1f); // LDR r2, [PC, #124]
    u16(caller + 6, 0x4479); // ADD r1, PC
    u32(caller + 8, 0x0a03f961);
    u16(caller + 12, 0x447a); // ADD r2, PC
    const nameCopy = [
      0xf961, 0x274f, // VLD1: overlapping final eight bytes into d18.
      0x4601, // MOV r1, r0: allocated name buffer.
      0xf941, 0x0a03, // VST1: first sixteen bytes, advance r1 by r3.
      0x2300, // MOVS r3, #0.
      0xf941, 0x270f, // VST1: last eight bytes.
      0x2121, 0x9102, // String allocation metadata at sp+8.
      0x6821, // LDR r1, [r4]: registry vtable.
      0x7583, // STRB r3, [r0, #22]: terminating zero.
      0x9004, // STR r0, [sp, #16]: name buffer.
      0x2016, // MOVS r0, #22: name length.
      0xf8d1, 0xc00c, // LDR r12, [r1, #12]: registration method.
      0x9003, // STR r0, [sp, #12]: store the length, not the vtable.
      0xa902, // ADD r1, sp, #8: string argument.
      0x9300, // STR r3, [sp]: final argument zero.
      0x4620, // MOV r0, r4: registry argument.
      0x2380, // MOVS r3, #128: object size.
      0x47e0, // BLX r12.
    ];
    for (final instruction in nameCopy.indexed) {
      u16(caller + 14 + instruction.$1 * 2, instruction.$2);
    }
    u32(caller + 128, (name - caller - 10) & 0xffffffff);
    u32(caller + 132, (field + 1 - caller - 16) & 0xffffffff);
    final context = _hex(
      '47f26250c0f26900cdf811002868436908208df8040028460321012298472968'
      'ce6a04aa0090284649466823b047',
    );
    bytes.setRange(field + 64, field + 64 + context.length, context);
  }
  if (patched) {
    bytes.setRange(
      field + 64,
      field + 68,
      _hex(is64 ? '0a008052' : '40f20000'),
    );
  }
  return bytes;
}

void _check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void checkBindingLocatorSmoke() {
  for (final is64 in [false, true]) {
    final abi = is64 ? 'arm64-v8a' : 'armeabi-v7a';
    for (final shift in [0, 0x60]) {
      for (final base in [0x10000, 0x70000000]) {
        final original = bindingLocatorFixture(
          is64: is64,
          shift: shift,
          imageBase: base,
          useAdrp: is64,
        );
        final before = Uint8List.fromList(original);
        final result = patchApkNativeBindingLibrary(original, abi: abi);
        _check(!result.alreadyPatched, 'New structure recognized: $abi');
        final expected = bindingLocatorFixture(
          is64: is64,
          shift: shift,
          imageBase: base,
          useAdrp: is64,
          patched: true,
        );
        _check(
          result.bytes.indexed.every((pair) => pair.$2 == expected[pair.$1]),
          'Only the field-name instruction changes: $abi',
        );
        _check(
          original.indexed.every((pair) => pair.$2 == before[pair.$1]),
          'Input remains unchanged: $abi',
        );
        final again = patchApkNativeBindingLibrary(result.bytes, abi: abi);
        _check(again.alreadyPatched, 'Idempotent structure: $abi');
      }
    }
    void rejected(Uint8List bytes, String detail) {
      final before = Uint8List.fromList(bytes);
      var unsupported = false;
      try {
        patchApkNativeBindingLibrary(bytes, abi: abi);
      } on ApkNativeBindingUnsupportedException {
        unsupported = true;
      }
      _check(unsupported, 'Unproved structure is rejected: $abi/$detail');
      _check(
        bytes.indexed.every((pair) => pair.$2 == before[pair.$1]),
        'Rejected input remains unchanged: $abi/$detail',
      );
    }

    rejected(bindingLocatorFixture(is64: is64)..[0x300] ^= 1, 'wrong type');
    final duplicate = bindingLocatorFixture(is64: is64);
    final length = is64 ? 76 : 46;
    duplicate.setRange(
      0x700,
      0x700 + length,
      duplicate.sublist(0x640, 0x640 + length),
    );
    rejected(duplicate, 'duplicate field');
    final missingIndex = bindingLocatorFixture(is64: is64);
    ByteData.sublistView(
      missingIndex,
    ).setUint32(is64 ? 120 : 84, 0, Endian.little);
    rejected(missingIndex, 'no unwind index');
    final wrongCallback = bindingLocatorFixture(is64: is64);
    if (is64) {
      wrongCallback[0x530] = (wrongCallback[0x530] & 0xe0) | 3;
    } else {
      wrongCallback[0x505] = 0x4b;
    }
    rejected(wrongCallback, 'wrong callback register');
    final distantName = bindingLocatorFixture(is64: is64);
    final distantView = ByteData.sublistView(distantName);
    if (is64) {
      distantView.setUint32(0x530, 0, Endian.little);
      const relative = (0x600 - 0x5d0) & 0x1fffff;
      distantView.setUint32(
        0x5d0,
        0x10000002 | ((relative & 3) << 29) | ((relative >> 2) << 5),
        Endian.little,
      );
    } else {
      distantView.setUint16(0x50c, 0, Endian.little);
      distantView.setUint16(0x5c0, 0x4a0b, Endian.little);
      distantView.setUint16(0x5c2, 0x447a, Endian.little);
      distantView.setUint32(0x5f0, 0x601 - 0x5c6, Endian.little);
    }
    rejected(distantName, 'distant decoy type name in the same function');
    final lateName = bindingLocatorFixture(is64: is64);
    final lateView = ByteData.sublistView(lateName);
    if (is64) {
      lateView.setUint32(0x504, 0, Endian.little);
      const relative = (0x300 - 0x580) & 0x1fffff;
      lateView.setUint32(
        0x580,
        0x10000009 | ((relative & 3) << 29) | ((relative >> 2) << 5),
        Endian.little,
      );
    } else {
      lateView.setUint16(0x500, 0, Endian.little);
      lateView.setUint16(0x580, 0x490f, Endian.little);
      lateView.setUint16(0x582, 0x4479, Endian.little);
      lateView.setUint32(0x5c0, (0x300 - 0x586) & 0xffffffff, Endian.little);
    }
    rejected(lateName, 'unrelated type name after the callback');
    final clobbered = bindingLocatorFixture(is64: is64);
    ByteData.sublistView(clobbered).setUint32(
      is64 ? 0x508 : 0x50e,
      is64 ? 0xaa0003e9 : 0xbf004602,
      Endian.little,
    );
    rejected(clobbered, 'name or callback register clobbered before use');
    final interveningCall = bindingLocatorFixture(is64: is64);
    ByteData.sublistView(interveningCall).setUint32(
      is64 ? 0x508 : 0x50e,
      is64 ? 0x94000000 : 0xf800f000,
      Endian.little,
    );
    rejected(interveningCall, 'intervening registration call');
    final unaligned = bindingLocatorFixture(is64: is64);
    unaligned.setRange(
      0x641,
      0x641 + length,
      unaligned.sublist(0x640, 0x640 + length),
    );
    unaligned[0x640] = 0;
    rejected(unaligned, 'unaligned instruction');
    final outsideExecutable = bindingLocatorFixture(is64: is64);
    final outsideView = ByteData.sublistView(outsideExecutable);
    outsideView.setUint32(is64 ? 68 : 76, 4, Endian.little);
    rejected(outsideExecutable, 'nonexecutable field');
  }
}

void main() {
  checkBindingLocatorSmoke();
  // ignore: avoid_print
  print('Structural binding locator VM/JS checks passed');
}
