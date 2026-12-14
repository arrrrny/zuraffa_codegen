/// The `browser_rpc` plugin: emits the transport-neutral browser RPC seam from
/// one declaration (zuraffa_codegen#632).
///
/// The issue behind it (arrrrny/zuraffa_browser_core#2, epica#24 §4) asks for a
/// seam that is not tied to one transport: a versioned, concern-segregated
/// client contract; neutral capability descriptors (name, description,
/// inputSchema, mutability/risk, required capabilities, result contract) with
/// one catalog and one dispatcher; an in-process `EmbeddedBrowserRpcClient` and
/// a `BridgeBrowserRpcClient` that keeps the existing bridge wire; and one
/// shared contract suite both transports pass, with transport-specific cases
/// advertised through discovery.
///
/// The emitter writes every library through [CodeBuilderFactory], so the
/// output is 100% `package:code_builder` with no `StringBuffer`
/// (AGENTS.md rule 2), and it ships a compiles-clean gate alongside its unit
/// suite (AGENTS.md rule 15).
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_context.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/plugin_system/plugin_lifecycle.dart';
import '../emitter_support.dart';

/// The transports a browser RPC seam can ship.
enum BrowserRpcTransportKind {
  /// In-process dispatch: no socket, discovery file, JSON frame or process.
  embedded,

  /// The request wire carried over the host's existing bridge link.
  bridge,
}

/// One argument a capability accepts.
class BrowserRpcArgumentSpec {
  /// The argument name, as the intent's field.
  final String name;

  /// The Dart type the argument decodes to.
  final String type;

  /// Whether the dispatcher rejects a request that omits it.
  final bool required;

  /// The one-line description the descriptor's schema advertises.
  final String description;

  /// Creates an argument spec.
  const BrowserRpcArgumentSpec({
    required this.name,
    this.type = 'Object?',
    this.required = true,
    this.description = '',
  });
}

/// One capability a browser RPC seam exposes.
class BrowserRpcMethodSpec {
  /// The wire name, e.g. `browser_navigate`.
  final String name;

  /// The one-line description the descriptor advertises.
  final String description;

  /// The arguments the capability accepts.
  final List<BrowserRpcArgumentSpec> arguments;

  /// An explicit JSON-schema payload; derived from [arguments] when null.
  final Map<String, Object?>? inputSchema;

  /// `readOnly`, `idempotent` or `mutating`.
  final String mutability;

  /// `low`, `medium` or `high`.
  final String risk;

  /// Capabilities a transport must advertise to run this one.
  final List<String> requiredCapabilities;

  /// The success type the capability produces, e.g. `NavigationResult`.
  final String resultContract;

  /// Creates a capability spec.
  const BrowserRpcMethodSpec({
    required this.name,
    this.description = '',
    this.arguments = const [],
    this.inputSchema,
    this.mutability = 'readOnly',
    this.risk = 'low',
    this.requiredCapabilities = const [],
    this.resultContract = 'Object?',
  });

  /// The descriptor's schema: the explicit one, or one derived from
  /// [arguments] so the two can never disagree when none is given.
  Map<String, Object?> get resolvedInputSchema =>
      inputSchema ??
      {
        'type': 'object',
        'properties': {
          for (final argument in arguments)
            argument.name: {
              'type': argument.type,
              if (argument.description.isNotEmpty)
                'description': argument.description,
            },
        },
        'required': [
          for (final argument in arguments)
            if (argument.required) argument.name,
        ],
      };

  /// The arguments the dispatcher rejects a request without.
  List<String> get requiredArguments => [
    for (final argument in arguments)
      if (argument.required) argument.name,
  ];

  /// The typed invocation's name: the wire name in camelCase.
  String get invokeName {
    final parts = name
        .split(RegExp(r'[_\-\s]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return name;
    return parts.first +
        parts
            .skip(1)
            .map((part) => part[0].toUpperCase() + part.substring(1))
            .join();
  }

  /// Every reason this capability cannot be emitted, in the order checked.
  List<String> get problems {
    final seen = <String>{};
    return [
      if (!_identifier.hasMatch(name))
        '"$name" is not a valid capability name (expected a letter followed '
            'by letters, digits or "_")',
      if (_reserved.contains(name))
        '"$name" collides with a member the client seam already declares',
      if (description.trim().isEmpty) '"$name" declares no description',
      if (!_mutabilities.contains(mutability))
        '"$name" declares mutability "$mutability" (expected one of '
            '${_mutabilities.join(', ')})',
      if (!_risks.contains(risk))
        '"$name" declares risk "$risk" (expected one of ${_risks.join(', ')})',
      if (resultContract.trim().isEmpty)
        '"$name" declares an empty result contract',
      for (final argument in arguments)
        if (!_identifier.hasMatch(argument.name))
          '"$name" declares argument "${argument.name}", which is not a valid '
              'identifier',
      for (final argument in arguments)
        if (_argumentReserved.contains(argument.name))
          '"$name" declares argument "${argument.name}", which collides with a '
              'generated parameter or a Dart keyword',
      for (final argument in arguments)
        if (argument.type.trim().isEmpty)
          '"$name" declares argument "${argument.name}" with no type',
      for (final argument in arguments)
        if (!seen.add(argument.name))
          '"$name" declares argument "${argument.name}" more than once',
    ];
  }
}

/// One browser RPC declaration: the capability family and its methods.
class BrowserRpcSpec {
  /// The PascalCase capability family, e.g. `BrowserRpc`.
  final String capability;

  /// The contract version every emitted library speaks.
  final String version;

  /// The capabilities the seam exposes.
  final List<BrowserRpcMethodSpec> methods;

  /// The transports to emit; defaults to both.
  final List<String> transports;

  /// Creates a browser RPC spec.
  const BrowserRpcSpec({
    required this.capability,
    this.version = '1.0.0',
    this.methods = const [],
    this.transports = const ['embedded', 'bridge'],
  });

  /// Every reason this declaration cannot be emitted, in the order checked.
  List<String> get problems {
    final seen = <String>{};
    final seenInvoke = <String>{};
    return [
      if (!_identifier.hasMatch(capability))
        '"$capability" is not a valid capability family (expected a letter '
            'followed by letters, digits or "_")',
      if (version.trim().isEmpty) 'the contract version is empty',
      if (methods.isEmpty) 'the declaration names no methods',
      for (final method in methods)
        if (!seen.add(method.name))
          'method "${method.name}" is declared more than once',
      for (final method in methods)
        if (!seenInvoke.add(method.invokeName) ||
            _reserved.contains(method.invokeName))
          'method "${method.name}" normalizes to "${method.invokeName}", which '
              'collides with another method or a reserved client member',
      for (final method in methods) ...method.problems,
      for (final transport in transports)
        if (!_transportNames.contains(transport))
          'transport "$transport" is unknown (expected one of '
              '${_transportNames.join(', ')})',
      if (transports.isEmpty) 'no transport is selected',
    ];
  }
}

/// Emits the neutral browser RPC seam, its two transports and their contract
/// suite.
class BrowserRpcPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [spec].
  BrowserRpcPlugin({required this.spec});

  /// The declaration to emit.
  final BrowserRpcSpec spec;

  @override
  String get id => 'browser_rpc';

  @override
  String get name => 'Browser RPC Plugin';

  @override
  Set<Capability> get provides => {Capability.browserRpc};

  @override
  Future<ValidationResult> validate(PluginContext context) async {
    final reasons = spec.problems;
    if (reasons.isEmpty) return ValidationResult.success();
    return ValidationResult.failure(
      reasons,
      '${reasons.length} browser RPC problem(s)',
    );
  }

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    // Fail closed even when a caller skipped `validate`: a plugin that planned
    // nothing would look like a successful no-op.
    final reasons = spec.problems;
    if (reasons.isNotEmpty) {
      throw ZfaMisuseError(
        reasons.join('; '),
        fixHint:
            'give every method a unique identifier name, a description and a '
            'known mutability/risk, and select at least one transport',
      );
    }

    final packageName = GenerationContext.packageNameOf(context.pubspec);
    final emitter = _BrowserRpcEmitter(spec: spec, packageName: packageName);
    return GenerationPlan(
      operations: [
        generatedFile(path: emitter.clientPath, spec: emitter.clientLibrary()),
        generatedFile(
          path: emitter.capabilityPath,
          spec: emitter.capabilityLibrary(),
        ),
        if (emitter.embeddedSelected)
          generatedFile(
            path: emitter.embeddedPath,
            spec: emitter.embeddedLibrary(),
          ),
        if (emitter.bridgeSelected)
          generatedFile(
            path: emitter.bridgePath,
            spec: emitter.bridgeLibrary(),
          ),
        generatedFile(
          path: emitter.contractTestPath,
          spec: emitter.contractTestLibrary(),
        ),
      ],
    );
  }
}

