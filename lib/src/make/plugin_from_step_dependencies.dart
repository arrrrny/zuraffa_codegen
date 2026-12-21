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

/// A boolean use-case option, or `false` when absent.
bool _useCaseBool(MakeStep step, Map<String, Object?> spec, String key) {
  final raw = spec[key];
  if (raw == null) return false;
  if (raw is! bool) {
    throw CliUsageException(
      'usecase "${step.label}" has non-boolean "$key" '
      '(${raw.runtimeType}): expected true or false',
    );
  }
  return raw;
}

/// The consumer-owned shell surface a usecase step declares, or `null`.
///
/// The shell is the declarative half of a body-extension use case: extra
/// imports and parts, types declared outside the consumer package, extra
/// fields (with their constructor wiring) and an entry-signature override
/// (zuraffa_codegen#1326). Every key is optional; an absent `shell` keeps the
/// archetype-only shape.
UseCaseShellSpec? _useCaseShell(MakeStep step, Object? raw) {
  if (raw == null) return null;
  if (raw is! Map) {
    throw CliUsageException(
      'usecase "${step.label}" has a non-object "shell" '
      '(${raw.runtimeType}): expected an object',
    );
  }

  List<String> strings(String key) {
    final value = raw[key];
    if (value == null) return const [];
    if (value is! List) {
      throw CliUsageException(
        'usecase "${step.label}" has a non-list "shell.$key" '
        '(${value.runtimeType})',
      );
    }
    return [
      for (final item in value)
        if (_trimmed(item) case final String trimmed)
          trimmed
        else
          throw CliUsageException(
            'usecase "${step.label}" has an empty "shell.$key" entry',
          ),
    ];
  }

  bool flag(Map<Object?, Object?> source, String key, String where) {
    final value = source[key];
    if (value == null) return false;
    if (value is! bool) {
      throw CliUsageException(
        'usecase "${step.label}" has non-boolean "$key" on $where '
        '(${value.runtimeType}): expected true or false',
      );
    }
    return value;
  }

  final typeImports = <String, String>{};
  final rawTypeImports = raw['typeImports'];
  if (rawTypeImports != null) {
    if (rawTypeImports is! Map) {
      throw CliUsageException(
        'usecase "${step.label}" has a non-object "shell.typeImports"',
      );
    }
    for (final entry in rawTypeImports.entries) {
      final name = _trimmed(entry.key);
      final uri = _trimmed(entry.value);
      if (name == null || uri == null) {
        throw CliUsageException(
          'usecase "${step.label}" has a "shell.typeImports" entry that is '
          'not a name and a URI',
        );
      }
      typeImports[name] = uri;
    }
  }

  final fields = <UseCaseShellField>[];
  final rawFields = raw['fields'];
  if (rawFields != null) {
    if (rawFields is! List) {
      throw CliUsageException(
        'usecase "${step.label}" has a non-list "shell.fields"',
      );
    }
    for (final field in rawFields) {
      if (field is! Map) {
        throw CliUsageException(
          'usecase "${step.label}" has a "shell.fields" entry that is not an '
          'object',
        );
      }
      final name = _trimmed(field['name']);
      final type = _trimmed(field['type']);
      if (name == null) {
        throw CliUsageException(
          'usecase "${step.label}" has a shell field with no "name"',
        );
      }
      if (type == null) {
        throw CliUsageException(
          'usecase "${step.label}" has shell field "$name" with no "type"',
        );
      }
      final rawParameter = field['parameter'];
      final parameter = switch (rawParameter) {
        null => UseCaseFieldParameter.none,
        'requiredNamed' => UseCaseFieldParameter.requiredNamed,
        'optionalNamed' => UseCaseFieldParameter.optionalNamed,
        'positional' => UseCaseFieldParameter.positional,
        final unknown => throw CliUsageException(
          'usecase "${step.label}" has shell field "$name" with unknown '
          '"parameter" "$unknown" '
          '(expected requiredNamed|optionalNamed|positional)',
        ),
      };
      fields.add(
        UseCaseShellField(
          name: name,
          type: type,
          parameter: parameter,
          parameterName: _trimmed(field['parameterName']),
          defaultValue: _trimmed(field['default']),
          initializer: _trimmed(field['value']),
          isStatic: flag(field, 'static', 'shell field "$name"'),
          isConst: flag(field, 'const', 'shell field "$name"'),
        ),
      );
    }
  }

  final rawEntry = raw['entry'];
  UseCaseEntrySpec? entry;
  if (rawEntry != null) {
    if (rawEntry is! Map) {
      throw CliUsageException(
        'usecase "${step.label}" has a non-object "shell.entry"',
      );
    }
    final returnType = _trimmed(rawEntry['returnType']);
    if (returnType == null) {
      throw CliUsageException(
        'usecase "${step.label}" has a "shell.entry" with no "returnType"',
      );
    }
    final parameters = <UseCaseShellParameter>[];
    final rawParameters = rawEntry['parameters'];
    if (rawParameters != null) {
      if (rawParameters is! List) {
        throw CliUsageException(
          'usecase "${step.label}" has a non-list "shell.entry.parameters"',
        );
      }
      for (final parameter in rawParameters) {
        if (parameter is! Map) {
          throw CliUsageException(
            'usecase "${step.label}" has a "shell.entry.parameters" entry '
            'that is not an object',
          );
        }
        final name = _trimmed(parameter['name']);
        final type = _trimmed(parameter['type']);
        if (name == null || type == null) {
          throw CliUsageException(
            'usecase "${step.label}" has a shell entry parameter without '
            'both "name" and "type"',
          );
        }
        parameters.add(
          UseCaseShellParameter(
            name: name,
            type: type,
            named: flag(parameter, 'named', 'shell entry parameter "$name"'),
            required: flag(
              parameter,
              'required',
              'shell entry parameter "$name"',
            ),
            defaultValue: _trimmed(parameter['default']),
          ),
        );
      }
    }
    entry = UseCaseEntrySpec(
      name: _trimmed(rawEntry['name']) ?? 'execute',
      returnType: returnType,
      parameters: parameters,
      async: flag(rawEntry, 'async', 'shell entry'),
    );
  }

  return UseCaseShellSpec(
    imports: strings('imports'),
    parts: strings('parts'),
    typeImports: typeImports,
    fields: fields,
    entry: entry,
  );
}
