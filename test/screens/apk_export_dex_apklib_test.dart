import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';

import 'package:c_editor/screens/apk_export/apk_dex_apklib.dart';
import 'package:c_editor/screens/export/export_engine_base.dart';

/// Owned, valid loader DEX reused by the production fallback integration tests.
Uint8List ownedLibraryLoaderFixture({
  bool patched = false,
  bool unknownSelectorBody = false,
}) => _loaderFixture(
  patched: patched,
  unknownSelectorBody: unknownSelectorBody,
).bytes;

void main() {
  test('owned loader structure accepts relocated channel and SDK data', () {
    final hashes = <String>{};
    final methodIndexes = <int>{};
    final codeOffsets = <int>{};
    final lengths = <int>{};
    for (var i = 0; i < 5; i++) {
      final fixture = _loaderFixture(
        version: ['035', '037', '038', '039', '040'][i],
        sdkRevision: i,
        padding: i * 20,
      );
      final source = fixture.bytes;
      final before = Uint8List.fromList(source);
      final info = inspectApkLibraryLoaderDex(source);
      expect(info.targetMethodCount, 1);
      expect(info.isSupported, isTrue);
      expect(info.alreadyPatched, isFalse);
      expect(info.version, isNull);
      expect(info.profileName, 'sexy-app-framework-library-loader-v1');
      expect(info.sha256, crypto.sha256.convert(source).toString());
      hashes.add(info.sha256);
      methodIndexes.add(fixture.selectorMethodIndex);
      codeOffsets.add(fixture.selectorCodeAt);
      lengths.add(source.length);

      final output = patchApkLibraryLoaderDex(source);
      final expected = Uint8List.fromList(source);
      expected.setRange(
        fixture.selectorCodeAt + 16,
        fixture.selectorCodeAt + 20,
        [0x12, 0x10, 0x0f, 0x00],
      );
      _digests(expected);
      expect(output, expected);
      expect(source, before);
      expect(identical(output, source), isFalse);
      final patchedInfo = inspectApkLibraryLoaderDex(output);
      expect(patchedInfo.isSupported, isTrue);
      expect(patchedInfo.alreadyPatched, isTrue);
      expect(patchedInfo.version, isNull);
      final second = patchApkLibraryLoaderDex(output);
      expect(second, output);
      expect(identical(second, output), isFalse);
      expect(output, expected);
    }
    expect(hashes, hasLength(5));
    expect(methodIndexes, hasLength(5));
    expect(codeOffsets, hasLength(5));
    expect(lengths, hasLength(5));
  });

  test(
    'already-patched structure is recognized at an unknown channel hash',
    () {
      final fixture = _loaderFixture(
        sdkRevision: 9,
        padding: 108,
        patched: true,
      );
      final before = Uint8List.fromList(fixture.bytes);
      final info = inspectApkLibraryLoaderDex(fixture.bytes);
      expect(info.isSupported, isTrue);
      expect(info.alreadyPatched, isTrue);
      expect(info.version, isNull);
      expect(patchApkLibraryLoaderDex(fixture.bytes), before);
      expect(fixture.bytes, before);
    },
  );

  test('full target signature and a real definition are required', () {
    for (final fixture in [
      _loaderFixture(owner: 'Lexample/Other;'),
      _loaderFixture(selectorName: 'OtherMethod'),
      _loaderFixture(selectorReturn: 'I'),
      _loaderFixture(selectorParameters: ['I']),
      _loaderFixture(defineSelector: false),
    ]) {
      expect(inspectApkLibraryLoaderDex(fixture.bytes).targetMethodCount, 0);
      _expectUnsupported(fixture.bytes);
    }
  });

  test('an authentic caller cannot authorize an arbitrary selector stub', () {
    _expectUnsupported(_loaderFixture(stubSelector: true).bytes);
    _expectUnsupported(_loaderFixture(unknownSelectorBody: true).bytes);
    _expectUnsupported(
      _loaderFixture(patched: true, unknownSelectorBody: true).bytes,
    );
  });

  test(
    'both callers must preserve the true APK and false cached load paths',
    () {
      for (final caller in ['LazyCreate', 'onCreate']) {
        for (final defect in [
          'reverseBranch',
          'wrongLibrary',
          'wrongCachePath',
          'swapLoads',
          'extraTargetCall',
          'jumpIntoLoader',
          'missingCaller',
        ]) {
          _expectUnsupported(
            _loaderFixture(badCaller: caller, callerDefect: defect).bytes,
            reason: '$caller: $defect',
          );
        }
      }
      _expectUnsupported(
        _loaderFixture(
          badCaller: 'onCreate',
          callerDefect: 'unreachableLoader',
        ).bytes,
      );
    },
  );

  test('duplicate encoded target definitions are invalid', () {
    final bytes = _loaderFixture(duplicateSelector: true).bytes;
    expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
    expect(() => patchApkLibraryLoaderDex(bytes), _error('invalidApk'));
  });

  test('another definition cannot alias the selector code item', () {
    final bytes = _loaderFixture(aliasSelectorCode: true).bytes;
    expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
    expect(() => patchApkLibraryLoaderDex(bytes), _error('invalidApk'));
  });

  test('a method handle cannot introduce another selector caller', () {
    final fixture = _loaderFixture(version: '038');
    _expectUnsupported(_withMethodHandle(fixture, selector: true));
  });

  test('an unrelated SDK method handle preserves loader eligibility', () {
    final fixture = _loaderFixture(version: '038');
    final source = _withMethodHandle(fixture, selector: false);
    final before = Uint8List.fromList(source);
    expect(inspectApkLibraryLoaderDex(source).isSupported, isTrue);
    final output = patchApkLibraryLoaderDex(source);
    expect(inspectApkLibraryLoaderDex(output).alreadyPatched, isTrue);
    expect(source, before);
  });

  test('caller prefix exceptions cannot skip directly to the loader join', () {
    for (final caller in ['LazyCreate', 'onCreate']) {
      _expectUnsupported(
        _loaderFixture(badCaller: caller, callerDefect: 'prefixTry').bytes,
        reason: caller,
      );
    }
  });

  test('repaired digests cannot conceal an invalid selector debug offset', () {
    final fixture = _loaderFixture();
    final bytes = fixture.bytes;
    ByteData.sublistView(
      bytes,
    ).setUint32(fixture.selectorCodeAt + 8, bytes.length + 4, Endian.little);
    _digests(bytes);
    expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
  });

  test(
    'classic DEX versions inspect an unknown target without authorizing writes',
    () {
      for (final version in ['035', '037', '038', '039', '040']) {
        final source = _fixture(version: version);
        final before = Uint8List.fromList(source);
        final info = inspectApkLibraryLoaderDex(source);
        expect(info.targetMethodCount, 1);
        expect(info.hasTarget, isTrue);
        expect(info.isSupported, isFalse);
        expect(info.alreadyPatched, isFalse);
        expect(info.version, isNull);
        expect(info.profileName, isNull);
        expect(
          () => patchApkLibraryLoaderDex(source),
          _error('unsupportedApk'),
        );
        expect(source, before);
      }
    },
  );

  test('an external method reference is not another target definition', () {
    final source = _fixture(defined: false);
    final info = inspectApkLibraryLoaderDex(source);
    expect(info.targetMethodCount, 0);
    expect(info.hasTarget, isFalse);
    expect(info.isSupported, isFalse);
    expect(() => patchApkLibraryLoaderDex(source), _error('unsupportedApk'));
  });

  test('method name alone in another class does not match', () {
    expect(
      inspectApkLibraryLoaderDex(_fixture(owner: 'Lexample/Other;')).hasTarget,
      isFalse,
    );
    expect(
      inspectApkLibraryLoaderDex(_fixture(method: 'OtherMethod')).hasTarget,
      isFalse,
    );
  });

  test('missing/truncated magic and data are invalid APK failures', () {
    for (final bytes in [
      Uint8List(0),
      Uint8List(111),
      Uint8List.sublistView(_fixture(), 0, 120),
    ]) {
      expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
    }
  });

  test('unsupported DEX container version is rejected explicitly', () {
    final bytes = _fixture(version: '041');
    expect(() => inspectApkLibraryLoaderDex(bytes), _error('unsupportedApk'));
  });

  test('both Adler32 and SHA1 are verified before inspecting a target', () {
    final bytes = _fixture();
    bytes.last ^= 1;
    expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
    _checksum(bytes); // A valid outer checksum must not conceal a stale SHA1.
    expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
  });

  test('repaired digests do not make out-of-bounds tables valid', () {
    final bytes = _fixture();
    ByteData.sublistView(bytes).setUint32(92, 0xfffffff0, Endian.little);
    _digests(bytes);
    expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
  });

  test('map entries must agree with ID tables', () {
    final bytes = _fixture();
    final view = ByteData.sublistView(bytes);
    final map = view.getUint32(52, Endian.little);
    // Second entry is string_ids, whose declared count must match the header.
    view.setUint32(map + 4 + 12 + 4, 1, Endian.little);
    _digests(bytes);
    expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
  });

  test(
    'overflowing class-data ULEB128 is a controlled invalid APK failure',
    () {
      final bytes = _fixture();
      final view = ByteData.sublistView(bytes);
      final classAt = view.getUint32(100, Endian.little);
      final dataAt = view.getUint32(classAt + 24, Endian.little);
      bytes.setRange(dataAt, dataAt + 5, [0xff, 0xff, 0xff, 0xff, 0x7f]);
      _digests(bytes);
      expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
    },
  );

  test('a code item with oversized instruction count is rejected', () {
    final bytes = _fixture();
    final view = ByteData.sublistView(bytes);
    final map = view.getUint32(52, Endian.little);
    var code = -1;
    for (var i = 0; i < view.getUint32(map, Endian.little); i++) {
      final at = map + 4 + i * 12;
      if (view.getUint16(at, Endian.little) == 0x2001) {
        code = view.getUint32(at + 8, Endian.little);
      }
    }
    view.setUint32(code + 12, 0xffffffff, Endian.little);
    _digests(bytes);
    expect(() => inspectApkLibraryLoaderDex(bytes), _error('invalidApk'));
  });
}

