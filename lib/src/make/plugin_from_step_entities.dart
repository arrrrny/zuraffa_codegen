part of 'plugin_from_step.dart';

List<EntitySpec> _entitySpecs(MakeStep step) {
  final target = _requireTarget(step);
  final archetype = _archetypeOf(step.spec['archetype']);
  // The entity defaults (`principalKey: id`, one `id` field) only make sense
  // for an entity; a value hierarchy declares exactly the fields it wants.
  final spec = archetype == ZorphyArchetype.entity
      ? _mergeDefaults(step)
      : step.spec;
  final path = _outputPath(spec['path'], step);
  final fields = _fieldsFrom(spec['fields']);
  if (fields.isEmpty && archetype == ZorphyArchetype.entity) {
    throw CliUsageException(
      'spec for "${step.label}" declares no fields '
      '(expected {"fields": {"id": "String"}})',
    );
  }
  // One name or a composite list: zorphy's `principalKey` accepts either, and
  // a list cast to String? is the crash this parses away (issue #537).
  final principalKey = _principalKeyComponents(step, spec['principalKey']);
  final entities = <EntitySpec>[
    EntitySpec(
      name: target,
      principalKey: principalKey.isEmpty ? const ['id'] : principalKey,
      fields: fields,
      intents: _intentsFrom(step, spec['intents']),
      archetype: archetype,
      path: path,
      discriminator: spec['discriminator'] as String?,
      explicitSubTypes: _stringList(spec['explicitSubTypes']),
      replaySafe: spec['replaySafe'] as bool? ?? false,
      intentName: spec['intentName'] as String?,
      imports: _stringList(spec['imports']),
      schemaVersion: _schemaVersion(spec['schemaVersion'], step),
      migrateWireName: _migrateWireName(spec['migrateWireName'], step),
      mockSeeds: _mockSeeds(spec['mocks'], step, fields),
    ),
  ];
  final rawHierarchy = spec['hierarchy'];
  if (rawHierarchy != null && rawHierarchy is! List) {
    throw CliUsageException(
      'spec for "${step.label}" has "hierarchy" that is not a list',
    );
  }
  if (rawHierarchy is List) {
    for (var index = 0; index < rawHierarchy.length; index++) {
      final raw = rawHierarchy[index];
      if (raw is! Map) {
        throw CliUsageException(
          'spec for "${step.label}" has hierarchy[$index] that is not an '
          'object',
        );
      }
      final name = raw['name'] as String?;
      if (name == null) {
        throw CliUsageException(
          'spec for "${step.label}" has hierarchy[$index] without a "name"',
        );
      }
      final branchKey = _principalKeyComponents(step, raw['principalKey']);
      final branchFields = _fieldsFrom(raw['fields']);
      entities.add(
        EntitySpec(
          name: name,
          principalKey: branchKey.isEmpty ? null : branchKey,
          fields: branchFields,
          intents: _intentsFrom(step, raw['intents']),
          archetype: _archetypeOf(raw['archetype'] ?? archetype.name),
          path: _outputPath(raw['path'], step) ?? path,
          discriminator: raw['discriminator'] as String?,
          explicitSubTypes: _stringList(raw['explicitSubTypes']),
          implementsType: raw['implements'] as String?,
          replaySafe: raw['replaySafe'] as bool? ?? false,
          intentName: raw['intentName'] as String?,
          imports: _stringList(raw['imports']),
          schemaVersion: _schemaVersion(raw['schemaVersion'], step),
          migrateWireName: _migrateWireName(raw['migrateWireName'], step),
          mockSeeds: _mockSeeds(raw['mocks'], step, branchFields),
        ),
      );
    }
  }
  return entities;
}

