part of 'plugin_from_step.dart';

String? dependencyTargetFor({
  required String providerId,
  required MakeStep step,
}) {
  if (providerId != 'entity') return step.target;
  final merged = {...defaultSpecFor(step), ...step.spec};
  final outputType = merged['outputType'];
  return outputType is String && outputType.isNotEmpty
      ? outputType
      : step.target;
}

/// The step payload with [defaultSpecFor] filling anything it omits.
Map<String, Object?> _mergeDefaults(MakeStep step) => {
  ...defaultSpecFor(step),
  ...step.spec,
};

/// A boolean axis flag (`store`, `sync`) folded into the step's spec.
///
/// The flag is absent unless the payload names it, so a step without the axis
/// keeps the emission it had before the axis existed.
bool _boolFlag(MakeStep step, String key) => step.spec[key] == true;

/// The key types [zfaDescriptorOutboxCodec]'s default `decodeKey`
/// reconstructs exactly.
///
/// The default decoder is exact for a scalar key (`String`, `num`, `bool`) and
/// for the composite `Map<String, Object?>` key; every richer `K` (a value
/// object) decodes to a boundary error at drain time. `--sync` rejects such a
/// key at generation instead of emitting an outbox that cannot round-trip.
const Set<String> _wireExactKeyTypes = <String>{
  'String',
  'int',
  'double',
  'num',
  'bool',
  'Map<String, Object?>',
};

/// The entity's principal key, from the step payload.
///
/// A repository step carries no entity source, so the key shape comes from the
/// same `principalKey` / `fields` spec an entity step declares. `principalKey`
/// is one name (`#id`) or a list of them (`[#sellerId, #sku]`, a composite
/// identity); a composite key's Dart type is zorphy's generated
/// `<Entity>Key` record typedef, which is what the repository takes whole so a
/// partial key does not compile.
EntityKey _entityKey(MakeStep step, {required bool sync}) {
  final fields = _fieldsFrom(step.spec['fields']);
  final declared = <String, String>{
    for (final field in fields) field.name: field.type,
  };
  final components = _principalKeyComponents(step, step.spec['principalKey']);
  if (components.isEmpty) components.add('id');
  if (components.length == 1) {
    final name = components.single;
    final type = declared[name];
    if (type != null) return EntityKey(type: type, components: components);
    if (fields.isNotEmpty) {
      throw CliUsageException(
        'step "${step.label}" names principalKey "$name" but "fields" '
        'declares no field of that name',
      );
    }
    // A bare step has the entity plugin's default identity: `id`, a String.
    // `--sync` cannot assume that default: the outbox is generic over the
    // entity's real key type, so an unknown type is refused instead of being
    // emitted as `String` (the removed `_principalKeyType` refused it too).
    if (sync) {
      throw CliUsageException(
        'step "${step.label}" requests --sync but declares no "fields", so '
        'the principal key type is unknown; declare the entity fields so the '
        'outbox key type matches the entity',
      );
    }
    return EntityKey(type: 'String', components: components);
  }
  for (final name in components) {
    if (!declared.containsKey(name)) {
      throw CliUsageException(
        'step "${step.label}" declares the composite principalKey '
        '[${components.map((component) => '#$component').join(', ')}] but '
        '"fields" declares no field "$name"',
      );
    }
  }
  final target = step.target;
  if (target == null) {
    throw CliUsageException(
      'step "${step.label}" needs a target to name the composite key type '
      '(e.g. `repository:Listing`)',
    );
  }
  return EntityKey(type: '${target}Key', components: components);
}

/// The declared principal-key field names, in declaration order.
///
/// `principalKey` is a single name or a list of them; an absent value is the
/// default identity (`id`) the entity plugin also uses. Anything else is a
/// grammar problem: a non-string, empty or duplicated component would
/// otherwise be silently dropped or folded into a different key.
List<String> _principalKeyComponents(MakeStep step, Object? raw) {
  if (raw == null) return <String>[];
  if (raw is String) {
    if (raw.isEmpty) {
      throw CliUsageException(
        'step "${step.label}" declares an empty principalKey',
      );
    }
    return <String>[raw];
  }
  if (raw is! List) {
    throw CliUsageException(
      'step "${step.label}" declares principalKey as ${raw.runtimeType}; '
      'expected a field name or a list of field names',
    );
  }
  final components = <String>[];
  for (final item in raw) {
    if (item is! String || item.isEmpty) {
      throw CliUsageException(
        'step "${step.label}" declares principalKey $raw but every component '
        'must be a non-empty field name (got "$item")',
      );
    }
    if (components.contains(item)) {
      throw CliUsageException(
        'step "${step.label}" declares principalKey $raw with the component '
        '"$item" twice',
      );
    }
    components.add(item);
  }
  return components;
}

/// [keyType] when the outbox key decoder reconstructs it exactly, else exit 2.
String _requireWireExactKey(MakeStep step, String keyType) {
  final normalized = keyType.trim();
  if (_wireExactKeyTypes.contains(normalized)) return keyType;
  throw CliUsageException(
    'step "${step.label}" requests --sync for principal key type "$keyType", '
    'which the outbox key decoder cannot reconstruct from the wire; supported '
    'key types are ${_wireExactKeyTypes.join(', ')}',
  );
}

/// The `persistence` axis: the mechanism the DI registration resolves.
///
/// An absent value means "emit no registration"; an unknown one is a grammar
/// problem (exit 2), never a silently defaulted mechanism.
StorePersistence? _persistenceFlag(MakeStep step) {
  final raw = step.spec['persistence'];
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" needs a string "persistence" '
      '(expected ${StorePersistence.values.map((m) => m.name).join('|')})',
    );
  }
  try {
    return StorePersistence.parse(raw);
  } on FormatException catch (error) {
    throw CliUsageException(error.message);
  }
}

List<PatternField> _fieldsFrom(Object? raw) {
  if (raw is Map) {
    return [
      for (final entry in raw.entries)
        PatternField(name: '${entry.key}', type: '${entry.value}'),
    ];
  }
  if (raw is List) {
    return [
      for (final item in raw)
        if (item is Map && item['name'] != null)
          PatternField(
            name: '${item['name']}',
            type: '${item['type'] ?? 'String'}',
          ),
    ];
  }
  return const [];
}

/// [raw] as a non-empty trimmed string, or `null`.
String? _trimmed(Object? raw) {
  if (raw is! String) return null;
  final value = raw.trim();
  return value.isEmpty ? null : value;
}
