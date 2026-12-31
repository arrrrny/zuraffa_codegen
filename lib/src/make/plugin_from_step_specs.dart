part of 'plugin_from_step.dart';

EntityDescriptor _diEntity(MakeStep step) => _entityDescriptor(step);

/// One entity-shaped step as the descriptor every v8 entity consumer takes.
///
/// `mock`, `cache`, `sync`, `sqlite`, `strategy` and `di` all read the same
/// [EntityDescriptor]; the step declares the entity's fields and principal key
/// with the same `fields` / `principalKey` payload the `entity` and
/// `repository` steps use. Omitted, they are the default identity (`id:
/// String`).
EntityDescriptor _entityDescriptor(MakeStep step) {
  final target = _requireTarget(step);
  final key = _entityKey(step, sync: false);
  if (key.components.length > 1) {
    throw CliUsageException(
      'step "${step.label}" declares the composite principalKey '
      '[${key.components.map((component) => '#$component').join(', ')}]; '
      'only the `entity` and `repository` steps support a composite key',
    );
  }
  final fields = _fieldsFrom(step.spec['fields']);
  return EntityDescriptor(
    name: target,
    principalKey: key.components.single,
    fields: fields.isEmpty
        ? [
            ResolvedField(
              name: key.components.single,
              valueType: key.type,
              pointer: '/${key.components.single}',
            ),
          ]
        : fields
              .map(
                (field) => ResolvedField(
                  name: field.name,
                  valueType: field.type,
                  pointer: '/${field.name}',
                ),
              )
              .toList(),
  );
}

/// The service one `service:` step declares: the target is the capability, and
/// the optional `methods` payload lists its typed methods. An optional
/// `contractImportUri` names the intent/result contract library the emitted
/// service re-exports (arrrrny/zuraffa_codegen#2563 review finding 2).
ServiceSpec _serviceSpec(MakeStep step) => ServiceSpec(
  capability: _requireTarget(step),
  methods: _serviceMethods(step),
  contractImportUri: _trimmed(step.spec['contractImportUri']),
);

/// The provider one `provider:` step declares.
///
/// The target is the capability the driver implements; `driver` names the
/// concrete implementation (default `Default`) and `methods` lists what it
/// implements.
ProviderSpec _providerSpec(MakeStep step) => ProviderSpec(
  driver: _trimmed(step.spec['driver']) ?? 'Default',
  capability: _trimmed(step.spec['capability']) ?? _requireTarget(step),
  methods: _serviceMethods(step),
  backendImportUri: _trimmed(step.spec['backendImportUri']),
);

/// The `methods` payload of a capability step, in declaration order.
List<ServiceMethodSpec> _serviceMethods(MakeStep step) {
  final raw = step.spec['methods'];
  if (raw == null) return const [];
  if (raw is! List) {
    throw CliUsageException(
      'step "${step.label}" has "methods" that is not a list',
    );
  }
  return [
    for (var index = 0; index < raw.length; index++)
      _serviceMethod(step, raw[index], index),
  ];
}

/// One `methods[]` entry: `{name, inputs?, outputType?, kind?}`.
ServiceMethodSpec _serviceMethod(MakeStep step, Object? raw, int index) {
  if (raw is! Map) {
    throw CliUsageException(
      'step "${step.label}" has methods[$index] that is not an object',
    );
  }
  final name = raw['name'];
  if (name is! String || name.trim().isEmpty) {
    throw CliUsageException(
      'step "${step.label}" has methods[$index] without a "name"',
    );
  }
  final kind = _trimmed(raw['kind']);
  return ServiceMethodSpec(
    name: name.trim(),
    inputs: _fieldsFrom(raw['inputs']),
    outputType: _trimmed(raw['outputType']) ?? 'void',
    kind: switch (kind) {
      null || 'future' => ServiceReturnKind.future,
      'stream' => ServiceReturnKind.stream,
      final unknown => throw CliUsageException(
        'step "${step.label}" has methods[$index] with unknown kind '
        '"$unknown" (expected future|stream)',
      ),
    },
  );
}

