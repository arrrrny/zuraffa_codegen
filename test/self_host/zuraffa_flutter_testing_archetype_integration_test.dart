/// End-to-end proof for issue #1998 that the emitted zuraffa_flutter E2E
/// facade is a set of ZORPHY archetypes with a working strict codec:
///
///   1. the real emitter emits the facade parent + its part siblings with
///      `@ZorphyValue()` archetypes and a `part '...zorphy.dart'` directive and
///      no legacy `fromJson`/`toJson`;
///   2. a ZORPHY build (`build_runner` + `zorphy`, the toolchain the emitted
///      pubspec declares) generates the concrete sibling
///      `zfa_e2e_driver.zorphy.dart` with strict `fromWire`/`toWire`, value
///      equality and `copyWith`;
///   3. the generated package analyzes clean, and
///   4. `ZfaE2eWireCodec.encodeNode`/`decodeNode`/`treeDiffBetween` are
///      byte-compatible with the pre-#1998 hand-written wire shape and decode
///      every legacy lenient shape (map-key children fallbackId, list-or-map
///      bounds, resolvedText precedence, non-map default, omitted empty
///      children).
///
/// The byte-compat/lenient-decode probe is the proof the scratch harness ran,
/// kept in-suite so the behavior is a gated test. It is slow (a ZORPHY build
/// is ~90s cold) and skips when the resolved `zuraffa_core` toolchain is not
/// available, matching the repo's other compiles-clean gates.
library;

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';

/// The emitted facade files that form the self-contained E2E driver library
/// (the parent and its `part of` siblings) — enough to compile and exercise
/// the archetypes + codec, and nothing Flutter-dependent.
const String _driverCorePrefix = 'lib/src/testing/zfa_e2e_driver';

