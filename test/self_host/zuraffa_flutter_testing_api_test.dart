import 'dart:io';

import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The E2E facade's DTOs are Zorphy archetypes with strict generated codecs;
/// the facade-side [ZfaE2eWireCodec] adapters preserve the legacy wire shape.
/// These tests pin the EMITTED SOURCE (the archetypes, the codec, the
/// no-legacy guarantee, the extension/diff). The behavioral byte-compat and
/// lenient-decode proofs run in
/// `zuraffa_flutter_testing_archetype_integration_test.dart` (emit + zorphy
/// build + execute).
void main() {
  final api = emitTestingSingle(); // reassembled single facade (lossless from the #1865 split)
  final parent =
      emitTestingFacadeFiles()['lib/src/testing/zfa_e2e_driver.dart']!;

  group('ZfaE2eRect/ZfaE2eNode/ZfaE2eTreeDiff are Zorphy archetypes', () {
    test('each DTO is a Zorphy archetype with the ZorphyValue annotation', () {
      final dollarSign = r'$';
      for (final name in ['ZfaE2eRect', 'ZfaE2eNode', 'ZfaE2eTreeDiff']) {
        expect(
          api,
          contains('class $dollarSign$name'),
          reason: 'archetype $name',
        );
      }
      expect(api, contains('@ZorphyValue()'));
      expect(
        parent,
        contains("part 'zfa_e2e_driver.zorphy.dart';"),
        reason: 'the parent declares the Zorphy-generated sibling',
      );
    });

    test('no legacy fromJson/toJson in the emitted facade', () {
      expect(api, isNot(contains('factory ZfaE2eNode.fromJson(')));
      expect(api, isNot(contains('factory ZfaE2eRect.fromJson(')));
      expect(api, isNot(contains("name: 'fromJson'")));
      expect(api, isNot(contains("name: 'toJson'")));
      // The DTO codecs are the generated strict fromWire/toWire; the facade
      // calls them through the codec, not fromJson/toJson members.
      expect(api, contains('ZfaE2eNode.fromWire('));
      expect(api, contains('ZorphyWireMode.strict'));
      expect(api, contains('toWire()'));
      expect(api, isNot(contains('_signature')));
      expect(api, isNot(contains('double _number(')));
    });
  });

  group('ZfaE2eWireCodec adapters', () {
    test('decodeNode is strict and lenient on the legacy wire shapes', () {
      expect(api, contains('static ZfaE2eNode decodeNode('));
      expect(api, contains("String fallbackId = ''"));
      expect(api, contains('_normalizeNodeWire'));
      expect(api, contains('_normalizeRectWire'));
      expect(api, contains('_e2eDouble'));
      // map-key children fallbackId, list-or-map bounds, resolvedText, non-map default
      // Issue #2113: a non-string children map key throws ZfaE2eProtocolError
      // (never a TypeError), so the unchecked `entry.key as String` cast is
      // gone from the emitted codec.
      expect(
        api,
        contains(r'children map key must be a String, got ${key.runtimeType}'),
      );
      expect(api, isNot(contains('entry.key as String')));
      expect(api, contains('raw is List && raw.length >= 4'));
      expect(api, contains('_textOf(raw)'));
      expect(api, contains('ZfaE2eNode(contractId: fallbackId)'));
    });

    test(
      'a non-string children map key throws ZfaE2eProtocolError, never a '
      'TypeError (issue #2113)',
      () async {
        final normalizeNodeWire = _extractFunction(
          api,
          'Map<String, Object?> _normalizeNodeWire(',
        );
        final asMap = _extractFunction(api, 'Map<String, Object?> _asMap(');
        final normalizeRectWire = _extractFunction(
          api,
          'Map<String, Object?> _normalizeRectWire(',
        );
        final e2eDouble = _extractFunction(api, 'double _e2eDouble(');
        final textOf = _extractFunction(api, 'String? _textOf(');
        final workspace = await Directory.systemTemp.createTemp('zcg_norm_');
        addTearDown(() {
          if (workspace.existsSync()) workspace.deleteSync(recursive: true);
        });
        final probe = File('${workspace.path}/normalize_probe.dart')
          ..writeAsStringSync('''
class ZfaE2eProtocolError implements Exception {
  const ZfaE2eProtocolError(this.operation, this.answer, {this.detail});
  final String operation;
  final Map<String, Object?> answer;
  final String? detail;
  @override
  String toString() => 'ZfaE2eProtocolError: \$operation (\$detail)';
}

$normalizeNodeWire

$asMap

$e2eDouble

$normalizeRectWire

$textOf

void main() {
  bool throwsProtocolError(Map<String, Object?> raw) {
    try {
      _normalizeNodeWire(raw, 'root');
      return false;
    } on ZfaE2eProtocolError {
      return true;
    } catch (_) {
      return false;
    }
  }

  void check(bool actual, String label) {
    if (!actual) throw StateError('failed: \$label');
  }

  check(
    throwsProtocolError(<String, Object?>{
      'children': <int, Object?>{1: {'contractId': 'x'}},
    }),
    'an int children map key throws ZfaE2eProtocolError (not a TypeError)',
  );
  final normalized = _normalizeNodeWire(
    <String, Object?>{
      'children': <String, Object?>{
        'a': {'contractId': 'a'},
        'b': {'contractId': 'b'},
      },
    },
    'root',
  );
  check(normalized['children'] is List, 'string-keyed children still a list');
  check(
    (normalized['children'] as List).length == 2,
    'both string-keyed children kept',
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
              'the emitted _normalizeNodeWire failed: '
              '${run.stdout}\n${run.stderr}',
        );
        expect(run.stdout, contains('ok'));
      },
    );

    test('encodeNode preserves the exact legacy wire shape (empty children omitted)', () {
      expect(api, contains('static Map<String, Object?> encodeNode('));
      expect(api, contains('if (node.children.isNotEmpty)'));
      expect(api, contains("'bounds': node.bounds!.toWire()"));
      expect(api, contains("'children': <Object?>["));
      expect(api, contains('encodeNode(child)'));
    });

    test('treeDiffBetween uses structural node equality (issue 2121)', () {
      expect(api, contains('treeDiffBetween'));
      expect(api, contains('!_sameZfaE2eNode(previous, entry.value)'));
      // The old bare generated `==` comparison is gone from the computation.
      expect(api, isNot(contains('previous != entry.value')));
      expect(api, contains('static bool _sameZfaE2eNode('));
      expect(api, contains('static bool _sameZfaE2eValue('));
      expect(api, isNot(contains('_signature')));
    });

    test('flattened/find live in an extension on the generated node', () {
      expect(api, contains('extension ZfaE2eNodeFlattened on ZfaE2eNode'));
      expect(api, contains('Iterable<ZfaE2eNode> get flattened sync*'));
      expect(api, contains('ZfaE2eNode? find(String contractId)'));
      expect(api, contains('yield* child.flattened;'));
    });
  });

  group('ZfaE2eTreeDiff (source)', () {
    test('classifies added, removed and changed contract ids via structural equality (issue 2121)', () {
      expect(api, contains('treeDiffBetween'));
      expect(api, contains('!_sameZfaE2eNode(previous, entry.value)'));
      expect(api, isNot(contains('factory ZfaE2eTreeDiff.between(')));
      // The delimiter-collision case must read as a change via field equality.
      expect(api, isNot(contains("'_signature'")));
    });
  });

  group('the UI _answer', () {
    test(
      'an empty acknowledgment is an unknown outcome, not success',
      () async {
        final answer = _extractFunction(api, 'Map<String, Object?> _answer(');
        final workspace = await Directory.systemTemp.createTemp('zcg_');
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

  check(throwsUnavailable(const <String, Object?>{}), 'empty ack throws unknown outcome');
  check(
    throwsFailure(const <String, Object?>{'failure': {'code': 'nope'}}),
    'a structured failure still throws ZfaE2eFailure',
  );
  final normal = <String, Object?>{'ok': true, 'result': {'id': '1'}};
  check(_answer('ui.act', normal) == normal, 'a normal result passes through');
  print('ok');
}
''');
        final run = await Process.run(Platform.resolvedExecutable, [
          probe.path,
        ]);
        expect(
          run.exitCode,
          0,
          reason: 'the emitted _answer failed: ${run.stdout}\n${run.stderr}',
        );
        expect(run.stdout, contains('ok'));
      },
    );
  });

  group('ZfaE2eExtensionUi.readText resolvedText and matches (issue 1927)', () {
    test(
      '_textOf prefers a non-empty resolvedText over the static text',
      () async {
        final textOf = _extractFunction(api, 'String? _textOf(');
        final workspace = await Directory.systemTemp.createTemp('zcg_textof_');
        addTearDown(() {
          if (workspace.existsSync()) workspace.deleteSync(recursive: true);
        });
        final probe = File('${workspace.path}/textof_probe.dart')
          ..writeAsStringSync('''
$textOf

void main() {
  void check(Map<String, Object?> json, String? expected, String label) {
    final actual = _textOf(json);
    if (actual != expected) {
      print('ACTUAL: \$actual expected: \$expected (\$label)');
      throw StateError('mismatch: \$label');
    }
  }

  check({'text': 'static', 'resolvedText': '82 / 100'}, '82 / 100', 'resolvedText beats static');
  check({'text': 'static', 'resolvedText': ''}, 'static', 'empty resolvedText falls back');
  check({'text': null, 'resolvedText': 'x'}, 'x', 'null text uses resolvedText');
  check({'label': 'L', 'title': 'T'}, 'L', 'label before title');
  check({'text': 5}, null, 'non-string text is null');
  print('ok');
}
''');
        final run = await Process.run(Platform.resolvedExecutable, [
          probe.path,
        ]);
        expect(
          run.exitCode,
          0,
          reason: 'the emitted _textOf failed: ${run.stdout}\n${run.stderr}',
        );
        expect(run.stdout, contains('ok'));
      },
    );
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
