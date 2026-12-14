import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;

import '../export/export_engine_base.dart';

/// A class definition, rather than a type reference, found in one DEX entry.
/// The caller must establish a unique, complete superclass chain across all DEX
/// entries before replacing the APK's Application with a TwApplication subclass.
class ApkApplicationClassInspection {
  const ApkApplicationClassInspection({
    required this.className,
    required this.superClassName,
    required this.isTransparent,
    required this.usesMultiDex,
    this.rejectionReason,
  });

  final String className;
  final String? superClassName;
  final bool isTransparent;
  final bool usesMultiDex;
  final String? rejectionReason;
}

/// Recognizes complete Application forwarding wrappers for the export flow's
/// API 24+ native-multidex runtime. The only extra operation allowed is AndroidX
/// MultiDex.install(this/base), which is redundant on that runtime. The hook
/// itself installs MultiDex with base; do not use this check for older runtimes.
/// Names use Java's dotted binary format. A missing definition returns null;
/// malformed DEX data throws [ApkExportException], just as the loader inspector.
/// This checks the class's own behavior, not references to it in other classes.
ApkApplicationClassInspection? inspectApkApplicationWrapper(
  Uint8List source, {
  required String applicationName,
}) {
  try {
    final dex = _Dex(source);
    dex.targets();
    final descriptor = 'L${applicationName.replaceAll('.', '/')};';
    int? definition;
    for (var i = 0; i < dex.u32(96); i++) {
      final at = dex.u32(100) + i * 32;
      if (dex._type(dex.u32(at)) == descriptor) definition = at;
    }
    if (definition == null) return null;
    return _inspectApplicationClass(
      dex,
      definition,
      applicationName,
      descriptor,
    );
  } on FormatException catch (error) {
    throw ApkExportException('invalidApk', 'Invalid DEX: ${error.message}');
  }
}

ApkApplicationClassInspection _inspectApplicationClass(
  _Dex dex,
  int definition,
  String className,
  String descriptor,
) {
  final superclass = dex.u32(definition + 8);
  final superDescriptor = superclass == 0xffffffff
      ? null
      : dex._type(superclass);
  final superClassName =
      superDescriptor != null &&
          superDescriptor.startsWith('L') &&
          superDescriptor.endsWith(';')
      ? superDescriptor
            .substring(1, superDescriptor.length - 1)
            .replaceAll('/', '.')
      : null;
  var usesMultiDex = false;
  ApkApplicationClassInspection result([String? reason]) =>
      ApkApplicationClassInspection(
        className: className,
        superClassName: superClassName,
        isTransparent: reason == null,
        usesMultiDex: usesMultiDex,
        rejectionReason: reason,
      );

  // Only public classes (optionally final). Reject abstract, interface,
  // synthetic, annotation, enum and unrecognized access flags.
  if (!{0x1, 0x11}.contains(dex.u32(definition + 4))) {
    return result('Application wrapper must be a concrete public class');
  }
  if (superClassName == null || superDescriptor == descriptor) {
    return result('Application wrapper has no usable direct superclass');
  }
  final interfaces = dex.u32(definition + 12);
  if (interfaces != 0) {
    dex._data(interfaces, 4);
    final count = dex.u32(interfaces);
    if (interfaces % 4 != 0 ||
        count > (dex.bytes.length - interfaces - 4) ~/ 2) {
      throw const FormatException('DEX class interface list bounds');
    }
    for (var i = 0; i < count; i++) {
      dex._type(dex.u16(interfaces + 4 + i * 2));
    }
    if (count != 0) return result('Application wrapper declares interfaces');
  }
  if (dex.u32(definition + 28) != 0) {
    return result('Application wrapper declares static values');
  }
  var at = dex.u32(definition + 24);
  if (at == 0) return result('Application wrapper has no public constructor');
  final counts = <int>[];
  for (var i = 0; i < 4; i++) {
    final entry = dex._uleb(at);
    counts.add(entry.$1);
    at = entry.$2;
  }
  if (counts[0] != 0 || counts[1] != 0) {
    return result('Application wrapper declares fields');
  }
  final names = <String>{};
  var constructorCount = 0;
  for (final method in dex.methods) {
    final fullName = dex.methodDescriptor(method.index);
    if (!fullName.startsWith('$descriptor->')) continue;
    final signature = fullName.substring(descriptor.length + 2);
    if (!names.add(signature)) {
      return result('Application wrapper has duplicate method signatures');
    }
    final constructor = signature == '<init>()V';
    final attach = signature == 'attachBaseContext(Landroid/content/Context;)V';
    final arguments = _applicationLifecycleArguments[signature];
    if ((!constructor && !attach && arguments == null) ||
        method.direct != constructor ||
        (constructor
            ? method.flags != 0x10001
            : attach
            ? !{0x1, 0x4}.contains(method.flags)
            : method.flags != 0x1)) {
      return result('Application wrapper declares an unsupported method');
    }
    if (constructor) constructorCount++;
    final incoming = constructor
        ? 1
        : attach
        ? 2
        : arguments!;
    final code = method.codeOffset;
    if (code == 0 ||
        dex.u16(code) != incoming ||
        dex.u16(code + 2) != incoming ||
        dex.u16(code + 4) != incoming ||
        dex.u16(code + 6) != 0) {
      return result('Application wrapper method has unsupported code metadata');
    }
    final instructions = _instructions(dex, method);
    if (instructions == null ||
        (instructions.length != 2 && !(attach && instructions.length == 3)) ||
        instructions.last.words.length != 1 ||
        instructions.last.words.single != 0x000e ||
        !_applicationInvoke(
          dex,
          instructions.first,
          constructor ? 0x70 : 0x6f,
          '$superDescriptor->$signature',
          List.generate(incoming, (i) => i),
        )) {
      return result(
        'Application wrapper does more than forward to its superclass',
      );
    }
    if (instructions.length == 3) {
      final install = instructions[1];
      const installer =
          'Landroidx/multidex/MultiDex;->install(Landroid/content/Context;)V';
      if (!_applicationInvoke(dex, install, 0x71, installer, const [0]) &&
          !_applicationInvoke(dex, install, 0x71, installer, const [1])) {
        return result('Application wrapper has an unsupported MultiDex call');
      }
      usesMultiDex = true;
    }
  }
  if (constructorCount != 1) {
    return result(
      'Application wrapper must have one public no-argument constructor',
    );
  }
  return result();
}