Matcher _error(String code) =>
    throwsA(isA<ApkExportException>().having((e) => e.code, 'code', code));

void _expectUnsupported(Uint8List bytes, {String? reason}) {
  final before = Uint8List.fromList(bytes);
  final info = inspectApkLibraryLoaderDex(bytes);
  expect(info.isSupported, isFalse, reason: reason);
  expect(info.alreadyPatched, isFalse, reason: reason);
  expect(
    () => patchApkLibraryLoaderDex(bytes),
    _error('unsupportedApk'),
    reason: reason,
  );
  expect(bytes, before, reason: reason);
}

const _activity = 'Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;';
const _builder = 'Ljava/lang/StringBuilder;';
const _file = 'Ljava/io/File;';
const _string = 'Ljava/lang/String;';
const _preferences = 'Landroid/content/SharedPreferences;';
const _system = 'Ljava/lang/System;';
const _bundle = 'Landroid/os/Bundle;';
const _sdk = 'Lchannel/sdk/Bridge;';
const _androidActivity = 'Landroid/app/Activity;';
const _offlineSdk = 'Lcom/talkweb/twOfflineSdk/TwOfflineSDK;';
const _log = 'Landroid/util/Log;';

class _FixtureMethod {
  const _FixtureMethod(
    this.owner,
    this.name,
    this.returns, [
    this.parameters = const [],
  ]);
  final String owner, name, returns;
  final List<String> parameters;
  String get prototype => '(${parameters.join()})$returns';
  String get key => '$owner->$name$prototype';
  String get shorty => [
    returns,
    ...parameters,
  ].map((type) => type.length == 1 ? type : 'L').join();
}

