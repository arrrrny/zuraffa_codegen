import 'dart:io';

import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The value types of the E2E API: a node parses the app's tree answer
/// defensively, flattens depth first and round-trips its wire form.
void main() {
  final api = emitTestingSingle(); // reassembled single facade (lossless from the #1865 split)

  group('ZfaE2eNode', () {
    test('parses a contractId-keyed tree', () {
      expect(
        api,
        contains('static ZorphyBoundaryResult<ZfaE2eNode> fromWire('),
      );
      expect(api, contains('if (rawChildren is Map<String, Object?>)'));
      expect(
        api,
        contains('ZfaE2eNode.fromWire(entry.value, fallbackId: entry.key)'),
      );
    });

    test('flattens depth first and finds by contract id', () {
      expect(api, contains('Iterable<ZfaE2eNode> get flattened sync*'));
      expect(api, contains('yield* child.flattened;'));
      expect(api, contains('ZfaE2eNode? find(String contractId)'));
    });
  });

  group('ZfaE2eTreeDiff', () {
    test('classifies added, removed and changed contract ids', () {
      expect(api, contains('factory ZfaE2eTreeDiff.between('));
      expect(api, contains('final added = <String>['));
      expect(api, contains('final removed = <String>['));
      expect(
        api,
        contains('if (!_sameZfaE2eNode(previous, entry.value))'),
        reason: 'the change check compares fields structurally',
      );
      expect(
        api,
        isNot(contains('if (_signature(previous) != _signature(entry.value))')),
        reason: 'the delimiter-joined signature is gone',
      );
    });

    // Issue 1445 finding 4: the old `_signature` joined fields with `|`, so
    // `text: 'a|b', value: 'c'` and `text: 'a', value: 'b|c'` produced the
    // same signature and the diff reported no change. Extract the emitted
    // structural comparator and prove the collision now reads as a change.
    test('the structural comparator reads a text/value delimiter collision as a change', () async {
      final helper = _extractFunction(api, 'bool _sameZfaE2eNode(');
      final workspace = await Directory.systemTemp.createTemp('zcg_signature_');
      addTearDown(() {
        if (workspace.existsSync()) workspace.deleteSync(recursive: true);
      });
      final probe = File('${workspace.path}/signature_probe.dart')
        ..writeAsStringSync('''
class ZfaE2eRect {
  ZfaE2eRect({required this.left, required this.top, required this.width, required this.height});
  final double left;
  final double top;
  final double width;
  final double height;
}

class ZfaE2eNode {
  ZfaE2eNode({required this.contractId, this.text, this.value, this.enabled = true, this.visible = true, this.bounds, this.children = const <ZfaE2eNode>[]});
  final String contractId;
  final String? text;
  final Object? value;
  final bool enabled;
  final bool visible;
  final ZfaE2eRect? bounds;
  final List<ZfaE2eNode> children;
}

$helper

void main() {
  void check(bool actual, String label) {
    if (!actual) throw StateError('failed: \$label');
  }

  final rect = ZfaE2eRect(left: 0, top: 0, width: 10, height: 10);
  // The old signature conflated these two; structurally they differ in `text`
  // and `value`.
  final swappedText = ZfaE2eNode(contractId: 'x', text: 'a|b', value: 'c', bounds: rect);
  final swappedValue = ZfaE2eNode(contractId: 'x', text: 'a', value: 'b|c', bounds: rect);
  check(!_sameZfaE2eNode(swappedText, swappedValue), 'text/value delimiter collision is a change');
  // Truly identical nodes are equal.
  check(
    _sameZfaE2eNode(swappedText, ZfaE2eNode(contractId: 'x', text: 'a|b', value: 'c', bounds: rect)),
    'identical nodes are equal',
  );
  // A nested child change is detected recursively.
  final withChild = ZfaE2eNode(contractId: 'r', children: [
    ZfaE2eNode(contractId: 'c1', text: 'one'),
  ]);
  final withChangedChild = ZfaE2eNode(contractId: 'r', children: [
    ZfaE2eNode(contractId: 'c1', text: 'two'),
  ]);
  check(!_sameZfaE2eNode(withChild, withChangedChild), 'nested child text change is detected');
  // Bounds change is detected structurally.
  check(
    !_sameZfaE2eNode(
      ZfaE2eNode(contractId: 'x', bounds: ZfaE2eRect(left: 0, top: 0, width: 10, height: 10)),
      ZfaE2eNode(contractId: 'x', bounds: ZfaE2eRect(left: 0, top: 0, width: 11, height: 10)),
    ),
    'bounds change is detected',
  );
  print('ok');
}
''');
      final run = await Process.run(Platform.resolvedExecutable, [probe.path]);
      expect(
        run.exitCode,
        0,
        reason:
            'the emitted structural comparator failed its probe:\n'
            'STDOUT:${run.stdout}\nSTDERR:${run.stderr}',
      );
      expect(run.stdout, contains('ok'));
    });
  });

  group('ZfaE2eRect', () {
    test('reads both wire shapes and defaults to zero', () async {
      expect(
        api,
        contains('static ZorphyBoundaryResult<ZfaE2eRect> fromWire('),
      );
      // Mutation survivor: builtin.logical.and_chain2_1 at
      // lib/src/self_host/zuraffa_flutter_testing_api.dart:58 negated the list
      // guard's length check (`json is List<Object?> && json.length >= 4` ->
      // `&& !(json.length >= 4)`), so a four-field list fell back to zero and
      // a short list indexed json[3]; every earlier assertion still matched.
      // Pin the exact emitted guard and branch (issue #1550).
      expect(
        api,
        contains(r'''
    if (json is List<Object?> && json.length >= 4) {
      return BoundaryOk<ZfaE2eRect>(
        ZfaE2eRect(
          left: _number(json[0]),
          top: _number(json[1]),
          width: _number(json[2]),
          height: _number(json[3]),
        ),
      );
    }'''),
      );
      expect(api, isNot(contains('!(json.length >= 4)')));
      expect(
        api,
        contains('const ZfaE2eRect(left: 0, top: 0, width: 0, height: 0)'),
      );

      final rectClass = _extractFunction(api, 'class ZfaE2eRect');
      final number = _extractFunction(api, 'double _number(');
      final workspace = await Directory.systemTemp.createTemp('zcg_rect_');
      addTearDown(() {
        if (workspace.existsSync()) workspace.deleteSync(recursive: true);
      });
      final probe = File('${workspace.path}/rect_probe.dart')
        ..writeAsStringSync('''
import 'package:zuraffa_core/zuraffa_core.dart';

$rectClass

$number

void main() {
  void check(bool actual, String label) {
    if (!actual) throw StateError('failed: \$label');
  }

  // A map reads each named edge.
  final fromMap = ZfaE2eRect.fromWire(<String, Object?>{
    'left': 1,
    'top': 2,
    'width': 3,
    'height': 4,
  }).getOrThrow();
  check(
    fromMap.left == 1 &&
        fromMap.top == 2 &&
        fromMap.width == 3 &&
        fromMap.height == 4,
    'a map reads the four named edges',
  );

  // A list reads the four positional edges.
  final fromList = ZfaE2eRect.fromWire(<Object?>[5, 6, 7, 8]).getOrThrow();
  check(
    fromList.left == 5 &&
        fromList.top == 6 &&
        fromList.width == 7 &&
        fromList.height == 8,
    'a list reads the four positional edges',
  );

  // A short list falls through the list guard to the zero default.
  final short = ZfaE2eRect.fromWire(<Object?>[1, 2, 3]).getOrThrow();
  check(
    short.left == 0 &&
        short.top == 0 &&
        short.width == 0 &&
        short.height == 0,
    'a short list defaults to zero',
  );

  // Any other shape defaults to a zero rect.
  final fallback = ZfaE2eRect.fromWire(null).getOrThrow();
  check(
    fallback.left == 0 &&
        fallback.top == 0 &&
        fallback.width == 0 &&
        fallback.height == 0,
    'an unknown shape defaults to zero',
  );

  final other = ZfaE2eRect.fromWire('nope').getOrThrow();
  check(other.left == 0 && other.width == 0, 'an unknown shape defaults to zero');
  print('ok');
}
''');
      final pkgConfig = File('.dart_tool/package_config.json').absolute.path;
      final run = await Process.run(Platform.resolvedExecutable, [
        '--packages=$pkgConfig',
        'run',
        probe.path,
      ]);
      expect(
        run.exitCode,
        0,
        reason:
            'the emitted ZfaE2eRect.fromWire failed its probe:\n'
            'STDOUT:${run.stdout}\nSTDERR:${run.stderr}',
      );
      expect(run.stdout, contains('ok'));
    });
  });

  group('ZfaE2eTreeDiff.fromWire mode and element validation', () {
    test('strict rejects a non-string element with a BoundaryErr', () async {
      final probe =
          '''
import 'package:zuraffa_core/zuraffa_core.dart';
${_treeDiffDecls(api)}

void main() {
  void check(bool actual, String label) {
    if (!actual) throw StateError('failed: \$label');
  }

  final result = ZfaE2eTreeDiff.fromWire(<String, Object?>{
    'added': <Object?>['a', 2],
    'removed': <Object?>[],
    'changed': <Object?>[],
  });
  if (result is! BoundaryErr<ZfaE2eTreeDiff>) {
    throw StateError('strict should reject a non-string element');
  }
  check(
    result.violations.any(
      (v) => v.code == 'type_mismatch' && v.path == '/added',
    ),
    'strict reports a type_mismatch on /added',
  );
  print('ok');
}
''';
      await _runProbe(probe, 'strict TreeDiff element rejection');
    });

    test('tolerant drops non-string elements instead of rejecting', () async {
      final probe =
          '''
import 'package:zuraffa_core/zuraffa_core.dart';
${_treeDiffDecls(api)}

void main() {
  void check(bool actual, String label) {
    if (!actual) throw StateError('failed: \$label');
  }

  final result = ZfaE2eTreeDiff.fromWire(
    <String, Object?>{
      'added': <Object?>['a', 2],
      'removed': <Object?>[3, 'b'],
      'changed': <Object?>[],
    },
    mode: ZorphyWireMode.tolerant,
  );
  if (result is! BoundaryOk<ZfaE2eTreeDiff>) {
    throw StateError('tolerant should accept the lenient input');
  }
  final diff = result.getOrThrow();
  check(diff.added.join(',') == 'a', 'tolerant drops the non-string in added');
  check(diff.removed.join(',') == 'b', 'tolerant drops the non-string in removed');
  check(diff.changed.isEmpty, 'tolerant keeps a well-formed empty changed');
  print('ok');
}
''';
      await _runProbe(probe, 'tolerant TreeDiff leniency');
    });

    test(
      'strict accepts a well-formed diff and tolerant round-trips it',
      () async {
        final probe =
            '''
import 'package:zuraffa_core/zuraffa_core.dart';
${_treeDiffDecls(api)}

void main() {
  void check(bool actual, String label) {
    if (!actual) throw StateError('failed: \$label');
  }

  final wire = <String, Object?>{
    'added': <Object?>['c', 'a'],
    'removed': <Object?>['b'],
    'changed': <Object?>['d'],
  };
  final strict = ZfaE2eTreeDiff.fromWire(wire);
  if (strict is! BoundaryOk<ZfaE2eTreeDiff>) {
    throw StateError('strict rejected a well-formed diff');
  }
  final strictDiff = strict.getOrThrow();
  check(
    strictDiff.added.join(',') == 'c,a' &&
        strictDiff.removed.join(',') == 'b' &&
        strictDiff.changed.join(',') == 'd',
    'strict keeps the well-formed ids in order',
  );
  final tolerant = ZfaE2eTreeDiff.fromWire(wire, mode: ZorphyWireMode.tolerant);
  if (tolerant is! BoundaryOk<ZfaE2eTreeDiff>) {
    throw StateError('tolerant rejected a well-formed diff');
  }
  check(
    tolerant.getOrThrow().added.join(',') == 'c,a',
    'tolerant keeps the well-formed ids',
  );
  print('ok');
}
''';
        await _runProbe(probe, 'TreeDiff well-formed round-trip');
      },
    );
  });

  // Issue 1445 finding 6: an adapter reply that carries no JSON becomes an
  // empty map, and the old `_answer` returned it as success, so tap/waitIdle
  // reported completion with no evidence the action ran. Extract the emitted
  // `_answer` and prove an empty (absent-ack) reply now throws an unknown
  // outcome while a real failure and a normal result still behave.
  group('the UI _answer', () {
    test(
      'an empty acknowledgment is an unknown outcome, not success',
      () async {
        final answer = _extractFunction(api, 'Map<String, Object?> _answer(');
        final workspace = await Directory.systemTemp.createTemp('zcg_answer_');
        addTearDown(() {
          if (workspace.existsSync()) workspace.deleteSync(recursive: true);
        });
        final probe = File('${workspace.path}/answer_probe.dart')
          ..writeAsStringSync('''
class ZfaE2eFailure implements Exception {
  ZfaE2eFailure(this.operation, this.details);
  final String operation;
  final Map<String, Object?> details;
  @override
  String toString() => 'ZfaE2eFailure(\$operation)';
}

class ZfaE2eUnavailable implements Exception {
  ZfaE2eUnavailable(this.operation, this.message);
  final String operation;
  final String message;
  @override
  String toString() => 'ZfaE2eUnavailable(\$operation)';
}

$answer

void main() {
  bool throwsUnavailable(Map<String, Object?> answer) {
    try {
      _answer('ui.act', answer);
      return false;
    } on ZfaE2eUnavailable {
      return true;
    } catch (_) {
      return false;
    }
  }

  bool throwsFailure(Map<String, Object?> answer) {
    try {
      _answer('ui.act', answer);
      return false;
    } on ZfaE2eFailure {
      return true;
    } catch (_) {
      return false;
    }
  }

  void check(bool actual, String label) {
    if (!actual) throw StateError('failed: \$label');
  }

  // The absent ack (empty map, no JSON) must NOT be a silent success.
  check(throwsUnavailable(const <String, Object?>{}), 'empty ack throws unknown outcome');
  // A structured top-level failure still throws ZfaE2eFailure.
  check(
    throwsFailure(const <String, Object?>{
      'failure': {'code': 'nope'},
    }),
    'a structured failure still throws ZfaE2eFailure',
  );
  // A normal result passes through untouched.
  final normal = <String, Object?>{'ok': true, 'result': {'id': '1'}};
  check(
    _answer('ui.act', normal) == normal,
    'a normal result passes through',
  );
  print('ok');
}
''');
        final run = await Process.run(Platform.resolvedExecutable, [
          probe.path,
        ]);
        expect(
          run.exitCode,
          0,
          reason:
              'the emitted _answer failed its probe:\n'
              'STDOUT:${run.stdout}\nSTDERR:${run.stderr}',
        );
        expect(run.stdout, contains('ok'));
      },
    );
  });

  // Issue 1927: the emitted _textOf must prefer a non-empty resolvedText over
  // text/label/title, and readText must read a direct resolvedText or the
  // first match's resolvedText. These tests execute the exact emitted text.
  group('ZfaE2eNode.fromWire resolvedText precedence (issue 1927)', () {
    test('a null text falls back to a non-empty resolvedText', () async {
      final probe =
          '''
import 'package:zuraffa_core/zuraffa_core.dart';
${_nodeDecls(api)}

void main() {
  final node = ZfaE2eNode.fromWire(<String, Object?>{
    'contractId': 'zfa.total',
    'text': null,
    'resolvedText': '82 / 100',
  }).getOrThrow();
  if (node.text != '82 / 100') {
    print('ACTUAL: ' + (node.text ?? 'null'));
    throw StateError('mismatch');
  }
  print('ok');
}
''';
      await _runProbe(probe, 'null text -> resolvedText');
    });

    test('a static text loses to a non-empty resolvedText', () async {
      final probe =
          '''
import 'package:zuraffa_core/zuraffa_core.dart';
${_nodeDecls(api)}

void main() {
  final node = ZfaE2eNode.fromWire(<String, Object?>{
    'contractId': 'zfa.total',
    'text': 'static',
    'resolvedText': '82 / 100',
  }).getOrThrow();
  if (node.text != '82 / 100') {
    print('ACTUAL: ' + (node.text ?? 'null'));
    throw StateError('mismatch');
  }
  print('ok');
}
''';
      await _runProbe(probe, 'static text -> resolvedText');
    });

    test('an empty resolvedText falls back to the static text', () async {
      final probe =
          '''
import 'package:zuraffa_core/zuraffa_core.dart';
${_nodeDecls(api)}

void main() {
  final node = ZfaE2eNode.fromWire(<String, Object?>{
    'contractId': 'zfa.total',
    'text': 'fallback',
    'resolvedText': '',
  }).getOrThrow();
  if (node.text != 'fallback') {
    print('ACTUAL: ' + (node.text ?? 'null'));
    throw StateError('mismatch');
  }
  print('ok');
}
''';
      await _runProbe(probe, 'empty resolvedText -> static text');
    });
  });

  group('ZfaE2eExtensionUi.readText resolvedText and matches (issue 1927)', () {
    test(
      'reads the first match resolvedText from the query envelope',
      () async {
        final probe =
            '''
${_readTextDecls(api)}

void main() async {
  final ui = _ProbeUi(_FakeDriver((request) => <String, Object?>{
    'result': <String, Object?>{
      'count': 1,
      'matches': <Object?>[
        <String, Object?>{'contractId': 'zfa.total', 'resolvedText': '82 / 100'},
      ],
    },
  }));
  final text = await ui.readText('zfa.total');
  if (text != '82 / 100') {
    print('ACTUAL: ' + (text ?? 'null'));
    throw StateError('mismatch');
  }
  print('ok');
}
''';
        await _runProbe(probe, 'matches envelope');
      },
    );

    test('reads a direct resolvedText result', () async {
      final probe =
          '''
${_readTextDecls(api)}

void main() async {
  final ui = _ProbeUi(_FakeDriver((request) => <String, Object?>{
    'result': <String, Object?>{'resolvedText': '82 / 100'},
  }));
  final text = await ui.readText('zfa.total');
  if (text != '82 / 100') {
    print('ACTUAL: ' + (text ?? 'null'));
    throw StateError('mismatch');
  }
  print('ok');
}
''';
      await _runProbe(probe, 'direct resolvedText');
    });

    test('reads the legacy text result', () async {
      final probe =
          '''
${_readTextDecls(api)}

void main() async {
  final ui = _ProbeUi(_FakeDriver((request) => <String, Object?>{
    'result': <String, Object?>{'text': '0'},
  }));
  final text = await ui.readText('zfa.total');
  if (text != '0') {
    print('ACTUAL: ' + (text ?? 'null'));
    throw StateError('mismatch');
  }
  print('ok');
}
''';
      await _runProbe(probe, 'legacy text');
    });

    test('returns null when the matches list is empty', () async {
      final probe =
          '''
${_readTextDecls(api)}

void main() async {
  final ui = _ProbeUi(_FakeDriver((request) => <String, Object?>{
    'result': <String, Object?>{'count': 0, 'matches': <Object?>[]},
  }));
  final text = await ui.readText('zfa.total');
  if (text != null) {
    print('ACTUAL: ' + (text ?? 'null'));
    throw StateError('mismatch');
  }
  print('ok');
}
''';
      await _runProbe(probe, 'empty matches -> null');
    });
  });
}