// Number of incoming register words, including the unchanged receiver. Only
// Android Application's void lifecycle callbacks can be elided this way.
const _applicationLifecycleArguments = <String, int>{
  'onCreate()V': 1,
  'onTerminate()V': 1,
  'onConfigurationChanged(Landroid/content/res/Configuration;)V': 2,
  'onLowMemory()V': 1,
  'onTrimMemory(I)V': 2,
};

bool _applicationInvoke(
  _Dex dex,
  _Instruction instruction,
  int opcode,
  String descriptor,
  List<int> arguments,
) {
  final words = instruction.words;
  if (instruction.payload ||
      words.length != 3 ||
      dex.methodDescriptor(words[1]) != descriptor) {
    return false;
  }
  if (instruction.op == opcode) {
    var packed = 0;
    for (var i = 0; i < arguments.length; i++) {
      packed |= arguments[i] << (i * 4);
    }
    // Compare unused register nibbles too; they must be zero.
    return words[0] == (opcode | (arguments.length << 12)) &&
        words[2] == packed;
  }
  if (instruction.op != opcode + 6 ||
      words[0] != ((opcode + 6) | (arguments.length << 8)) ||
      words[2] != arguments.first) {
    return false;
  }
  return List.generate(
    arguments.length,
    (i) => arguments[i] == arguments.first + i,
  ).every((matches) => matches);
}

/// Rejects explicit dependencies on replaced wrappers outside their validated
/// inheritance chain. Call on every APK DEX after validating that chain. Merely
/// having a type_id is not a dependency; external hierarchy, signatures and
/// instruction references are. Reflection and JNI are outside this inspection.
/// Unrecognized instructions or dynamic call sites fail closed.
bool hasApkApplicationWrapperDependencies(
  Uint8List source, {
  required Set<String> applicationNames,
}) {
  try {
    final dex = _Dex(source);
    dex.targets();
    final wrappers = {
      for (final name in applicationNames) 'L${name.replaceAll('.', '/')};',
    };
    if (wrappers.isEmpty) return false;
    bool references(String descriptor) =>
        wrappers.any((wrapper) => descriptor.contains(wrapper));
    for (var i = 0; i < dex.u32(96); i++) {
      final at = dex.u32(100) + i * 32;
      if (wrappers.contains(dex._type(dex.u32(at)))) continue;
      final superclass = dex.u32(at + 8);
      if (superclass != 0xffffffff && references(dex._type(superclass))) {
        return true;
      }
      final interfaces = dex.u32(at + 12);
      if (interfaces != 0) {
        dex._data(interfaces, 4);
        final count = dex.u32(interfaces);
        if (interfaces % 4 != 0 ||
            count > (dex.bytes.length - interfaces - 4) ~/ 2) {
          throw const FormatException('DEX class interface list bounds');
        }
        for (var j = 0; j < count; j++) {
          if (references(dex._type(dex.u16(interfaces + 4 + j * 2)))) {
            return true;
          }
        }
      }
    }
    // Include references and declarations, but exclude the wrappers' own method
    // ids: their constructors and lifecycle definitions necessarily name them.
    for (var i = 0; i < dex.methodCount; i++) {
      final at = dex.u32(92) + i * 8;
      if (!wrappers.contains(dex._type(dex.u16(at))) &&
          references(dex.methodDescriptor(i))) {
        return true;
      }
    }
    for (var i = 0; i < dex.u32(80); i++) {
      if (references(dex.fieldDescriptor(i))) return true;
    }
    // A handle can escape through a call site or encoded value, without a normal
    // invoke instruction. Resolve the entire handle table rather than just ids.
    final map = dex.u32(52), mapCount = dex.u32(map);
    for (var i = 0; i < mapCount; i++) {
      final entry = map + 4 + i * 12;
      if (dex.u16(entry) != 0x0008) continue;
      final count = dex.u32(entry + 4), offset = dex.u32(entry + 8);
      dex._data(offset, count * 8);
      if (offset % 4 != 0) {
        throw const FormatException('DEX method handle alignment');
      }
      for (var j = 0; j < count; j++) {
        final at = offset + j * 8, kind = dex.u16(at);
        if (kind > 8 || dex.u16(at + 2) != 0 || dex.u16(at + 6) != 0) {
          throw const FormatException('Invalid DEX method handle');
        }
        final index = dex.u16(at + 4);
        if (references(
          kind >= 4 ? dex.methodDescriptor(index) : dex.fieldDescriptor(index),
        )) {
          return true;
        }
      }
    }
    for (final method in dex.methods) {
      final at = dex.u32(92) + method.index * 8;
      if (wrappers.contains(dex._type(dex.u16(at))) || method.codeOffset == 0) {
        continue;
      }
      final instructions = _instructions(dex, method);
      if (instructions == null) return true;
      for (final instruction in instructions) {
        if (instruction.payload) continue;
        final op = instruction.op, words = instruction.words;
        if ({0x1c, 0x1f, 0x20, 0x22, 0x23, 0x24, 0x25}.contains(op) &&
            references(dex._type(words[1]))) {
          return true;
        }
        if (op >= 0x52 &&
            op <= 0x6d &&
            references(dex.fieldDescriptor(words[1]))) {
          return true;
        }
        if (_isInvoke(op) && references(dex.methodDescriptor(words[1]))) {
          return true;
        }
        if ((op == 0xfa || op == 0xfb || op == 0xff) &&
            _applicationPrototypeReferences(
              dex,
              op == 0xff ? words[1] : words[3],
              references,
            )) {
          return true;
        }
        if (op == 0xfc || op == 0xfd) return true;
      }
    }
    return false;
  } on FormatException catch (error) {
    throw ApkExportException('invalidApk', 'Invalid DEX: ${error.message}');
  }
}