class _LoaderFixture {
  const _LoaderFixture(
    this.bytes,
    this.selectorCodeAt,
    this.selectorMethodIndex,
    this.sdkMethodIndex,
  );
  final Uint8List bytes;
  final int selectorCodeAt, selectorMethodIndex, sdkMethodIndex;
}

/// Append an owned method_handle_item before the terminal map, moving no code
/// or ID tables. The handle invokes either the selector or an unrelated SDK.
Uint8List _withMethodHandle(_LoaderFixture fixture, {required bool selector}) {
  final source = fixture.bytes, original = ByteData.sublistView(source);
  final oldMap = original.getUint32(52, Endian.little);
  final count = original.getUint32(oldMap, Endian.little);
  assert(oldMap + 4 + count * 12 == source.length);
  final entries = <(int, int, int)>[
    for (var i = 0; i < count; i++)
      (
        original.getUint16(oldMap + 4 + i * 12, Endian.little),
        original.getUint32(oldMap + 8 + i * 12, Endian.little),
        original.getUint32(oldMap + 12 + i * 12, Endian.little),
      ),
    (0x0008, 1, oldMap),
  ];
  final newMap = oldMap + 8;
  for (var i = 0; i < entries.length; i++) {
    if (entries[i].$1 == 0x1000) entries[i] = (0x1000, 1, newMap);
  }
  entries.sort((a, b) => a.$3.compareTo(b.$3));
  final bytes = Uint8List(source.length + 20);
  bytes.setRange(0, oldMap, source);
  final view = ByteData.sublistView(bytes);
  void u16(int at, int value) => view.setUint16(at, value, Endian.little);
  void u32(int at, int value) => view.setUint32(at, value, Endian.little);
  u16(oldMap, selector ? 7 : 4); // invoke-direct / invoke-static.
  u16(
    oldMap + 4,
    selector ? fixture.selectorMethodIndex : fixture.sdkMethodIndex,
  );
  u32(newMap, entries.length);
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[i], at = newMap + 4 + i * 12;
    u16(at, entry.$1);
    u32(at + 4, entry.$2);
    u32(at + 8, entry.$3);
  }
  u32(32, bytes.length);
  u32(52, newMap);
  u32(104, bytes.length - view.getUint32(108, Endian.little));
  _digests(bytes);
  return bytes;
}