/// The `principalKey` / `fields` payload a consumer-declared entity implies.
///
/// A capability-closure entity step is machine-synthesized with
/// [defaultSpecFor]'s `id` defaults, but the entity it stands for may already
/// exist in the consumer tree with another surface. The runner reuses the
/// existing library yet still emits the missing paired test (#543), so that
/// test must pin the REAL principal key and fields or it references `id` on a
/// type that never declared it (arrrrny/zuraffa#2558).
///
/// [uri] is the `package:` URI [TypeLibraryResolver] resolved [target] to; the
/// entity's own library and every `part` it names are read from source. An
/// empty map means the declaration could not be recovered, leaving the
/// defaults in place.
Map<String, Object?> declaredEntityPayload(
  String root,
  String uri,
  String target,
) {
  final path = PackageConfigLookup(projectRoot: p.normalize(p.absolute(root)))
      .packageUriPath(Uri.parse(uri));
  if (path == null) return const {};
  final file = File(path);
  if (!file.existsSync()) return const {};
  final source = file.readAsStringSync();
  final unit = FileParser.parseString(source);
  final generated = <String>[];
  for (final directive in unit.directives.whereType<PartDirective>()) {
    final part = directive.uri.stringValue;
    if (part == null) continue;
    final partFile = File(p.join(p.dirname(path), part));
    if (partFile.existsSync()) generated.add(partFile.readAsStringSync());
  }
  final resolved = EntityFieldResolver.resolveAll(
    source,
    generatedSources: generated,
  );
  if (resolved.isEmpty) return const {};
  final matching = resolved.where((c) => c.entityName == target);
  if (matching.isEmpty) return const {};
  final info = matching.first;
  final fields = info.fields.isNotEmpty
      ? {for (final field in info.fields) field.name: field.valueType}
      : _specGetterFields(unit, info.entityName);
  return {
    if (info.principalKeyComponents.isNotEmpty)
      'principalKey': info.principalKeyComponents.length == 1
          ? info.principalKeyComponents.single
          : info.principalKeyComponents,
    if (fields.isNotEmpty) 'fields': fields,
  };
}

/// The fields a `$<Entity>` spec class declares as getters, in declaration
/// order.
///
/// The fallback for a declaration whose generated `<Entity>Fields` part is not
/// on disk: the spec class is the authored surface, so its getters still name
/// every field (with the nullability the type carries).
Map<String, String> _specGetterFields(CompilationUnit unit, String entityName) {
  for (final declaration in unit.declarations) {
    if (declaration is! ClassDeclaration) continue;
    final name = declaration.namePart.typeName.lexeme;
    if (name != entityName && name != '\$$entityName') continue;
    final fields = <String, String>{};
    for (final member in declaration.body.members) {
      if (member is MethodDeclaration && member.isGetter) {
        final type = member.returnType?.toSource();
        if (type != null) fields[member.name.lexeme] = type;
      } else if (member is FieldDeclaration && !member.isStatic) {
        // A non-static field declaration is part of the authored surface too
        // (issue #2215: the getter-only fallback skipped it); a static field
        // is not an instance field and must not leak into the payload. A
        // `String a, b;` list shares its declared type across the variables.
        final list = member.fields;
        final type = list.type?.toSource();
        if (type != null) {
          for (final variable in list.variables) {
            fields[variable.name.lexeme] = type;
          }
        }
      }
    }
    if (fields.isNotEmpty) return fields;
  }
  return const {};
}

/// Parses an archetype name, defaulting to `entity`.
ZorphyArchetype _archetypeOf(Object? raw) {
  if (raw == null) return ZorphyArchetype.entity;
  final name = '$raw';
  return ZorphyArchetype.values.firstWhere(
    (archetype) => archetype.name == name,
    orElse: () => throw CliUsageException(
      'unknown archetype "$name" '
      '(expected entity|value|union|state|intent)',
    ),
  );
}

