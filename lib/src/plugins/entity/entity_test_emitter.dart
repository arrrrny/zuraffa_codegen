/// Emits the paired test that pins the generated Zorphy surface of the domain
/// entities a `zfa make entity` step writes.
///
/// A codegen-mandated delivery is 100% generated output, tests included: a
/// hand-written entity test is a failure even when the entity itself is
/// generated (zuraffa_codegen#357). This emitter writes the test beside the
/// entity library and asserts the surface zorphy generates from the
/// `$<Entity>` spec:
///
///  * the principal key the `@ZorphyEntity(principalKey:)` declares, through
///    the descriptor's `principalKeyFields` / `encodeKey` / `validateKey` /
///    `keyDigest` / `keyComponent`;
///  * a patch applies field by field, and its envelope round-trips through
///    `fromWire`;
///  * a lens gets and sets one field, and the field descriptor keeps its
///    pointer;
///  * `fromWire(toWire())` round-trips, and a corrupt wire map is a boundary
///    rejection rather than a throw.
///
/// The seed instance is zorphy's own `<Entity>MockData`, so the test never
/// fabricates field values this emitter cannot know. An entity whose required
/// field zorphy cannot seed fails the generated test with zorphy's documented
/// `UnsupportedError` — the signal to give that field a `@ZorphyMock` hint,
/// never a reason to hand-write the test.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../../core/builder/patterns/common_patterns.dart';
import '../../core/builder/shared/spec_library.dart';
import 'intent_test_emitter.dart';

/// One domain entity the paired test pins.
class EntityTestTarget {
  /// Creates a target for the entity named [name].
  const EntityTestTarget({
    required this.name,
    this.principalKey,
    this.fields = const [],
    this.schemaVersion,
    this.migrateWireName,
  });

  /// The entity class name, without the `$` prefix (e.g. `'User'`).
  final String name;

  /// The principal-key field names in declaration order, or `null` for an
  /// entity that declares none.
  ///
  /// One name is a scalar identity; several are the composite key zorphy
  /// describes as a record typedef (issue #537).
  final List<String>? principalKey;

  /// The entity's fields, in declaration order.
  final List<PatternField> fields;

  /// The entity's wire schema version, or `null` when it is unversioned.
  ///
  /// A versioned entity gets a row pinning the descriptor's version and the
  /// forward-version boundary rejection (#525).
  final int? schemaVersion;

  /// The upcaster symbol the descriptor wires, or `null` when the entity
  /// declares none.
  ///
  /// A named upcaster gets a row proving the descriptor carries it and that a
  /// wire map persisted by an older version decodes through it (#525).
  final String? migrateWireName;
}

/// Emits the `<entity>_test.dart` paired with an emitted entity library.
class EntityTestEmitter {
  /// Creates the emitter.
  const EntityTestEmitter();

  /// Emits the boundary groups of an intent hierarchy declared in the same
  /// library (issue #633).
  final IntentTestEmitter _intentEmitter = const IntentTestEmitter();

  /// The test path paired with the entity library at [entityPath].
  ///
  /// AGENTS.md rule 11 pairs `lib/src/<path>.dart` with `test/<path>_test.dart`,
  /// so the generated test lands exactly where the pairing gate looks.
  String testPathFor(String entityPath) {
    var relative = entityPath;
    for (final prefix in const ['lib/src/', 'lib/']) {
      if (relative.startsWith(prefix)) {
        relative = relative.substring(prefix.length);
        break;
      }
    }
    final stem = relative.endsWith('.dart')
        ? relative.substring(0, relative.length - '.dart'.length)
        : relative;
    return 'test/${stem}_test.dart';
  }

