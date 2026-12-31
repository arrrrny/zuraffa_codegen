/// Emits the boundary tests paired with an emitted `@ZorphyIntent` hierarchy.
///
/// A codegen-mandated delivery is 100% generated output, tests included
/// (zuraffa_codegen#357), and an intent hierarchy is the archetype family whose
/// payload is replayed across a trust boundary: the test that pins its wire
/// contract is part of the emitter's deliverable, not a hand-written extra
/// (issue #633).
///
/// The emitted rows assert the surface zorphy generates from the `$`-prefixed
/// declarations:
///
///  * the sealed root dispatches a leaf's `toWire()` back to that leaf;
///  * every leaf carries its own `intentName` (declared `name:` or the class
///    name) and `replaySafe` decision across the round trip;
///  * `intentDigest()` is stable across the wire;
///  * a wire map with the discriminator removed is a boundary rejection,
///    never a throw.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/patterns/common_patterns.dart';
import '../../core/builder/shared/spec_library.dart';

/// One node of an emitted `@ZorphyIntent` hierarchy the paired test pins.
class IntentTestTarget {
  /// Creates a target for the intent node named [name].
  const IntentTestTarget({
    required this.name,
    required this.root,
    required this.discriminator,
    this.implementsType,
    this.intentName,
    this.replaySafe = false,
    this.fields = const [],
    this.declaresSubTypes = false,
  });

  /// The node's class name, without the `$` prefix.
  final String name;

  /// The hierarchy root's class name, without the `$` prefix.
  final String root;

  /// The wire discriminator field the root declares.
  final String discriminator;

  /// The parent this node implements, or `null` for the root.
  final String? implementsType;

  /// The DECLARED wire/identity name, or `null` when zorphy defaults to
  /// [name].
  final String? intentName;

  /// Whether replaying this node is side-effect-safe.
  final bool replaySafe;

  /// The node's fields, in declaration order.
  final List<PatternField> fields;

  /// Whether the node declares subtypes zorphy dispatches to.
  ///
  /// [IntentTestEmitter.groups] sees only the nodes of one library, so a
  /// subtype declared elsewhere is invisible there; the generator passes the
  /// spec's own declaration so a dispatch root is never classified as a leaf.
  final bool declaresSubTypes;

  /// The identity the generated `intentName` getter reports.
  String get effectiveIntentName => intentName ?? name;

  /// Whether zorphy emits a descriptor field for this node.
  ///
  /// The registry takes `descriptor` unless the payload already declares it,
  /// then `intentDescriptor`; a node occupying both gets no descriptor, so
  /// the test must not name one.
  bool get hasDescriptor =>
      !fields.any((field) => field.name == 'descriptor') &&
      !fields.any((field) => field.name == 'intentDescriptor');
}

/// Emits the `group(...)` blocks of the test paired with an intent library.
class IntentTestEmitter {
  /// Creates the emitter.
  const IntentTestEmitter();

  /// One group per hierarchy in [nodes], in declaration order.
  ///
  /// [nodes] is every intent archetype the library declares. Only concrete
  /// leaves get the round-trip rows: a dispatch node's `MockData.single`
  /// rotates into a leaf, so asserting its own runtime type would be a false
  /// failure.
  List<Code> groups(List<IntentTestTarget> nodes) {
    final byRoot = <String, List<IntentTestTarget>>{};
    for (final node in nodes) {
      byRoot.putIfAbsent(node.root, () => []).add(node);
    }
    return [
      for (final entry in byRoot.entries)
        _hierarchyGroup(entry.key, entry.value),
    ];
  }

  /// The group of the hierarchy rooted at [root].
  Code _hierarchyGroup(String root, List<IntentTestTarget> nodes) {
    final implemented = _implementedTypes(nodes);
    final byName = <String, IntentTestTarget>{
      for (final node in nodes) node.name: node,
    };
    // The root may not be an intent at all: an intent's `implements` chain can
    // reach a non-intent archetype in the same request, and only intents are
    // passed here. Tolerating the miss keeps the group emitting.
    final rootNode = byName[root];
    final sealedRoot = rootNode != null && _dispatches(rootNode, implemented);
    final tests = <Code>[
      if (rootNode != null && rootNode.hasDescriptor)
        _rootContractTest(rootNode),
      for (final node in nodes)
        if (!_dispatches(node, implemented))
          ..._leafTests(node, sealedRoot: sealedRoot),
    ];
    return _ref('group')
        .call([SpecLibrary.dartStringLiteral(root), _closure(tests)])
        .statement;
  }

