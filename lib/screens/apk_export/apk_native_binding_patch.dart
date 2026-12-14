import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../export/export_engine_base.dart' show ApkExportException;

/// A copy of the selected APK library, never a bundled replacement game ELF.
class ApkNativeBindingPatch {
  const ApkNativeBindingPatch({
    required this.bytes,
    required this.version,
    required this.profileName,
    required this.alreadyPatched,
  });

  final Uint8List bytes;
  final String version;
  final String profileName;
  final bool alreadyPatched;
}

/// A valid game library whose binding patch target cannot be proved.
/// Callers may keep the original library and its normal update loader.
class ApkNativeBindingUnsupportedException extends ApkExportException {
  const ApkNativeBindingUnsupportedException(String detail)
    : super('unsupportedApk', detail);
}

class _Profile {
  const _Profile(
    this.version,
    this.abi,
    this.length,
    this.originalSha,
    this.patchedSha,
    this.buildId,
    this.offset,
  );
  final String version;
  final String abi;
  final int length;
  final String originalSha;
  final String patchedSha;
  final String buildId;
  final int offset;
}

// Type-scoped S2C_ICloud_LoginResult.bui registration sites. These are not the
// first occurrences of the short instruction pattern in an arbitrary library.
const _profiles = [
  _Profile(
    '4.3.0',
    'arm64-v8a',
    101759568,
    'a16dd0b856223b5760f0844231b89b9e9fa4289541daaeb2db9b9160fc542967',
    '0ff95a6e74f8589bfed58e848e5b351d9a16c7e5deb3114a6224bdcc898b975c',
    'd1c7a18400e7a2bef4dcfff282cfcf80ed421723',
    0x230ea64,
  ),
  _Profile(
    '4.3.0',
    'armeabi-v7a',
    65597240,
    '51bc1ea3290e123e120f4b8ea45d6aafe7a0782f2d2accb582020542279a42ad',
    '333225608eb6b7585c495d8581b5afeb41411aabc84dbd3280087bc6b61c9f74',
    'ea4d73a113a8a9fde09af915e435c7cca207c1fe',
    0xfc5b08,
  ),
  _Profile(
    '4.3.2',
    'arm64-v8a',
    104534176,
    '6c33c8f241730b8fe004122be8ab5aa239b1138b609bbd8819e4e8f12a6273ec',
    'bcc0dc8b52a0cce5daa383028817d3dcec5804b8ff80304afe5f3338d928a9ae',
    'd5c3aa46f6cf1a64819fe659b0e6b145ee46c6a4',
    0x23d34d0,
  ),
  _Profile(
    '4.3.2',
    'armeabi-v7a',
    67524296,
    '0678c80fb5cc2f7d574c9bd3467f8d5e38ec5de3b1c0067bccb7593b48bafdf9',
    '1f62365aabdc790bb6fff1e2674e46bfb5300c5ee892850f915cdaf25a791bdb',
    '41ca94c62634dfb50b1e7dd14ea7b19b4addbf01',
    0x1026db8,
  ),
];

Uint8List _hex(String text) => Uint8List.fromList([
  for (var p = 0; p < text.length; p += 2)
    int.parse(text.substring(p, p + 2), radix: 16),
]);

bool _equalAt(Uint8List bytes, int offset, Uint8List expected) {
  if (offset < 0 || offset + expected.length > bytes.length) return false;
  for (var i = 0; i < expected.length; i++) {
    if (bytes[offset + i] != expected[i]) return false;
  }
  return true;
}

int _occurrences(Uint8List bytes, Uint8List needle) {
  var count = 0;
  var at = 0;
  while (at < bytes.length) {
    at = bytes.indexOf(needle.first, at);
    if (at < 0) return count;
    if (_equalAt(bytes, at, needle) && ++count > 1) return count;
    at++;
  }
  return count;
}

