part of 'plugin_from_step.dart';

ZuraffaCodegenPlugin pluginFromStep(
  MakeStep step, {
  String? root,
  Map<String, PortSpec> ports = const <String, PortSpec>{},
  FileSystem? fileSystem,
  String? coreVersion,
}) {
  switch (step.plugin) {
    case 'entity':
      return EntityPlugin(entities: _entitySpecs(step), root: root);
    case 'repository':
      final sync = _boolFlag(step, 'sync');
      final key = _entityKey(step, sync: sync);
      // The outbox is generic over the entity's own key type and its default
      // codec can only rebuild the wire-exact ones; a key it cannot round-trip
      // is refused here, at generation, not at drain time.
      if (sync) _requireWireExactKey(step, key.type);
      return RepositoryPlugin(
        entities: [_requireTarget(step)],
        store: _boolFlag(step, 'store'),
        persistence: _persistenceFlag(step),
        sync: sync,
        key: key,
        root: root,
      );
    case 'usecase':
      return UseCasePlugin(usecases: [_useCaseSpec(step)], root: root);
    case 'agent_tools':
      return AgentToolsPlugin(packs: [_agentToolPack(step)]);
    case 'browser_rpc':
      return BrowserRpcPlugin(spec: _browserRpcSpec(step));
    case 'state':
      final feature = _trimmed(step.spec['feature']);
      final target = _requireTarget(step);
      return StatePlugin(
        target: target,
        entityPath: _trimmed(step.spec['entityPath']),
        feature: feature == null
            ? null
            : _pathSegment(step, 'feature', feature),
        outputRoot: _outputRoot(step),
        intents: _intents(step, target),
      );
    case 'di':
      return DiPlugin(entities: [_diEntity(step)]);
    case 'package':
      return PackagePlugin(
        package: PackageSpec(
          name: _packageName(step),
          mode: _trimmed(step.spec['mode']) ?? PackageSpec.defaultMode,
        ),
      );
    case 'module':
      return ModulePlugin(
        module: ModuleSpec(
          name: _requireTarget(step),
          features: _stringList(step.spec['features']),
          id: _trimmed(step.spec['id']),
          dependsOn: _stringList(step.spec['dependsOn']),
          descriptors: _stringList(step.spec['descriptors']),
          lifecycle: _boolFlag(step, 'lifecycle'),
        ),
      );
    case 'platform':
      return PlatformPlugin(
        platform: PlatformSpec(
          name: _requireTarget(step),
          channel: _trimmed(step.spec['channel']),
        ),
      );
    case 'datasource':
      return DataSourcePlugin(
        dataSources: [
          DataSourceSpec(
            entityType: _requireTarget(step),
            mechanism: _trimmed(step.spec['mechanism']) ?? 'Remote',
          ),
        ],
      );
    case 'service':
      return ServicePlugin(services: [_serviceSpec(step)]);
    case 'provider':
      return ProviderPlugin(providers: [_providerSpec(step)]);
    case 'mock':
      final port = step.target == null ? null : ports[step.target!];
      if (port != null) return MockPlugin(entities: const [], ports: [port]);
      return MockPlugin(
        entities: [_entityDescriptor(step)],
        capabilities: _stringList(step.spec['capabilities']),
      );
    case 'cache':
      return CachePlugin(entities: [_entityDescriptor(step)]);
    case 'sync':
      return SyncPlugin(entities: [_entityDescriptor(step)]);
    case 'sqlite':
      return SqlitePlugin(entities: [_entityDescriptor(step)]);
    case 'strategy':
      return StrategyPlugin(entities: [_entityDescriptor(step)]);
    case 'skeleton':
      return SkeletonPlugin(
        skeleton: SkeletonSpec(
          name: _requireTarget(step),
          bones: _stringList(step.spec['bones']),
        ),
      );
    case 'i18n':
      return I18nPlugin(spec: _i18nSpec(step));
    case 'route':
      return RoutePlugin(
        route: _routeSpec(step),
        feature: snakeCase(_requireTarget(step)),
      );
    case 'controller':
      return ControllerPlugin(feature: _vpcFeature(step));
    case 'presenter':
      return PresenterPlugin(feature: _vpcFeature(step));
    case 'view':
      return ViewPlugin(feature: _vpcFeature(step));
    case 'dynamic_ui':
      return DynamicUiPlugin(spec: _dynamicUiSpec(step));
    case 'test':
      return PresentationTestPlugin(spec: _presentationTestSpec(step));
    case 'form':
      return FormPlugin(spec: FormSpec(entity: _requireTarget(step)));
    case 'skin':
      return SkinPlugin();
    case 'theme':
      return ThemePlugin(spec: const ThemeSpec());
    case 'tui':
      return TuiPlugin(screen: _tuiScreen(step));
    case 'dda.durable':
      // A DDA step runs one emitter over the whole source tree; a target or a
      // spec payload would be silently ignored, so both are refused instead.
      if (step.target != null) {
        throw CliUsageException(
          'step "${step.label}" scans the source tree: drop the '
          '":${step.target}" target',
        );
      }
      if (step.spec.isNotEmpty) {
        throw CliUsageException(
          'step "${step.label}" takes no --spec: it scans the source tree',
        );
      }
      return DdaMakePlugin(
        plugin: DurableDdaPlugin(
          fileSystem: fileSystem,
          coreVersion: coreVersion,
        ),
      );
    default:
      throw CliUsageException(
        'plugin "${step.plugin}" is not wired for `make` yet',
      );
  }
}