/// The behavioral probe: compares the facade's codec against a
/// reimplementation of the pre-#1998 hand-written wire shape and decodes every
/// lenient legacy shape. A raw string so its own `$`/`${}` interpolation stays
/// literal in the generated file.
const String _probe = r'''
import 'dart:io';
import 'package:zuraffa_flutter_testing/src/testing/zfa_e2e_driver.dart';

Map<String, Object?> oldRectToJson(ZfaE2eRect r) => {'left': r.left, 'top': r.top, 'width': r.width, 'height': r.height};
Map<String, Object?> oldNodeToJson(ZfaE2eNode n) => {
  'contractId': n.contractId,
  if (n.text != null) 'text': n.text,
  if (n.value != null) 'value': n.value,
  'enabled': n.enabled,
  'visible': n.visible,
  if (n.bounds != null) 'bounds': oldRectToJson(n.bounds!),
  if (n.children.isNotEmpty) 'children': [for (final c in n.children) oldNodeToJson(c)],
};
Map<String, Object?> oldDiffToJson(ZfaE2eTreeDiff d) => {'added': d.added, 'removed': d.removed, 'changed': d.changed};

bool sameMap(Map<Object?, Object?> a, Map<Object?, Object?> b) {
  if (a.keys.length != b.keys.length || !a.keys.every(b.containsKey)) return false;
  for (final k in a.keys) {
    final x = a[k], y = b[k];
    if (x is List && y is List) {
      if (x.length != y.length) return false;
      for (var i = 0; i < x.length; i++) {
        if (x[i] is Map && y[i] is Map) { if (!sameMap(x[i], y[i])) return false; }
        else if (x[i] != y[i]) return false;
      }
    } else if (x is Map && y is Map) { if (!sameMap(x, y)) return false; }
    else if (x != y) return false;
  }
  return true;
}

int _fails = 0;
void check(String label, bool ok) { if (!ok) _fails++; print('${ok ? "SAME" : "DIFF"}  $label'); }
void checkEncode(String label, ZfaE2eNode n) {
  final ok = sameMap(oldNodeToJson(n), ZfaE2eWireCodec.encodeNode(n));
  if (!ok) _fails++;
  print('${ok ? "SAME" : "DIFF"}  encode $label');
  if (!ok) { print('   old: ${oldNodeToJson(n)}'); print('   new: ${ZfaE2eWireCodec.encodeNode(n)}'); }
}
void main() {
  final rect = ZfaE2eRect(left: 1, top: 2, width: 3, height: 4);
  checkEncode('leaf (empty children omitted)', ZfaE2eNode(contractId: 'a'));
  checkEncode('full + children', ZfaE2eNode(contractId: 'r', text: 't', value: 5, enabled: false, visible: false, bounds: rect, children: [ZfaE2eNode(contractId: 'c1', text: 'x', bounds: rect)]));
  checkEncode('null fields + empty children', ZfaE2eNode(contractId: 'n', text: null, value: null, bounds: null, children: const []));
  checkEncode('nested empty-child leaf', ZfaE2eNode(contractId: 'r', children: [ZfaE2eNode(contractId: 'c1', children: [ZfaE2eNode(contractId: 'c2')])]));
  check('encode treeDiff', sameMap(oldDiffToJson(ZfaE2eTreeDiff(added: const ['a'], removed: const [], changed: const ['b'])), ZfaE2eTreeDiff(added: const ['a'], removed: const [], changed: const ['b']).toWire()));
  check('encode rect', sameMap(oldRectToJson(rect), rect.toWire()));

  ZfaE2eNode decode(Object? raw, [String fallbackId = '']) => ZfaE2eWireCodec.decodeNode(raw, fallbackId: fallbackId);
  void checkDec(String label, Object? wire, ZfaE2eNode expect) {
    final ok = decode(wire) == expect;
    if (!ok) _fails++;
    print('${ok ? "SAME" : "DIFF"}  decode $label');
  }
  checkDec('map-children fallbackId', {
    'contractId': 'r', 'enabled': true, 'visible': true,
    'children': {'c1': {'text': 'x'}, 'c2': {'contractId': 'c2', 'text': 'y'}},
  }, ZfaE2eNode(contractId: 'r', children: [ZfaE2eNode(contractId: 'c1', text: 'x'), ZfaE2eNode(contractId: 'c2', text: 'y')]));
  checkDec('list-rect bounds', {
    'contractId': 'r', 'enabled': true, 'visible': true, 'bounds': [1.0, 2.0, 3.0, 4.0],
  }, ZfaE2eNode(contractId: 'r', bounds: ZfaE2eRect(left: 1, top: 2, width: 3, height: 4)));
  checkDec('resolvedText feeds text (#1927)', {
    'contractId': 'r', 'text': null, 'resolvedText': '82 / 100', 'enabled': true, 'visible': true,
  }, ZfaE2eNode(contractId: 'r', text: '82 / 100'));
  final nonMap = decode('nope', 'root');
  final nonMapOk = nonMap.contractId == 'root' && nonMap.children.isEmpty;
  if (!nonMapOk) _fails++;
  print('${nonMapOk ? "SAME" : "DIFF"}  decode non-map -> fallbackId default');
  final leaf = decode({'contractId': 'a', 'enabled': true, 'visible': true});
  final leafOk = leaf.children.isEmpty && leaf.contractId == 'a';
  if (!leafOk) _fails++;
  print('${leafOk ? "SAME" : "DIFF"}  decode omitted children -> empty');
  final canon = decode({
    'contractId': 'r', 'text': 't', 'value': 5, 'enabled': false, 'visible': false,
    'bounds': {'left': 1.0, 'top': 2.0, 'width': 3.0, 'height': 4.0},
    'children': [{'contractId': 'c1', 'text': 'x', 'enabled': true, 'visible': true, 'children': []}],
  });
  final canonOk = canon.contractId == 'r' && canon.text == 't' && canon.value == 5 && canon.bounds == rect && canon.children.length == 1 && canon.children.first.contractId == 'c1';
  if (!canonOk) _fails++;
  print('${canonOk ? "SAME" : "DIFF"}  decode canonical full wire');
  final rt = decode({'contractId': 'r', 'text': 't', 'enabled': true, 'visible': true, 'children': {'c1': {'text': 'x'}}});
  check('round-trip encode(decode(map-children))', sameMap(oldNodeToJson(rt), ZfaE2eWireCodec.encodeNode(rt)));

  // Issue 2121: equal collection-valued node state must not false-change.
  // The generated ZfaE2eNode.== compares `value` with `==`, which is identity
  // for a Map/List, so two decodes of equal collection-valued state report a
  // false "changed". treeDiffBetween must use a structural node equality.
  // Two separate literals keep the decoded Map/List instances distinct (the
  // bug needs distinct-but-equal collections, not one shared instance).
  ZfaE2eNode freshCollectionsTree() => ZfaE2eWireCodec.decodeNode(<String, Object?>{
    'contractId': 'r',
    'text': 't',
    'value': {'selected': ['a']},
    'enabled': true,
    'visible': true,
    'children': [
      {'contractId': 'c1', 'value': [1, 2], 'enabled': true, 'visible': true},
    ],
  });
  ZfaE2eNode freshChangedTree() => ZfaE2eWireCodec.decodeNode(<String, Object?>{
    'contractId': 'r',
    'text': 't',
    'value': {'selected': ['b']}, // differs from freshCollectionsTree's ['a']
    'enabled': true,
    'visible': true,
    'children': [
      {'contractId': 'c1', 'value': [1, 2], 'enabled': true, 'visible': true},
    ],
  });
  final diffEqualCollections = ZfaE2eWireCodec.treeDiffBetween(
    freshCollectionsTree(),
    freshCollectionsTree(),
  );
  final collectionsOk = !diffEqualCollections.changed.contains('r') &&
      !diffEqualCollections.changed.contains('c1');
  if (!collectionsOk) _fails++;
  print('${collectionsOk ? "SAME" : "DIFF"}  treeDiff equal collection-valued state -> no changed ${diffEqualCollections.changed}');
  // anti-mask: a genuinely different collection still changes, and its equal
  // sibling does not false-change (no masking, no blanket no-op).
  final diffChanged = ZfaE2eWireCodec.treeDiffBetween(
    freshCollectionsTree(),
    freshChangedTree(),
  );
  final changedOk = diffChanged.changed.contains('r') &&
      !diffChanged.changed.contains('c1');
  if (!changedOk) _fails++;
  print('${changedOk ? "SAME" : "DIFF"}  treeDiff different collection value -> changed ${diffChanged.changed}');
  // equal primitives still not changed (the fix is not a blanket no-op).
  final diffPrimitives = ZfaE2eWireCodec.treeDiffBetween(
    ZfaE2eWireCodec.decodeNode({'contractId': 'p', 'value': 7, 'enabled': true, 'visible': true}),
    ZfaE2eWireCodec.decodeNode({'contractId': 'p', 'value': 7, 'enabled': true, 'visible': true}),
  );
  final primitivesOk = !diffPrimitives.changed.contains('p');
  if (!primitivesOk) _fails++;
  print('${primitivesOk ? "SAME" : "DIFF"}  treeDiff equal primitive value -> no changed ${diffPrimitives.changed}');

  print(_fails == 0 ? '\nALL BYTE-COMPAT / LENIENT-DECODE / STRUCTURAL-EQUALITY CHECKS PASSED' : '\n$_fails CHECK(S) FAILED');
  if (_fails != 0) exit(1);
}
''';