class _Elf {
  _Elf(this.bytes, this.abi) : view = ByteData.sublistView(bytes) {
    if (bytes.length < 52 ||
        !_equalAt(bytes, 0, _hex('7f454c46')) ||
        bytes[5] != 1 ||
        bytes[6] != 1) {
      _invalid();
    }
    final elfClass = bytes[4];
    if (elfClass != 1 && elfClass != 2) _invalid();
    is64 = elfClass == 2;
    if (bytes.length < (is64 ? 64 : 52) || u16(16) != 3 || u32(20) != 1) {
      _invalid();
    }
    final machine = u16(18);
    if ((abi == 'arm64-v8a' && (!is64 || machine != 183)) ||
        (abi == 'armeabi-v7a' && (is64 || machine != 40)) ||
        !['arm64-v8a', 'armeabi-v7a'].contains(abi)) {
      throw ApkExportException('unsupportedApk', 'Native ABI mismatch: $abi');
    }
    final phoff = is64 ? u64(32) : u32(28);
    final entsize = u16(is64 ? 54 : 42);
    final count = u16(is64 ? 56 : 44);
    if (entsize != (is64 ? 56 : 32) || count == 0 || count > 128) _invalid();
    range(phoff, entsize * count);
    for (var i = 0; i < count; i++) {
      final p = phoff + i * entsize;
      final type = u32(p);
      final offset = is64 ? u64(p + 8) : u32(p + 4);
      final address = is64 ? u64(p + 16) : u32(p + 8);
      final size = is64 ? u64(p + 32) : u32(p + 16);
      final memory = is64 ? u64(p + 40) : u32(p + 20);
      final flags = u32(p + (is64 ? 4 : 24));
      if (type != 1 && type != 4 && type != 0x6474e550 && type != 0x70000001) {
        continue;
      }
      range(offset, size);
      if (type == 1) {
        if (size > memory) _invalid();
        loads.add((offset, address, size, flags));
      } else if (type == 4) {
        _notes(offset, size);
      } else {
        unwind.add((type, offset, address, size));
      }
    }
    if (loads.isEmpty) _invalid();
  }

  final Uint8List bytes;
  final ByteData view;
  final String abi;
  late final bool is64;
  final loads = <(int, int, int, int)>[];
  final unwind = <(int, int, int, int)>[];
  String buildId = '';

  Never _invalid() =>
      throw ApkExportException('invalidApk', 'Invalid ELF: $abi');
  void range(int offset, int size) {
    if (offset < 0 ||
        size < 0 ||
        offset > bytes.length ||
        size > bytes.length - offset) {
      _invalid();
    }
  }

  int u16(int at) {
    range(at, 2);
    return view.getUint16(at, Endian.little);
  }

  int u32(int at) {
    range(at, 4);
    return view.getUint32(at, Endian.little);
  }

  int u64(int at) {
    final lo = u32(at), hi = u32(at + 4);
    if (hi > 0x1fffff) _invalid();
    return hi * 0x100000000 + lo;
  }

  void _notes(int offset, int size) {
    final end = offset + size;
    var p = offset;
    while (p < end) {
      if (end - p < 12) _invalid();
      final namesz = u32(p), descsz = u32(p + 4), type = u32(p + 8);
      final name = p + 12;
      final desc = name + ((namesz + 3) ~/ 4) * 4;
      final next = desc + ((descsz + 3) ~/ 4) * 4;
      if (next > end || next <= p) _invalid();
      if (type == 3 && namesz == 4 && _equalAt(bytes, name, _hex('474e5500'))) {
        if (descsz == 0 || descsz > 64) _invalid();
        final value = bytes
            .sublist(desc, desc + descsz)
            .map((v) => v.toRadixString(16).padLeft(2, '0'))
            .join();
        if (buildId.isNotEmpty && buildId != value) _invalid();
        buildId = value;
      }
      p = next;
    }
  }

  bool executableTarget(int offset, int length) => loads.any(
    (load) =>
        offset >= load.$1 &&
        offset + length <= load.$1 + load.$3 &&
        load.$4 & 1 != 0,
  );

  int? addressOf(int offset) {
    for (final load in loads) {
      if (offset >= load.$1 && offset < load.$1 + load.$3) {
        return load.$2 + offset - load.$1;
      }
    }
    return null;
  }

  int? offsetOf(int address, [int length = 1]) {
    final matches = <int>[];
    for (final load in loads) {
      if (address >= load.$2 &&
          length >= 0 &&
          address - load.$2 <= load.$3 - length) {
        matches.add(load.$1 + address - load.$2);
      }
    }
    return matches.length == 1 ? matches.single : null;
  }
}

const _typeName = 'S2C_ICloud_LoginResult';

int _signed(int value, int bits) {
  final sign = 1 << (bits - 1);
  return value & sign == 0 ? value : value - sign * 2;
}

