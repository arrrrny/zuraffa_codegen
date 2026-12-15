/// Builds a concrete plugin instance from a [MakeStep].
///
/// `zfaDefaultRegistry()` registers every emitter with **empty** inputs, which
/// is what the catalog needs but useless for running one: a step carries a
/// target and a payload, so this is the adapter between the two
/// (zuraffa_codegen#124).
///
/// A plugin that is not wired yet fails loudly with exit `2` instead of
/// planning nothing. Silent no-ops are the defect this whole wave exists to
/// remove — `state` currently plans zero operations and reports success
/// (zuraffa_codegen#126).
library;

import '../cli/cli_runner.dart';
import '../core/ast/entity_field_resolver.dart';
import '../core/builder/factories/store_binding_factory.dart';
import '../core/builder/factories/usecase_factory.dart';
import '../core/builder/patterns/common_patterns.dart';
import '../core/builder/patterns/form_patterns.dart';
import '../core/builder/patterns/i18n_patterns.dart';
import '../core/builder/patterns/service_patterns.dart';
import '../core/builder/patterns/theme_patterns.dart';
import '../core/builder/patterns/usecase_patterns.dart';
import '../core/builder/patterns/vpc_patterns.dart';
import '../core/builder/shared/entity_key.dart';
import '../core/builder/shared/naming.dart';
import '../core/plugin_system/plugin_interface.dart';
import '../plugins/agent_tools/agent_tools_plugin.dart';
import '../plugins/browser_rpc/browser_rpc_plugin.dart';
import '../plugins/cache/cache_plugin.dart';
import '../plugins/controller/controller_plugin.dart';
import '../plugins/datasource/datasource_plugin.dart';
import '../plugins/dynamic_ui/dynamic_ui_plugin.dart';
import '../plugins/dynamic_ui/dynamic_ui_spec.dart';
import '../plugins/di/di_plugin.dart';
import '../plugins/entity/entity_plugin.dart';
import '../plugins/entity_descriptor.dart';
import '../plugins/form/form_plugin.dart';
import '../plugins/i18n/i18n_plugin.dart';
import '../plugins/mock/mock_plugin.dart';
import '../plugins/module/module_plugin.dart';
import '../plugins/package/package_plugin.dart';
import '../plugins/platform/platform_plugin.dart';
import '../plugins/presenter/presenter_plugin.dart';
import '../plugins/presentation_test/presentation_test_plugin.dart';
import '../plugins/presentation_test/presentation_test_spec.dart';
import '../plugins/provider/provider_plugin.dart';
import '../plugins/repository/repository_plugin.dart';
import '../plugins/route/route_plugin.dart';
import '../plugins/service/service_plugin.dart';
import '../plugins/skeleton/skeleton_plugin.dart';
import '../plugins/skin/skin_plugin.dart';
import '../plugins/sqlite/sqlite_plugin.dart';
import '../plugins/state/state_plugin.dart';
import '../plugins/strategy/strategy_plugin.dart';
import '../plugins/sync/sync_plugin.dart';
import '../plugins/theme/theme_plugin.dart';
import '../plugins/tui/tui_plugin.dart';
import '../plugins/usecase/usecase_plugin.dart';
import '../plugins/view/view_plugin.dart';
import 'make_step.dart';