/// The resolved `zuraffa_core` root from this repo's package_config.json, or
/// null when it is not resolvable (the test then skips, like the compiles-clean
/// gates).
String? _resolvedCoreRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync()) as Map<String, Object?>;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  final configDir = config.parent.path;
  for (final entry in packages) {
    if (entry is! Map) continue;
    if (entry['name'] != 'zuraffa_core') continue;
    final rootUri = entry['rootUri'] as String? ?? '';
    final root = _resolveRootUri(rootUri, configDir);
    if (root == null) return null;
    return root;
  }
  return null;
}

String? _resolveRootUri(String rootUri, String configDir) {
  var path = rootUri;
  if (path.startsWith('file://')) {
    path = Uri.decodeComponent(Uri.parse(path).path);
  }
  // Absolute paths (POSIX or Windows) are used as-is; only a relative rootUri
  // is resolved against the package_config.json directory. Joining an absolute
  // path against the config dir produced a bogus `.dart_tool/...` path and
  // broke `dart pub get` in the integration test.
  if (path.startsWith('/') || RegExp(r'^[A-Za-z]:').hasMatch(path)) return path;
  return _join(configDir, path);
}

/// Joins with '/', which `dart:io` accepts on every platform (the repo's
/// compiles-clean gates build paths the same way).
String _join(String dir, String child) =>
    '$dir/${child.replaceFirst(RegExp(r'^/+'), '')}';

/// Runs [argv] in [cwd], echoing stdout/stderr, and returns the exit code.
Future<int> _run(List<String> argv, String cwd) async {
  final captured = await _capture(argv, cwd);
  if (captured.out.isNotEmpty) stdout.write(captured.out);
  if (captured.err.isNotEmpty) stderr.write(captured.err);
  return captured.code;
}

/// Runs [argv] in [cwd] and returns its streams/exit code, normalizing the
/// `ProcessResult` streams to `String` (they are typed loosely across SDKs so
/// callers never hit a non-bool/nullable condition).
Future<({String out, String err, int code})> _capture(
  List<String> argv,
  String cwd,
) async {
  final result = await Process.run(
    argv.first,
    argv.skip(1).toList(),
    workingDirectory: cwd,
  );
  final out = result.stdout;
  final err = result.stderr;
  return (
    out: out is String ? out : '',
    err: err is String ? err : '',
    code: result.exitCode,
  );
}

