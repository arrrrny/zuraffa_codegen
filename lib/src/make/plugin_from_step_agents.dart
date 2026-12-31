part of 'plugin_from_step.dart';

final RegExp _dartIdentifier = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');

/// The `@ZorphyMock` field hints a spec declares under `mocks`
/// (zuraffa_codegen#616).
///
/// The value is `{ "<field>": "<preset>" }` shorthand or
/// `{ "<field>": {"preset": …, "example": …} }`. A hint for a field the
/// archetype does not declare is a usage error: it would annotate nothing and
/// quietly leave the test unseeded.
Map<String, MockSeed> _mockSeeds(
  Object? raw,
  MakeStep step,
  List<PatternField> fields,
) {
  if (raw == null) return const {};
  if (raw is! Map) {
    throw CliUsageException(
      'spec for "${step.label}" has "mocks" that is not an object',
    );
  }
  final declared = {for (final field in fields) field.name};
  final seeds = <String, MockSeed>{};
  for (final entry in raw.entries) {
    final name = '${entry.key}';
    if (!declared.contains(name)) {
      throw CliUsageException(
        'spec for "${step.label}" declares a mock for "$name", which is not '
        'one of its fields (${declared.join(', ')})',
      );
    }
    final value = entry.value;
    if (value is String) {
      if (value.isEmpty) {
        throw CliUsageException(
          'spec for "${step.label}" declares an empty mock preset for "$name"',
        );
      }
      seeds[name] = MockSeed(preset: value);
      continue;
    }
    if (value is! Map) {
      throw CliUsageException(
        'spec for "${step.label}" has a mock for "$name" that is '
        '${value.runtimeType} (expected a preset name or an object with '
        '"preset"/"example")',
      );
    }
    final unknown = value.keys.where((k) => k != 'preset' && k != 'example');
    if (unknown.isNotEmpty) {
      throw CliUsageException(
        'spec for "${step.label}" has a mock for "$name" with unknown '
        '${unknown.length == 1 ? 'key' : 'keys'} '
        '${unknown.map((k) => '"$k"').join(', ')} '
        '(expected only "preset"/"example")',
      );
    }
    final preset = value['preset'];
    if (preset != null && preset is! String) {
      throw CliUsageException(
        'spec for "${step.label}" has a mock "preset" for "$name" that is '
        '${preset.runtimeType} (expected a string)',
      );
    }
    if (preset is String && preset.isEmpty) {
      throw CliUsageException(
        'spec for "${step.label}" declares an empty mock preset for "$name"',
      );
    }
    final hasExample = value.containsKey('example');
    if (preset == null && !hasExample) {
      throw CliUsageException(
        'spec for "${step.label}" has a mock for "$name" with neither '
        '"preset" nor "example"',
      );
    }
    seeds[name] = MockSeed(
      preset: preset as String?,
      example: value['example'],
      hasExample: hasExample,
    );
  }
  return seeds;
}

/// [raw] as a nullable string, or exit `2`.
///
/// A JSON value that is neither a string nor null is a usage error: the raw
/// `as` cast used to throw an uncaught `TypeError` (exit 1) instead (#2172).
String? _optionalString(MakeStep step, String key, Object? raw) {
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has $key that is not a string '
      '(${raw.runtimeType})',
    );
  }
  return raw;
}

/// [raw] as a nullable boolean, or exit `2`.
///
/// A JSON value that is neither a boolean nor null is a usage error, not an
/// uncaught `TypeError` (#2172).
bool? _optionalBool(MakeStep step, String key, Object? raw) {
  if (raw == null) return null;
  if (raw is! bool) {
    throw CliUsageException(
      'step "${step.label}" has $key that is not a boolean '
      '(${raw.runtimeType})',
    );
  }
  return raw;
}

/// [raw] as a positive-integer use-case version, or exit `2`.
///
/// Absent means the legacy default `1`; `0`, a negative, or a non-integer is a
/// usage error, so an invalid version never reaches the emitted use case
/// (#2172).
int _useCaseVersion(MakeStep step, Object? raw) {
  if (raw == null) return 1;
  if (raw is! int || raw < 1) {
    throw CliUsageException(
      'usecase "${step.label}" has "version" that is not a positive integer '
      '($raw)',
    );
  }
  return raw;
}

/// [raw] as a list, or an empty list when null, or exit `2`.
///
/// A non-null non-list is a usage error rather than the uncaught `TypeError`
/// the raw `as List` cast used to throw (#2172).
List<Object?> _listOrEmpty(MakeStep step, String key, Object? raw) {
  if (raw == null) return const <Object?>[];
  if (raw is! List) {
    throw CliUsageException('step "${step.label}" has $key that is not a list');
  }
  return raw;
}

/// The `@ZorphyIntent` command types a spec declares.
///
/// A field whose JSON type does not match its slot is a usage error, not an
/// uncaught `TypeError` (#2172). A null name is still skipped, as before.
List<IntentSpec> _intentsFrom(MakeStep step, Object? raw) {
  final intents = <IntentSpec>[];
  if (raw is! List) return intents;
  for (final item in raw) {
    if (item is! Map) continue;
    final name = _optionalString(step, 'intents[].name', item['name']);
    if (name == null) continue;
    intents.add(
      IntentSpec(
        name: name,
        fields: _fieldsFrom(item['fields']),
        replaySafe:
            _optionalBool(step, 'intents[].replaySafe', item['replaySafe']) ??
            false,
        intentName: _optionalString(
          step,
          'intents[].intentName',
          item['intentName'],
        ),
      ),
    );
  }
  return intents;
}

/// The agent-tool pack a `agent_tools:<PackName>` step declares.
///
/// The target is the pack class name; `tools` is a list of
/// `{name, description, arguments?, outputType?, replaySafe?}` maps. A pack
/// with no tools is a usage error the plugin's own `problems` reports (exit 2),
/// so the grammar does not duplicate that rule here.
AgentToolPackSpec _agentToolPack(MakeStep step) {
  final target = _requireTarget(step);
  final spec = _mergeDefaults(step);
  return AgentToolPackSpec(
    name: target,
    agent: _trimmed(spec['agent']) ?? target,
    description: _trimmed(spec['description']) ?? '',
    tools: [
      for (final raw in _listOrEmpty(step, 'tools', spec['tools']))
        if (raw is Map && raw['name'] is String)
          AgentToolSpec(
            name: raw['name'] as String,
            description:
                _optionalString(
                  step,
                  'tools[].description',
                  raw['description'],
                ) ??
                '',
            arguments: _fieldsFrom(raw['arguments']),
            outputType: _trimmed(raw['outputType']) ?? 'Object?',
            replaySafe:
                _optionalBool(step, 'tools[].replaySafe', raw['replaySafe']) ??
                false,
          ),
    ],
  );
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