/// Constructs the plugin [step] names, or throws [CliUsageException].
///
/// The exception is the contract: an unknown or unwired plugin is a grammar
/// problem (exit `2`), never a quiet success.
ZuraffaCodegenPlugin pluginFromStep(MakeStep step, {String? root}) {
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
      return TuiPlugin(screen: TuiScreen(name: _requireTarget(step)));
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
List<VpcIntent> _intents(MakeStep step, String entity) {
  final raw = step.spec['intents'];
  if (raw != null && raw is! List) {
    throw CliUsageException(
      'step "${step.label}" has "intents" that is not a list',
    );
  }
  final intents = <VpcIntent>[];
  final sliceTypes = <String, String>{};
  final items = raw as List? ?? const [];
  for (var index = 0; index < items.length; index++) {
    final item = items[index];
    if (item is! Map) {
      throw CliUsageException(
        'step "${step.label}" has intents[$index] that is not an object',
      );
    }
    final name = item['name'];
    if (name is! String || name.trim().isEmpty) {
      throw CliUsageException(
        'step "${step.label}" has intents[$index] without a "name"',
      );
    }
    final clean = _identifierValue(step, 'intents[$index].name', name.trim());
    final usecase = _identifierValue(
      step,
      'intents[$index].usecase',
      _trimmed(item['usecase']) ?? '${clean}UseCase',
    );
    final resultType = _typeValue(
      step,
      'intents[$index].resultType',
      _trimmed(item['resultType']) ?? entity,
    );
    // The UiState declares `editDraft` / `submitSlice` itself; an intent
    // naming one would emit a duplicate getter.
    final slice = _identifierValue(
      step,
      'intents[$index].slice',
      _trimmed(item['slice']) ?? 'activeSlice',
    );
    if (slice == 'editDraft' || slice == 'submitSlice') {
      throw CliUsageException(
        'step "${step.label}" has intents[$index] settling "$slice", which '
        'the UiState already declares; name the intent slice differently',
      );
    }
    final declared = sliceTypes[slice];
    if (declared != null && declared != resultType) {
      throw CliUsageException(
        'step "${step.label}" has intents settling "$slice" with both '
        '"$declared" and "$resultType": one UiState slice has one type',
      );
    }
    sliceTypes[slice] = resultType;
    intents.add(
      VpcIntent(
        name: clean,
        usecase: usecase,
        resultType: resultType,
        slice: slice,
        usecasePath: _usecasePath(step, item['usecasePath'], index),
      ),
    );
  }
  return intents;
}

/// The package-relative use-case directory a VPC step declares, or `null`.
String? _usecaseRoot(MakeStep step) {
  final raw = step.spec['usecaseRoot'];
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has usecaseRoot that is not a string',
    );
  }
  return _relativePath(step, 'usecaseRoot', raw);
}

/// One intent's `usecasePath`: a safe package-relative `.dart` file, or `null`.
String? _usecasePath(MakeStep step, Object? raw, int index) {
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has intents[$index].usecasePath that is not a '
      'string',
    );
  }
  final path = _relativePath(step, 'intents[$index].usecasePath', raw);
  if (!path.endsWith('.dart')) {
    throw CliUsageException(
      'step "${step.label}" has intents[$index].usecasePath "$path", which '
      'does not end with ".dart"',
    );
  }
  return path;
}

/// The package-relative output root a VPC step declares, or `null`.
String? _outputRoot(MakeStep step) {
  final raw = step.spec['outputRoot'];
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has outputRoot that is not a string',
    );
  }
  return _relativePath(step, 'outputRoot', raw);
}

/// [value] as a safe package-relative POSIX path.
///
/// The path is joined into a filesystem path by the emitter, so it is
/// validated here: no leading `/`, no `.`/`..` segment and no empty segment.
/// Anything else could escape the package directory (zuraffa_codegen#637).
String _relativePath(MakeStep step, String key, String value) {
  final trimmed = value.trim();
  // The path is joined into a filesystem path on the host, so a backslash is
  // a separator there too (Windows): `lib\..\outside` must not pass the
  // `..` test as one opaque segment.
  final segments = trimmed.split(RegExp(r'[/\\]'));
  if (trimmed.isEmpty ||
      trimmed.startsWith('/') ||
      trimmed.startsWith(r'\') ||
      segments.any(
        (s) =>
            s.isEmpty ||
            s == '.' ||
            s == '..' ||
            RegExp(r'^[A-Za-z]:').hasMatch(s),
      )) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which is not a safe relative '
      'path: expected segments like lib/src/presentation',
    );
  }
  // The validated path is consumed as a POSIX URI by the emitters, so a
  // Windows-authored separator is normalized rather than passed through
  // (zuraffa_codegen#641).
  return segments.join('/');
}