  /// The library of the test paired with the reaction-intent codec.
  ///
  /// The codec is emitted at the data boundary, away from the intent family,
  /// so the test imports both: [codecImport] names the codec, [intentImport]
  /// the family whose `<Leaf>MockData` seeds every round-trip row. [root] is
  /// the family's sealed root and [nodes] its intent nodes (root included).
  Library codecTestLibrary({
    required String codecImport,
    required String intentImport,
    required IntentTestTarget root,
    required List<IntentTestTarget> nodes,
    bool flutter = false,
  }) {
    final leaves = _leavesOf(nodes);
    // With no concrete leaf in the request there is no round-trip row to emit.
    // The family still gets one non-empty constructibility row, and the unused
    // family import is dropped — emitting an empty group plus two unused
    // imports left the generated test uncompilable-by-lint (zuraffa_codegen#2164).
    final List<Code> rows = leaves.isEmpty
        ? [
            _test('the reaction codec for ${root.name} is constructible', [
              _declare(
                'codec',
                refer('${root.name}ReactionIntentCodec').call([]),
              ),
              _expect(
                refer('codec'),
                refer('isA<${root.name}ReactionIntentCodec>').call([]),
              ),
            ]),
          ]
        : _codecTests(root, leaves);
    return Library(
      (b) => b
        ..directives.addAll([
          Directive.import(codecImport),
          if (leaves.isNotEmpty) Directive.import(intentImport),
          Directive.import(
            flutter
                ? 'package:flutter_test/flutter_test.dart'
                : 'package:test/test.dart',
          ),
        ])
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..body = Block(
                (block) => block
                  ..statements.add(
                    _ref('group').call([
                      SpecLibrary.dartStringLiteral(root.name),
                      _closure(rows),
                    ]).statement,
                  ),
              ),
          ),
        ),
    );
  }

  /// The concrete leaves of [nodes].
  ///
  /// The same dispatch test the hierarchy group applies: a node that declares
  /// subtypes, or that another node implements, is a dispatch root, not a
  /// leaf.
  List<IntentTestTarget> _leavesOf(List<IntentTestTarget> nodes) {
    final implemented = _implementedTypes(nodes);
    return [
      for (final node in nodes)
        if (!_dispatches(node, implemented)) node,
    ];
  }

  /// The supertypes implemented by [nodes].
  Set<String> _implementedTypes(List<IntentTestTarget> nodes) => {
    for (final node in nodes)
      if (node.implementsType != null) node.implementsType!,
  };

  /// Whether [node] dispatches to subtypes instead of being a concrete leaf.
  ///
  /// A dispatch node emits a `fromWire` that reads the discriminator tag; a
  /// concrete leaf's never does. Subtypes may be declared outside [nodes], so
  /// the node's own declaration counts too.
  bool _dispatches(IntentTestTarget node, Set<String> implemented) =>
      node.declaresSubTypes || implemented.contains(node.name);

  /// The root row: the sealed root's descriptor carries the hierarchy wire
  /// contract (declared identity, baseline replay decision, discriminator).
  Code _rootContractTest(IntentTestTarget root) {
    final descriptor = refer(root.name).property('descriptor');
    return _test('the sealed root declares the wire contract', [
      _expect(
        descriptor.property('intentName'),
        SpecLibrary.dartStringLiteral(root.effectiveIntentName),
      ),
      _expect(descriptor.property('replaySafe'), literalBool(root.replaySafe)),
      _expect(
        descriptor.property('discriminator'),
        SpecLibrary.dartStringLiteral(root.discriminator),
      ),
    ]);
  }

  /// Every row of one concrete leaf.
  ///
  /// [sealedRoot] is whether the hierarchy root dispatches: then the leaf's
  /// wire map round-trips through that root and a map missing the
  /// discriminator is a rejection. A standalone intent has no dispatch root,
  /// so it round-trips through its own boundary and its `fromWire` never reads
  /// the tag.
  List<Code> _leafTests(IntentTestTarget leaf, {required bool sealedRoot}) => [
    _roundTripTest(leaf, sealedRoot: sealedRoot),
    if (leaf.hasDescriptor) _identityTest(leaf),
    if (sealedRoot) _corruptWireTest(leaf),
  ];

  /// The round-trip row: the root decodes the leaf's wire map back to the
  /// same leaf, preserving its identity, replay decision and digest.
  Code _roundTripTest(IntentTestTarget leaf, {required bool sealedRoot}) {
    final intent = refer('intent');
    final decoded = refer('decoded');
    final value = refer('value');
    final boundary = sealedRoot ? leaf.root : leaf.name;
    return _test(
      'round-trips through '
      '${sealedRoot ? 'the sealed root' : 'its own boundary'} (${leaf.name})',
      [
        _declare('intent', _mockSingle(leaf.name)),
        _declare(
          'decoded',
          _invoke(refer(boundary), 'fromWire', [_invoke(intent, 'toWire')]),
        ),
        _expect(decoded.property('isOk'), _matcher('isTrue')),
        _declare('value', _invoke(decoded, 'getOrThrow')),
        _expect(value, refer('isA<${leaf.name}>').call([])),
        _expect(
          value.property('intentName'),
          SpecLibrary.dartStringLiteral(leaf.effectiveIntentName),
        ),
        _expect(value.property('replaySafe'), literalBool(leaf.replaySafe)),
        _expect(
          _invoke(value, 'intentDigest'),
          _invoke(intent, 'intentDigest'),
        ),
      ],
    );
  }

  /// The identity row: the leaf's own descriptor reports its declared name
  /// and replay decision, so a rename cannot silently change the identity a
  /// persisted intent resolves by.
  Code _identityTest(IntentTestTarget leaf) {
    final descriptor = refer(leaf.name).property('descriptor');
    return _test(
      'declares its identity and replay classification (${leaf.name})',
      [
        _expect(
          descriptor.property('intentName'),
          SpecLibrary.dartStringLiteral(leaf.effectiveIntentName),
        ),
        _expect(
          descriptor.property('replaySafe'),
          literalBool(leaf.replaySafe),
        ),
        _expect(
          descriptor.property('discriminator'),
          SpecLibrary.dartStringLiteral(leaf.discriminator),
        ),
      ],
    );
  }

  /// The rejection row: a wire map without the discriminator is a boundary
  /// error, never a throw.
  ///
  /// Only a dispatch root validates the tag, so this row is emitted only for
  /// a leaf of a dispatching hierarchy (see [_leafTests]).
  Code _corruptWireTest(IntentTestTarget leaf) {
    final wire = refer('wire');
    return _test(
      'fromWire rejects a map without the discriminator (${leaf.name})',
      [
        _declare('wire', _invoke(_mockSingle(leaf.name), 'toWire')),
        wire.property('remove').call([
          SpecLibrary.dartStringLiteral(leaf.discriminator),
        ]).statement,
        _expect(
          _invoke(refer(leaf.root), 'fromWire', [wire]).property('isOk'),
          _matcher('isFalse'),
        ),
      ],
    );
  }

  /// The reaction-codec rows: the family codec round-trips every leaf and
  /// refuses both a mismatched identity and a map the root cannot decode.
  ///
  /// The codec is what a dead-letter replay trusts, so the rows assert the
  /// two halves of that trust: the wire a leaf encodes comes back as the same
  /// leaf, and a persisted name that does not match the wire's identity is an
  /// error rather than a silently replayed wrong intent.
  List<Code> _codecTests(IntentTestTarget root, List<IntentTestTarget> leaves) {
    final codec = refer('${root.name}ReactionIntentCodec');
    final first = leaves.isEmpty ? null : leaves.first;
    return [
      for (final leaf in leaves)
        _test('the reaction codec round-trips ${leaf.name}', [
          _declare('codec', codec.call([])),
          _declare('intent', _mockSingle(leaf.name)),
          _declare(
            'wire',
            _invoke(refer('codec'), 'encode', [refer('intent')]),
          ),
          _declare(
            'decoded',
            _invoke(refer('codec'), 'decode', [
              _invoke(refer('codec'), 'intentName', [refer('intent')]),
              refer('wire'),
            ]),
          ),
          _expect(refer('decoded'), refer('isA<${leaf.name}>').call([])),
          _expect(
            _invoke(refer('decoded').asA(refer(leaf.name)), 'toWire'),
            _matcher('equals').call([refer('wire')]),
          ),
        ]),
      if (first != null)
        _test('the reaction codec refuses a mismatched intent name', [
          _declare('codec', codec.call([])),
          _declare('wire', _invoke(_mockSingle(first.name), 'toWire')),
          _expect(
            _closure([
              _invoke(refer('codec'), 'decode', [
                SpecLibrary.dartStringLiteral(
                  'not-${first.effectiveIntentName}',
                ),
                refer('wire'),
              ]).statement,
            ]),
            _matcher('throwsArgumentError'),
          ),
          _expect(
            _closure([
              _invoke(refer('codec'), 'decode', [
                SpecLibrary.dartStringLiteral('any'),
                literalMap(<String, Expression>{}),
              ]).statement,
            ]),
            _matcher('throwsArgumentError'),
          ),
        ]),
    ];
  }

  /// `<Name>MockData.single()`.
  Expression _mockSingle(String name) =>
      _invoke(refer('${name}MockData'), 'single');

  /// `expect(actual, matcher);`.
  Code _expect(Expression actual, Expression matcher) =>
      refer('expect').call([actual, matcher]).statement;

  /// A bare matcher reference (`isTrue`, `isFalse`, …).
  Expression _matcher(String name) => refer(name);

  /// `final <name> = <value>;`.
  Code _declare(String name, Expression value) =>
      declareFinal(name).assign(value).statement;

  /// `target.<method>(<args>)`.
  Expression _invoke(
    Expression target,
    String method, [
    List<Expression> arguments = const [],
  ]) => target.property(method).call(arguments);

  /// `() { <statements> }`, as the argument `group` / `test` take.
  Expression _closure(List<Code> statements) => Method(
    (m) => m..body = Block((block) => block..statements.addAll(statements)),
  ).closure;

  /// `test('<name>', () { <statements> });`.
  Code _test(String name, List<Code> statements) =>
      _ref('test')
          .call([SpecLibrary.dartStringLiteral(name), _closure(statements)])
          .statement;

  /// `refer(<name>)`, kept as one seam so every emitted symbol is built the
  /// same way.
  Reference _ref(String name) => refer(name);
}