bool _applicationPrototypeReferences(
  _Dex dex,
  int index,
  bool Function(String) references,
) {
  if (index >= dex.protoCount) {
    throw const FormatException('Invalid prototype index');
  }
  final at = dex.u32(76) + index * 12;
  if (references(dex._type(dex.u32(at + 4)))) return true;
  final parameters = dex.u32(at + 8);
  if (parameters == 0) return false;
  dex._data(parameters, 4);
  final count = dex.u32(parameters);
  if (parameters % 4 != 0 || count > (dex.bytes.length - parameters - 4) ~/ 2) {
    throw const FormatException('DEX parameter list bounds');
  }
  for (var i = 0; i < count; i++) {
    if (references(dex._type(dex.u16(parameters + 4 + i * 2)))) return true;
  }
  return false;
}

/// Result for one DEX entry. References to a method in another DEX do not count
/// as definitions. An APK must contain exactly one [hasTarget] entry.
class ApkLibraryLoaderDexInspection {
  const ApkLibraryLoaderDexInspection({
    required this.sha256,
    required this.targetMethodCount,
    required this.isSupported,
    required this.alreadyPatched,
    this.selectorAlreadyPinned = false,
    this.profileName,
    this.version,
  });

  final String sha256;
  final int targetMethodCount;
  final bool isSupported;
  final bool alreadyPatched;

  /// The selector starts with `return true`, even if the rest of its loader
  /// template is unrecognized. This observation never authorizes patching.
  final bool selectorAlreadyPinned;
  final String? profileName;
  final String? version;
  bool get hasTarget => targetMethodCount != 0;
}

/// Checks classic DEX headers, digests, table bounds and method definitions.
/// This is not a general Dalvik verifier. Eligibility requires the complete known
/// selector body and both loading branches in its callers, resolving references
/// by descriptor/value rather than by DEX table index or file offset.
ApkLibraryLoaderDexInspection inspectApkLibraryLoaderDex(Uint8List source) =>
    _inspect(source).inspection;

/// Forces the verified loader selector to return true, which selects the APK's
/// `System.loadLibrary("Src")` branch in the verified loading template. The source
/// is never changed; even an already-patched input returns an independent copy.
Uint8List patchApkLibraryLoaderDex(Uint8List source) {
  final inspected = _inspect(source);
  final method = inspected.method;
  if (!inspected.inspection.isSupported || method == null) {
    throw ApkExportException(
      'unsupportedApk',
      'Unsupported APK library-loader DEX (${inspected.inspection.sha256}; '
          '${inspected.inspection.targetMethodCount} target definitions)',
    );
  }
  final output = Uint8List.fromList(source);
  if (!inspected.inspection.alreadyPatched) {
    output.setRange(
      method.codeOffset + 16,
      method.codeOffset + 20,
      _replacement,
    );
    output.setRange(
      12,
      32,
      crypto.sha1.convert(Uint8List.sublistView(output, 32)).bytes,
    );
    ByteData.sublistView(
      output,
    ).setUint32(8, _adler32(output, 12), Endian.little);
    final verified = _inspect(output);
    if (!verified.inspection.isSupported ||
        !verified.inspection.alreadyPatched ||
        verified.method?.codeOffset != method.codeOffset) {
      throw const ApkExportException(
        'invalidApk',
        'Patched DEX failed library-loader verification',
      );
    }
  }
  return output;
}

const _targetClass = 'Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;';
const _targetName = 'NeedLoadCacheLib';
const _replacement = <int>[0x12, 0x10, 0x0f, 0x00]; // const/4 v0,1; return v0

// Historical hashes are diagnostic version labels only, never patch authority.
const _knownVersions = <String, String>{
  'c18cefb9815c3a3052c9954aded96f3eb5130cad497e69df8560ef189e4cf987': '4.3.0',
  'f44038d7d5377762be653d86ef8ac42265f40c94b2f4f264286c60329102a511': '4.3.0',
  'c28b0da939034ca1bf44eeeaa3b495736e271e9cb4aed354b52af7b88b733905': '4.3.2',
  'bebe619fbaa6b75638578abe7fd10d0acc26b2cfef180fb30a47dec8fc435cd2': '4.3.2',
};

class _Inspected {
  _Inspected(this.inspection, this.method);
  final ApkLibraryLoaderDexInspection inspection;
  final _Method? method;
}

_Inspected _inspect(Uint8List source) {
  try {
    final dex = _Dex(source);
    final targets = dex.targets();
    final hash = crypto.sha256.convert(source).toString();
    final method = targets.length == 1 ? targets.single : null;
    bool hasPinnedPrefix(_Method target) =>
        target.codeOffset != 0 &&
        dex.u32(target.codeOffset + 12) >= 2 &&
        dex.u32(target.codeOffset + 16) == 0x000f1012;
    final patched = method != null && hasPinnedPrefix(method);
    final supported = method != null && _matches(dex, method, patched);
    return _Inspected(
      ApkLibraryLoaderDexInspection(
        sha256: hash,
        targetMethodCount: targets.length,
        isSupported: supported,
        alreadyPatched: supported && patched,
        selectorAlreadyPinned: targets.any(hasPinnedPrefix),
        profileName: supported ? 'sexy-app-framework-library-loader-v1' : null,
        version: supported ? _knownVersions[hash] : null,
      ),
      supported ? method : null,
    );
  } on FormatException catch (error) {
    throw ApkExportException('invalidApk', 'Invalid DEX: ${error.message}');
  }
}