/// The dynamic-UI screen one `dynamic_ui:` step declares.
///
/// The target names the screen; `root` is the declarative node tree (required),
/// `screenId` defaults to the snake-case target, and `outputRoot` /
/// `directory` move the artifacts out of the default
/// `lib/src/presentation/dynamic_ui`.
DynamicUiSpec _dynamicUiSpec(MakeStep step) {
  final target = _requireTarget(step);
  final rawRoot = step.spec['root'];
  if (rawRoot is! Map) {
    throw CliUsageException('step "${step.label}" needs a "root" node object');
  }
  final outputRoot = _outputRoot(step) ?? 'lib/src/presentation';
  final directory = step.spec['directory'] == null
      ? '$outputRoot/dynamic_ui'
      : _relativePath(step, 'directory', '${step.spec['directory']}');
  final rawVersion = step.spec['schemaVersion'];
  final schemaVersion = rawVersion ?? DynamicUiSpec.writerSchemaVersion;
  if (schemaVersion is! int ||
      schemaVersion < 1 ||
      schemaVersion > DynamicUiSpec.writerSchemaVersion) {
    throw CliUsageException(
      'step "${step.label}" has schemaVersion "$rawVersion": expected an '
      'integer 1..${DynamicUiSpec.writerSchemaVersion}',
    );
  }
  final rawParams = step.spec['initialLocalParams'];
  if (rawParams != null && rawParams is! Map) {
    throw CliUsageException(
      'step "${step.label}" has "initialLocalParams" that is not an object',
    );
  }
  final spec = DynamicUiSpec(
    screenId: _trimmed(step.spec['screenId']) ?? snakeCase(target),
    title: _trimmed(step.spec['title']) ?? target,
    directory: directory,
    root: Map<String, Object?>.from(rawRoot),
    schemaVersion: schemaVersion,
    initialLocalParams: rawParams == null
        ? const {}
        : Map<String, Object?>.from(rawParams as Map),
    registryClassName: _trimmed(step.spec['registryClassName']) == null
        ? null
        : _identifierValue(
            step,
            'registryClassName',
            _trimmed(step.spec['registryClassName'])!,
          ),
  );
  try {
    spec.document();
  } on FormatException catch (error) {
    throw CliUsageException('step "${step.label}": ${error.message}');
  }
  return spec;
}

/// The presentation test one `test:` step declares.
///
/// `screenPath` and `registryPath` are the artifacts under test (required);
/// `registryClass` defaults to `<Target>UiCodecRegistry`, `groupName` to
/// `<Target>Ui`, and `outputPath` to the screen path mirrored under `test/`.
/// `visual: true` emits the Flutter widget/visual verification suite
/// (zuraffa_codegen#698), configured by `largeTextScale`, `frameBudget`,
/// `goldenDirectory` and `registryImport`.
PresentationTestSpec _presentationTestSpec(MakeStep step) {
  final target = _requireTarget(step);
  final screenPath = _requiredPath(step, 'screenPath', suffix: '.json');
  final registryPath = _requiredPath(step, 'registryPath', suffix: '.dart');
  final outputPath = step.spec['outputPath'] == null
      ? null
      : _requiredPath(step, 'outputPath', suffix: '_test.dart');
  final largeTextScale = step.spec['largeTextScale'];
  final frameBudget = step.spec['frameBudget'];
  return PresentationTestSpec(
    groupName: _trimmed(step.spec['groupName']) ?? '${target}Ui',
    screenPath: screenPath,
    registryPath: registryPath,
    registryClass: _identifierValue(
      step,
      'registryClass',
      _trimmed(step.spec['registryClass']) ?? '${target}UiCodecRegistry',
    ),
    outputPath: outputPath,
    visual: step.spec['visual'] == true,
    largeTextScale: _positiveNumber(step, 'largeTextScale', largeTextScale, 2),
    frameBudget: _positiveInt(step, 'frameBudget', frameBudget, 8),
    goldenDirectory: _trimmed(step.spec['goldenDirectory']),
    registryImportOverride: _trimmed(step.spec['registryImport']),
  );
}

/// A positive `num` spec value, or [fallback] when the key is absent.
///
/// A present but non-numeric or non-positive value fails the step: silently
/// falling back would assert a scale or budget the caller never asked for.
double _positiveNumber(
  MakeStep step,
  String key,
  Object? raw,
  double fallback,
) {
  if (raw == null) return fallback;
  if (raw is! num) {
    throw CliUsageException(
      'step "${step.label}" has $key "$raw", which is not a number',
    );
  }
  if (raw <= 0) {
    throw CliUsageException(
      'step "${step.label}" has $key "$raw", which must be greater than 0',
    );
  }
  return raw.toDouble();
}

/// [_positiveNumber] narrowed to an `int`.
int _positiveInt(MakeStep step, String key, Object? raw, int fallback) =>
    _positiveNumber(step, key, raw, fallback.toDouble()).toInt();