/// The package a test scaffold imports when the consumer package is known.
typedef _PackageName = String?;

/// Emits every library a [BrowserRpcSpec] is made of.
class _BrowserRpcEmitter {
  const _BrowserRpcEmitter({required this.spec, required this.packageName});

  final BrowserRpcSpec spec;
  final _PackageName packageName;

  /// The PascalCase family the emitted types are named after.
  String get prefix => spec.capability;

  /// The snake_case directory every library lives under.
  String get feature => snakeCase(spec.capability);

  /// `lib/src/domain/<feature>/<feature>_client.dart`.
  String get clientPath => 'lib/src/domain/$feature/${feature}_client.dart';

  /// `lib/src/domain/<feature>/<feature>_capability.dart`.
  String get capabilityPath =>
      'lib/src/domain/$feature/${feature}_capability.dart';

  /// `lib/src/domain/<feature>/embedded_<feature>_client.dart`.
  String get embeddedPath =>
      'lib/src/domain/$feature/embedded_${feature}_client.dart';

  /// `lib/src/domain/<feature>/bridge_<feature>_client.dart`.
  String get bridgePath =>
      'lib/src/domain/$feature/bridge_${feature}_client.dart';

  /// `test/domain/<feature>/<feature>_contract_test.dart`.
  String get contractTestPath =>
      'test/domain/$feature/${feature}_contract_test.dart';

  /// Whether the embedded transport was selected.
  bool get embeddedSelected =>
      spec.transports.contains(BrowserRpcTransportKind.embedded.name);

  /// Whether the bridge transport was selected.
  bool get bridgeSelected =>
      spec.transports.contains(BrowserRpcTransportKind.bridge.name);

  /// `BrowserRpcClient`.
  String get clientName => '${prefix}Client';

  /// `BrowserRpcRequest`.
  String get requestName => '${prefix}Request';

  /// `BrowserRpcResponse`.
  String get responseName => '${prefix}Response';

  /// `BrowserRpcError`.
  String get errorName => '${prefix}Error';

  /// `BrowserRpcTransport`.
  String get transportName => '${prefix}Transport';

  /// `BrowserRpcMutability`.
  String get mutabilityName => '${prefix}Mutability';

  /// `BrowserRpcRisk`.
  String get riskName => '${prefix}Risk';

  /// `BrowserRpcCapabilityDescriptor`.
  String get descriptorName => '${prefix}CapabilityDescriptor';

  /// `BrowserRpcCatalog`.
  String get catalogName => '${prefix}Catalog';

  /// `BrowserRpcPolicy`.
  String get policyName => '${prefix}Policy';

  /// `BrowserRpcPolicyDecision`.
  String get policyDecisionName => '${prefix}PolicyDecision';

  /// `BrowserRpcDispatcher`.
  String get dispatcherName => '${prefix}Dispatcher';

  /// `EmbeddedBrowserRpcClient`.
  String get embeddedName => 'Embedded$clientName';

  /// `BridgeBrowserRpcClient`.
  String get bridgeName => 'Bridge$clientName';

  /// `BrowserRpcBridge`.
  String get bridgeInterfaceName => '${prefix}Bridge';

  /// `browserRpcContractVersion`.
  String get contractVersionName =>
      '${spec.capability[0].toLowerCase()}${spec.capability.substring(1)}'
      'ContractVersion';

  /// The descriptor list constant's name.
  String get descriptorsName =>
      '${spec.capability[0].toLowerCase()}${spec.capability.substring(1)}'
      'Descriptors';

  // ---------------------------------------------------------------------------
  // The client seam.
  // ---------------------------------------------------------------------------