Never _unsupported(String detail) =>
    throw ApkNativeBindingUnsupportedException(detail);

/// Uses the loader's unwind index, not stripped C++ symbols or guessed prologues.
class _Functions {
  _Functions(this.elf) {
    final expected = elf.is64 ? 0x6474e550 : 0x70000001;
    final tables = elf.unwind.where((table) => table.$1 == expected).toList();
    if (tables.length != 1) _unsupported('Missing or ambiguous unwind index');
    final table = tables.single;
    base = table.$3;
    if (elf.is64) {
      // Version 1, PC-relative EH pointer, udata4 count, data-relative sdata4
      // binary search table. Other legal encodings require a separate decoder.
      if (table.$4 < 12 || elf.u32(table.$2) != 0x3b031b01) {
        _unsupported('Unsupported EH index encoding');
      }
      count = elf.u32(table.$2 + 8);
      if (count < 2 || count > (table.$4 - 12) ~/ 8) {
        elf._invalid();
      }
      offset = table.$2 + 12;
    } else {
      if (table.$4 % 8 != 0 || table.$4 < 16) {
        elf._invalid();
      }
      count = table.$4 ~/ 8;
      offset = table.$2;
    }
  }

  final _Elf elf;
  late final int base;
  late final int offset;
  late final int count;

  int start(int index) {
    if (index < 0 || index >= count) elf._invalid();
    final at = offset + index * 8;
    return elf.is64
        ? base + _signed(elf.u32(at), 32)
        : base + index * 8 + _signed(elf.u32(at) & 0x7fffffff, 31);
  }

  int containing(int address) {
    var low = 0, high = count;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (start(middle) <= address) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return low - 1;
  }

  (int, int)? bounds(int index) {
    if (index < 0 || index >= count - 1) return null;
    final from = start(index), end = start(index + 1);
    if (end <= from || end - from > 64 * 1024) return null;
    final at = elf.offsetOf(from, end - from);
    if (at == null || !elf.executableTarget(at, end - from)) return null;
    return (at, at + end - from);
  }
}

/// Resolves only address-forming instructions, never executing game code.
/// A reference records the actual destination register as well as its address.
Iterable<(int, int, int)> _references(_Elf elf, int from, int end) sync* {
  if (elf.is64) {
    for (var at = from; at + 4 <= end; at += 4) {
      final word = elf.u32(at);
      final kind = (word >> 24) & 0x9f;
      if (kind != 0x10 && kind != 0x90) continue;
      final reg = word & 31;
      final immediate = _signed(
        (((word >> 5) & 0x7ffff) * 4) + ((word >> 29) & 3),
        21,
      );
      final pc = elf.addressOf(at)!;
      if (kind == 0x10) {
        yield (reg, pc + immediate, at);
      } else if (at + 8 <= end) {
        final next = elf.u32(at + 4);
        if (next >> 22 == 0x244 &&
            (next & 31) == reg &&
            ((next >> 5) & 31) == reg) {
          yield (
            reg,
            pc - pc % 4096 + immediate * 4096 + ((next >> 10) & 4095),
            at + 4,
          );
        }
      }
    }
    return;
  }

  int width(int half) => half >> 11 >= 0x1d ? 4 : 2;
  for (var at = from; at + 2 <= end;) {
    final half = elf.u16(at), step = width(half);
    if (at + step > end) return;
    if (half & 0xf800 == 0x4800) {
      final reg = (half >> 8) & 7;
      final pc = elf.addressOf(at)!;
      final poolAddress = (pc + 4) ~/ 4 * 4 + (half & 255) * 4;
      final pool = elf.offsetOf(poolAddress, 4);
      // Literal pools must belong to this same unwind-scoped function.
      if (pool != null && pool >= from && pool + 4 <= end) {
        for (var next = at + 2; next + 2 <= end && next <= at + 16;) {
          final h = elf.u16(next), size = width(h);
          if (next + size > end) break;
          if (h & 0xff00 == 0x4400) {
            final destination = (h & 7) | ((h >> 4) & 8);
            final operand = (h >> 3) & 15;
            if (destination == reg) {
              if (operand == 15) {
                yield (
                  reg,
                  elf.addressOf(next)! + 4 + _signed(elf.u32(pool), 32),
                  next,
                );
              }
              break;
            }
          } else if ((h & 0xf800 == 0x4800 || h & 0xf800 == 0x2000) &&
              ((h >> 8) & 7) != reg) {
            // Another literal load or MOVS to a different register.
          } else if (size == 4 && h & 0xfff0 == 0xf960 && (h & 15) != reg) {
            // VLD1 to vector registers; only its different base can change.
          } else {
            break;
          }
          next += size;
        }
      }
    }
    at += step;
  }
}

