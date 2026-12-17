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
/// the optional `methods` payload lists its typed methods.
ServiceSpec _serviceSpec(MakeStep step) => ServiceSpec(
  capability: _requireTarget(step),
  methods: _serviceMethods(step),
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