  /// The library emitted for the test paired with [entityPath].
  ///
  /// [entities] are the entity archetypes the entity library declares; each
  /// contributes one `group`. [packageName] is the consumer package name when
  /// it is known, so the entity import is `package:<name>/<path>`; without it
  /// the import is relative, which needs no pubspec and is always valid from
  /// the paired test's own location. [flutter] selects the test harness import:
  /// a Flutter package carries `flutter_test`, not the standalone `test`
  /// package, so importing `package:test/test.dart` there does not resolve
  /// (zuraffa_codegen#495).
  Library emitLibrary({
    required String entityPath,
    required List<EntityTestTarget> entities,
    List<IntentTestTarget> intents = const [],
    String? packageName,
    bool flutter = false,
  }) {
    final testPath = testPathFor(entityPath);
    final packageImport = packageName != null && entityPath.startsWith('lib/')
        ? 'package:$packageName/${entityPath.substring('lib/'.length)}'
        : null;
    final entityImport =
        packageImport ??
        p.url.relative(entityPath, from: p.url.dirname(testPath));
    final testImport = flutter
        ? 'package:flutter_test/flutter_test.dart'
        : 'package:test/test.dart';
    final imports = packageImport == null
        ? [testImport, entityImport]
        : [entityImport, testImport];
    return Library(
      (b) => b
        ..directives.addAll(imports.map(Directive.import))
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..body = Block(
                (block) => block
                  ..statements.addAll([
                    for (final entity in entities) _group(entity),
                    ..._intentEmitter.groups(intents),
                  ]),
              ),
          ),
        ),
    );
  }

  /// One `group('<Entity>', () { ... })` with every surface row.
  Code _group(EntityTestTarget entity) {
    final required = _requiredField(entity);
    final tests = <Code>[
      if (entity.principalKey != null) _principalKeyTest(entity),
      if (entity.fields.isNotEmpty) _patchTest(entity),
      if (entity.fields.isNotEmpty) _lensTest(entity),
      _wireRoundTripTest(entity),
      if (entity.schemaVersion != null) _schemaVersionTest(entity),
      if (entity.migrateWireName != null) _upcastTest(entity),
      if (required != null) _corruptWireTest(entity, required),
    ];
    return _ref('group')
        .call([SpecLibrary.dartStringLiteral(entity.name), _closure(tests)])
        .statement;
  }

  /// The principal-key row: the declared key is the descriptor's, and the
  /// seeded instance encodes to it.
  Code _principalKeyTest(EntityTestTarget entity) {
    final name = entity.name;
    final keys = entity.principalKey!;
    final baseline = refer('baseline');
    final descriptor = refer(name).property('descriptor');
    final fields = descriptor.property('principalKeyFields');
    return _test('descriptor carries the principal key', [
      _declare('baseline', _mockSingle(name)),
      // A composite key has several fields: `.single` would throw at runtime,
      // so the row pins the count and both ends of the declared order instead.
      if (keys.length == 1)
        _expect(
          fields.property('single').property('name'),
          SpecLibrary.dartStringLiteral(keys.single),
        )
      else ...[
        _expect(fields.property('length'), literalNum(keys.length)),
        _expect(
          fields.property('first').property('name'),
          SpecLibrary.dartStringLiteral(keys.first),
        ),
        _expect(
          fields.property('last').property('name'),
          SpecLibrary.dartStringLiteral(keys.last),
        ),
      ],
      if (keys.length == 1)
        _expect(
          baseline.property('principalKey'),
          baseline.property(keys.single),
        ),
      _expect(
        _invoke(descriptor, 'encodeKey', [baseline]),
        literalMap({for (final key in keys) key: baseline.property(key)}),
      ),
      _expect(
        _invoke(descriptor, 'validateKey', [baseline]).property('isOk'),
        _matcher('isTrue'),
      ),
      _expect(
        _invoke(descriptor, 'keyDigest', [baseline]),
        _invoke(descriptor, 'keyDigest', [_mockSingle(name)]),
      ),
      _expect(
        _invoke(descriptor, 'keyComponent', [
          baseline,
          SpecLibrary.dartStringLiteral(keys.first),
        ]),
        baseline.property(keys.first),
      ),
    ]);
  }

  /// The patch row: a sample patch applies, diffs back to itself, and its
  /// envelope decodes to the same patch.
  Code _patchTest(EntityTestTarget entity) {
    final name = entity.name;
    final baseline = refer('baseline');
    final patch = refer('patch');
    final applied = refer('applied');
    return _test('a patch applies field by field', [
      _declare('baseline', _mockSingle(name)),
      _declare('patch', _invoke(refer('${name}MockData'), 'samplePatch')),
      _declare('applied', _invoke(patch, 'apply', [baseline])),
      _expect(
        refer('${name}Patch').call([]).property('isEmpty'),
        _matcher('isTrue'),
      ),
      _expect(
        _invoke(refer('${name}Patch'), 'diff', [
          baseline,
          applied,
        ]).property('apply').call([baseline]),
        applied,
      ),
      _declare(
        'decoded',
        _invoke(refer('${name}Patch'), 'fromWire', [
          _invoke(patch, 'toEnvelope', [], {
            if (entity.principalKey != null)
              'principalKey': baseline.property('principalKey'),
          }),
        ]),
      ),
      _expect(refer('decoded').property('isOk'), _matcher('isTrue')),
      _expect(
        _invoke(refer('decoded').property('valueOrNull').nullChecked, 'apply', [
          baseline,
        ]),
        applied,
      ),
    ]);
  }

  /// The lens row: one field is read and written through its lens while the
  /// field descriptor keeps the same pointer.
  Code _lensTest(EntityTestTarget entity) {
    final name = entity.name;
    final field = entity.fields.last.name;
    final baseline = refer('baseline');
    final updated = refer('updated');
    final other = refer('other');
    return _test('a lens gets and sets one field', [
      _declare('baseline', _mockSingle(name)),
      _declare('other', _mockSingle(name, seed: 1)),
      _declare('lens', refer(name).property('lenses').property(field)),
      _expect(
        refer('lens').property('path'),
        SpecLibrary.dartStringLiteral('/$field'),
      ),
      _expect(
        _invoke(refer('lens'), 'get', [baseline]),
        baseline.property(field),
      ),
      _declare(
        'updated',
        _invoke(refer('lens'), 'set', [baseline, other.property(field)]),
      ),
      _expect(
        updated,
        baseline.property('copyWith').call([], {field: other.property(field)}),
      ),
      _expect(
        refer('${name}Fields').property(field).property('pointer'),
        SpecLibrary.dartStringLiteral('/$field'),
      ),
      _expect(
        _invoke(refer(name), 'resolvePath', [
          SpecLibrary.dartStringLiteral('/$field'),
        ]),
        _matcher('isNotNull'),
      ),
    ]);
  }

  /// The wire row: the seeded instance survives its own boundary codec.
  Code _wireRoundTripTest(EntityTestTarget entity) {
    final name = entity.name;
    final baseline = refer('baseline');
    final wire = refer('wire');
    final decoded = refer('decoded');
    return _test('fromWire(toWire()) round-trips', [
      _declare('baseline', _mockSingle(name)),
      _declare('wire', _invoke(baseline, 'toWire')),
      _declare('decoded', _invoke(refer(name), 'fromWire', [wire])),
      _expect(decoded.property('isOk'), _matcher('isTrue')),
      _expect(decoded.property('valueOrNull'), baseline),
      _expect(
        _invoke(refer(name).property('descriptor'), 'fromWire', [
          wire,
        ]).property('valueOrNull'),
        baseline,
      ),
    ]);
  }

  /// The version row: the descriptor carries the declared schema version, and
  /// a wire map persisted by a NEWER version is a boundary rejection rather
  /// than a silent decode (#525).
  Code _schemaVersionTest(EntityTestTarget entity) {
    final name = entity.name;
    final version = entity.schemaVersion!;
    final wire = refer('wire');
    return _test('fromWire rejects a forward schemaVersion', [
      _expect(
        refer(name).property('descriptor').property('schemaVersion'),
        literalNum(version),
      ),
      _declare('wire', _invoke(_mockSingle(name), 'toWire')),
      wire
          .index(SpecLibrary.dartStringLiteral('schemaVersion'))
          .assign(literalNum(version + 1))
          .statement,
      _expect(
        _invoke(refer(name), 'fromWire', [wire]).property('isOk'),
        _matcher('isFalse'),
      ),
    ]);
  }

  /// The upcast row: the descriptor wires the declared upcaster, and a wire
  /// map persisted by an OLDER version decodes through it instead of being
  /// rejected (#525).
  Code _upcastTest(EntityTestTarget entity) {
    final name = entity.name;
    final version = entity.schemaVersion ?? 1;
    final wire = refer('wire');
    return _test('fromWire upcasts a persisted schemaVersion', [
      _expect(
        refer(name).property('descriptor').property('migrateWire'),
        _matcher('isNotNull'),
      ),
      if (version > 1) ...[
        _declare('wire', _invoke(_mockSingle(name), 'toWire')),
        wire
            .index(SpecLibrary.dartStringLiteral('schemaVersion'))
            .assign(literalNum(version - 1))
            .statement,
        _expect(
          _invoke(refer(name), 'fromWire', [wire]).property('isOk'),
          _matcher('isTrue'),
        ),
      ],
    ]);
  }

  /// The rejection row: a required field removed from a valid wire map is a
  /// boundary error, never a throw.
  Code _corruptWireTest(EntityTestTarget entity, String field) {
    final name = entity.name;
    final wire = refer('wire');
    return _test('fromWire rejects a corrupt map', [
      _declare('wire', _invoke(_mockSingle(name), 'toWire')),
      wire.property('remove').call([
        SpecLibrary.dartStringLiteral(field),
      ]).statement,
      _expect(
        _invoke(refer(name), 'fromWire', [wire]).property('isOk'),
        _matcher('isFalse'),
      ),
    ]);
  }

  /// The first field a wire map cannot omit: the principal key when it is
  /// required, else the first non-nullable field, else `null` (an entity of
  /// only nullable fields has no required key to remove).
  String? _requiredField(EntityTestTarget entity) {
    bool required(PatternField field) => !field.type.trim().endsWith('?');
    final keys = entity.principalKey;
    if (keys != null) {
      for (final key in keys) {
        for (final field in entity.fields) {
          if (field.name == key && required(field)) return key;
        }
      }
    }
    for (final field in entity.fields) {
      if (required(field)) return field.name;
    }
    return null;
  }

  /// `<Entity>MockData.single([seed: n])`.
  Expression _mockSingle(String name, {int? seed}) => _invoke(
    refer('${name}MockData'),
    'single',
    const [],
    {if (seed != null) 'seed': literalNum(seed)},
  );

  /// `expect(actual, matcher);`.
  Code _expect(Expression actual, Expression matcher) =>
      refer('expect').call([actual, matcher]).statement;

  /// A bare matcher reference (`isTrue`, `isNotNull`, …).
  Expression _matcher(String name) => refer(name);

  /// `final <name> = <value>;`.
  Code _declare(String name, Expression value) =>
      declareFinal(name).assign(value).statement;

  /// `target.<method>(<args>, <named>)`.
  Expression _invoke(
    Expression target,
    String method, [
    List<Expression> arguments = const [],
    Map<String, Expression> named = const {},
  ]) => target.property(method).call(arguments, named);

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