  /// The versioned client contract, request/response values and error taxonomy.
  Library clientLibrary() {
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..body.addAll([
          Field(
            (f) => f
              ..name = contractVersionName
              ..modifier = FieldModifier.constant
              ..type = refer('String')
              ..assignment = literalString(spec.version).code,
          ),
          _transportEnum(),
          _mutabilityEnum(),
          _riskEnum(),
          _capabilitySetClass(),
          _capabilitySetWire(),
          _errorBase(),
          for (final error in _errorSubclasses()) error,
          _requestClass(),
          _requestWire(),
          _responseClass(),
          _responseWire(),
          _clientInterface(),
          _typedExtension(),
        ]),
    );
  }

  Enum _transportEnum() => Enum(
    (e) => e
      ..name = transportName
      ..values.addAll([
        for (final transport in BrowserRpcTransportKind.values)
          EnumValue((v) => v..name = transport.name),
      ]),
  );

  Enum _mutabilityEnum() => Enum(
    (e) => e
      ..name = mutabilityName
      ..values.addAll([
        EnumValue((v) => v..name = 'readOnly'),
        EnumValue((v) => v..name = 'idempotent'),
        EnumValue((v) => v..name = 'mutating'),
      ]),
  );

  Enum _riskEnum() => Enum(
    (e) => e
      ..name = riskName
      ..values.addAll([
        EnumValue((v) => v..name = 'low'),
        EnumValue((v) => v..name = 'medium'),
        EnumValue((v) => v..name = 'high'),
      ]),
  );

  Class _capabilitySetClass() => Class(
    (c) => c
      ..name = 'CapabilitySet'
      ..modifier = ClassModifier.final$
      ..constructors.addAll([
        Constructor(
          (ctor) => ctor
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'version'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'capabilities'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalConstSet(
                    <Object?>{},
                    refer('String'),
                  ).code,
              ),
            ]),
        ),
        Constructor(
          (ctor) => ctor
            ..name = 'fromWire'
            ..factory = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'wire'
                  ..type = _mapOf('String', 'Object?'),
              ),
            )
            ..body = Code(
              "return CapabilitySet(version: wire['version'] as String? ?? '', "
              'capabilities: {...(wire[\'capabilities\'] as List<Object?>? ?? '
              'const <Object?>[]).whereType<String>()});',
            ),
        ),
      ])
      ..fields.addAll([
        finalField(name: 'version', type: refer('String')),
        finalField(name: 'capabilities', type: _setOf('String')),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'contains'
            ..returns = refer('bool')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'capability'
                  ..type = refer('String'),
              ),
            )
            ..lambda = true
            ..body = Code('capabilities.contains(capability)'),
        ),
        Method(
          (m) => m
            ..name = 'containsAll'
            ..returns = refer('bool')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'required'
                  ..type = TypeReference(
                    (t) => t
                      ..symbol = 'Iterable'
                      ..types.add(refer('String')),
                  ),
              ),
            )
            ..lambda = true
            ..body = Code('required.every(capabilities.contains)'),
        ),
        Method(
          (m) => m
            ..name = 'isEmpty'
            ..type = MethodType.getter
            ..returns = refer('bool')
            ..lambda = true
            ..body = Code('capabilities.isEmpty'),
        ),
        Method(
          (m) => m
            ..name = 'sorted'
            ..type = MethodType.getter
            ..returns = _listOf('String')
            ..lambda = true
            ..body = Code('[...capabilities]..sort()'),
        ),
        Method(
          (m) => m
            ..name = 'union'
            ..returns = refer('CapabilitySet')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'other'
                  ..type = refer('CapabilitySet'),
              ),
            )
            ..lambda = true
            ..body = Code(
              'CapabilitySet(version: version, capabilities: '
              '{...capabilities, ...other.capabilities})',
            ),
        ),
        Method(
          (m) => m
            ..name = 'intersect'
            ..returns = refer('CapabilitySet')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'other'
                  ..type = refer('CapabilitySet'),
              ),
            )
            ..lambda = true
            ..body = Code(
              'CapabilitySet(version: version, capabilities: '
              '{...capabilities.where(other.capabilities.contains)})',
            ),
        ),
      ]),
  );

  /// The wire codec of [CapabilitySet], kept off the class body so the type is
  /// not a concrete class *declaring* a codec (ZFA010, AGENTS.md rule 7).
  Extension _capabilitySetWire() => Extension(
    (e) => e
      ..name = '${prefix}CapabilitySetWire'
      ..on = refer('CapabilitySet')
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..lambda = true
            ..body = Code("{'version': version, 'capabilities': sorted}"),
        ),
      ),
  );

  Class _errorBase() => Class(
    (c) => c
      ..name = errorName
      ..abstract = true
      ..implements.add(refer('Exception'))
      ..constructors.add(
        Constructor(
          (ctor) => ctor
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'message'
                  ..toThis = true,
              ),
            )
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'cause'
                  ..named = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'details'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalConstMap(
                    <Object?, Object?>{},
                    refer('String'),
                    refer('Object?'),
                  ).code,
              ),
            ]),
        ),
      )
      ..fields.addAll([
        finalField(name: 'message', type: refer('String')),
        finalField(name: 'cause', type: refer('Object?')),
        finalField(name: 'details', type: _mapOf('String', 'Object?')),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'code'
            ..type = MethodType.getter
            ..returns = refer('String'),
        ),
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..lambda = true
            ..body = Code(
              "{'code': code, 'message': message, 'details': details}",
            ),
        ),
        Method(
          (m) => m
            ..name = 'fromWire'
            ..static = true
            ..returns = refer(errorName)
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'wire'
                  ..type = _mapOf('String', 'Object?'),
              ),
            )
            ..body = Code(
              "final code = wire['code'];\n"
              "final message = wire['message'] as String? ?? "
              "'browser RPC failure';\n"
              "final details = wire['details'] as Map<String, Object?>? ?? "
              'const <String, Object?>{};\n'
              'return switch (code) {\n'
              "  'transport' => ${prefix}TransportError(message, "
              'details: details),\n'
              "  'unsupported_capability' => "
              '${prefix}UnsupportedCapabilityError(message, '
              'details: details),\n'
              "  'invalid_arguments' => ${prefix}InvalidArgumentsError("
              'message, details: details),\n'
              "  'policy_denied' => ${prefix}PolicyDeniedError(message, "
              'details: details),\n'
              '  _ => ${prefix}ExecutionError(message, details: details),\n'
              '};\n',
            ),
        ),
        Method(
          (m) => m
            ..name = 'toString'
            ..annotations.add(refer('override'))
            ..returns = refer('String')
            ..lambda = true
            ..body = Code("'\$code: \$message'"),
        ),
      ]),
  );

  List<Class> _errorSubclasses() {
    Class subclass(String name, String code) => Class(
      (c) => c
        ..name = '$prefix$name'
        ..modifier = ClassModifier.final$
        ..extend = refer(errorName)
        ..constructors.add(
          Constructor(
            (ctor) => ctor
              ..constant = true
              ..requiredParameters.add(
                Parameter(
                  (q) => q
                    ..name = 'message'
                    ..toSuper = true,
                ),
              )
              ..optionalParameters.addAll([
                Parameter(
                  (q) => q
                    ..name = 'cause'
                    ..named = true
                    ..toSuper = true,
                ),
                Parameter(
                  (q) => q
                    ..name = 'details'
                    ..named = true
                    ..toSuper = true,
                ),
              ]),
          ),
        )
        ..methods.add(
          Method(
            (m) => m
              ..name = 'code'
              ..annotations.add(refer('override'))
              ..type = MethodType.getter
              ..returns = refer('String')
              ..lambda = true
              ..body = literalString(code).code,
          ),
        ),
    );
    return [
      subclass('TransportError', 'transport'),
      subclass('UnsupportedCapabilityError', 'unsupported_capability'),
      subclass('InvalidArgumentsError', 'invalid_arguments'),
      subclass('PolicyDeniedError', 'policy_denied'),
      subclass('ExecutionError', 'execution'),
    ];
  }

  Class _requestClass() => Class(
    (c) => c
      ..name = requestName
      ..modifier = ClassModifier.final$
      ..constructors.addAll([
        Constructor(
          (ctor) => ctor
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'capability'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'arguments'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalConstMap(
                    <Object?, Object?>{},
                    refer('String'),
                    refer('Object?'),
                  ).code,
              ),
            ]),
        ),
        Constructor(
          (ctor) => ctor
            ..name = 'fromWire'
            ..factory = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'wire'
                  ..type = _mapOf('String', 'Object?'),
              ),
            )
            ..body = Code(
              "return $requestName(capability: wire['capability'] as String? "
              "?? '', arguments: wire['arguments'] as Map<String, Object?>? "
              '?? const <String, Object?>{});',
            ),
        ),
      ])
      ..fields.addAll([
        finalField(name: 'capability', type: refer('String')),
        finalField(name: 'arguments', type: _mapOf('String', 'Object?')),
      ]),
  );

  /// The wire codec of [requestName], kept off the class body (ZFA010).
  Extension _requestWire() => Extension(
    (e) => e
      ..name = '${prefix}RequestWire'
      ..on = refer(requestName)
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..lambda = true
            ..body = Code("{'capability': capability, 'arguments': arguments}"),
        ),
      ),
  );

  Class _responseClass() => Class(
    (c) => c
      ..name = responseName
      ..modifier = ClassModifier.final$
      ..constructors.addAll([
        Constructor(
          (ctor) => ctor
            ..name = 'ok'
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'result'
                  ..toThis = true,
              ),
            )
            ..initializers.add(Code('error = null')),
        ),
        Constructor(
          (ctor) => ctor
            ..name = 'failed'
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'error'
                  ..toThis = true,
              ),
            )
            ..initializers.add(Code('result = null')),
        ),
        Constructor(
          (ctor) => ctor
            ..name = 'fromWire'
            ..factory = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'wire'
                  ..type = _mapOf('String', 'Object?'),
              ),
            )
            ..body = Code(
              "final error = wire['error'];\n"
              'if (error is Map<String, Object?>) {\n'
              '  return $responseName.failed($errorName.fromWire(error));\n'
              '}\n'
              "return $responseName.ok(wire['result']);\n",
            ),
        ),
      ])
      ..fields.addAll([
        finalField(name: 'result', type: refer('Object?')),
        finalField(name: 'error', type: refer('$errorName?')),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'isOk'
            ..type = MethodType.getter
            ..returns = refer('bool')
            ..lambda = true
            ..body = Code('error == null'),
        ),
        Method(
          (m) => m
            ..name = 'resultAs'
            ..types.add(refer('T'))
            ..returns = refer('T?')
            ..lambda = true
            ..body = Code('result is T ? result as T : null'),
        ),
      ]),
  );

  /// The wire codec of [responseName], kept off the class body (ZFA010).
  Extension _responseWire() => Extension(
    (e) => e
      ..name = '${prefix}ResponseWire'
      ..on = refer(responseName)
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..lambda = true
            ..body = Code(
              "error == null ? {'result': result} : {'error': error!.toWire()}",
            ),
        ),
      ),
  );

  Class _clientInterface() => Class(
    (c) => c
      ..name = clientName
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'transport'
            ..type = MethodType.getter
            ..returns = refer(transportName),
        ),
        Method(
          (m) => m
            ..name = 'capabilities'
            ..type = MethodType.getter
            ..returns = refer('CapabilitySet'),
        ),
        Method(
          (m) => m
            ..name = 'invoke'
            ..returns = _futureOf(responseName)
            ..requiredParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'request'
                  ..type = refer(requestName),
              ),
              Parameter(
                (q) => q
                  ..name = 'ctx'
                  ..type = _zfaContext(),
              ),
            ]),
        ),
      ]),
  );

  Extension _typedExtension() => Extension(
    (e) => e
      ..name = '${prefix}Typed'
      ..on = refer(clientName)
      ..methods.addAll([
        for (final method in spec.methods) _typedInvocation(method),
      ]),
  );

  Method _typedInvocation(BrowserRpcMethodSpec method) => Method(
    (m) => m
      ..name = method.invokeName
      ..returns = _futureOf(responseName)
      ..optionalParameters.addAll([
        for (final argument in method.arguments)
          Parameter(
            (q) => q
              ..name = argument.name
              ..named = true
              ..required = argument.required
              ..type = refer(
                argument.required
                    ? argument.type
                    : _nullableType(argument.type),
              ),
          ),
        Parameter(
          (q) => q
            ..name = 'ctx'
            ..named = true
            ..required = true
            ..type = _zfaContext(),
        ),
      ])
      ..lambda = true
      ..body = Code(
        'invoke($requestName(capability: ${literalString(method.name)}, '
        'arguments: <String, Object?>{'
        '${[for (final argument in method.arguments) "${literalString(argument.name)}: ${argument.name}"].join(', ')}}), ctx)',
      ),
  );

  // ---------------------------------------------------------------------------
  // The neutral catalog and dispatcher.
  // ---------------------------------------------------------------------------

  /// The descriptor, catalog, policy hook and shared dispatcher.
  Library capabilityLibrary() {
    final clientUri = _uriOf(clientPath, from: capabilityPath);
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(clientUri))
        ..body.addAll([
          _descriptorClass(),
          _descriptorWire(),
          Field(
            (f) => f
              ..name = descriptorsName
              ..modifier = FieldModifier.constant
              ..type = _listOf(descriptorName)
              ..assignment = literalConstList([
                for (final method in spec.methods)
                  refer(descriptorName).call([], {
                    'name': literalString(method.name),
                    'description': literalString(method.description),
                    'inputSchema': _literalJson(method.resolvedInputSchema),
                    'mutability': refer('$mutabilityName.${method.mutability}'),
                    'risk': refer('$riskName.${method.risk}'),
                    'requiredCapabilities': literalConstSet(
                      method.requiredCapabilities.toSet(),
                    ),
                    'resultContract': literalString(method.resultContract),
                  }),
              ]).code,
          ),
          _catalogClass(),
          _policyClass(),
          _policyDecisionClass(),
          _dispatcherClass(),
        ]),
    );
  }

  Class _descriptorClass() => Class(
    (c) => c
      ..name = descriptorName
      ..modifier = ClassModifier.final$
      ..constructors.add(
        Constructor(
          (ctor) => ctor
            ..constant = true
            ..optionalParameters.addAll([
              for (final field in const [
                'name',
                'description',
                'inputSchema',
                'mutability',
                'risk',
                'requiredCapabilities',
                'resultContract',
              ])
                Parameter(
                  (q) => q
                    ..name = field
                    ..named = true
                    ..required = true
                    ..toThis = true,
                ),
            ]),
        ),
      )
      ..fields.addAll([
        finalField(name: 'name', type: refer('String')),
        finalField(name: 'description', type: refer('String')),
        finalField(name: 'inputSchema', type: _mapOf('String', 'Object?')),
        finalField(name: 'mutability', type: refer(mutabilityName)),
        finalField(name: 'risk', type: refer(riskName)),
        finalField(name: 'requiredCapabilities', type: _setOf('String')),
        finalField(name: 'resultContract', type: refer('String')),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'requiredArguments'
            ..type = MethodType.getter
            ..returns = _listOf('String')
            ..body = Code(
              "final required = inputSchema['required'];\n"
              'return required is List\n'
              '    ? required.whereType<String>().toList()\n'
              '    : const <String>[];\n',
            ),
        ),
      ]),
  );

  /// The wire codec of [descriptorName], kept off the class body (ZFA010).
  Extension _descriptorWire() => Extension(
    (e) => e
      ..name = '${prefix}CapabilityDescriptorWire'
      ..on = refer(descriptorName)
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..lambda = true
            ..body = Code(
              "{'name': name, 'description': description, "
              "'inputSchema': inputSchema, 'mutability': mutability.name, "
              "'risk': risk.name, 'requiredCapabilities': [..."
              'requiredCapabilities]..sort(), '
              "'resultContract': resultContract}",
            ),
        ),
      ),
  );

  Class _catalogClass() => Class(
    (c) => c
      ..name = catalogName
      ..modifier = ClassModifier.final$
      ..constructors.add(
        Constructor(
          (ctor) => ctor
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'descriptors'
                  ..type = TypeReference(
                    (t) => t
                      ..symbol = 'Iterable'
                      ..types.add(refer(descriptorName)),
                  ),
              ),
            )
            ..initializers.add(
              Code('descriptors = List.unmodifiable(descriptors)'),
            )
            ..body = Code(
              'for (final descriptor in this.descriptors) {\n'
              '  _byName[descriptor.name] = descriptor;\n'
              '}\n',
            ),
        ),
      )
      ..fields.addAll([
        finalField(name: 'descriptors', type: _listOf(descriptorName)),
        Field(
          (f) => f
            ..name = '_byName'
            ..modifier = FieldModifier.final$
            ..type = _mapOf('String', descriptorName)
            ..assignment = literalMap(<Object?, Object?>{}).code,
        ),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'lookup'
            ..returns = refer('$descriptorName?')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'name'
                  ..type = refer('String'),
              ),
            )
            ..lambda = true
            ..body = Code('_byName[name]'),
        ),
        Method(
          (m) => m
            ..name = 'capabilityNames'
            ..type = MethodType.getter
            ..returns = _setOf('String')
            ..lambda = true
            ..body = Code('_byName.keys.toSet()'),
        ),
        Method(
          (m) => m
            ..name = 'capabilitySet'
            ..returns = refer('CapabilitySet')
            ..optionalParameters.add(
              Parameter(
                (q) => q
                  ..name = 'version'
                  ..named = true
                  ..required = true
                  ..type = refer('String'),
              ),
            )
            ..lambda = true
            ..body = Code(
              'CapabilitySet(version: version, capabilities: {\n'
              '  for (final descriptor in descriptors) ...[\n'
              '    descriptor.name,\n'
              '    ...descriptor.requiredCapabilities,\n'
              '  ],\n'
              '})',
            ),
        ),
      ]),
  );

  Class _policyClass() => Class(
    (c) => c
      ..name = policyName
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..methods.add(
        Method(
          (m) => m
            ..name = 'evaluate'
            ..returns = _futureOf(policyDecisionName)
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'request'
                  ..named = true
                  ..required = true
                  ..type = refer(requestName),
              ),
              Parameter(
                (q) => q
                  ..name = 'descriptor'
                  ..named = true
                  ..required = true
                  ..type = refer(descriptorName),
              ),
              Parameter(
                (q) => q
                  ..name = 'ctx'
                  ..named = true
                  ..required = true
                  ..type = _zfaContext(),
              ),
            ]),
        ),
      ),
  );

  Class _policyDecisionClass() => Class(
    (c) => c
      ..name = policyDecisionName
      ..modifier = ClassModifier.final$
      ..constructors.addAll([
        Constructor(
          (ctor) => ctor
            ..name = 'allow'
            ..constant = true
            ..initializers.addAll([
              Code('allowed = true'),
              Code('reason = null'),
            ]),
        ),
        Constructor(
          (ctor) => ctor
            ..name = 'deny'
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'reason'
                  ..toThis = true,
              ),
            )
            ..initializers.add(Code('allowed = false')),
        ),
      ])
      ..fields.addAll([
        finalField(name: 'allowed', type: refer('bool')),
        finalField(name: 'reason', type: refer('String?')),
      ]),
  );

  Class _dispatcherClass() => Class(
    (c) => c
      ..name = dispatcherName
      ..modifier = ClassModifier.final$
      ..constructors.add(
        Constructor(
          (ctor) => ctor
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'catalog'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'policy'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'handlers'
                  ..named = true
                  ..required = true
                  ..type = _mapOf('String', _handlerType),
              ),
            ])
            ..initializers.add(Code('_handlers = Map.unmodifiable(handlers)')),
        ),
      )
      ..fields.addAll([
        finalField(name: 'catalog', type: refer(catalogName)),
        finalField(name: 'policy', type: refer(policyName)),
        Field(
          (f) => f
            ..name = '_handlers'
            ..modifier = FieldModifier.final$
            ..type = _mapOf('String', _handlerType),
        ),
      ])
      ..methods.add(
        Method(
          (m) => m
            ..name = 'dispatch'
            ..modifier = MethodModifier.async
            ..returns = _futureOf(responseName)
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'request'
                  ..named = true
                  ..required = true
                  ..type = refer(requestName),
              ),
              Parameter(
                (q) => q
                  ..name = 'capabilities'
                  ..named = true
                  ..required = true
                  ..type = refer('CapabilitySet'),
              ),
              Parameter(
                (q) => q
                  ..name = 'ctx'
                  ..named = true
                  ..required = true
                  ..type = _zfaContext(),
              ),
            ])
            ..body = Code(
              'final descriptor = catalog.lookup(request.capability);\n'
              'if (descriptor == null) {\n'
              '  return $responseName.failed(${prefix}UnsupportedCapabilityError(\n'
              '    \'no capability named "\${request.capability}"\',\n'
              '    details: <String, Object?>{\'capability\': request.capability},\n'
              '  ));\n'
              '}\n'
              'if (!capabilities.containsAll(descriptor.requiredCapabilities)) {\n'
              '  return $responseName.failed(${prefix}UnsupportedCapabilityError(\n'
              '    \'transport lacks a capability "\${request.capability}" requires\',\n'
              '    details: <String, Object?>{\n'
              '      \'capability\': request.capability,\n'
              '      \'required\': [...descriptor.requiredCapabilities]..sort(),\n'
              '    },\n'
              '  ));\n'
              '}\n'
              'final missing = <String>[\n'
              '  for (final argument in descriptor.requiredArguments)\n'
              '    if (!request.arguments.containsKey(argument)) argument,\n'
              '];\n'
              'if (missing.isNotEmpty) {\n'
              '  return $responseName.failed(${prefix}InvalidArgumentsError(\n'
              '    \'"\${request.capability}" is missing required arguments\',\n'
              '    details: <String, Object?>{\n'
              '      \'capability\': request.capability,\n'
              '      \'missing\': missing,\n'
              '    },\n'
              '  ));\n'
              '}\n'
              'final decision = await policy.evaluate(\n'
              '  request: request,\n'
              '  descriptor: descriptor,\n'
              '  ctx: ctx,\n'
              ');\n'
              'if (!decision.allowed) {\n'
              '  return $responseName.failed(${prefix}PolicyDeniedError(\n'
              '    decision.reason ?? \'denied by policy\',\n'
              '    details: <String, Object?>{\'capability\': request.capability},\n'
              '  ));\n'
              '}\n'
              'final handler = _handlers[request.capability];\n'
              'if (handler == null) {\n'
              '  return $responseName.failed(${prefix}UnsupportedCapabilityError(\n'
              '    \'no handler is installed for "\${request.capability}"\',\n'
              '    details: <String, Object?>{\'capability\': request.capability},\n'
              '  ));\n'
              '}\n'
              'try {\n'
              '  return $responseName.ok(await handler(request.arguments));\n'
              '} on $errorName catch (error) {\n'
              '  return $responseName.failed(error);\n'
              '} catch (error) {\n'
              '  return $responseName.failed(${prefix}ExecutionError(\n'
              '    \'handler for "\${request.capability}" threw\',\n'
              '    cause: error,\n'
              '    details: <String, Object?>{\'capability\': request.capability},\n'
              '  ));\n'
              '}\n',
            ),
        ),
      ),
  );

  // ---------------------------------------------------------------------------
  // The two transports.
  // ---------------------------------------------------------------------------

  /// `EmbeddedBrowserRpcClient` — direct in-process dispatch.
  Library embeddedLibrary() {
    final clientUri = _uriOf(clientPath, from: embeddedPath);
    final capabilityUri = _uriOf(capabilityPath, from: embeddedPath);
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(clientUri))
        ..directives.add(Directive.import(capabilityUri))
        ..body.add(
          Class(
            (c) => c
              ..name = embeddedName
              ..modifier = ClassModifier.final$
              ..implements.add(refer(clientName))
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..constant = true
                    ..optionalParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'dispatcher'
                          ..named = true
                          ..required = true
                          ..toThis = true,
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'capabilities'
                          ..named = true
                          ..required = true
                          ..toThis = true,
                      ),
                    ]),
                ),
              )
              ..fields.addAll([
                finalField(name: 'dispatcher', type: refer(dispatcherName)),
                Field(
                  (b) => b
                    ..name = 'capabilities'
                    ..type = refer('CapabilitySet')
                    ..modifier = FieldModifier.final$
                    ..annotations.add(refer('override')),
                ),
              ])
              ..methods.addAll([
                Method(
                  (m) => m
                    ..name = 'transport'
                    ..annotations.add(refer('override'))
                    ..type = MethodType.getter
                    ..returns = refer(transportName)
                    ..lambda = true
                    ..body = Code('$transportName.embedded'),
                ),
                Method(
                  (m) => m
                    ..name = 'invoke'
                    ..annotations.add(refer('override'))
                    ..returns = _futureOf(responseName)
                    ..requiredParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'request'
                          ..type = refer(requestName),
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'ctx'
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..lambda = true
                    ..body = Code(
                      'dispatcher.dispatch(request: request, '
                      'capabilities: capabilities, ctx: ctx)',
                    ),
                ),
              ]),
          ),
        ),
    );
  }

  /// `BridgeBrowserRpcClient` and the bridge wire it preserves.
  Library bridgeLibrary() {
    final clientUri = _uriOf(clientPath, from: bridgePath);
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(clientUri))
        ..body.addAll([
          Class(
            (c) => c
              ..name = bridgeInterfaceName
              ..abstract = true
              ..modifier = ClassModifier.interface
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'send'
                    ..returns = _futureOf(_mapOf('String', 'Object?'))
                    ..requiredParameters.add(
                      Parameter(
                        (q) => q
                          ..name = 'frame'
                          ..type = _mapOf('String', 'Object?'),
                      ),
                    ),
                ),
              ),
          ),
          Class(
            (c) => c
              ..name = bridgeName
              ..modifier = ClassModifier.final$
              ..implements.add(refer(clientName))
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..constant = true
                    ..optionalParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'bridge'
                          ..named = true
                          ..required = true
                          ..toThis = true,
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'capabilities'
                          ..named = true
                          ..required = true
                          ..toThis = true,
                      ),
                    ]),
                ),
              )
              ..fields.addAll([
                finalField(name: 'bridge', type: refer(bridgeInterfaceName)),
                Field(
                  (b) => b
                    ..name = 'capabilities'
                    ..type = refer('CapabilitySet')
                    ..modifier = FieldModifier.final$
                    ..annotations.add(refer('override')),
                ),
              ])
              ..methods.addAll([
                Method(
                  (m) => m
                    ..name = 'transport'
                    ..annotations.add(refer('override'))
                    ..type = MethodType.getter
                    ..returns = refer(transportName)
                    ..lambda = true
                    ..body = Code('$transportName.bridge'),
                ),
                Method(
                  (m) => m
                    ..name = 'invoke'
                    ..annotations.add(refer('override'))
                    ..modifier = MethodModifier.async
                    ..returns = _futureOf(responseName)
                    ..requiredParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'request'
                          ..type = refer(requestName),
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'ctx'
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..body = Code(
                      'try {\n'
                      '  final frame = await bridge.send(<String, Object?>{\n'
                      "    'kind': '$feature.invoke',\n"
                      "    'version': capabilities.version,\n"
                      "    'request': request.toWire(),\n"
                      '  });\n'
                      '  return $responseName.fromWire(frame);\n'
                      '} catch (error) {\n'
                      '  return $responseName.failed(${prefix}TransportError(\n'
                      "    'bridge transport failed',\n"
                      '    cause: error,\n'
                      '  ));\n'
                      '}\n',
                    ),
                ),
              ]),
          ),
        ]),
    );
  }

  // ---------------------------------------------------------------------------
  // The shared contract suite.
  // ---------------------------------------------------------------------------

  /// The test both transports run, plus their discovery-advertised cases.
  Library contractTestLibrary() {
    final clientUri = _uriOf(clientPath, from: contractTestPath);
    final capabilityUri = _uriOf(capabilityPath, from: contractTestPath);
    final embeddedUri = _uriOf(embeddedPath, from: contractTestPath);
    final bridgeUri = _uriOf(bridgePath, from: contractTestPath);
    final first = spec.methods.first;
    final withRequired = _firstOrNull(
      spec.methods.where((method) => method.requiredArguments.isNotEmpty),
    );
    final arguments = <String, Object?>{
      for (final argument in first.arguments)
        if (argument.required) argument.name: _sampleValue(argument.type),
    };
    final requiredArguments = <String, Object?>{
      for (final argument in (withRequired ?? first).arguments)
        if (argument.required) argument.name: _sampleValue(argument.type),
    };
    final missingArgumentTest = withRequired == null
        ? ''
        : "  test('rejects a request missing a required argument', () async {\n"
              '    final response = await client.invoke(\n'
              '      $requestName(\n'
              '        capability: ${literalString(withRequired.name)},\n'
              '      ),\n'
              '      ZfaContext.root(),\n'
              '    );\n'
              '    expect(response.error, isA<${prefix}InvalidArgumentsError>());\n'
              '  });\n'
              '\n';
    final embeddedLiteral = literalString(
      'transport.${BrowserRpcTransportKind.embedded.name}',
    );
    final bridgeLiteral = literalString(
      'transport.${BrowserRpcTransportKind.bridge.name}',
    );

    return Library(
      (b) => b
        ..directives.add(Directive.import('package:test/test.dart'))
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.addAll([
          Directive.import(clientUri),
          Directive.import(capabilityUri),
          if (embeddedSelected) Directive.import(embeddedUri),
          if (bridgeSelected) Directive.import(bridgeUri),
        ])
        ..body.addAll([
          Field(
            (f) => f
              ..name = '_catalog'
              ..modifier = FieldModifier.final$
              ..type = refer(catalogName)
              ..assignment = refer(catalogName)
                  .call([refer(descriptorsName)])
                  .code,
          ),
          Field(
            (f) => f
              ..name = '_policy'
              ..modifier = FieldModifier.final$
              ..type = refer('_RecordingPolicy')
              ..assignment = refer('_RecordingPolicy').call([]).code,
          ),
          Field(
            (f) => f
              ..name = '_dispatcher'
              ..modifier = FieldModifier.final$
              ..type = refer(dispatcherName)
              ..assignment = refer(dispatcherName).call([], {
                'catalog': refer('_catalog'),
                'policy': refer('_policy'),
                'handlers': literalMap({
                  for (final method in spec.methods)
                    method.name: Method(
                      (m) => m
                        ..lambda = true
                        ..requiredParameters.add(
                          Parameter(
                            (q) => q
                              ..name = 'arguments'
                              ..type = _mapOf('String', 'Object?'),
                          ),
                        )
                        ..body = Code('Future<Object?>.value(arguments)'),
                    ).closure,
                }),
              }).code,
          ),
          Method(
            (m) => m
              ..name = '_capabilitiesFor'
              ..returns = refer('CapabilitySet')
              ..requiredParameters.add(
                Parameter(
                  (q) => q
                    ..name = 'transport'
                    ..type = refer(transportName),
                ),
              )
              ..lambda = true
              ..body = Code(
                '_catalog.capabilitySet(version: $contractVersionName)'
                '.union(CapabilitySet(version: $contractVersionName, '
                "capabilities: {'transport.\${transport.name}'}))",
              ),
          ),
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..body = Code(
                '${embeddedSelected ? "runContractSuite('embedded', () => "
                          '$embeddedName(dispatcher: _dispatcher, '
                          'capabilities: _capabilitiesFor($transportName.embedded)));\n' : ''}'
                '${bridgeSelected ? "runContractSuite('bridge', () => "
                          '$bridgeName(bridge: _LoopbackBridge(_dispatcher, '
                          '_capabilitiesFor($transportName.bridge)), '
                          'capabilities: _capabilitiesFor($transportName.bridge)));\n' : ''}',
              ),
          ),
          Method(
            (m) => m
              ..name = 'runContractSuite'
              ..returns = refer('void')
              ..requiredParameters.addAll([
                Parameter(
                  (q) => q
                    ..name = 'name'
                    ..type = refer('String'),
                ),
                Parameter(
                  (q) => q
                    ..name = 'createClient'
                    ..type = refer('$clientName Function()'),
                ),
              ])
              ..body = Code(
                "group('\$name transport contract', () {\n"
                '  late $clientName client;\n'
                '  setUp(() {\n'
                '    client = createClient();\n'
                '    _policy.denyNext = false;\n'
                '  });\n'
                '\n'
                "  test('advertises a versioned capability set with every "
                "catalog entry', () {\n"
                '    expect(client.capabilities.version, $contractVersionName);\n'
                '    for (final descriptor in _catalog.descriptors) {\n'
                '      expect(\n'
                '        client.capabilities.contains(descriptor.name),\n'
                '        isTrue,\n'
                '        reason: descriptor.name,\n'
                '      );\n'
                '      for (final required in descriptor.requiredCapabilities) {\n'
                '        expect(\n'
                '          client.capabilities.contains(required),\n'
                '          isTrue,\n'
                '          reason: required,\n'
                '        );\n'
                '      }\n'
                '    }\n'
                '  });\n'
                '\n'
                "  test('dispatches a known capability', () async {\n"
                '    final response = await client.invoke(\n'
                '      $requestName(\n'
                '        capability: ${literalString(first.name)},\n'
                '        arguments: ${_source(_literalJson(arguments))},\n'
                '      ),\n'
                '      ZfaContext.root(),\n'
                '    );\n'
                '    expect(response.isOk, isTrue, reason: response.error?.message);\n'
                '    expect(response.resultAs<Map<String, Object?>>(), isNotNull);\n'
                '  });\n'
                '\n'
                "  test('maps an unknown capability onto the error taxonomy', "
                '() async {\n'
                '    final response = await client.invoke(\n'
                '      const $requestName(capability: \'not_a_capability\'),\n'
                '      ZfaContext.root(),\n'
                '    );\n'
                '    expect(response.error, isA<${prefix}UnsupportedCapabilityError>());\n'
                "    expect(response.error!.code, 'unsupported_capability');\n"
                '  });\n'
                '\n'
                '$missingArgumentTest'
                "  test('surfaces a policy denial', () async {\n"
                '    _policy.denyNext = true;\n'
                '    final response = await client.invoke(\n'
                '      $requestName(\n'
                '        capability: ${literalString((withRequired ?? first).name)},\n'
                '        arguments: ${_source(_literalJson(requiredArguments))},\n'
                '      ),\n'
                '      ZfaContext.root(),\n'
                '    );\n'
                '    expect(response.error, isA<${prefix}PolicyDeniedError>());\n'
                '  });\n'
                '\n'
                "  test('advertises its transport-specific cases through "
                "discovery', () {\n"
                '    if (client.capabilities.contains($embeddedLiteral)) {\n'
                '      expect(client.transport, $transportName.embedded);\n'
                '    }\n'
                '    if (client.capabilities.contains($bridgeLiteral)) {\n'
                '      expect(client.transport, $transportName.bridge);\n'
                '    }\n'
                '  });\n'
                '});\n',
              ),
          ),
          Class(
            (c) => c
              ..name = '_RecordingPolicy'
              ..modifier = ClassModifier.final$
              ..implements.add(refer(policyName))
              ..fields.add(
                Field(
                  (f) => f
                    ..name = 'denyNext'
                    ..type = refer('bool')
                    ..assignment = literalBool(false).code,
                ),
              )
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'evaluate'
                    ..annotations.add(refer('override'))
                    ..modifier = MethodModifier.async
                    ..returns = _futureOf(policyDecisionName)
                    ..optionalParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'request'
                          ..named = true
                          ..required = true
                          ..type = refer(requestName),
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'descriptor'
                          ..named = true
                          ..required = true
                          ..type = refer(descriptorName),
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'ctx'
                          ..named = true
                          ..required = true
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..body = Code(
                      'if (denyNext) {\n'
                      '  return const $policyDecisionName.deny(\n'
                      "    'denied by the contract suite',\n"
                      '  );\n'
                      '}\n'
                      'return const $policyDecisionName.allow();\n',
                    ),
                ),
              ),
          ),
          if (bridgeSelected)
            Class(
              (c) => c
                ..name = '_LoopbackBridge'
                ..modifier = ClassModifier.final$
                ..implements.add(refer(bridgeInterfaceName))
                ..constructors.add(
                  Constructor(
                    (ctor) => ctor
                      ..requiredParameters.addAll([
                        Parameter(
                          (q) => q
                            ..name = '_dispatcher'
                            ..toThis = true,
                        ),
                        Parameter(
                          (q) => q
                            ..name = '_capabilities'
                            ..toThis = true,
                        ),
                      ]),
                  ),
                )
                ..fields.addAll([
                  finalField(name: '_dispatcher', type: refer(dispatcherName)),
                  finalField(
                    name: '_capabilities',
                    type: refer('CapabilitySet'),
                  ),
                ])
                ..methods.add(
                  Method(
                    (m) => m
                      ..name = 'send'
                      ..annotations.add(refer('override'))
                      ..modifier = MethodModifier.async
                      ..returns = _futureOf(_mapOf('String', 'Object?'))
                      ..requiredParameters.add(
                        Parameter(
                          (q) => q
                            ..name = 'frame'
                            ..type = _mapOf('String', 'Object?'),
                        ),
                      )
                      ..body = Code(
                        'final request = $requestName.fromWire(\n'
                        "  frame['request'] as Map<String, Object?>,\n"
                        ');\n'
                        'final response = await _dispatcher.dispatch(\n'
                        '  request: request,\n'
                        '  capabilities: _capabilities,\n'
                        '  ctx: ZfaContext.root(),\n'
                        ');\n'
                        'return response.toWire();\n',
                      ),
                  ),
                ),
            ),
        ]),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared helpers.
  // ---------------------------------------------------------------------------

  Reference get _handlerType =>
      refer('Future<Object?> Function(Map<String, Object?>)');

  /// A sample value for a declared argument [type], so the contract suite can
  /// send a request the dispatcher accepts.
  Object? _sampleValue(String type) {
    final trimmed = type.trim();
    if (trimmed == 'String') return 'sample';
    if (trimmed == 'int') return 1;
    if (trimmed == 'double' || trimmed == 'num') return 1.0;
    if (trimmed == 'bool') return true;
    if (trimmed == 'Map<String, Object?>') return <String, Object?>{};
    if (trimmed == 'List<String>') return <String>[];
    return null;
  }

  /// The Dart source of [expression], so it can be spliced into a raw [Code]
  /// body (an Expression's own toString is a debug form, not source).
  String _source(Expression expression) => expression
      .accept<StringSink>(
        DartEmitter(allocator: Allocator(), useNullSafetySyntax: true),
      )
      .toString();

  /// Emits a JSON value as a const literal expression.
  Expression _literalJson(Object? value) {
    if (value is Map) {
      return literalConstMap({
        for (final entry in value.entries) entry.key: _literalJson(entry.value),
      });
    }
    if (value is List) {
      return literalConstList([for (final item in value) _literalJson(item)]);
    }
    if (value is String) return literalString(value);
    if (value is bool) return literalBool(value);
    if (value is num) return literal(value);
    return literalNull;
  }

  Reference _mapOf(String key, Object value) => TypeReference(
    (t) => t
      ..symbol = 'Map'
      ..types.addAll([refer(key), _asReference(value)]),
  );

  Reference _asReference(Object value) =>
      value is Reference ? value : refer(value as String);

  Reference _listOf(String element) => TypeReference(
    (t) => t
      ..symbol = 'List'
      ..types.add(refer(element)),
  );

  Reference _setOf(String element) => TypeReference(
    (t) => t
      ..symbol = 'Set'
      ..types.add(refer(element)),
  );

  Reference _futureOf(Object value) => TypeReference(
    (t) => t
      ..symbol = 'Future'
      ..types.add(_asReference(value)),
  );

  /// The import URI of [path] as seen from [from] (both repo-relative).
  String _uriOf(String path, {required String from}) {
    final package = packageName;
    if (package != null && path.startsWith('lib/')) {
      return 'package:$package/${path.substring('lib/'.length)}';
    }
    return p.url.relative(path, from: p.url.dirname(from));
  }
}