/// A caller-chosen output path: a safe package-relative `.dart` file, or exit
/// `2`.
///
/// The path is joined into a filesystem path by the emitter, so it goes through
/// the shared path validator — a `..`/absolute segment would emit a library
/// outside the package (the #2172 path-traversal hole `_outputPath` used to
/// leave open).
String? _outputPath(Object? raw, MakeStep step) {
  if (raw == null) return null;
  final path = _relativePath(step, 'path', '$raw');
  if (!path.endsWith('.dart')) {
    throw CliUsageException(
      'spec for "${step.label}" has path "$path", which is not a .dart file',
    );
  }
  return path;
}

/// The string entries of a JSON list, rejecting anything malformed.
List<String> _stringList(Object? raw) {
  if (raw == null) return const [];
  if (raw is! List) {
    throw CliUsageException('expected a list of names, got $raw');
  }
  final names = <String>[];
  for (final item in raw) {
    if (item is! String || item.isEmpty) {
      throw CliUsageException('expected a non-empty name, got "$item"');
    }
    names.add(item);
  }
  return names;
}

/// The entity's wire schema version, or exit `2` when it is not a positive
/// integer (#525).
int? _schemaVersion(Object? raw, MakeStep step) {
  if (raw == null) return null;
  if (raw is! int || raw < 1) {
    throw CliUsageException(
      'spec for "${step.label}" has "schemaVersion": \'$raw\' '
      '(expected a positive integer)',
    );
  }
  return raw;
}

/// The upcaster symbol the entity descriptor wires in, or exit `2` when it is
/// not a Dart identifier (#525).
///
/// The name is emitted as a symbol reference (`#<name>`), so anything that is
/// not an identifier produces a library that cannot compile.
String? _migrateWireName(Object? raw, MakeStep step) {
  if (raw == null) return null;
  final name = raw is String ? raw.trim() : null;
  if (name == null || !_dartIdentifier.hasMatch(name)) {
    throw CliUsageException(
      'spec for "${step.label}" has "migrateWireName": \'$raw\' '
      '(expected a Dart identifier, e.g. migrateProfile)',
    );
  }
  return name;
}

/// A Dart identifier: the shape a symbol reference (`#<name>`) accepts.

/// Maps one `phases[]` `arguments` entry: the leading positional arguments the
/// capability method takes, as Dart expressions in the phase scope.
///
/// An entry is either a bare expression string or a `{from, to}` mapping that
/// binds the expression to the callee's parameter name (zuraffa_codegen#947).
/// An empty list is the intentional "no leading arguments" case (a capability
/// method that takes only the trailing context), distinct from an absent
/// entry, which leaves the arguments to be inferred.
List<PhaseArgument>? _phaseArguments(Object? raw, MakeStep step) {
  if (raw == null) return null;
  if (raw is! List) {
    throw CliUsageException(
      'usecase "${step.label}" has a phase "arguments" that is not a '
      'list of Dart expressions or {from, to} mappings',
    );
  }
  final arguments = <PhaseArgument>[];
  for (final argument in raw) {
    if (argument is String) {
      final expression = argument.trim();
      if (expression.isEmpty) {
        throw CliUsageException(
          'usecase "${step.label}" has a phase "arguments" entry that is an '
          'empty Dart expression',
        );
      }
      arguments.add(PhaseArgument(expression));
      continue;
    }
    if (argument is Map) {
      final unknown = [
        for (final key in argument.keys)
          if (key != 'from' && key != 'to') key,
      ];
      if (unknown.isNotEmpty) {
        throw CliUsageException(
          'usecase "${step.label}" has a phase argument mapping with unknown '
          '${unknown.length == 1 ? 'key' : 'keys'} '
          '${unknown.map((key) => '"$key"').join(', ')} '
          '(expected only "from"/"to")',
        );
      }
      final from = argument['from'];
      final to = argument['to'];
      if (from is! String ||
          from.trim().isEmpty ||
          to is! String ||
          to.trim().isEmpty) {
        throw CliUsageException(
          'usecase "${step.label}" has a phase argument mapping that needs a '
          'non-empty "from" expression and "to" parameter name',
        );
      }
      arguments.add(
        PhaseArgument.mapped(expression: from.trim(), parameter: to.trim()),
      );
      continue;
    }
    throw CliUsageException(
      'usecase "${step.label}" has a phase "arguments" entry of '
      '${argument.runtimeType}: expected a Dart expression or a '
      '{from, to} mapping',
    );
  }
  return arguments;
}