/// A required package-relative path spec value ending with [suffix].
String _requiredPath(MakeStep step, String key, {required String suffix}) {
  final raw = step.spec[key];
  if (raw is! String) {
    throw CliUsageException('step "${step.label}" needs a "$key" path');
  }
  final value = _relativePath(step, key, raw);
  if (!value.endsWith(suffix)) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which does not end with '
      '"$suffix"',
    );
  }
  return value;
}

/// The typed route one `route:` step declares.
///
/// The target names the feature; `className` defaults to `<Target>View` and
/// the path to `/<target-kebab>`. Path/query parameters are `{name: Type}`
/// maps, `guards` a list of guard class names, `guardImports` the
/// `{Guard: package URI}` map that makes each guard resolvable in the emitted
/// library (required for every declared guard), and `tabs` nested routes with
/// their own `className` / `path` / parameters.
RouteSpec _routeSpec(MakeStep step) {
  final target = _requireTarget(step);
  final className = _trimmed(step.spec['className']) ?? '${target}View';
  final rawTabs = step.spec['tabs'];
  if (rawTabs != null && rawTabs is! List) {
    throw CliUsageException(
      'step "${step.label}" has "tabs" that is not a list',
    );
  }
  final guards = _stringList(step.spec['guards']);
  final guardImports = _stringMap(
    step,
    step.spec['guardImports'],
    'guardImports',
  );
  _requireGuardImports(step, guards, guardImports);
  return RouteSpec(
    className: className,
    path: _trimmed(step.spec['path']) ?? '/${_kebab(target)}',
    pathParameters: _stringMap(
      step,
      step.spec['pathParameters'],
      'pathParameters',
    ),
    queryParameters: _stringMap(
      step,
      step.spec['queryParameters'],
      'queryParameters',
    ),
    guards: guards,
    guardImports: guardImports,
    argsSchema: _trimmed(step.spec['argsSchema']),
    tabs: [
      for (final tab in (rawTabs as List? ?? const [])) _tabRoute(step, tab),
    ],
  );
}

/// One nested `tabs[]` route of a [RouteSpec].
RouteSpec _tabRoute(MakeStep step, Object? raw) {
  if (raw is! Map) {
    throw CliUsageException(
      'step "${step.label}" has a tabs entry that is not an object',
    );
  }
  final className = _trimmed(raw['className']);
  if (className == null) {
    throw CliUsageException(
      'step "${step.label}" has a tabs entry without a "className"',
    );
  }
  final guards = _stringList(raw['guards']);
  final guardImports = _stringMap(
    step,
    raw['guardImports'],
    'tabs.guardImports',
  );
  _requireGuardImports(step, guards, guardImports);
  return RouteSpec(
    className: className,
    path: _trimmed(raw['path']) ?? '/${_kebab(className)}',
    pathParameters: _stringMap(
      step,
      raw['pathParameters'],
      'tabs.pathParameters',
    ),
    queryParameters: _stringMap(
      step,
      raw['queryParameters'],
      'tabs.queryParameters',
    ),
    guards: guards,
    guardImports: guardImports,
  );
}

/// Refuses a guard the emitted library cannot resolve.
///
/// A guard is referenced by class name (`middleware: [AuthGuard]`, a typed
/// constructor field), so the import that declares it must be supplied with
/// it: a bare name emits a library that does not compile.
void _requireGuardImports(
  MakeStep step,
  List<String> guards,
  Map<String, String> guardImports,
) {
  for (final guard in guards) {
    if (!guardImports.containsKey(guard)) {
      throw CliUsageException(
        'step "${step.label}" declares guard "$guard" without a '
        '"guardImports" entry: pass {"guardImports": {"$guard": '
        '"package:<app>/<path>.dart"}} so the emitted route resolves it',
      );
    }
  }
}

/// A `{name: Type}` map from a step payload, rejecting malformed entries.
Map<String, String> _stringMap(MakeStep step, Object? raw, String key) {
  if (raw == null) return const {};
  if (raw is! Map) {
    throw CliUsageException(
      'step "${step.label}" has "$key" that is not an object',
    );
  }
  final result = <String, String>{};
  for (final entry in raw.entries) {
    final name = entry.key;
    final type = entry.value;
    if (name is! String ||
        !_identifier.hasMatch(name) ||
        type is! String ||
        type.isEmpty) {
      throw CliUsageException(
        'step "${step.label}" has "$key" with a malformed entry '
        '"$name": "$type" (expected a Dart identifier name and a non-empty '
        'value)',
      );
    }
    result[name] = type;
  }
  return result;
}