/// The browser RPC declaration [step] carries, or exit `2`.
///
/// The target is the capability family (`browser_rpc:BrowserRpc`); a spec's
/// `capability` is the fallback when the step is untargeted, so both
/// `zfa make browser_rpc:BrowserRpc --spec …` and
/// `zfa make browser_rpc --spec '{"capability":"BrowserRpc", …}'` work.
BrowserRpcSpec _browserRpcSpec(MakeStep step) {
  final capability =
      step.target ?? _trimmed(step.spec['capability']) ?? 'Example';
  final methods = <BrowserRpcMethodSpec>[];
  final rawMethods = step.spec['methods'];
  if (rawMethods is List) {
    for (final raw in rawMethods) {
      if (raw is! Map) {
        throw CliUsageException(
          'step "${step.label}" has a method that is not a JSON object',
        );
      }
      final method = Map<String, Object?>.from(raw);
      final name = _trimmed(method['name']);
      if (name == null) {
        throw CliUsageException(
          'step "${step.label}" has a method with no name',
        );
      }
      methods.add(
        BrowserRpcMethodSpec(
          name: name,
          description: _trimmed(method['description']) ?? '',
          arguments: _browserRpcArguments(step, method['arguments']),
          inputSchema: method['inputSchema'] is Map
              ? Map<String, Object?>.from(method['inputSchema'] as Map)
              : null,
          mutability: _trimmed(method['mutability']) ?? 'readOnly',
          risk: _trimmed(method['risk']) ?? 'low',
          requiredCapabilities: _stringList(method['requiredCapabilities']),
          resultContract: _trimmed(method['resultContract']) ?? 'Object?',
        ),
      );
    }
  }
  return BrowserRpcSpec(
    capability: capability,
    version: _trimmed(step.spec['version']) ?? '1.0.0',
    methods: methods,
    transports: step.spec.containsKey('transports')
        ? _stringList(step.spec['transports'])
        : const ['embedded', 'bridge'],
  );
}

/// The argument list of one browser RPC method.
List<BrowserRpcArgumentSpec> _browserRpcArguments(MakeStep step, Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final entry in raw)
      if (entry is Map)
        BrowserRpcArgumentSpec(
          name: _trimmed(entry['name']) ?? '',
          type: _trimmed(entry['type']) ?? 'Object?',
          required: entry['required'] is bool
              ? entry['required'] as bool
              : true,
          description: _trimmed(entry['description']) ?? '',
        )
      else
        throw CliUsageException(
          'step "${step.label}" has an argument that is not a JSON object',
        ),
  ];
}

/// The package name a `package:` step declares, or exit `2`.
///
/// The name is user input with two sinks: a Dart class name (`_pascal`) and a
/// file path (`snakeCase`). A separator or `..` in it would make the plan
/// write outside `lib/src/package/`, and a space would emit an uncompilable
/// class, so it is validated here before [PackageSpec] is constructed.
String _packageName(MakeStep step) {
  final name = _trimmed(step.spec['name']) ?? step.target;
  if (name == null) {
    throw CliUsageException(
      'step "${step.label}" needs a package name: pass '
      '--spec \'{"name":"demo"}\' or a target (`package:demo`)',
    );
  }
  if (!RegExp(r'^[A-Za-z][A-Za-z0-9_-]*$').hasMatch(name)) {
    throw CliUsageException(
      'step "${step.label}" has package name "$name", which is not a valid '
      'Dart identifier: expected a letter followed by letters, digits, "_" '
      'or "-"',
    );
  }
  return name;
}

/// The target a single-target plugin requires, or exit `2`.
String _requireTarget(MakeStep step) {
  final target = step.target;
  if (target == null) {
    throw CliUsageException(
      'step "${step.plugin}" needs a target, e.g. `${step.plugin}:Product`',
    );
  }
  return target;
}

/// Minimal valid default payload for a step with no `--spec`
/// (locked rule 1: `zfa make entity:Product --check` must work with no file).
Map<String, Object?> defaultSpecFor(MakeStep step) => switch (step.plugin) {
  'entity' => const {
    'principalKey': 'id',
    'fields': {'id': 'String'},
  },
  'repository' => const {},
  'usecase' => const {},
  'agent_tools' => const {},
  'browser_rpc' => const {
    'capability': 'Example',
    'version': '1.0.0',
    'methods': [
      {
        'name': 'ping',
        'description': 'A default capability.',
        'mutability': 'readOnly',
        'risk': 'low',
        'resultContract': 'Object?',
      },
    ],
  },
  'state' => const {},
  'di' => const {},
  _ => const {},
};

/// The payload a **capability-closure** step is synthesized with.
///
/// A closure step is machine-generated, not operator-written, so it must carry
/// a complete valid spec on its own: `make state:Product --with-deps` pulls in
/// `usecase:Product`, and a synthesized use case keeps the durable shape (the
/// closure's identity + phases make it durable) so a capability closure never
/// silently changes shape. An operator who names `usecase:X` directly with no
/// payload still gets the ephemeral archetype from [defaultSpecFor], never this
/// durable synthesis.
Map<String, Object?> synthesizedSpecFor(MakeStep step) {
  final base = defaultSpecFor(step);
  if (step.plugin != 'usecase') return base;
  final target = step.target ?? 'Entity';
  return {
    ...base,
    'outputType': target,
    'identityFields': const ['id'],
    'phases': [
      {
        'name': 'run',
        'inputType': '${target}Intent',
        'outputType': target,
        'serviceField': '_service',
        'executeMethod': 'run',
      },
    ],
  };
}

/// The DI module's entity descriptor for a (targeted) `di` step.
///
/// A bare `di` step has no target and plans no module (the registry's empty
/// plugin); `di:Product` binds `ProductRepository` and registers
/// `Product.descriptor`.