bool _matches(_Dex dex, _Method method, bool patched) {
  final code = method.codeOffset;
  if (code == 0 ||
      method.flags != 2 ||
      !method.direct ||
      dex.u16(code) != 8 ||
      dex.u16(code + 2) != 1 ||
      dex.u16(code + 4) != 3 ||
      dex.u16(code + 6) != 0 ||
      dex.u32(code + 12) != 70) {
    return false;
  }
  if (!_matchTemplate(dex, method, 0, _selectorTemplate, patched: patched)) {
    return false;
  }
  if (dex.hasTargetMethodHandle()) return false;
  final callers = <String, _Method>{};
  for (final defined in dex.activityMethods) {
    final name = dex.methodDescriptor(defined.index);
    if (name == '$_targetClass->LazyCreate(Landroid/os/Bundle;)V' ||
        name == '$_targetClass->onCreate(Landroid/os/Bundle;)V') {
      if (callers.containsKey(name)) return false;
      callers[name] = defined;
    }
  }
  if (callers.length != 2) return false;
  final allowedCalls = <int, int>{};
  for (final caller in callers.values) {
    final lazy = dex.methodDescriptor(caller.index).contains('->LazyCreate(');
    if (!_matchesCaller(dex, caller, lazy)) return false;
    allowedCalls[caller.index] = lazy ? 3 : 22;
  }
  // The private selector must have exactly the two verified call sites. Decode
  // instructions (including payload sizes), so operand words cannot be mistaken
  // for calls and an extra caller cannot silently inherit the new return value.
  var calls = 0;
  for (final defined in dex.methods) {
    if (defined.codeOffset == 0) continue;
    final instructions = _instructions(dex, defined);
    if (instructions == null) return false;
    for (final instruction in instructions) {
      if (_isInvoke(instruction.op) &&
          dex.methodDescriptor(instruction.words[1]) ==
              '$_targetClass->$_targetName()Z') {
        if (allowedCalls[defined.index] != instruction.pc) return false;
        calls++;
      }
    }
  }
  return calls == 2;
}

class _Method {
  _Method(this.index, this.flags, this.codeOffset, this.direct);
  final int index, flags, codeOffset;
  final bool direct;
}

const _builder = 'Ljava/lang/StringBuilder;';
const _stringType = 'Ljava/lang/String;';
const _builderInit = '$_builder-><init>()V';
const _append = '$_builder->append($_stringType)$_builder';
const _toString = '$_builder->toString()$_stringType';
const _folder = '$_targetClass->GetUserDataFolder()$_stringType';
const _load = 'Ljava/lang/System;->load($_stringType)V';
const _loadLibrary = 'Ljava/lang/System;->loadLibrary($_stringType)V';

// Each row is one instruction: opcode/register word, symbolic reference (when
// present), then unchanged register/branch/literal words. All 70 code units are
// accounted for, including the unreachable original tail in a patched input.
const _selectorTemplate = <List<Object>>[
  [0x0022, _builder],
  [0x1070, _builderInit, 0],
  [0x1070, _folder, 7],
  [0x010c],
  [0x206e, _append, 0x0010],
  [0x000c],
  [0x011a, '/libSrc.so'],
  [0x206e, _append, 0x0010],
  [0x000c],
  [0x106e, _toString, 0],
  [0x000c],
  [0x0122, 'Ljava/io/File;'],
  [0x2070, 'Ljava/io/File;-><init>($_stringType)V', 1],
  [0x106e, 'Ljava/io/File;->exists()Z', 1],
  [0x000a],
  [0x1212],
  [0x0039, 3],
  [0x020f],
  [0x1070, '$_targetClass->GetCurrentVersionCode()$_stringType', 7],
  [0x000c],
  [0x0312],
  [
    0x206e,
    '$_targetClass->getPreferences(I)Landroid/content/SharedPreferences;',
    0x0037,
  ],
  [0x040c],
  [0x051a, 'HotUpdateSOHostVersionCode'],
  [0x061a, ''],
  [
    0x3072,
    'Landroid/content/SharedPreferences;->getString($_stringType$_stringType)$_stringType',
    0x0654,
  ],
  [0x050c],
  [0x106e, '$_stringType->isEmpty()Z', 0],
  [0x060a],
  [0x0639, 9],
  [0x206e, '$_stringType->equals(Ljava/lang/Object;)Z', 0x0050],
  [0x000a],
  [0x0038, 3],
  [0x030f],
  [
    0x3070,
    '$_targetClass->InvalidateHotUpdateSO(Ljava/io/File;Landroid/content/SharedPreferences;)V',
    0x0417,
  ],
  [0x020f],
];

const _onCreatePrefix = <List<Object>>[
  [0x0108, 16],
  [0x0063, '$_targetClass->DEBUG:Z'],
  [0x021a, 'Activity'],
  [0x0038, 7],
  [0x001a, 'onCreate.'],
  [0x2071, 'Landroid/util/Log;->i($_stringType$_stringType)I', 2],
  [
    0x0177,
    'Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onCreate(Landroid/app/Activity;)V',
    16,
  ],
  [0x0275, 'Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V', 16],
  [0x0174, '$_targetClass->HideBottomUIMenu()V', 16],
];

bool _matchTemplate(
  _Dex dex,
  _Method method,
  int start,
  List<List<Object>> template, {
  bool patched = false,
}) {
  final code = method.codeOffset;
  var pc = start;
  for (var i = 0; i < template.length; i++) {
    final expected = template[i];
    if (pc + expected.length > dex.u32(code + 12)) return false;
    final at = code + 16 + pc * 2;
    if (patched && i == 0) {
      if (dex.u32(at) != 0x000f1012) return false;
    } else {
      for (var j = 0; j < expected.length; j++) {
        final word = dex.u16(at + j * 2), value = expected[j];
        if (value is int) {
          if (word != value) return false;
        } else {
          final op = (expected.first as int) & 255;
          final actual = op == 0x1a
              ? dex._string(word)
              : op == 0x22
              ? dex._type(word)
              : op == 0x63
              ? dex.fieldDescriptor(word)
              : dex.methodDescriptor(word);
          if (actual != value) return false;
        }
      }
    }
    pc += expected.length;
  }
  return true;
}

List<List<Object>> _loaderTemplate(bool lazy) {
  final self = lazy ? 13 : 16, temp = lazy ? 1 : 3;
  final direct = lazy ? 0x1070 : 0x0176;
  return [
    [direct, '$_targetClass->$_targetName()Z', self],
    [0x000a],
    [0x0039, 29], // true -> the Src/loadLibrary branch, never the cache path
    [0x0022, _builder],
    [0x1070, _builderInit, 0],
    [direct, _folder, self],
    [(temp << 8) | 0x0c],
    [0x206e, _append, temp << 4],
    [0x000c],
    [(temp << 8) | 0x1a, '/libSrc.so'],
    [0x206e, _append, temp << 4],
    [0x000c],
    [0x106e, _toString, 0],
    [0x000c],
    [0x1071, _load, 0],
    [0x0628], // cache path rejoins after loadLibrary
    [0x001a, 'Src'],
    [0x1071, _loadLibrary, 0],
  ];
}