bool _registrationTail(_Elf elf, int at) {
  if (elf.is64) {
    final tail = _hex(
      '610080522200805200013fd6880240f9e40300aa082d40f9'
      'e2830091e00314aae10313aa',
    );
    return elf.executableTarget(at, 76) &&
        _equalAt(elf.bytes, at + 32, tail) &&
        (elf.u32(at + 68) & 0xffe0001f) == 0x52800003 &&
        elf.u32(at + 72) == 0xd63f0100;
  }
  return elf.executableTarget(at, 46) &&
      _equalAt(elf.bytes, at + 30, _hex('2968ce6a04aa009028464946')) &&
      elf.u16(at + 42) & 0xff00 == 0x2300 &&
      elf.u16(at + 44) == 0x47b0;
}

bool _ownerCall(_Elf elf, int from, int end, int namedAt, int callbackAt) {
  if (elf.is64) {
    // The complete 22-byte name is copied from x9 into a temporary string,
    // which is passed in x1 together with callback x2 to this same call.
    // There are no unexamined instructions in which either can be clobbered.
    if (callbackAt != namedAt + 44 || namedAt + 64 > end) return false;
    if (!_equalAt(
      elf.bytes,
      namedAt + 4,
      _hex(
        '88058052ff5f00392001c03d29e140f8e8030039e013803c'
        'e9f300f8080040f9080d40f9',
      ),
    )) {
      return false;
    }
    final before = elf.u32(callbackAt - 4);
    final callback = elf.u32(callbackAt);
    final isAdr = ((callback >> 24) & 0x9f) == 0x10;
    if (isAdr
        ? before != 0xd503201f
        : ((before >> 24) & 0x9f) != 0x90 || (before & 31) != 2) {
      return false;
    }
    return elf.u32(callbackAt + 4) == 0x910003e1 &&
        (elf.u32(callbackAt + 8) & 0xffe0001f) == 0x52800003 &&
        elf.u32(callbackAt + 12) == 0x2a1f03e4 &&
        elf.u32(callbackAt + 16) == 0xd63f0100;
  }
  // The Thumb string uses a 14-byte post-increment while copying its 22
  // bytes. r2 remains the decoded callback throughout the checked sequence.
  return namedAt >= from + 4 &&
      callbackAt == namedAt + 6 &&
      namedAt + 52 <= end &&
      elf.u16(namedAt - 4) == 0x230e &&
      _equalAt(elf.bytes, namedAt + 2, _hex('61f9030a')) &&
      _equalAt(
        elf.bytes,
        namedAt + 8,
        _hex(
          '61f94f27014641f9030a002341f90f2721210291216883750490'
          '1620d1f80cc0039002a900932046',
        ),
      ) &&
      elf.u16(namedAt + 48) & 0xff00 == 0x2300 &&
      elf.u16(namedAt + 50) == 0x47e0;
}