/// Cuts one declared function out of emitted source, from its signature to
/// the brace that closes it, so a probe can execute the exact emitted text.
String _extractFunction(String source, String signature) {
  final start = source.indexOf(signature);
  expect(start, isNot(-1), reason: 'emitted source declares no $signature');
  var depth = 0;
  for (var index = start; index < source.length; index++) {
    final char = source[index];
    if (char == '{') {
      depth++;
    } else if (char == '}') {
      depth--;
      if (depth == 0) {
        return source.substring(start, index + 1);
      }
    }
  }
  fail('unbalanced braces in $signature');
}

/// The emitted `ZfaE2eRect`/`ZfaE2eNode`/`_textOf`/`_number` declarations,
/// extracted from the reassembled facade so a probe executes the exact
/// emitted text (issue 1927's `_textOf` fix).
String _nodeDecls(String api) => [
  _extractFunction(api, 'class ZfaE2eRect'),
  _extractFunction(api, 'class ZfaE2eNode'),
  _extractFunction(api, 'String? _textOf(Map<String, Object?> json)'),
  _extractFunction(api, 'double _number(Object? value)'),
].join('\n');

/// The emitted `readText`/`_answer`/`_textOf` plus the exception and driver
/// stubs a probe needs to execute them standalone (issue 1927's `readText`
/// fix). The extracted methods keep their own `$` interpolations as literal
/// text; this scaffolding carries none.
/// The emitted `ZfaE2eTreeDiff` class, the rect/node helpers it references
/// through `between`, and the `_stringList` helper it calls, extracted from
/// the reassembled facade so a probe executes the exact emitted text (review
/// finding 2's element validation and finding 1's mode dispatch).
String _treeDiffDecls(String api) => [
  _nodeDecls(api),
  _extractFunction(api, 'class ZfaE2eTreeDiff'),
  _extractFunction(api, 'bool _sameZfaE2eNode('),
  _extractFunction(api, 'List<String> _stringList('),
].join('\n');

