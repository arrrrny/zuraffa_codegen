/// The identity wire normalizer shared by every durable use-case emitter.
///
/// `ZfaTask.taskId` is `zfaCanonicalJson(extractIdentity(input))`, so a raw
/// archetype or enum in the identity map is a `JsonUnsupportedObjectError` at
/// runtime (zuraffa_codegen#1363). Both emitters of durable use cases emit the
/// same `_zfaIdentityWireValue` helper, so the two surfaces cannot drift.
library;

import 'package:code_builder/code_builder.dart';

import 'spec_library.dart';

/// The private wire normalizer every generated `extractIdentity` entry runs
/// through.
///
/// An identity field's static type is not visible to the generator: it lives
/// on the task input, a type the annotated declaration only names. So the
/// normalization is by RUNTIME shape, which is also the only form that covers
/// a nullable field without a null check at every entry:
///
///  * `null` stays `null` (a nullable identity component is absent, not a
///    member call on null);
///  * an `Enum` becomes its `name` (an enum has no JSON form of its own);
///  * a Zorphy archetype (`@ZorphyValue`, a union, …) becomes its `toWire()`
///    map, because it is `ZorphyWireEncodable` and has no `toJson`;
///  * a `Map` normalizes every value recursively (a key is stringified by
///    `zfaCanonicalJson` already);
///  * an `Iterable` becomes a `List` of normalized elements, because
///    `zfaCanonicalJson` understands `List` and not an arbitrary `Iterable`
///    (`Set`, a lazy iterable);
///  * every value JSON already understands passes through unchanged.
///
/// `ZfaTask.taskId` is `zfaCanonicalJson(extractIdentity(input))`, so a raw
/// archetype or enum here is a `JsonUnsupportedObjectError` at runtime
/// (zuraffa_codegen#1363).
Method identityWireValue() => Method(
  (m) => m
    ..name = '_zfaIdentityWireValue'
    ..returns = refer('Object?')
    ..lambda = true
    ..requiredParameters.add(
      Parameter(
        (p) => p
          ..name = 'value'
          ..type = refer('Object?'),
      ),
    )
    ..body = Code.scope(
      (a) =>
          'switch (value) {\n'
          '  null => null,\n'
          '  final Enum enumValue => enumValue.name,\n'
          '  final ${a(refer('ZorphyWireEncodable', SpecUrls.zorphyAnnotation))} encodable => encodable.toWire(),\n'
          '  final Map<Object?, Object?> map => <Object?, Object?>{\n'
          '    for (final entry in map.entries)\n'
          '      entry.key: _zfaIdentityWireValue(entry.value),\n'
          '  },\n'
          '  final Iterable<Object?> values =>\n'
          '      <Object?>[for (final value in values) _zfaIdentityWireValue(value)],\n'
          '  final Object? other => other,\n'
          '}',
    ),
);