/// Maps one `phases[]` `call` entry; absent means infer it from the dependency.
DurablePhaseCall? _phaseCall(Object? raw, MakeStep step) {
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'usecase "${step.label}" has a non-string phase "call" '
      '(${raw.runtimeType})',
    );
  }
  return switch (raw.trim()) {
    'context' => DurablePhaseCall.context,
    'namedContext' => DurablePhaseCall.namedContext,
    'requestIdContext' => DurablePhaseCall.requestIdContext,
    'phaseRuntime' => DurablePhaseCall.phaseRuntime,
    final unknown => throw CliUsageException(
      'usecase "${step.label}" has an unknown phase "call" "$unknown": '
      'expected ${DurablePhaseCall.grammarHint}',
    ),
  };
}

/// The type a synthesized dependency step should be built for.
///
/// Target propagation is deliberately **type-aware, not blind**: a
/// `usecase:UpdateProduct` step consumes the entity named by its own
/// `outputType`, which is usually *not* the use case's target. Blindly
/// forwarding `UpdateProduct` would make the closure emit an entity called
/// `UpdateProduct` — a footgun that looks like it worked.
///
/// There is no verb-stripping heuristic here on purpose: an operator who names
/// a use case after its command passes `--spec '{"outputType":"Product"}'`, and
/// the closure diagnostic always states which target it synthesized.

/// [value] as one safe path segment and Dart identifier, or exit `2`.
///
/// User input that reaches a filesystem path must not carry a separator or
/// `..`: `VpcFeature.directory` is `lib/src/features/$value`, and the file
/// system resolves that join without a containment check.
String _pathSegment(MakeStep step, String key, String value) {
  if (!RegExp(r'^[A-Za-z][A-Za-z0-9_]*$').hasMatch(value)) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which is not a safe path '
      'segment: expected a letter followed by letters, digits or "_"',
    );
  }
  return value;
}

/// [value] as a Dart identifier, or exit `2`.
String _identifierValue(MakeStep step, String key, String value) {
  if (!_identifier.hasMatch(value)) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which is not a Dart identifier',
    );
  }
  return value;
}

/// [value] as a Dart type reference, or exit `2`.
String _typeValue(MakeStep step, String key, String value) {
  if (!_typeName.hasMatch(value)) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which is not a Dart type',
    );
  }
  return value;
}

/// `pool-task` from `PoolTask`.
String _kebab(String name) => snakeCase(name).replaceAll('_', '-');

/// The archetype specs one `entity:` step emits.
///
/// The step itself is the hierarchy ROOT; an optional `hierarchy` list adds
/// branches (each `implements` a node by name) that share the root's output
/// path unless they override it. A `value` root emits `@ZorphyValue` with its
/// `discriminator` / `explicitSubTypes` instead of `@ZorphyEntity` (#306).

/// The `zuraffa_tui` screen one `tui:` step declares.
///
/// The target names the screen; `widgets` is the widget contract id list the
/// emitted screen composes, and `outputDir` moves the scaffold out of
/// `lib/src/tui` when the consumer keeps its screens elsewhere (#1252).
TuiScreen _tuiScreen(MakeStep step) {
  return TuiScreen(
    name: _requireTarget(step),
    widgets: _stringList(step.spec['widgets']),
    outputDir: _tuiOutputDir(step),
  );
}

/// The package-relative screen directory a `tui:` step declares, or the
/// default `lib/src/tui`.
String _tuiOutputDir(MakeStep step) {
  final raw = step.spec['outputDir'];
  if (raw == null) return TuiScreen.defaultOutputDir;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has outputDir that is not a string',
    );
  }
  return _relativePath(step, 'outputDir', raw);
}