String _readTextDecls(String api) {
  final readText = _extractFunction(
    api,
    'Future<String?> readText(String contractId) async',
  );
  final answer = _extractFunction(
    api,
    'Map<String, Object?> _answer(String operation, Map<String, Object?> answer)',
  );
  final textOf = _extractFunction(
    api,
    'String? _textOf(Map<String, Object?> json)',
  );
  return '''
class ZfaE2eFailure implements Exception {
  ZfaE2eFailure(this.operation, this.details);
  final String operation;
  final Map<String, Object?> details;
}

class ZfaE2eUnavailable implements Exception {
  ZfaE2eUnavailable(this.operation, this.message);
  final String operation;
  final String message;
}

class _FakeDriver {
  final Map<String, Object?> Function(Map<String, Object?> request) onQuery;
  _FakeDriver(this.onQuery);
  Future<Map<String, Object?>> call(
    String extension, [
    Map<String, Object?> request = const <String, Object?>{},
  ]) async {
    if (extension == 'ui.query') return onQuery(request);
    throw StateError('unexpected extension');
  }
}

class _ProbeUi {
  final _FakeDriver _driver;
  _ProbeUi(this._driver);
$answer
$readText
}

$textOf
''';
}

/// Writes [body] to a scratch probe and runs it with the Dart VM, failing the
/// test unless it exits 0 and prints `ok`.
Future<void> _runProbe(String body, String label) async {
  final workspace = await Directory.systemTemp.createTemp('zcg_1927_');
  addTearDown(() {
    if (workspace.existsSync()) workspace.deleteSync(recursive: true);
  });
  final probe = File('${workspace.path}/probe_issue1927.dart')
    ..writeAsStringSync(body);
  // The probe imports package:zuraffa_core for the Zorro boundary types the
  // emitted DTOs reference, so it runs against this package's resolution.
  final pkgConfig = File('.dart_tool/package_config.json').absolute.path;
  final run = await Process.run(Platform.resolvedExecutable, [
    '--packages=$pkgConfig',
    'run',
    probe.path,
  ]);
  expect(
    run.exitCode,
    0,
    reason: '$label probe failed:\nSTDOUT:${run.stdout}\nSTDERR:${run.stderr}',
  );
  expect(run.stdout, contains('ok'), reason: '$label probe did not report ok');
}
