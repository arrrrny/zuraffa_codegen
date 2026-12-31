import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/entity/intent_test_emitter.dart';

void main() {
  const emitter = IntentTestEmitter();

  String emit(List<IntentTestTarget> nodes) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..body = Block(
                (block) => block..statements.addAll(emitter.groups(nodes)),
              ),
          ),
        ),
    ),
  );

  String emitCodec(IntentTestTarget root, List<IntentTestTarget> nodes) =>
      CodeBuilderFactory.emit(
        emitter.codecTestLibrary(
          codecImport: 'reaction_codec.dart',
          intentImport: 'intents.dart',
          root: root,
          nodes: nodes,
        ),
      );

  const root = IntentTestTarget(
    name: 'AgentSessionIntent',
    root: 'AgentSessionIntent',
    discriminator: 'kind',
    intentName: 'agentSession',
  );
  const started = IntentTestTarget(
    name: 'SessionStarted',
    root: 'AgentSessionIntent',
    discriminator: 'kind',
    implementsType: 'AgentSessionIntent',
    intentName: 'sessionStarted',
    replaySafe: true,
    fields: [PatternField(name: 'id', type: 'String')],
  );
  const ended = IntentTestTarget(
    name: 'SessionEnded',
    root: 'AgentSessionIntent',
    discriminator: 'kind',
    implementsType: 'AgentSessionIntent',
    replaySafe: true,
  );

  test('groups the hierarchy under its root', () {
    final content = emit([root, started, ended]);
    expect(content, contains("group('AgentSessionIntent'"));
    expect(content, isNot(contains("group('SessionStarted'")));
  });

  test('the intent group carries no reaction-codec rows', () {
    // The codec is a data-boundary artifact (#1398): its rows live in the
    // codec's paired test, never in the pure intent library's test.
    final content = emit([root, started, ended]);
    expect(content, isNot(contains('ReactionIntentCodec')));
    expect(content, isNot(contains('codec.decode')));
  });

  test('pins the root wire contract from the root descriptor', () {
    final content = emit([root, started]);
    expect(
      content,
      contains(
        "expect(AgentSessionIntent.descriptor.intentName, 'agentSession')",
      ),
    );
    expect(
      content,
      contains('expect(AgentSessionIntent.descriptor.replaySafe, false)'),
    );
    expect(
      content,
      contains("expect(AgentSessionIntent.descriptor.discriminator, 'kind')"),
    );
  });

  test('emits a reaction-codec round trip per leaf', () {
    final content = emitCodec(root, [root, started, ended]);
    expect(
      content,
      contains('final codec = AgentSessionIntentReactionIntentCodec()'),
    );
    expect(content, contains('final wire = codec.encode(intent)'));
    expect(content, contains('codec.decode(codec.intentName(intent), wire)'));
    expect(content, contains('isA<SessionStarted>()'));
    expect(content, contains('(decoded as SessionStarted).toWire()'));
    expect(content, contains('isA<SessionEnded>()'));
  });

  test('emits the reaction-codec refusals', () {
    final content = emitCodec(root, [root, started]);
    expect(content, contains("codec.decode('not-sessionStarted', wire)"));
    expect(content, contains("codec.decode('any',"));
    expect(content, contains('throwsArgumentError'));
  });

  test('a standalone intent is its own codec family', () {
    const ping = IntentTestTarget(
      name: 'Ping',
      root: 'Ping',
      discriminator: 'kind',
    );
    final content = emitCodec(ping, [ping]);
    expect(content, contains('final codec = PingReactionIntentCodec()'));
    expect(content, contains('isA<Ping>()'));
  });

  test('the codec test imports the codec, the family and the harness', () {
    final content = emitCodec(root, [root, started]);
    expect(content, contains("import 'reaction_codec.dart';"));
    expect(content, contains("import 'intents.dart';"));
    expect(content, contains("import 'package:test/test.dart';"));
    expect(content, contains("group('AgentSessionIntent'"));
  });

  test('a Flutter consumer gets the flutter_test harness', () {
    final content = CodeBuilderFactory.emit(
      emitter.codecTestLibrary(
        codecImport: 'reaction_codec.dart',
        intentImport: 'intents.dart',
        root: root,
        nodes: [root, started],
        flutter: true,
      ),
    );
    expect(
      content,
      contains("import 'package:flutter_test/flutter_test.dart';"),
    );
    expect(content, isNot(contains("import 'package:test/test.dart';")));
  });

  test('round-trips every leaf through the sealed root', () {
    final content = emit([root, started, ended]);
    expect(content, contains('AgentSessionIntent.fromWire(intent.toWire())'));
    expect(content, contains('isA<SessionStarted>()'));
    expect(content, contains('isA<SessionEnded>()'));
    expect(content, contains("expect(value.intentName, 'sessionStarted')"));
    expect(content, contains('expect(value.replaySafe, true)'));
    expect(
      content,
      contains('expect(value.intentDigest(), intent.intentDigest())'),
    );
  });

  test('falls back to the class name for an undeclared intent name', () {
    final content = emit([root, ended]);
    expect(content, contains("expect(value.intentName, 'SessionEnded')"));
    expect(
      content,
      contains("expect(SessionEnded.descriptor.intentName, 'SessionEnded')"),
    );
  });

  test('rejects a wire map without the discriminator', () {
    final content = emit([root, started]);
    expect(content, contains("wire.remove('kind')"));
    expect(
      content,
      contains('expect(AgentSessionIntent.fromWire(wire).isOk, isFalse)'),
    );
  });

  test('a standalone intent is its own root and leaf', () {
    const standalone = IntentTestTarget(
      name: 'Ping',
      root: 'Ping',
      discriminator: 'kind',
      replaySafe: true,
    );
    final content = emit([standalone]);
    expect(content, contains("group('Ping'"));
    expect(content, contains('Ping.fromWire(intent.toWire())'));
    expect(content, contains('isA<Ping>()'));
    // A concrete leaf's fromWire never reads the discriminator, so removing
    // it still decodes: the rejection row would be a false failure.
    expect(content, isNot(contains('wire.remove')));
    expect(content, isNot(contains('isFalse')));
  });

  test('a dispatch root does not get its own round-trip row', () {
    final content = emit([root, started, ended]);
    expect(content, isNot(contains('isA<AgentSessionIntent>()')));
    expect(content, contains('isA<SessionStarted>()'));
  });

  test('a declared subtype marks the root as dispatching even when the '
      'subtype is not among the nodes', () {
    const dispatchRoot = IntentTestTarget(
      name: 'AgentSessionIntent',
      root: 'AgentSessionIntent',
      discriminator: 'kind',
      declaresSubTypes: true,
    );
    final content = emit([dispatchRoot]);
    expect(content, isNot(contains('isA<AgentSessionIntent>()')));
    expect(content, contains("group('AgentSessionIntent'"));
  });

  test('a root that is not among the nodes does not throw', () {
    const orphan = IntentTestTarget(
      name: 'Attached',
      root: 'SomeEntity',
      discriminator: 'kind',
      implementsType: 'SomeEntity',
    );
    final content = emit([orphan]);
    expect(content, contains("group('SomeEntity'"));
    expect(content, contains('Attached.fromWire(intent.toWire())'));
    expect(content, isNot(contains('wire.remove')));
  });

  test('generated test names carry the leaf name', () {
    final content = emit([root, started, ended]);
    expect(
      content,
      contains('round-trips through the sealed root (SessionStarted)'),
    );
    expect(
      content,
      contains(
        'declares its identity and replay classification (SessionStarted)',
      ),
    );
    expect(
      content,
      contains(
        'fromWire rejects a map without the discriminator (SessionEnded)',
      ),
    );
  });

  test('a dispatch node that is not a leaf gets no round-trip row', () {
    const middle = IntentTestTarget(
      name: 'SessionLifecycle',
      root: 'AgentSessionIntent',
      discriminator: 'kind',
      implementsType: 'AgentSessionIntent',
    );
    const leaf = IntentTestTarget(
      name: 'SessionStarted',
      root: 'AgentSessionIntent',
      discriminator: 'kind',
      implementsType: 'SessionLifecycle',
    );
    final content = emit([root, middle, leaf]);
    expect(content, isNot(contains('isA<SessionLifecycle>()')));
    expect(content, contains('isA<SessionStarted>()'));
  });

  test('a node whose payload occupies both registry names loses its '
      'descriptor rows', () {
    const shadowed = IntentTestTarget(
      name: 'Shadowed',
      root: 'Shadowed',
      discriminator: 'kind',
      fields: [PatternField(name: 'descriptor', type: 'String')],
    );
    final content = emit([shadowed]);
    expect(content, isNot(contains('Shadowed.descriptor')));
    expect(content, contains('isA<Shadowed>()'));
  });

  test('emission is deterministic', () {
    expect(emit([root, started, ended]), emit([root, started, ended]));
  });

  test('a root with no local leaf still gets a non-empty codec test (issue #2164)', () {
    const dispatchRoot = IntentTestTarget(
      name: 'AgentSessionIntent',
      root: 'AgentSessionIntent',
      discriminator: 'kind',
      intentName: 'agentSession',
      declaresSubTypes: true,
    );
    final content = emitCodec(dispatchRoot, [dispatchRoot]);
    // Non-empty: a constructibility row, not an empty group.
    expect(content, contains('expect('));
    expect(content, contains('ReactionIntentCodec'));
    // The unused intent import is dropped; the codec import stays and is used.
    expect(content, isNot(contains("import 'intents.dart';")));
    expect(content, contains("import 'reaction_codec.dart';"));
    expect(content, contains("group('AgentSessionIntent'"));
  });

  test(
    'escapes a dollar sign and a backslash in a discriminator (issue #2149)',
    () {
      // literalString(raw: false) on the discriminator (line 205) left `$` and
      // `\` unescaped in the emitted contract assertion.
      const disc =
          'k'
          r'$nd\te'; // k$nd\te
      const trickyRoot = IntentTestTarget(
        name: 'Root',
        root: 'Root',
        discriminator: disc,
      );
      final content = emit([trickyRoot]);
      expect(content, contains(r"'k\$nd\\te'"));
      expect(parseString(content: content).errors, isEmpty);
    },
  );
}
