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
    final implemented = <String>{
      for (final node in nodes)
        if (node.implementsType != null) node.implementsType!,
    };
    final leaves = [
      for (final node in nodes)
        if (!implemented.contains(node.name)) node,
    ];
    final rootNode = nodes.firstWhere((node) => node.name == root);
    final tests = <Code>[
      if (rootNode.hasDescriptor) _rootContractTest(rootNode),
      for (final leaf in leaves) ..._leafTests(leaf),
    ];
    return _ref('group').call([literalString(root), _closure(tests)]).statement;
  }

  /// The root row: the sealed root's descriptor carries the hierarchy wire
  /// contract (declared identity, baseline replay decision, discriminator).
  Code _rootContractTest(IntentTestTarget root) {
    final descriptor = refer(root.name).property('descriptor');
    return _test('the sealed root declares the wire contract', [
      _expect(
        descriptor.property('intentName'),
        literalString(root.effectiveIntentName),
      ),
      _expect(descriptor.property('replaySafe'), literalBool(root.replaySafe)),
      _expect(
        descriptor.property('discriminator'),
        literalString(root.discriminator),
      ),
    ]);
  }

  /// Every row of one concrete leaf.
  List<Code> _leafTests(IntentTestTarget leaf) => [
    _roundTripTest(leaf),
    if (leaf.hasDescriptor) _identityTest(leaf),
    _corruptWireTest(leaf),
  ];

  /// The round-trip row: the root decodes the leaf's wire map back to the
  /// same leaf, preserving its identity, replay decision and digest.
  Code _roundTripTest(IntentTestTarget leaf) {
    final intent = refer('intent');
    final decoded = refer('decoded');
    final value = refer('value');
    return _test('round-trips through the sealed root', [
      _declare('intent', _mockSingle(leaf.name)),
      _declare(
        'decoded',
        _invoke(refer(leaf.root), 'fromWire', [_invoke(intent, 'toWire')]),
      ),
      _expect(decoded.property('isOk'), _matcher('isTrue')),
      _declare('value', _invoke(decoded, 'getOrThrow')),
      _expect(value, refer('isA<${leaf.name}>').call([])),
      _expect(
        value.property('intentName'),
        literalString(leaf.effectiveIntentName),
      ),
      _expect(value.property('replaySafe'), literalBool(leaf.replaySafe)),
      _expect(_invoke(value, 'intentDigest'), _invoke(intent, 'intentDigest')),
    ]);
  }

  /// The identity row: the leaf's own descriptor reports its declared name
  /// and replay decision, so a rename cannot silently change the identity a
  /// persisted intent resolves by.
  Code _identityTest(IntentTestTarget leaf) {
    final descriptor = refer(leaf.name).property('descriptor');
    return _test('declares its identity and replay classification', [
      _expect(
        descriptor.property('intentName'),
        literalString(leaf.effectiveIntentName),
      ),
      _expect(descriptor.property('replaySafe'), literalBool(leaf.replaySafe)),
      _expect(
        descriptor.property('discriminator'),
        literalString(leaf.discriminator),
      ),
    ]);
  }

  /// The rejection row: a wire map without the discriminator is a boundary
  /// error, never a throw.
  Code _corruptWireTest(IntentTestTarget leaf) {
    final wire = refer('wire');
    return _test('fromWire rejects a map without the discriminator', [
      _declare('wire', _invoke(_mockSingle(leaf.name), 'toWire')),
      wire.property('remove').call([
        literalString(leaf.discriminator),
      ]).statement,
      _expect(
        _invoke(refer(leaf.root), 'fromWire', [wire]).property('isOk'),
        _matcher('isFalse'),
      ),
    ]);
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
      _ref('test').call([literalString(name), _closure(statements)]).statement;

  /// `refer(<name>)`, kept as one seam so every emitted symbol is built the
  /// same way.
  Reference _ref(String name) => refer(name);
}
