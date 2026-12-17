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
      intents: _intentsFrom(spec['intents']),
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
          intents: _intentsFrom(raw['intents']),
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

/// A caller-chosen output path, rejecting anything that is not a Dart file.
String? _outputPath(Object? raw, MakeStep step) {
  if (raw == null) return null;
  final path = '$raw';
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