/// Owned DEX assembled from symbolic references. Only the loader instructions
/// express the supported contract; SDK methods and all physical IDs are ours.
_LoaderFixture _loaderFixture({
  String version = '037',
  int sdkRevision = 0,
  int padding = 0,
  String owner = _activity,
  String selectorName = 'NeedLoadCacheLib',
  String selectorReturn = 'Z',
  List<String> selectorParameters = const [],
  bool defineSelector = true,
  bool duplicateSelector = false,
  bool aliasSelectorCode = false,
  bool patched = false,
  bool stubSelector = false,
  bool unknownSelectorBody = false,
  String? badCaller,
  String? callerDefect,
}) {
  final selector = _FixtureMethod(
    owner,
    selectorName,
    selectorReturn,
    selectorParameters,
  );
  final lazy = _FixtureMethod(owner, 'LazyCreate', 'V', [_bundle]);
  final onCreate = _FixtureMethod(owner, 'onCreate', 'V', [_bundle]);
  final sdkMethods = [
    for (var i = 0; i <= sdkRevision; i++)
      _FixtureMethod(_sdk, 'sdk${i.toString().padLeft(3, '0')}', 'V'),
  ];
  final methods = <_FixtureMethod>[
    selector,
    lazy,
    onCreate,
    _FixtureMethod(owner, 'GetUserDataFolder', _string),
    _FixtureMethod(owner, 'GetCurrentVersionCode', _string),
    _FixtureMethod(owner, 'HideBottomUIMenu', 'V'),
    _FixtureMethod(owner, 'getPreferences', _preferences, ['I']),
    _FixtureMethod(owner, 'InvalidateHotUpdateSO', 'V', [_file, _preferences]),
    const _FixtureMethod(_builder, '<init>', 'V'),
    const _FixtureMethod(_builder, 'append', _builder, [_string]),
    const _FixtureMethod(_builder, 'toString', _string),
    const _FixtureMethod(_file, '<init>', 'V', [_string]),
    const _FixtureMethod(_file, 'exists', 'Z'),
    const _FixtureMethod(_preferences, 'getString', _string, [
      _string,
      _string,
    ]),
    const _FixtureMethod(_string, 'isEmpty', 'Z'),
    const _FixtureMethod(_string, 'equals', 'Z', ['Ljava/lang/Object;']),
    const _FixtureMethod(_system, 'load', 'V', [_string]),
    const _FixtureMethod(_system, 'loadLibrary', 'V', [_string]),
    const _FixtureMethod(_log, 'i', 'I', [_string, _string]),
    const _FixtureMethod(_offlineSdk, 'onCreate', 'V', [_androidActivity]),
    const _FixtureMethod(_androidActivity, 'onCreate', 'V', [_bundle]),
    ...sdkMethods,
  ];
  final typeNames = <String>{
    for (final method in methods) ...[
      method.owner,
      method.returns,
      ...method.parameters,
    ],
  }.toList()..sort();
  final strings = <String>{
    ...typeNames,
    for (final method in methods) ...[method.name, method.shorty],
    '/libSrc.so',
    'Src',
    'OtherSrc',
    '/libOtherSrc.so',
    'HotUpdateSOHostVersionCode',
    'DEBUG',
    'Activity',
    'onCreate.',
    '',
    'SDK channel revision $sdkRevision ${List.filled(sdkRevision, 'x').join()}',
  }.toList()..sort();
  final stringIndexes = {
    for (var i = 0; i < strings.length; i++) strings[i]: i,
  };
  final typeIndexes = {
    for (var i = 0; i < typeNames.length; i++) typeNames[i]: i,
  };
  final protos =
      <String, _FixtureMethod>{
        for (final method in methods) method.prototype: method,
      }.values.toList()..sort((a, b) {
        var order = typeIndexes[a.returns]!.compareTo(typeIndexes[b.returns]!);
        if (order != 0) return order;
        for (
          var i = 0;
          i < a.parameters.length && i < b.parameters.length;
          i++
        ) {
          order = typeIndexes[a.parameters[i]]!.compareTo(
            typeIndexes[b.parameters[i]]!,
          );
          if (order != 0) return order;
        }
        return a.parameters.length.compareTo(b.parameters.length);
      });
  final protoIndexes = {
    for (var i = 0; i < protos.length; i++) protos[i].prototype: i,
  };
  methods.sort((a, b) {
    var order = typeIndexes[a.owner]!.compareTo(typeIndexes[b.owner]!);
    if (order != 0) return order;
    order = stringIndexes[a.name]!.compareTo(stringIndexes[b.name]!);
    return order != 0
        ? order
        : protoIndexes[a.prototype]!.compareTo(protoIndexes[b.prototype]!);
  });
  final methodIndexes = {
    for (var i = 0; i < methods.length; i++) methods[i].key: i,
  };
  int methodIndex(
    String owner,
    String name,
    String returns, [
    List<String> parameters = const [],
  ]) => methodIndexes[_FixtureMethod(owner, name, returns, parameters).key]!;
  List<int> invoke(
    int opcode,
    String owner,
    String name,
    String returns,
    List<int> registers, [
    List<String> parameters = const [],
  ]) {
    var packed = 0;
    for (var i = 0; i < registers.length; i++) {
      packed |= registers[i] << (4 * i);
    }
    return [
      opcode | (registers.length << 12),
      methodIndex(owner, name, returns, parameters),
      packed,
    ];
  }

  List<int> range(
    int opcode,
    String name,
    String returns, [
    List<String> parameters = const [],
  ]) => [opcode | 0x0100, methodIndex(owner, name, returns, parameters), 16];
  List<int> newInstance(int register, String type) => [
    0x22 | (register << 8),
    typeIndexes[type]!,
  ];
  List<int> string(int register, String value) => [
    0x1a | (register << 8),
    stringIndexes[value]!,
  ];

  var selectorUnits = <int>[
    ...newInstance(0, _builder),
    ...invoke(0x70, _builder, '<init>', 'V', [0]),
    ...invoke(0x70, owner, 'GetUserDataFolder', _string, [7]),
    0x010c,
    ...invoke(0x6e, _builder, 'append', _builder, [0, 1], [_string]),
    0x000c,
    ...string(1, '/libSrc.so'),
    ...invoke(0x6e, _builder, 'append', _builder, [0, 1], [_string]),
    0x000c,
    ...invoke(0x6e, _builder, 'toString', _string, [0]),
    0x000c,
    ...newInstance(1, _file),
    ...invoke(0x70, _file, '<init>', 'V', [1, 0], [_string]),
    ...invoke(0x6e, _file, 'exists', 'Z', [1]),
    0x000a,
    0x1212,
    0x0039,
    3,
    0x020f,
    ...invoke(0x70, owner, 'GetCurrentVersionCode', _string, [7]),
    0x000c,
    0x0312,
    ...invoke(0x6e, owner, 'getPreferences', _preferences, [7, 3], ['I']),
    0x040c,
    ...string(5, 'HotUpdateSOHostVersionCode'),
    ...string(6, ''),
    ...invoke(
      0x72,
      _preferences,
      'getString',
      _string,
      [4, 5, 6],
      [_string, _string],
    ),
    0x050c,
    ...invoke(0x6e, _string, 'isEmpty', 'Z', [0]),
    0x060a,
    0x0639,
    9,
    ...invoke(0x6e, _string, 'equals', 'Z', [0, 5], ['Ljava/lang/Object;']),
    0x000a,
    0x0038,
    3,
    0x030f,
    ...invoke(
      0x70,
      owner,
      'InvalidateHotUpdateSO',
      'V',
      [7, 1, 4],
      [_file, _preferences],
    ),
    0x020f,
  ];
  assert(selectorUnits.length == 70);
  if (unknownSelectorBody) {
    selectorUnits[14] = stringIndexes['/libOtherSrc.so']!;
  }
  if (patched) selectorUnits.setRange(0, 2, [0x1012, 0x000f]);
  if (stubSelector) selectorUnits = [0x1012, 0x000f];

  List<int> callerUnits(String name) {
    final isLazy = name == 'LazyCreate';
    final bad = name == badCaller;
    final cache = bad && callerDefect == 'wrongCachePath'
        ? '/libOtherSrc.so'
        : '/libSrc.so';
    final library = bad && callerDefect == 'wrongLibrary' ? 'OtherSrc' : 'Src';
    final swap = bad && callerDefect == 'swapLoads';
    final units = <int>[
      if (isLazy)
        ...invoke(0x6e, owner, 'HideBottomUIMenu', 'V', [13])
      else ...[
        0x0108,
        16,
        0x0063,
        0, // DEBUG:Z field index.
        ...string(2, 'Activity'),
        0x0038,
        7,
        ...string(0, 'onCreate.'),
        ...invoke(0x71, _log, 'i', 'I', [2, 0], [_string, _string]),
        0x0177,
        methodIndex(_offlineSdk, 'onCreate', 'V', [_androidActivity]),
        16,
        0x0275,
        methodIndex(_androidActivity, 'onCreate', 'V', [_bundle]),
        16,
        ...range(0x74, 'HideBottomUIMenu', 'V'),
      ],
      if (isLazy)
        ...invoke(0x70, owner, selectorName, selectorReturn, [
          13,
        ], selectorParameters)
      else
        ...range(0x76, selectorName, selectorReturn, selectorParameters),
      0x000a,
      bad && callerDefect == 'reverseBranch' ? 0x0038 : 0x0039,
      0x001d,
      ...newInstance(0, _builder),
      ...invoke(0x70, _builder, '<init>', 'V', [0]),
      if (isLazy)
        ...invoke(0x70, owner, 'GetUserDataFolder', _string, [13])
      else
        ...range(0x76, 'GetUserDataFolder', _string),
      isLazy ? 0x010c : 0x030c,
      ...invoke(
        0x6e,
        _builder,
        'append',
        _builder,
        [0, isLazy ? 1 : 3],
        [_string],
      ),
      0x000c,
      ...string(isLazy ? 1 : 3, cache),
      ...invoke(
        0x6e,
        _builder,
        'append',
        _builder,
        [0, isLazy ? 1 : 3],
        [_string],
      ),
      0x000c,
      ...invoke(0x6e, _builder, 'toString', _string, [0]),
      0x000c,
      ...invoke(
        0x71,
        _system,
        swap ? 'loadLibrary' : 'load',
        'V',
        [0],
        [_string],
      ),
      0x0628,
      ...string(0, library),
      ...invoke(
        0x71,
        _system,
        swap ? 'load' : 'loadLibrary',
        'V',
        [0],
        [_string],
      ),
    ];
    assert(units.length == (isLazy ? 41 : 60));
    if (bad && callerDefect == 'unreachableLoader') {
      units[0] = 0x000e;
      units[1] = 0x0000;
    }
    if (bad && callerDefect == 'extraTargetCall') {
      units.addAll(
        isLazy
            ? invoke(0x70, owner, selectorName, selectorReturn, [
                13,
              ], selectorParameters)
            : range(0x76, selectorName, selectorReturn, selectorParameters),
      );
    }
    if (bad && callerDefect == 'jumpIntoLoader') {
      if (isLazy) {
        units.addAll([
          0x0038,
          0xffe0,
        ]); // Unit 41 branches to the cache body at 9.
      } else {
        units[2] = 0x1a28; // Prefix unit 2 jumps into the cache body at 28.
      }
    }
    return [...units, 0x000e];
  }

  const stringIds = 112;
  final typeIds = stringIds + strings.length * 4;
  final protoIds = typeIds + typeNames.length * 4;
  final fieldIds = protoIds + protos.length * 12;
  final methodIds = fieldIds + 8;
  final classDefs = methodIds + methods.length * 8;
  final classes = [owner, _sdk]..sort();
  final dataOffset = classDefs + classes.length * 32;
  final data = List<int>.filled(dataOffset, 0, growable: true);
  void align() {
    while (data.length % 4 != 0) {
      data.add(0);
    }
  }

  void append16(int value) => data.addAll([value & 255, (value >> 8) & 255]);
  void append32(int value) => data.addAll([
    value & 255,
    (value >> 8) & 255,
    (value >> 16) & 255,
    (value >> 24) & 255,
  ]);
  final stringOffsets = <int>[];
  for (final value in strings) {
    stringOffsets.add(data.length);
    data.addAll([..._uleb(value.length), ...value.codeUnits, 0]);
  }
  align();
  final parameterOffsets = <String, int>{};
  for (final proto in protos.where((proto) => proto.parameters.isNotEmpty)) {
    parameterOffsets[proto.prototype] = data.length;
    append32(proto.parameters.length);
    for (final parameter in proto.parameters) {
      append16(typeIndexes[parameter]!);
    }
    align();
  }
  data.addAll(List<int>.filled(padding, 0));
  align();
  final codeOffsets = <String, int>{};
  final codeHeaders = <(int, int, int, int, List<int>)>[];
  final codeTries = <int>{};
  void code(
    _FixtureMethod method,
    int registers,
    int ins,
    int outs,
    List<int> units,
  ) {
    align();
    codeOffsets[method.key] = data.length;
    codeHeaders.add((data.length, registers, ins, outs, units));
    data.addAll(List<int>.filled(16, 0));
    for (final unit in units) {
      append16(unit);
    }
    if (method.name == badCaller && callerDefect == 'prefixTry') {
      codeTries.add(codeOffsets[method.key]!);
      if (units.length.isOdd) append16(0);
      final lazy = method.name == 'LazyCreate';
      append32(lazy ? 0 : 13); // HideBottomUIMenu / SDK onCreate invoke.
      append16(3);
      append16(1); // Offset of the sole catch-all handler from its list start.
      data.addAll([1, 0, ..._uleb(lazy ? 41 : 60)]);
    }
  }

  for (final method in sdkMethods) {
    code(method, 0, 0, 0, [...List<int>.filled(sdkRevision, 0), 0x000e]);
  }
  code(selector, 8, 1, 3, selectorUnits);
  code(lazy, 15, 2, 2, callerUnits('LazyCreate'));
  code(onCreate, 18, 2, 2, callerUnits('onCreate'));
  if (aliasSelectorCode) {
    codeOffsets[sdkMethods.first.key] = codeOffsets[selector.key]!;
  }
  final classDataOffsets = <String, int>{};
  for (final className in classes) {
    classDataOffsets[className] = data.length;
    final direct = className == owner
        ? [if (defineSelector) selector, if (duplicateSelector) selector]
        : sdkMethods;
    final virtual = className == owner
        ? [
            for (final method in [lazy, onCreate])
              if (method.name != badCaller || callerDefect != 'missingCaller')
                method,
          ]
        : <_FixtureMethod>[];
    data.addAll([
      className == owner ? 1 : 0,
      0,
      ..._uleb(direct.length),
      ..._uleb(virtual.length),
    ]);
    if (className == owner) data.addAll([0, 9]); // public static DEBUG:Z.
    for (final definitions in [direct, virtual]) {
      definitions.sort(
        (a, b) => methodIndexes[a.key]!.compareTo(methodIndexes[b.key]!),
      );
      var previous = 0;
      for (final method in definitions) {
        final index = methodIndexes[method.key]!;
        final flags = method == selector
            ? 2
            : className == _sdk
            ? 9
            : 1;
        data.addAll([
          ..._uleb(index - previous),
          ..._uleb(flags),
          ..._uleb(codeOffsets[method.key]!),
        ]);
        previous = index;
      }
    }
  }
  align();
  final mapAt = data.length;
  final entries = <(int, int, int)>[
    (0, 1, 0),
    (1, strings.length, stringIds),
    (2, typeNames.length, typeIds),
    (3, protos.length, protoIds),
    (4, 1, fieldIds),
    (5, methods.length, methodIds),
    (6, classes.length, classDefs),
    (0x2002, strings.length, stringOffsets.first),
    if (parameterOffsets.isNotEmpty)
      (0x1001, parameterOffsets.length, parameterOffsets.values.first),
    (0x2001, codeHeaders.length, codeHeaders.first.$1),
    (0x2000, classes.length, classDataOffsets.values.first),
    (0x1000, 1, mapAt),
  ];
  data.addAll(List<int>.filled(4 + entries.length * 12, 0));
  final bytes = Uint8List.fromList(data), view = ByteData.sublistView(bytes);
  void u32(int at, int value) => view.setUint32(at, value, Endian.little);
  void u16(int at, int value) => view.setUint16(at, value, Endian.little);
  bytes.setRange(0, 8, [...'dex\n$version'.codeUnits, 0]);
  for (final field in <int, int>{
    32: bytes.length,
    36: 112,
    40: 0x12345678,
    52: mapAt,
    56: strings.length,
    60: stringIds,
    64: typeNames.length,
    68: typeIds,
    72: protos.length,
    76: protoIds,
    80: 1,
    84: fieldIds,
    88: methods.length,
    92: methodIds,
    96: classes.length,
    100: classDefs,
    104: bytes.length - dataOffset,
    108: dataOffset,
  }.entries) {
    u32(field.key, field.value);
  }
  for (var i = 0; i < strings.length; i++) {
    u32(stringIds + 4 * i, stringOffsets[i]);
  }
  for (var i = 0; i < typeNames.length; i++) {
    u32(typeIds + 4 * i, stringIndexes[typeNames[i]]!);
  }
  for (var i = 0; i < protos.length; i++) {
    final proto = protos[i], at = protoIds + 12 * i;
    u32(at, stringIndexes[proto.shorty]!);
    u32(at + 4, typeIndexes[proto.returns]!);
    u32(at + 8, parameterOffsets[proto.prototype] ?? 0);
  }
  for (var i = 0; i < methods.length; i++) {
    final method = methods[i], at = methodIds + 8 * i;
    u16(at, typeIndexes[method.owner]!);
    u16(at + 2, protoIndexes[method.prototype]!);
    u32(at + 4, stringIndexes[method.name]!);
  }
  u16(fieldIds, typeIndexes[owner]!);
  u16(fieldIds + 2, typeIndexes['Z']!);
  u32(fieldIds + 4, stringIndexes['DEBUG']!);
  for (var i = 0; i < classes.length; i++) {
    final at = classDefs + 32 * i;
    u32(at, typeIndexes[classes[i]]!);
    u32(at + 4, 1);
    u32(at + 8, 0xffffffff);
    u32(at + 16, 0xffffffff);
    u32(at + 24, classDataOffsets[classes[i]]!);
  }
  for (final header in codeHeaders) {
    u16(header.$1, header.$2);
    u16(header.$1 + 2, header.$3);
    u16(header.$1 + 4, header.$4);
    u16(header.$1 + 6, codeTries.contains(header.$1) ? 1 : 0);
    u32(header.$1 + 12, header.$5.length);
  }
  u32(mapAt, entries.length);
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[i], at = mapAt + 4 + 12 * i;
    u16(at, entry.$1);
    u32(at + 4, entry.$2);
    u32(at + 8, entry.$3);
  }
  _digests(bytes);
  return _LoaderFixture(
    bytes,
    codeOffsets[selector.key]!,
    methodIndexes[selector.key]!,
    methodIndexes[sdkMethods.first.key]!,
  );
}