/// The localization one `i18n:` step declares.
///
/// The target is the strings class name; `defaultLocale` and plain
/// `{key, value}` messages are optional. ICU plural/gender messages are a
/// richer shape than a JSON step can express, so they are refused here rather
/// than silently downgraded to a plain message.
I18nSpec _i18nSpec(MakeStep step) {
  final raw = step.spec['messages'];
  if (raw != null && raw is! List) {
    throw CliUsageException(
      'step "${step.label}" has "messages" that is not a list',
    );
  }
  final messages = <I18nMessage>[];
  final items = raw as List? ?? const [];
  for (var index = 0; index < items.length; index++) {
    final item = items[index];
    if (item is! Map) {
      throw CliUsageException(
        'step "${step.label}" has messages[$index] that is not an object',
      );
    }
    final key = item['key'];
    if (key is! String || key.isEmpty) {
      throw CliUsageException(
        'step "${step.label}" has messages[$index] without a "key"',
      );
    }
    if (item['plural'] != null || item['gender'] != null) {
      throw CliUsageException(
        'step "${step.label}" declares message "$key" with plural/gender; the '
        'make payload supports plain "value" messages only',
      );
    }
    final value = item['value'];
    if (value is! String) {
      throw CliUsageException(
        'step "${step.label}" declares message "$key" without a string '
        '"value"',
      );
    }
    messages.add(I18nMessage(key: key, value: value));
  }
  return I18nSpec(
    className: _trimmed(step.spec['className']) ?? _requireTarget(step),
    defaultLocale: _trimmed(step.spec['defaultLocale']) ?? 'en',
    messages: messages,
  );
}

/// The feature one VPC step (`controller`, `presenter`, `view`) describes.
///
/// The target is the entity; `feature` overrides the derived snake-case name,
/// and `intents` lists the `@ZorphyIntent` commands the controller dispatches
/// (`{name, usecase?, resultType?, slice?}`).
VpcFeature _vpcFeature(MakeStep step) {
  final entity = _requireTarget(step);
  final feature = _trimmed(step.spec['feature']);
  return VpcFeature(
    entity: entity,
    feature: feature == null
        ? snakeCase(entity)
        : _pathSegment(step, 'feature', feature),
    intents: _intents(step, entity),
    entityPath: _trimmed(step.spec['entityPath']),
    intentsPath: _intentsPath(step),
    outputRoot: _outputRoot(step),
    usecaseRoot: _usecaseRoot(step),
  );
}

/// The package-relative intents library a VPC step declares, or `null`.
String? _intentsPath(MakeStep step) {
  final raw = step.spec['intentsPath'];
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has intentsPath that is not a string',
    );
  }
  return _relativePath(step, 'intentsPath', raw);
}

/// The `@ZorphyIntent` commands a VPC step declares, in order.
///
/// Each entry is `{name, usecase?, resultType?, slice?, usecasePath?}`. Two
/// intents may settle one slice only when they agree on its type: the UiState
/// declares one getter per slice, so a `bool` approval and an entity-typed
/// load cannot share `activeSlice` (zuraffa_codegen#639).

// --- use-case template grammar (zuraffa_codegen#1167) ---

/// Reads one template block, rejecting a non-object and an unknown key.
Map<Object?, Object?> _templateBlock(
  MakeStep step,
  Object? raw,
  String template,
  Set<String> allowed,
) {
  if (raw is! Map) {
    throw CliUsageException(
      'usecase "${step.label}" has "$template" that is not an object',
    );
  }
  final unknown = [
    for (final key in raw.keys)
      if (!allowed.contains('$key')) key,
  ];
  if (unknown.isNotEmpty) {
    throw CliUsageException(
      'usecase "${step.label}" has "$template" with unknown '
      '${unknown.length == 1 ? 'key' : 'keys'} '
      '${unknown.map((key) => '"$key"').join(', ')} '
      '(expected only ${allowed.map((key) => '"$key"').join(', ')})',
    );
  }
  return raw;
}