void main() {
  late String coreRoot;

  setUpAll(() {
    final resolved = _resolvedCoreRoot();
    if (resolved == null) {
      markTestSkipped('zuraffa_core not resolvable from package_config.json');
      return;
    }
    coreRoot = resolved;
  });

  test('emits zorphy archetypes, generates the .zorphy.dart, and stays '
      'byte-compatible with the legacy wire', () async {
    final manifest = ManifestReader(
      coreBarrelPath: '$coreRoot/lib/zuraffa_core.dart',
    ).read();
    final workspace = await Directory.systemTemp.createTemp('zcg_archetype_');
    addTearDown(() {
      if (workspace.existsSync()) workspace.deleteSync(recursive: true);
    });

    // 1. Emit the driver-core companion package (parent + part siblings) via
    //    the real companion emitter and assert the archetypes / no legacy
    //    codec / part directive. Issue 2079: the E2E driver core lives in the
    //    dev-only zuraffa_flutter_testing companion, not the facade.
    final emitted = const ZuraffaFlutterTestingEmitter()
        .emitCompanionPackage(manifest)
        .where(
          (op) =>
              op.path.startsWith(_driverCorePrefix) &&
              !op.path.contains('_vm') &&
              !op.path.contains('_widget') &&
              op.path.endsWith('.dart'),
        )
        .toList();
    expect(
      emitted,
      isNotEmpty,
      reason: 'emitter produced no driver-core files',
    );
    for (final op in emitted) {
      final file = File('${workspace.path}/${op.path}')
        ..createSync(recursive: true);
      file.writeAsStringSync(op.content!);
    }
    final parent = emitted
        .firstWhere((op) => op.path.endsWith('zfa_e2e_driver.dart'))
        .content!;
    expect(parent, contains('@ZorphyValue()'));
    expect(parent, contains(r"part 'zfa_e2e_driver.zorphy.dart';"));
    expect(parent, isNot(contains('factory ZfaE2eNode.fromJson(')));
    expect(parent, isNot(contains('factory ZfaE2eRect.fromJson(')));
    expect(parent, isNot(contains("name: 'toJson'")));

    // 2. Pubspec: the companion plus the ZORPHY build toolchain the emitter
    //    declares (mirrors the emitted zuraffa_flutter_testing pubspec).
    File('${workspace.path}/pubspec.yaml').writeAsStringSync(
      'name: zuraffa_flutter_testing\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: ^3.13.0\n'
      'dependencies:\n'
      '  zuraffa_core: ^${manifest.coreVersion}\n'
      '  zorphy_annotation: ^3.11.6\n'
      'dev_dependencies:\n'
      '  build_runner: ^2.16.1\n'
      '  zorphy: ^3.11.6\n',
    );

    // 3. Resolve, generate the .zorphy.dart with a ZORPHY build, analyze.
    expect(
      await _run(['dart', 'pub', 'get'], workspace.path),
      0,
      reason: 'pub get failed',
    );
    expect(
      await _run(['dart', 'run', 'zorphy:zorphy_cli', 'build'], workspace.path),
      0,
      reason: 'zorphy build failed to generate the .zorphy.dart',
    );
    // The ZORPHY build writes the concrete sibling next to the archetype
    // spec. Locate it by glob (and report the tree if it landed elsewhere,
    // e.g. a build/ output) so the failure names the real location.
    // The build generates the sibling; locate it anywhere under the workspace
    // and dump the full tree if it did not land next to the spec.
    final allFiles = <String>[];
    final wsDir = Directory(workspace.path);
    if (wsDir.existsSync()) {
      for (final e in wsDir.listSync(recursive: true)) {
        if (e is File) allFiles.add(e.path);
      }
    }
    final generatedParts = allFiles
        .where((p) => p.endsWith('.zorphy.dart'))
        .map(File.new)
        .toList();
    expect(
      generatedParts,
      isNotEmpty,
      reason:
          'the zorphy build generated no *.zorphy.dart anywhere; '
          'workspace files: ${allFiles.join(', ')}',
    );
    final generated = generatedParts.firstWhere(
      (f) => f.path.endsWith('zfa_e2e_driver.zorphy.dart'),
      orElse: () => generatedParts.first,
    );
    final generatedText = generated.readAsStringSync();
    expect(generatedText, contains('fromWire'));
    expect(generatedText, contains('toWire'));
    expect(
      await _run(['dart', 'analyze', 'lib'], workspace.path),
      0,
      reason: 'the generated facade does not analyze clean',
    );

    // 4. The behavioral probe: byte-compat + lenient decode.
    Directory('${workspace.path}/bin').createSync();
    File('${workspace.path}/bin/probe.dart').writeAsStringSync(_probe);
    final probe = await _capture([
      Platform.resolvedExecutable,
      'bin/probe.dart',
    ], workspace.path);
    if (probe.out.isNotEmpty) stdout.write(probe.out);
    if (probe.err.isNotEmpty) stderr.write(probe.err);
    expect(
      probe.code,
      0,
      reason: 'the byte-compat/lenient-decode probe failed',
    );
    expect(
      probe.out,
      contains(
        'ALL BYTE-COMPAT / LENIENT-DECODE / STRUCTURAL-EQUALITY CHECKS PASSED',
      ),
    );
    expect(probe.out, isNot(contains('DIFF')));
  }, timeout: const Timeout(Duration(minutes: 10)));
}