/// A Dart identifier emitted into generated code.
final RegExp _identifier = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');

/// A Dart type reference: an identifier optionally carrying generic arguments.
final RegExp _typeName = RegExp(
  r'^[A-Za-z_][A-Za-z0-9_]*(<[A-Za-z0-9_,<>? ]+>)?$',
);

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

/// The `@ZorphyIntent` command types a spec declares.
List<IntentSpec> _intentsFrom(Object? raw) {
  final intents = <IntentSpec>[];
  if (raw is! List) return intents;
  for (final item in raw) {
    if (item is! Map) continue;
    final name = item['name'] as String?;
    if (name == null) continue;
    intents.add(
      IntentSpec(
        name: name,
        fields: _fieldsFrom(item['fields']),
        replaySafe: item['replaySafe'] as bool? ?? false,
        intentName: item['intentName'] as String?,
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
      for (final raw in (spec['tools'] as List? ?? const []))
        if (raw is Map && raw['name'] is String)
          AgentToolSpec(
            name: raw['name'] as String,
            description: (raw['description'] as String?) ?? '',
            arguments: _fieldsFrom(raw['arguments']),
            outputType: _trimmed(raw['outputType']) ?? 'Object?',
            replaySafe: raw['replaySafe'] as bool? ?? false,
          ),
    ],
  );
}

UseCaseSpec _useCaseSpec(MakeStep step) {
  final target = _requireTarget(step);
  final spec = _mergeDefaults(step);
  final kindName = spec['kind'] as String? ?? 'use';
  final kind = UseCaseKind.values.firstWhere(
    (k) => k.name == kindName,
    orElse: () => throw CliUsageException(
      'unknown use case kind "$kindName" '
      '(expected use|watch|sync)',
    ),
  );
  final dependencies = <String>[
    for (final dep in (spec['dependencies'] as List? ?? const []))
      if (dep is String && dep.trim().isNotEmpty) dep.trim(),
  ];

  // A use case is durable when the spec asks for it, or when it carries the
  // durable structure (identityFields or phases). Without either it is the
  // ephemeral archetype subclass (zuraffa_codegen#486). Either half alone is
  // still durable intent: the guards below then name the missing half, so the
  // operator gets exit 2 and a fix line instead of a silently downgraded
  // artifact. The grammar — not the plugin — reports an incomplete durable
  // spec, so no stack trace comes from deep inside planning.
  //
  // An explicit `durable: false` may still declare ONE phase: the ephemeral
  // archetype has no checkpoint graph, but the phase names the port call its
  // `execute` body wires (zuraffa_codegen#574). More than one phase is a
  // durable task, and identity fields have no ephemeral meaning.
  final identityFields = <String>[
    for (final field in (spec['identityFields'] as List? ?? const []))
      if (field is String && field.isNotEmpty) field,
  ];
  final phases = <DurablePhase>[
    for (final raw in (spec['phases'] as List? ?? const []))
      if (raw is Map) _durablePhase(raw, step),
  ];
  final requestedDurable = spec['durable'];
  if (requestedDurable != null && requestedDurable is! bool) {
    throw CliUsageException(
      'usecase "${step.label}" has a non-boolean "durable" '
      '(${requestedDurable.runtimeType}): expected true or false',
    );
  }
  final hasDurableStructure = identityFields.isNotEmpty || phases.isNotEmpty;
  if (requestedDurable == false && identityFields.isNotEmpty) {
    throw CliUsageException(
      'usecase "${step.label}" sets "durable": false but declares '
      '"identityFields"; drop the identity fields or the flag',
    );
  }
  final durable = requestedDurable is bool
      ? requestedDurable
      : hasDurableStructure;
  if (durable && identityFields.isEmpty) {
    throw CliUsageException(
      'usecase "${step.label}" needs non-empty "identityFields"',
    );
  }
  if (durable && phases.isEmpty) {
    throw CliUsageException(
      'usecase "${step.label}" needs at least one phase in "phases"',
    );
  }
  final outputType = _trimmed(spec['outputType']) ?? target;
  final intentType = _trimmed(spec['intentType']) ?? 'Update$target';
  if (!durable && phases.isNotEmpty) {
    _checkEphemeralPhase(step, phases, kind, intentType, outputType);
  }

  return UseCaseSpec(
    name: _trimmed(spec['name']) ?? target,
    outputType: outputType,
    intentType: intentType,
    kind: kind,
    dependencies: dependencies.isEmpty ? ['${target}Repository'] : dependencies,
    durable: durable,
    version: spec['version'] as int? ?? 1,
    identityFields: identityFields,
    phases: phases,
  );
}

/// Rejects an ephemeral phase the wired `execute` body could not carry.
///
/// The ephemeral archetype has one `execute(Intent, ZfaContext)` and no
/// checkpoint graph, so exactly one phase may wire it, the phase must consume
/// the intent and produce the output, and the call convention must be one the
/// body can express without a phase runtime (zuraffa_codegen#574).
void _checkEphemeralPhase(
  MakeStep step,
  List<DurablePhase> phases,
  UseCaseKind kind,
  String intentType,
  String outputType,
) {
  if (kind != UseCaseKind.use) {
    throw CliUsageException(
      'usecase "${step.label}" sets "durable": false with a phase, but '
      'kind "${kind.name}" is not "use": only the async archetype can await '
      'a port call',
    );
  }
  if (phases.length != 1) {
    throw CliUsageException(
      'usecase "${step.label}" sets "durable": false with ${phases.length} '
      'phases; an ephemeral use case wires exactly one phase',
    );
  }
  final phase = phases.single;
  if (phase.inputType != intentType) {
    throw CliUsageException(
      'usecase "${step.label}" has an ephemeral phase whose "inputType" '
      '(${phase.inputType}) is not the use case intentType ($intentType)',
    );
  }
  if (phase.outputType != outputType) {
    throw CliUsageException(
      'usecase "${step.label}" has an ephemeral phase whose "outputType" '
      '(${phase.outputType}) is not the use case outputType ($outputType)',
    );
  }
  if (phase.call == DurablePhaseCall.phaseRuntime) {
    throw CliUsageException(
      'usecase "${step.label}" has an ephemeral phase with '
      '"call": "phaseRuntime", which needs the durable runtime; '
      'use "context" or "requestIdContext"',
    );
  }
}

/// Maps one `phases[]` entry, rejecting an incomplete phase by name.
DurablePhase _durablePhase(Map<Object?, Object?> raw, MakeStep step) {
  final name = raw['name'];
  final inputType = raw['inputType'];
  final outputType = raw['outputType'];
  final serviceField = raw['serviceField'];
  final executeMethod = raw['executeMethod'];
  if (name is! String ||
      inputType is! String ||
      outputType is! String ||
      serviceField is! String ||
      executeMethod is! String) {
    throw CliUsageException(
      'usecase "${step.label}" has a phase missing one of '
      'name/inputType/outputType/serviceField/executeMethod',
    );
  }
  final compensate = raw['compensateMethod'];
  return DurablePhase(
    name: name.trim(),
    inputType: inputType.trim(),
    outputType: outputType.trim(),
    serviceField: serviceField.trim(),
    executeMethod: executeMethod.trim(),
    compensateMethod: compensate is String ? compensate.trim() : null,
    arguments: _phaseArguments(raw['arguments'], step),
    call: _phaseCall(raw['call'], step),
  );
}

/// Maps one `phases[]` `arguments` entry: the leading positional arguments the
/// capability method takes, as Dart expressions in the phase scope.
///
/// An empty list is the intentional "no leading arguments" case (a capability
/// method that takes only the trailing context), distinct from an absent
/// entry, which leaves the arguments to be inferred.
List<String>? _phaseArguments(Object? raw, MakeStep step) {
  if (raw == null) return null;
  if (raw is! List ||
      raw.any((argument) => argument is! String || argument.trim().isEmpty)) {
    throw CliUsageException(
      'usecase "${step.label}" has a phase "arguments" that is not a '
      'list of Dart expressions',
    );
  }
  return [for (final argument in raw) (argument as String).trim()];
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
    'requestIdContext' => DurablePhaseCall.requestIdContext,
    'phaseRuntime' => DurablePhaseCall.phaseRuntime,
    final unknown => throw CliUsageException(
      'usecase "${step.label}" has an unknown phase "call" "$unknown": '
      'expected context, requestIdContext or phaseRuntime',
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