/// A positive integer option of [template], or exit 2.
int _templatePositiveInt(
  MakeStep step,
  Object? raw,
  String template,
  String key, {
  int? fallback,
}) {
  if (raw == null) {
    if (fallback != null) return fallback;
    throw CliUsageException(
      'usecase "${step.label}" has "$template" without "$key"',
    );
  }
  if (raw is! int || raw < 1) {
    throw CliUsageException(
      'usecase "${step.label}" has "$template.$key" = $raw: expected a '
      'positive integer',
    );
  }
  return raw;
}

/// A boolean option of [template], or exit 2.
bool _templateBool(
  MakeStep step,
  Object? raw,
  String template,
  String key,
  bool fallback,
) {
  if (raw == null) return fallback;
  if (raw is! bool) {
    throw CliUsageException(
      'usecase "${step.label}" has non-boolean "$template.$key" '
      '(${raw.runtimeType}): expected true or false',
    );
  }
  return raw;
}

/// The service field a template calls: its own option, or the only
/// dependency's derived field.
String _templateServiceField(
  MakeStep step,
  Map<Object?, Object?> raw,
  String template,
  List<String> dependencies,
) {
  final explicit = _trimmed(raw['serviceField']);
  if (explicit != null) return explicit;
  if (dependencies.length == 1) {
    return dependencyFieldName(dependencies.single);
  }
  throw CliUsageException(
    'usecase "${step.label}" has "$template" without "serviceField" and '
    '${dependencies.length} dependencies to choose from '
    '(${dependencies.map(dependencyFieldName).join(', ')})',
  );
}

/// The call convention a template's port methods use.
DurablePhaseCall _templateCall(MakeStep step, Object? raw, String template) {
  if (raw == null) return DurablePhaseCall.requestIdContext;
  final call = _phaseCall(raw, step);
  if (call == null) return DurablePhaseCall.requestIdContext;
  if (call == DurablePhaseCall.phaseRuntime) {
    throw CliUsageException(
      'usecase "${step.label}" has "$template.call": "phaseRuntime", which '
      'needs the durable runtime; use ${DurablePhaseCall.ephemeralHint}',
    );
  }
  return call;
}

/// Parses a freshness window: an integer of milliseconds or a duration
/// string (`500ms`, `5s`, `5m`, `2h`, `1d`).
Duration _freshnessWindow(MakeStep step, Object? raw) {
  if (raw is int && raw > 0) return Duration(milliseconds: raw);
  if (raw is String) {
    final match = RegExp(r'^([0-9]+)(ms|s|m|h|d)$')
        .firstMatch(raw.trim().toLowerCase());
    if (match != null) {
      final value = int.parse(match.group(1)!);
      if (value > 0) {
        return switch (match.group(2)!) {
          'ms' => Duration(milliseconds: value),
          's' => Duration(seconds: value),
          'm' => Duration(minutes: value),
          'h' => Duration(hours: value),
          _ => Duration(days: value),
        };
      }
    }
  }
  throw CliUsageException(
    'usecase "${step.label}" has "storeFreshness.freshnessWindow" = $raw: '
    'expected a positive duration like "500ms", "5s", "5m", "2h" or '
    'milliseconds as an integer',
  );
}