bool _matchesCaller(_Dex dex, _Method method, bool lazy) {
  final code = method.codeOffset, start = lazy ? 3 : 22, end = lazy ? 41 : 60;
  if (code == 0 ||
      method.flags != 1 ||
      method.direct ||
      dex.u16(code) != (lazy ? 15 : 18) ||
      dex.u16(code + 2) != 2 ||
      dex.u16(code + 4) < 2 ||
      dex.u16(code + 4) > dex.u16(code) ||
      dex.u32(code + 12) <= end ||
      !_matchTemplate(dex, method, start, _loaderTemplate(lazy))) {
    return false;
  }
  if (lazy &&
      !_matchTemplate(dex, method, 0, const [
        [0x106e, '$_targetClass->HideBottomUIMenu()V', 13],
      ])) {
    return false;
  }
  if (!lazy && !_matchTemplate(dex, method, 0, _onCreatePrefix)) return false;
  final instructions = _instructions(dex, method);
  if (instructions == null) return false;
  final starts = {
    for (final item in instructions)
      if (!item.payload) item.pc,
  };
  if (!starts.contains(start) || !starts.contains(end)) return false;
  for (final item in instructions) {
    if (_isInvoke(item.op)) {
      final name = dex.methodDescriptor(item.words[1]);
      if ((name == _load && item.pc != start + 29) ||
          (name == _loadLibrary && item.pc != start + 35)) {
        return false;
      }
    }
    final targets = _branchTargets(instructions, item);
    if (targets == null) return false;
    for (final target in targets) {
      if (!starts.contains(target) || (item.pc >= end && target < end)) {
        return false;
      }
    }
  }
  // Exceptions must not bypass the selector or either load branch. Original
  // callers contain later try blocks; those do not constrain unrelated code.
  return dex.safeCallerTries(method, starts, 0, end);
}

class _Instruction {
  _Instruction(this.pc, this.op, this.words, {this.payload = false});
  final int pc, op;
  final List<int> words;
  final bool payload;
}

bool _isInvoke(int op) =>
    (op >= 0x6e && op <= 0x72) ||
    (op >= 0x74 && op <= 0x78) ||
    op == 0xfa ||
    op == 0xfb;

// Instruction sizes only; no rewriting or speculative interpretation. Unknown
// opcodes fail closed. Payloads are decoded as data and cannot become call sites.
List<_Instruction>? _instructions(_Dex dex, _Method method) {
  final code = method.codeOffset, count = dex.u32(code + 12);
  final result = <_Instruction>[];
  for (var pc = 0; pc < count;) {
    final at = code + 16 + pc * 2, first = dex.u16(at), op = first & 255;
    var size = 0, payload = false;
    if (op == 0 && first != 0) {
      payload = true;
      if (pc.isOdd || pc + 2 > count) return null;
      final n = dex.u16(at + 2);
      if (first == 0x0100) {
        size = 4 + n * 2;
      } else if (first == 0x0200) {
        size = 2 + n * 4;
      } else if (first == 0x0300) {
        if (pc + 4 > count || !{1, 2, 4, 8}.contains(n)) return null;
        size = 4 + (n * dex.u32(at + 4) + 1) ~/ 2;
      } else {
        return null;
      }
    } else if (op == 0x18) {
      size = 5;
    } else if (op == 0xfa || op == 0xfb) {
      size = 4;
    } else if ({
          0x03,
          0x06,
          0x09,
          0x14,
          0x17,
          0x1b,
          0x24,
          0x25,
          0x26,
          0x2a,
          0x2b,
          0x2c,
          0xfc,
          0xfd,
        }.contains(op) ||
        _isInvoke(op)) {
      size = 3;
    } else if ({
          0x02,
          0x05,
          0x08,
          0x13,
          0x15,
          0x16,
          0x19,
          0x1a,
          0x1c,
          0x1f,
          0x20,
          0x22,
          0x23,
          0x29,
          0xfe,
          0xff,
        }.contains(op) ||
        (op >= 0x2d && op <= 0x3d) ||
        (op >= 0x44 && op <= 0x6d) ||
        (op >= 0x90 && op <= 0xaf) ||
        (op >= 0xd0 && op <= 0xe2)) {
      size = 2;
    } else if (op <= 0x12 ||
        {0x1d, 0x1e, 0x21, 0x27, 0x28}.contains(op) ||
        (op >= 0x7b && op <= 0x8f) ||
        (op >= 0xb0 && op <= 0xcf)) {
      size = 1;
    } else {
      return null;
    }
    if (size > count - pc) return null;
    result.add(
      _Instruction(pc, op, [
        for (var j = 0; j < size; j++) dex.u16(at + j * 2),
      ], payload: payload),
    );
    pc += size;
  }
  return result;
}

int _signed16(int n) => n >= 0x8000 ? n - 0x10000 : n;
int _signed32(int low, int high) {
  final n = low + high * 65536;
  return n >= 0x80000000 ? n - 0x100000000 : n;
}

List<int>? _branchTargets(List<_Instruction> all, _Instruction item) {
  if (item.payload) return const [];
  final op = item.op, words = item.words, pc = item.pc;
  if (op == 0x28) {
    final n = words[0] >> 8;
    return [pc + (n >= 128 ? n - 256 : n)];
  }
  if (op == 0x29 || (op >= 0x32 && op <= 0x3d)) {
    return [pc + _signed16(words[1])];
  }
  if (op == 0x2a) return [pc + _signed32(words[1], words[2])];
  if (op != 0x26 && op != 0x2b && op != 0x2c) return const [];
  final payloadPc = pc + _signed32(words[1], words[2]);
  final candidates = all.where(
    (entry) => entry.pc == payloadPc && entry.payload,
  );
  if (candidates.length != 1) return null;
  final data = candidates.single.words;
  if (data[0] !=
      (op == 0x26
          ? 0x0300
          : op == 0x2b
          ? 0x0100
          : 0x0200)) {
    return null;
  }
  if (op == 0x26) return const [];
  final n = data[1], start = op == 0x2b ? 4 : 2 + n * 2;
  return [
    for (var i = 0; i < n; i++)
      pc + _signed32(data[start + i * 2], data[start + i * 2 + 1]),
  ];
}