int _locate(_Elf elf, Uint8List original, Uint8List patched) {
  final name = Uint8List.fromList([..._typeName.codeUnits, 0]);
  final nameOffset = elf.bytes.indexOf(name.first);
  // The full name is also checked through each decoded address reference.
  if (nameOffset < 0) _unsupported('Missing binding response type');
  final functions = _Functions(elf);
  final candidates = <int>{};
  for (final context in [original, patched]) {
    var at = 0, examined = 0;
    while (at < elf.bytes.length) {
      at = elf.bytes.indexOf(context.first, at);
      if (at < 0) break;
      final candidate = at++;
      if (!_equalAt(elf.bytes, candidate, context)) continue;
      if (++examined > 16) _unsupported('Ambiguous binding field contexts');
      if (candidate % (elf.is64 ? 4 : 2) != 0 ||
          !_registrationTail(elf, candidate)) {
        continue;
      }
      final address = elf.addressOf(candidate)!;
      final index = functions.containing(address);
      final body = functions.bounds(index);
      final requiredLength = elf.is64 ? 76 : 46;
      if (body == null ||
          candidate < body.$1 ||
          candidate + requiredLength > body.$2) {
        continue;
      }
      final callback = functions.start(index);
      var typeLinks = 0;
      // Reflection registration supplies this function as its callback. Its
      // nearby unwind-scoped caller must name the exact login response type.
      for (
        var previous = index - 1;
        previous >= 0 && previous >= index - 8;
        previous--
      ) {
        final caller = functions.bounds(previous);
        if (caller == null || body.$1 - caller.$1 > 64 * 1024) continue;
        final namedTypes = <int>[], callbacks = <int>[];
        for (final reference in _references(elf, caller.$1, caller.$2)) {
          final target = elf.offsetOf(reference.$2, name.length);
          if (reference.$1 == (elf.is64 ? 9 : 1) &&
              target != null &&
              _equalAt(elf.bytes, target, name)) {
            namedTypes.add(reference.$3);
          }
          if (reference.$1 == 2 &&
              reference.$2 == callback + (elf.is64 ? 0 : 1)) {
            callbacks.add(reference.$3);
          }
        }
        for (final namedAt in namedTypes) {
          for (final callbackAt in callbacks) {
            // The type name is formed immediately before its field callback
            // argument. Unrelated references elsewhere in a caller do not
            // establish ownership, even when both addresses happen to occur.
            if (callbackAt > namedAt &&
                callbackAt - namedAt <= 128 &&
                _ownerCall(elf, caller.$1, caller.$2, namedAt, callbackAt)) {
              typeLinks++;
            }
          }
        }
      }
      if (typeLinks == 1) candidates.add(candidate);
    }
  }
  if (candidates.length != 1) {
    _unsupported('No unique type-scoped binding field registration');
  }
  return candidates.single;
}

/// Patches a verified login-response field registration. Known complete hashes
/// retain their exact checks; new builds require an unwind-scoped reflection
/// callback linked to the exact response type plus the full field/call sequence.
/// Unsupported structures are reported before any input mutation.
ApkNativeBindingPatch patchApkNativeBindingLibrary(
  Uint8List source, {
  required String abi,
}) {
  final elf = _Elf(source, abi);
  final digest = sha256.convert(source).toString();
  _Profile? selected;
  for (final p in _profiles) {
    if (p.abi == abi &&
        p.length == source.length &&
        p.buildId == elf.buildId &&
        (p.originalSha == digest || p.patchedSha == digest)) {
      selected = p;
      break;
    }
  }
  final context = _hex(
    elf.is64
        ? '4aac8e520b0180522a0da072e8830039281540f9eb230039ea1302b8e00314aa'
        : '47f26250c0f26900cdf811002868436908208df8040028460321012298472968',
  );
  final replacement = _hex(elf.is64 ? '0a008052' : '40f20000');
  final patchedContext = Uint8List.fromList(context)
    ..setRange(0, replacement.length, replacement);
  late final int offset;
  late final bool already;
  if (selected case final p?) {
    offset = p.offset;
    already = digest == p.patchedSha;
    final expected = already ? patchedContext : context;
    if (!elf.executableTarget(offset, expected.length) ||
        !_equalAt(source, offset, expected) ||
        _occurrences(source, expected) != 1) {
      _unsupported('Unexpected native target: ${p.version}/$abi');
    }
  } else {
    try {
      offset = _locate(elf, context, patchedContext);
    } on ApkNativeBindingUnsupportedException catch (error) {
      throw ApkNativeBindingUnsupportedException(
        '${error.detail}; $abi, SHA256 $digest',
      );
    }
    already = _equalAt(source, offset, patchedContext);
  }
  final output = Uint8List.fromList(source);
  output.setRange(offset, offset + replacement.length, replacement);
  if (selected case final p?) {
    if (sha256.convert(output).toString() != p.patchedSha) {
      _unsupported('Native patch verification failed: ${p.version}/$abi');
    }
  } else if (!_equalAt(output, offset, patchedContext)) {
    _unsupported('Native instruction verification failed: $abi');
  }
  return ApkNativeBindingPatch(
    bytes: output,
    version: selected?.version ?? 'structural',
    profileName: selected == null
        ? 'structural/$abi@0x${offset.toRadixString(16)}'
        : '${selected.version}/$abi',
    alreadyPatched: already,
  );
}