/// The pooled-stream template, or null when the spec declares none.
UseCaseStreamingSpec? _streamingSpec(
  MakeStep step,
  Object? raw, {
  required List<String> dependencies,
}) {
  if (raw == null) return null;
  final block = _templateBlock(step, raw, 'streaming', const {
    'poolSize',
    'perItemTimeoutMs',
    'backpressure',
    'capacity',
    'sourceMethod',
    'itemMethod',
    'serviceField',
    'call',
  });
  final sourceMethod = _trimmed(block['sourceMethod']);
  if (sourceMethod == null) {
    throw CliUsageException(
      'usecase "${step.label}" has "streaming" without "sourceMethod"',
    );
  }
  final itemMethod = _trimmed(block['itemMethod']);
  if (itemMethod == null) {
    throw CliUsageException(
      'usecase "${step.label}" has "streaming" without "itemMethod"',
    );
  }
  final backpressureName = _trimmed(block['backpressure']) ?? 'dropOldest';
  final backpressure = switch (backpressureName) {
    'dropOldest' => UseCaseBackpressure.dropOldest,
    'buffer' || 'dropLatest' => UseCaseBackpressure.dropLatest,
    'error' || 'failOnOverflow' => UseCaseBackpressure.failOnOverflow,
    _ => throw CliUsageException(
      'usecase "${step.label}" has unknown "streaming.backpressure" '
      '"$backpressureName": expected dropOldest, buffer or error',
    ),
  };
  final timeoutRaw = block['perItemTimeoutMs'];
  return UseCaseStreamingSpec(
    serviceField: _templateServiceField(step, block, 'streaming', dependencies),
    sourceMethod: sourceMethod,
    itemMethod: itemMethod,
    call: _templateCall(step, block['call'], 'streaming'),
    poolSize: _templatePositiveInt(
      step,
      block['poolSize'],
      'streaming',
      'poolSize',
      fallback: 4,
    ),
    perItemTimeoutMs: timeoutRaw == null
        ? null
        : _templatePositiveInt(
            step,
            timeoutRaw,
            'streaming',
            'perItemTimeoutMs',
          ),
    backpressure: backpressure,
    capacity: _templatePositiveInt(
      step,
      block['capacity'],
      'streaming',
      'capacity',
      fallback: 16,
    ),
  );
}

/// The store-freshness template, or null when the spec declares none.
UseCaseStoreFreshnessSpec? _storeFreshnessSpec(
  MakeStep step,
  Object? raw, {
  required List<String> dependencies,
}) {
  if (raw == null) return null;
  final block = _templateBlock(step, raw, 'storeFreshness', const {
    'freshnessWindow',
    'keyExpression',
    'storeType',
    'freshField',
    'portMethod',
    'serviceField',
    'call',
  });
  final keyExpression = _trimmed(block['keyExpression']);
  if (keyExpression == null) {
    throw CliUsageException(
      'usecase "${step.label}" has "storeFreshness" without "keyExpression"',
    );
  }
  final portMethod = _trimmed(block['portMethod']);
  if (portMethod == null) {
    throw CliUsageException(
      'usecase "${step.label}" has "storeFreshness" without "portMethod"',
    );
  }
  if (block['freshnessWindow'] == null) {
    throw CliUsageException(
      'usecase "${step.label}" has "storeFreshness" without '
      '"freshnessWindow"',
    );
  }
  return UseCaseStoreFreshnessSpec(
    serviceField: _templateServiceField(
      step,
      block,
      'storeFreshness',
      dependencies,
    ),
    portMethod: portMethod,
    call: _templateCall(step, block['call'], 'storeFreshness'),
    keyExpression: keyExpression,
    freshnessWindow: _freshnessWindow(step, block['freshnessWindow']),
    storeType: _trimmed(block['storeType']),
    freshField: _trimmed(block['freshField']) ?? 'updatedAt',
  );
}

/// The durable-guard template, or null when the spec declares none.
UseCaseDurableGuardSpec? _durableGuardSpec(MakeStep step, Object? raw) {
  if (raw == null) return null;
  final block = _templateBlock(step, raw, 'durableGuard', const {
    'journalFirst',
    'idempotencyKeyTemplate',
    'replayPolicy',
    'commitOnTerminalFailure',
  });
  final replayPolicyName = _trimmed(block['replayPolicy']) ?? 'unsafe';
  final replayPolicy = switch (replayPolicyName) {
    'safe' => UseCaseReplayPolicy.safe,
    'unsafe' => UseCaseReplayPolicy.unsafe,
    _ => throw CliUsageException(
      'usecase "${step.label}" has unknown "durableGuard.replayPolicy" '
      '"$replayPolicyName": expected safe or unsafe',
    ),
  };
  return UseCaseDurableGuardSpec(
    journalFirst: _templateBool(
      step,
      block['journalFirst'],
      'durableGuard',
      'journalFirst',
      true,
    ),
    idempotencyKeyTemplate: _trimmed(block['idempotencyKeyTemplate']),
    replayPolicy: replayPolicy,
    commitOnTerminalFailure: _templateBool(
      step,
      block['commitOnTerminalFailure'],
      'durableGuard',
      'commitOnTerminalFailure',
      true,
    ),
  );
}