class _Dex {
  _Dex(this.bytes) : view = ByteData.sublistView(bytes) {
    if (bytes.length < 112 ||
        bytes[0] != 0x64 ||
        bytes[1] != 0x65 ||
        bytes[2] != 0x78 ||
        bytes[3] != 0x0a ||
        bytes[7] != 0) {
      throw const FormatException('Missing classic DEX header');
    }
    final version = String.fromCharCodes(bytes.sublist(4, 7));
    if (!{'035', '037', '038', '039', '040'}.contains(version)) {
      throw ApkExportException(
        'unsupportedApk',
        'Unsupported DEX version $version',
      );
    }
    if (u32(32) != bytes.length || u32(36) != 112 || u32(40) != 0x12345678) {
      throw const FormatException('DEX size, header or byte order');
    }
    if (u32(8) != _adler32(bytes, 12)) {
      throw const FormatException('DEX Adler32 mismatch');
    }
    final signature = crypto.sha1
        .convert(Uint8List.sublistView(bytes, 32))
        .bytes;
    if (!List.generate(
      20,
      (i) => i,
    ).every((i) => bytes[12 + i] == signature[i])) {
      throw const FormatException('DEX SHA1 mismatch');
    }
    dataOffset = u32(108);
    if (dataOffset < 112 ||
        dataOffset % 4 != 0 ||
        u32(104) != bytes.length - dataOffset) {
      throw const FormatException('DEX data section bounds');
    }
    final linkSize = u32(44), linkOffset = u32(48);
    if (linkSize == 0 ? linkOffset != 0 : !_inBounds(linkOffset, linkSize)) {
      throw const FormatException('DEX link section bounds');
    }
    final spans = <(int, int)>[];
    for (final entry in const [
      (56, 4),
      (64, 4),
      (72, 12),
      (80, 8),
      (88, 8),
      (96, 32),
    ]) {
      final count = u32(entry.$1), offset = u32(entry.$1 + 4);
      if (count == 0) {
        if (offset != 0) {
          throw const FormatException('Nonempty zero-size table');
        }
      } else {
        if (offset < 112 ||
            offset % 4 != 0 ||
            count > (dataOffset - offset) ~/ entry.$2 ||
            offset > dataOffset) {
          throw const FormatException('DEX id table bounds');
        }
        spans.add((offset, offset + count * entry.$2));
      }
    }
    spans.sort((a, b) => a.$1.compareTo(b.$1));
    for (var i = 1; i < spans.length; i++) {
      if (spans[i].$1 < spans[i - 1].$2) {
        throw const FormatException('Overlapping DEX id tables');
      }
    }
    _map();
  }

  final Uint8List bytes;
  final ByteData view;
  late final int dataOffset;
  final _strings = <int, String>{};
  final _methodNames = <int, String>{};
  final methods = <_Method>[];
  final activityMethods = <_Method>[];
  int get stringCount => u32(56);
  int get typeCount => u32(64);
  int get protoCount => u32(72);
  int get methodCount => u32(88);
  bool _inBounds(int offset, int count) =>
      offset >= 0 &&
      count >= 0 &&
      offset <= bytes.length &&
      count <= bytes.length - offset;
  void _range(int offset, int count) {
    if (!_inBounds(offset, count)) {
      throw const FormatException('Truncated DEX item');
    }
  }

  void _data(int offset, [int count = 1]) {
    if (offset < dataOffset) {
      throw const FormatException('Invalid DEX data offset');
    }
    _range(offset, count);
  }

  int u16(int offset) {
    _range(offset, 2);
    return view.getUint16(offset, Endian.little);
  }

  int u32(int offset) {
    _range(offset, 4);
    return view.getUint32(offset, Endian.little);
  }

  void _map() {
    final at = u32(52);
    _data(at, 4);
    final count = u32(at);
    if (at % 4 != 0 || count > (bytes.length - at - 4) ~/ 12) {
      throw const FormatException('Invalid DEX map');
    }
    final entries = <int, (int, int)>{};
    var previousOffset = -1;
    for (var i = 0; i < count; i++) {
      final p = at + 4 + i * 12;
      final type = u16(p), size = u32(p + 4), offset = u32(p + 8);
      if (u16(p + 2) != 0 ||
          size == 0 ||
          offset >= bytes.length ||
          offset < previousOffset ||
          entries.containsKey(type)) {
        throw const FormatException('Invalid DEX map entry');
      }
      entries[type] = (size, offset);
      previousOffset = offset;
    }
    if (entries[0] != (1, 0) || entries[0x1000] != (1, at)) {
      throw const FormatException('DEX map/header mismatch');
    }
    for (var i = 1; i <= 6; i++) {
      final size = u32(48 + i * 8), offset = u32(52 + i * 8);
      if (size == 0 ? entries.containsKey(i) : entries[i] != (size, offset)) {
        throw const FormatException('DEX map/id-table mismatch');
      }
    }
  }

  (int, int) _uleb(int offset) {
    var value = 0;
    for (var i = 0; i < 5; i++) {
      _range(offset, 1);
      final b = bytes[offset++];
      if (i == 4 && b > 15) {
        throw const FormatException('DEX ULEB128 overflow');
      }
      value += (b & 127) * (1 << (i * 7));
      if (b & 128 == 0) {
        return (value, offset);
      }
    }
    throw const FormatException('Unterminated DEX ULEB128');
  }

