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

import '../../core/dart_reserved_words.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_context.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/plugin_system/plugin_lifecycle.dart';
import '../emitter_support.dart';

part 'browser_rpc_client_emitters.dart';
part 'browser_rpc_contract_emitters.dart';
part 'browser_rpc_catalog_emitters.dart';
part 'browser_rpc_runtime_emitters.dart';
part 'browser_rpc_contract_test_emitters.dart';
part 'browser_rpc_contract_test_suite_emitters.dart';
part 'browser_rpc_error_emitters.dart';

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
              'type': _jsonSchemaType(argument.type),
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

  /// `BrowserRpcCapabilityAvailability`.
  String get availabilityName => '${prefix}CapabilityAvailability';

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
  // dynamic/Null/void must not gain a '?': dynamic is already nullable and a
  // '?' on them is unnecessary (or invalid) under --fatal-infos.
  if (trimmed == 'dynamic' || trimmed == 'Null' || trimmed == 'void') {
    return trimmed;
  }
  return trimmed.endsWith('?') ? trimmed : '$trimmed?';
}

/// The JSON scalar Dart type to JSON Schema type map, for the nullable type
/// arrays [jsonSchemaType] emits (#2742).
const Map<String, String> _jsonScalars = {
  'String': 'string',
  'bool': 'boolean',
  'int': 'integer',
  'double': 'number',
  'num': 'number',
};

/// The JSON Schema `type` for [dartType]: a JSON type array
/// (`['<json>', 'null']`) when the Dart type is nullable, so a nullable
/// optional intent field is representable in the emitted schema (#2742);
/// otherwise the type verbatim, unchanged. Covers the JSON scalar Dart types
/// (the issue's fields); any other type keeps its current verbatim rendering.
Object? _jsonSchemaType(String dartType) {
  final trimmed = dartType.trim();
  final nullable =
      trimmed.length > 1 &&
      trimmed.endsWith('?') &&
      trimmed != 'dynamic?' &&
      trimmed != 'Null?' &&
      trimmed != 'void?';
  if (!nullable) return dartType;
  final json = _jsonScalars[trimmed.substring(0, trimmed.length - 1)];
  return json == null ? dartType : [json, 'null'];
}

/// The mutability values a method may declare.
const List<String> _mutabilities = ['readOnly', 'idempotent', 'mutating'];

/// The risk values a method may declare.
const List<String> _risks = ['low', 'medium', 'high'];

/// The transport names a declaration may select.
const List<String> _transportNames = ['embedded', 'bridge'];

/// Members the client seam already declares, plus Dart's reserved words and
/// built-in identifiers, so a method cannot shadow them.
const Set<String> _reserved = {
  'invoke',
  'transport',
  'capabilities',
  ...dartReservedWords,
};

/// Names a typed extension cannot emit as a named parameter: the `ctx`
/// parameter it always adds, plus Dart's reserved words and built-in
/// identifiers.
const Set<String> _argumentReserved = {...dartReservedWords, 'ctx', 'invoke'};

/// A valid Dart identifier: a letter, then letters, digits or `_`.
final RegExp _identifier = RegExp(r'^[A-Za-z][A-Za-z0-9_]*$');