/// The first element of [values], or null when it is empty.
T? _firstOrNull<T>(Iterable<T> values) {
  for (final value in values) {
    return value;
  }
  return null;
}

/// The kernel context reference every emitted signature carries.
Reference _zfaContext() => refer('ZfaContext', SpecUrls.zuraffaCore);

/// [type], made nullable unless it already is.
String _nullableType(String type) {
  final trimmed = type.trim();
  return trimmed.endsWith('?') ? trimmed : '$trimmed?';
}

/// The mutability values a method may declare.
const List<String> _mutabilities = ['readOnly', 'idempotent', 'mutating'];

/// The risk values a method may declare.
const List<String> _risks = ['low', 'medium', 'high'];

/// The transport names a declaration may select.
const List<String> _transportNames = ['embedded', 'bridge'];

/// Members the client seam already declares, so a method cannot shadow them.
const Set<String> _reserved = {'invoke', 'transport', 'capabilities'};

/// Names a typed extension cannot emit as a named parameter: the `ctx`
/// parameter it always adds, plus Dart's reserved words and built-in
/// identifiers.
const Set<String> _argumentReserved = {..._dartKeywords, 'ctx'};

/// Dart's reserved words and built-in identifiers.
const Set<String> _dartKeywords = {
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'base',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'Function',
  'get',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'library',
  'mixin',
  'new',
  'null',
  'of',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'sealed',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'sync',
  'this',
  'throw',
  'true',
  'try',
  'typedef',
  'var',
  'void',
  'when',
  'while',
  'with',
  'yield',
};

/// A valid Dart identifier: a letter, then letters, digits or `_`.
final RegExp _identifier = RegExp(r'^[A-Za-z][A-Za-z0-9_]*$');