  String _string(int index) {
    if (index >= stringCount) {
      throw const FormatException('Invalid string index');
    }
    return _strings.putIfAbsent(index, () {
      var p = u32(u32(60) + index * 4);
      _data(p);
      final header = _uleb(p);
      p = header.$2;
      final units = <int>[];
      while (true) {
        _range(p, 1);
        final a = bytes[p++];
        if (a == 0) {
          break;
        }
        if (a < 128) {
          units.add(a);
        } else if (a & 0xe0 == 0xc0) {
          _range(p, 1);
          final b = bytes[p++];
          final unit = (a & 31) * 64 + (b & 63);
          if (b & 0xc0 != 0x80 || (unit < 128 && unit != 0)) {
            throw const FormatException('Invalid modified UTF8');
          }
          units.add(unit);
        } else if (a & 0xf0 == 0xe0) {
          _range(p, 2);
          final b = bytes[p++], c = bytes[p++];
          final unit = (a & 15) * 4096 + (b & 63) * 64 + (c & 63);
          if (b & 0xc0 != 0x80 || c & 0xc0 != 0x80 || unit < 2048) {
            throw const FormatException('Invalid modified UTF8');
          }
          units.add(unit);
        } else {
          throw const FormatException('Invalid modified UTF8');
        }
        if (units.length > header.$1) {
          throw const FormatException('DEX string length');
        }
      }
      if (units.length != header.$1) {
        throw const FormatException('DEX string length');
      }
      return String.fromCharCodes(units);
    });
  }

  String _type(int index) {
    if (index >= typeCount) {
      throw const FormatException('Invalid type index');
    }
    return _string(u32(u32(68) + index * 4));
  }

  String fieldDescriptor(int index) {
    if (index < 0 || index >= u32(80)) {
      throw const FormatException('Invalid field index');
    }
    final p = u32(84) + index * 8;
    return '${_type(u16(p))}->${_string(u32(p + 4))}:${_type(u16(p + 2))}';
  }

  bool hasTargetMethodHandle() {
    final map = u32(52), count = u32(map);
    for (var i = 0; i < count; i++) {
      final entry = map + 4 + i * 12;
      if (u16(entry) != 0x0008) continue;
      final size = u32(entry + 4), offset = u32(entry + 8);
      _data(offset, size * 8);
      if (offset % 4 != 0) {
        throw const FormatException('DEX method handle alignment');
      }
      for (var j = 0; j < size; j++) {
        final at = offset + j * 8, kind = u16(at), reference = u16(at + 4);
        if (kind > 8 || u16(at + 2) != 0 || u16(at + 6) != 0) {
          throw const FormatException('Invalid DEX method handle');
        }
        if (kind >= 4) {
          // Include aliases of method_ids with the same resolved signature.
          // Unrelated SDK handles and invoke-custom sites remain eligible.
          if (methodDescriptor(reference) == '$_targetClass->$_targetName()Z') {
            return true;
          }
        } else {
          fieldDescriptor(reference);
        }
      }
    }
    return false;
  }

  String methodDescriptor(int index) => _methodNames.putIfAbsent(index, () {
    if (index < 0 || index >= methodCount) {
      throw const FormatException('Invalid method index');
    }
    final p = u32(92) + index * 8;
    final owner = _type(u16(p)), name = _string(u32(p + 4)), proto = u16(p + 2);
    if (proto >= protoCount) {
      throw const FormatException('Invalid prototype index');
    }
    final at = u32(76) + proto * 12;
    final result = _type(u32(at + 4)), parameters = u32(at + 8);
    final args = <String>[];
    if (parameters != 0) {
      _data(parameters, 4);
      final count = u32(parameters);
      if (parameters % 4 != 0 || count > (bytes.length - parameters - 4) ~/ 2) {
        throw const FormatException('DEX parameter list bounds');
      }
      for (var i = 0; i < count; i++) {
        args.add(_type(u16(parameters + 4 + i * 2)));
      }
    }
    String shortType(String type) =>
        type.startsWith('L') || type.startsWith('[') ? 'L' : type;
    if (_string(u32(at)) != shortType(result) + args.map(shortType).join()) {
      throw const FormatException('DEX prototype shorty mismatch');
    }
    return '$owner->$name(${args.join()})$result';
  });

  (int, int) _sleb(int offset) {
    var value = 0, shift = 0;
    for (var i = 0; i < 5; i++) {
      _range(offset, 1);
      final b = bytes[offset++];
      if (i == 4 && b > 7 && b < 0x78) {
        throw const FormatException('DEX SLEB128 overflow');
      }
      value += (b & 127) * (1 << shift);
      shift += 7;
      if (b & 128 == 0) {
        if (b & 64 != 0) value -= 1 << shift;
        return (value, offset);
      }
    }
    throw const FormatException('Unterminated DEX SLEB128');
  }

  int _codeEnd(int code) {
    final units = u32(code + 12), count = u16(code + 6);
    var at = code + 16 + units * 2;
    if (count == 0) return at;
    if (units.isOdd) {
      if (u16(at) != 0) throw const FormatException('DEX code padding');
      at += 2;
    }
    _data(at, count * 8 + 1);
    final base = at + count * 8, head = _uleb(base);
    var p = head.$2;
    if (head.$1 > bytes.length - p) {
      throw const FormatException('DEX catch handler count');
    }
    final handlers = <int>{};
    for (var i = 0; i < head.$1; i++) {
      handlers.add(p - base);
      final size = _sleb(p);
      p = size.$2;
      if (size.$1.abs() > typeCount) {
        throw const FormatException('DEX catch type count');
      }
      for (var j = 0; j < size.$1.abs(); j++) {
        final type = _uleb(p);
        _type(type.$1);
        final target = _uleb(type.$2);
        p = target.$2;
        if (target.$1 >= units) {
          throw const FormatException('DEX catch address');
        }
      }
      if (size.$1 <= 0) {
        final target = _uleb(p);
        p = target.$2;
        if (target.$1 >= units) {
          throw const FormatException('DEX catch address');
        }
      }
    }
    var previousEnd = 0;
    for (var i = 0; i < count; i++) {
      final entry = at + i * 8,
          start = u32(entry),
          end = start + u16(entry + 4);
      if (start < previousEnd ||
          start >= end ||
          end > units ||
          !handlers.contains(u16(entry + 6))) {
        throw const FormatException('DEX try item bounds or handler');
      }
      previousEnd = end;
    }
    return p;
  }