/// Small structurally bounded fixtures are our own test data, never game DEX.
Uint8List _fixture({
  String version = '037',
  bool defined = true,
  String owner = 'Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;',
  String method = 'NeedLoadCacheLib',
}) {
  final strings = [owner, method, 'Z'];
  const stringIds = 112, typeIds = 124, protoIds = 132, methodIds = 144;
  const classDefs = 152, dataOffset = 184;
  final data = List<int>.filled(dataOffset, 0, growable: true);
  final stringOffsets = <int>[];
  for (final string in strings) {
    stringOffsets.add(data.length);
    data.addAll(_uleb(string.length));
    data.addAll(string.codeUnits);
    data.add(0);
  }
  void align() {
    while (data.length % 4 != 0) {
      data.add(0);
    }
  }

  align();
  final codeAt = data.length;
  data.addAll(List<int>.filled(16, 0));
  data.addAll([0x12, 0x10, 0x0f, 0x00]);
  final classDataAt = data.length;
  data.addAll([0, 0, defined ? 1 : 0, 0]);
  if (defined) {
    data.addAll([0, 2, ..._uleb(codeAt)]);
  }
  align();
  final mapAt = data.length;
  final entries = <(int, int, int)>[
    (0, 1, 0),
    (1, 3, stringIds),
    (2, 2, typeIds),
    (3, 1, protoIds),
    (5, 1, methodIds),
    (6, 1, classDefs),
    (0x2002, 3, stringOffsets.first),
    (0x2001, 1, codeAt),
    (0x2000, 1, classDataAt),
    (0x1000, 1, mapAt),
  ];
  data.addAll(List<int>.filled(4 + entries.length * 12, 0));
  final bytes = Uint8List.fromList(data), view = ByteData.sublistView(bytes);
  void u32(int at, int value) => view.setUint32(at, value, Endian.little);
  void u16(int at, int value) => view.setUint16(at, value, Endian.little);
  bytes.setRange(0, 8, [...'dex\n$version'.codeUnits, 0]);
  u32(32, bytes.length);
  u32(36, 112);
  u32(40, 0x12345678);
  u32(52, mapAt);
  u32(56, 3);
  u32(60, stringIds);
  u32(64, 2);
  u32(68, typeIds);
  u32(72, 1);
  u32(76, protoIds);
  u32(88, 1);
  u32(92, methodIds);
  u32(96, 1);
  u32(100, classDefs);
  u32(104, bytes.length - dataOffset);
  u32(108, dataOffset);
  for (var i = 0; i < stringOffsets.length; i++) {
    u32(stringIds + 4 * i, stringOffsets[i]);
  }
  u32(typeIds, 0);
  u32(typeIds + 4, 2);
  u32(protoIds, 2);
  u32(protoIds + 4, 1);
  u16(methodIds, 0);
  u16(methodIds + 2, 0);
  u32(methodIds + 4, 1);
  u32(classDefs, 0);
  u32(classDefs + 4, 1);
  u32(classDefs + 8, 0xffffffff);
  u32(classDefs + 16, 0xffffffff);
  u32(classDefs + 24, classDataAt);
  u16(codeAt, 1);
  u16(codeAt + 2, 1);
  u32(codeAt + 12, 2);
  u32(mapAt, entries.length);
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[i], at = mapAt + 4 + i * 12;
    u16(at, entry.$1);
    u32(at + 4, entry.$2);
    u32(at + 8, entry.$3);
  }
  _digests(bytes);
  return bytes;
}

List<int> _uleb(int value) {
  final result = <int>[];
  do {
    final byte = value & 127;
    value >>= 7;
    result.add(byte | (value != 0 ? 128 : 0));
  } while (value != 0);
  return result;
}

void _digests(Uint8List bytes) {
  bytes.setRange(
    12,
    32,
    crypto.sha1.convert(Uint8List.sublistView(bytes, 32)).bytes,
  );
  _checksum(bytes);
}

void _checksum(Uint8List bytes) {
  var a = 1, b = 0;
  for (var i = 12; i < bytes.length; i++) {
    a = (a + bytes[i]) % 65521;
    b = (b + a) % 65521;
  }
  ByteData.sublistView(bytes).setUint32(8, b * 65536 + a, Endian.little);
}