  bool safeCallerTries(
    _Method method,
    Set<int> starts,
    int protectedStart,
    int protectedEnd,
  ) {
    final code = method.codeOffset,
        units = u32(code + 12),
        count = u16(code + 6);
    if (count == 0) return true;
    var at = code + 16 + units * 2;
    if (units.isOdd) {
      if (u16(at) != 0) throw const FormatException('DEX code padding');
      at += 2;
    }
    _data(at, count * 8 + 1);
    final base = at + count * 8, head = _uleb(base);
    var p = head.$2;
    if (head.$1 > bytes.length - p) {
      throw const FormatException('DEX catch handler count');
    }
    final handlers = <int>{};
    for (var i = 0; i < head.$1; i++) {
      handlers.add(p - base);
      final size = _sleb(p);
      p = size.$2;
      if (size.$1.abs() > typeCount) {
        throw const FormatException('DEX catch type count');
      }
      for (var j = 0; j < size.$1.abs(); j++) {
        final type = _uleb(p);
        _type(type.$1);
        final target = _uleb(type.$2);
        p = target.$2;
        if (!starts.contains(target.$1) ||
            (target.$1 >= protectedStart && target.$1 < protectedEnd)) {
          return false;
        }
      }
      if (size.$1 <= 0) {
        final target = _uleb(p);
        p = target.$2;
        if (!starts.contains(target.$1) ||
            (target.$1 >= protectedStart && target.$1 < protectedEnd)) {
          return false;
        }
      }
    }
    var previousEnd = 0;
    for (var i = 0; i < count; i++) {
      final entry = at + i * 8,
          start = u32(entry),
          end = start + u16(entry + 4);
      if (start < previousEnd ||
          start >= end ||
          end > units ||
          !starts.contains(start) ||
          (end != units && !starts.contains(end)) ||
          !handlers.contains(u16(entry + 6))) {
        throw const FormatException('DEX try item bounds or handler');
      }
      if (start < protectedEnd && end > protectedStart) return false;
      previousEnd = end;
    }
    return true;
  }

  bool _targetMethod(int index, int definingClass) {
    if (index >= methodCount) {
      throw const FormatException('Invalid method index');
    }
    final p = u32(92) + index * 8;
    final owner = u16(p), proto = u16(p + 2), name = u32(p + 4);
    if (owner != definingClass || proto >= protoCount) {
      throw const FormatException('DEX method owner/prototype mismatch');
    }
    final ownerName = _type(owner), methodName = _string(name);
    final protoAt = u32(76) + proto * 12;
    final shorty = _string(u32(protoAt)), returnType = _type(u32(protoAt + 4));
    final parameters = u32(protoAt + 8);
    var parameterCount = 0;
    if (parameters != 0) {
      _data(parameters, 4);
      parameterCount = u32(parameters);
      if (parameters % 4 != 0 ||
          parameterCount > (bytes.length - parameters - 4) ~/ 2) {
        throw const FormatException('DEX parameter list bounds');
      }
      for (var i = 0; i < parameterCount; i++) {
        _type(u16(parameters + 4 + i * 2));
      }
    }
    return ownerName == _targetClass &&
        methodName == _targetName &&
        shorty == 'Z' &&
        returnType == 'Z' &&
        parameterCount == 0;
  }

  List<_Method> targets() {
    final result = <_Method>[];
    final classes = <String>{};
    final codeSpans = <(int, int)>[];
    for (var i = 0; i < u32(96); i++) {
      final p = u32(100) + i * 32, owner = u32(p);
      final ownerName = _type(owner);
      if (!classes.add(ownerName)) {
        throw const FormatException('Duplicate DEX class');
      }
      var at = u32(p + 24);
      if (at == 0) {
        continue;
      }
      _data(at);
      final counts = <int>[];
      for (var j = 0; j < 4; j++) {
        final v = _uleb(at);
        counts.add(v.$1);
        at = v.$2;
      }
      for (final count in counts.take(2)) {
        if (count > u32(80)) {
          throw const FormatException('DEX class field count');
        }
        var index = 0;
        for (var j = 0; j < count; j++) {
          final delta = _uleb(at);
          at = delta.$2;
          index += delta.$1;
          final flags = _uleb(at);
          at = flags.$2;
          if (index >= u32(80) ||
              (j != 0 && delta.$1 == 0) ||
              u16(u32(84) + index * 8) != owner) {
            throw const FormatException('DEX class field index');
          }
        }
      }
      final defined = <int>{};
      for (var group = 2; group < 4; group++) {
        final count = counts[group];
        if (count > methodCount) {
          throw const FormatException('DEX class method count');
        }
        var index = 0;
        for (var j = 0; j < count; j++) {
          final delta = _uleb(at);
          at = delta.$2;
          index += delta.$1;
          final flags = _uleb(at);
          at = flags.$2;
          final code = _uleb(at);
          at = code.$2;
          if (!defined.add(index) || (j != 0 && delta.$1 == 0)) {
            throw const FormatException('Duplicate DEX method definition');
          }
          final target = _targetMethod(index, owner);
          if (code.$1 != 0) {
            _data(code.$1, 16);
            if (code.$1 % 4 != 0 ||
                u16(code.$1) < u16(code.$1 + 2) ||
                u32(code.$1 + 12) > (bytes.length - code.$1 - 16) ~/ 2) {
              throw const FormatException('DEX code item bounds');
            }
            final debug = u32(code.$1 + 8);
            if (debug != 0) _data(debug);
            codeSpans.add((code.$1, _codeEnd(code.$1)));
          }
          final method = _Method(index, flags.$1, code.$1, group == 2);
          methods.add(method);
          if (ownerName == _targetClass) activityMethods.add(method);
          if (target) {
            result.add(method);
          }
        }
      }
    }
    codeSpans.sort((a, b) => a.$1.compareTo(b.$1));
    for (var i = 1; i < codeSpans.length; i++) {
      if (codeSpans[i].$1 < codeSpans[i - 1].$2) {
        throw const FormatException('Overlapping DEX method code');
      }
    }
    return result;
  }
}

int _adler32(Uint8List bytes, int start) {
  var a = 1, b = 0, offset = start;
  while (offset < bytes.length) {
    final end = offset + 5552 < bytes.length ? offset + 5552 : bytes.length;
    while (offset < end) {
      a += bytes[offset++];
      b += a;
    }
    a %= 65521;
    b %= 65521;
  }
  return b * 65536 + a;
}
