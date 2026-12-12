/// The `agent_tools` plugin: emits the `@ZorphyIntent` command class, the
/// ephemeral `(Intent, ZfaContext)` use case, the paired test scaffold and the
/// neutral tool-pack descriptor for every tool an agent can mount.
///
/// The issue this plugin answers (`arrrrny/zuraffa_codegen#532`) is the gap
/// behind `arrrrny/zuraffa_browser_core#20`: `@ZorphyIntent` commands existed
/// only as `VpcIntent` descriptors consumed by the controller/presenter
/// forwarders, and nothing emitted the command classes as source or composed a
/// tool pack an agent host could mount. The emitted pack is deliberately
/// NEUTRAL: it names each tool, decodes the LLM's JSON arguments through the
/// intent's generated `fromWire` (the validation the issue asks for), and hands
/// execution to a `ZfaAgentToolExecutor` seam the host implements with its own
/// `ZfaContext`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../../core/builder/patterns/common_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_context.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/plugin_system/plugin_lifecycle.dart';
import '../emitter_support.dart';

/// One agent tool: the command an LLM dispatches and the use case that runs it.
class AgentToolSpec {
  /// The wire name the agent calls, e.g. `'browser_open'`.
  final String name;

  /// The one-line description the pack advertises to the model.
  final String description;

  /// The arguments the tool accepts, as the intent's fields.
  final List<PatternField> arguments;

  /// The success output type the use case produces.
  final String outputType;

  /// Whether replaying this command is side-effect-safe.
  final bool replaySafe;

  /// Creates an agent-tool spec.
  const AgentToolSpec({
    required this.name,
    required this.description,
    this.arguments = const [],
    this.outputType = 'Object?',
    this.replaySafe = false,
  });

  /// The command class name: the tool name in PascalCase plus `Intent`.
  String get intentName => '${_pascal(name)}Intent';

  /// The use-case class name: the tool name in PascalCase plus one `UseCase`.
  ///
  /// Resolved through [useCaseClassName] so the framework's suffix rule stays
  /// in one place: a tool named `browser_open_use_case` keeps its single
  /// suffix instead of growing a second one.
  String get useCaseName => useCaseClassName(_pascal(name));

  /// The intent library path, e.g. `lib/src/domain/intents/browser_open_intent.dart`.
  String get intentPath =>
      'lib/src/domain/intents/${snakeCase(intentName)}.dart';

  /// The use-case library path, e.g.
  /// `lib/src/domain/usecases/browser_open_use_case.dart`.
  String get useCasePath =>
      'lib/src/domain/usecases/${snakeCase(useCaseName)}.dart';

  /// Every reason this spec cannot be emitted, in the order checked.
  List<String> get problems => [
    if (!_identifier.hasMatch(name))
      '"$name" is not a valid tool name (expected a letter followed by '
          'letters, digits or "_")',
    if (description.trim().isEmpty) '"$name" declares no description',
    for (final argument in arguments)
      if (!_identifier.hasMatch(argument.name))
        '"$name" declares argument "${argument.name}", which is not a valid '
            'identifier',
    for (final argument in arguments)
      if (argument.type.trim().isEmpty)
        '"$name" declares argument "${argument.name}" with no type',
  ];
}

/// One neutral agent tool pack.
class AgentToolPackSpec {
  /// The pack class name, e.g. `'ZuraffaBrowserToolPack'`.
  final String name;

  /// The agent id the pack advertises, e.g. `'zuraffa_browser'`.
  final String agent;

  /// The one-line description of the pack.
  final String description;

  /// The tools the pack composes.
  final List<AgentToolSpec> tools;

  /// Creates a pack spec.
  const AgentToolPackSpec({
    required this.name,
    required this.agent,
    required this.description,
    this.tools = const [],
  });

  /// The pack library path, e.g.
  /// `lib/src/domain/agent_tools/zuraffa_browser_tool_pack.dart`.
  String get path => 'lib/src/domain/agent_tools/${snakeCase(name)}.dart';

  /// Every reason this pack cannot be emitted, in the order checked.
  List<String> get problems {
    final seen = <String>{};
    return [
      if (!_identifier.hasMatch(name)) 'pack "$name" is not a valid class name',
      if (!_identifier.hasMatch(agent))
        'pack "$name" declares agent id "$agent", which is not a valid '
            'identifier',
      if (description.trim().isEmpty) 'pack "$name" declares no description',
      if (tools.isEmpty) 'pack "$name" declares no tools',
      for (final tool in tools) ...tool.problems,
      for (final tool in tools)
        if (!seen.add(tool.name))
          'pack "$name" declares tool "${tool.name}" more than once',
    ];
  }
}

/// Emits intent commands, use cases, test scaffolds and pack descriptors.
class AgentToolsPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [packs].
  AgentToolsPlugin({required this.packs});

  /// The packs to emit.
  final List<AgentToolPackSpec> packs;

  @override
  String get id => 'agent_tools';

  @override
  String get name => 'Agent Tools Plugin';

  @override
  Set<Capability> get provides => {Capability.agentTools};

  @override
  Future<ValidationResult> validate(PluginContext context) async {
    final reasons = [for (final pack in packs) ...pack.problems];
    if (reasons.isEmpty) return ValidationResult.success();
    return ValidationResult.failure(
      reasons,
      '${reasons.length} agent-tool pack problem(s)',
    );
  }

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    // Fail closed even when a caller skipped `validate`: a plugin that planned
    // nothing would look like a successful no-op.
    final reasons = [for (final pack in packs) ...pack.problems];
    if (reasons.isNotEmpty) {
      throw ZfaMisuseError(
        reasons.join('; '),
        fixHint:
            'give every tool a unique identifier name and a description, and '
            'every pack at least one tool',
      );
    }

    final packageName = GenerationContext.packageNameOf(context.pubspec);
    final emitter = _AgentToolEmitter(packageName: packageName);
    return GenerationPlan(
      operations: [
        if (packs.isNotEmpty)
          generatedFile(path: emitter.seamPath, spec: emitter.seamLibrary()),
        for (final pack in packs) ...[
          for (final tool in pack.tools) ...[
            generatedFile(
              path: tool.intentPath,
              spec: emitter.intentLibrary(tool),
            ),
            generatedFile(
              path: tool.useCasePath,
              spec: emitter.useCaseLibrary(pack, tool),
            ),
            generatedFile(
              path: emitter.useCaseTestPath(tool),
              spec: emitter.useCaseTestLibrary(pack, tool),
            ),
          ],
          generatedFile(path: pack.path, spec: emitter.packLibrary(pack)),
          generatedFile(
            path: emitter.packTestPath(pack),
            spec: emitter.packTestLibrary(pack),
          ),
        ],
      ],
    );
  }
}

/// The package a test scaffold imports when the consumer package is known.
///
/// Without it (a bare plugin test) the scaffold imports its siblings
/// relatively, which needs no pubspec and is always valid from the test's own
/// location.
typedef _PackageName = String?;

/// Emits the libraries and test scaffolds an agent-tool pack is made of.
class _AgentToolEmitter {
  const _AgentToolEmitter({required this.packageName});

  final _PackageName packageName;

  /// The pack-independent seam library every pack and use case shares.
  ///
  /// It is emitted once per plan: a package with two packs would otherwise
  /// declare `ZfaAgentToolExecutor` twice, and the two declarations are
  /// different types that cannot be passed to each other's use cases.
  String get seamPath => 'lib/src/domain/agent_tools/zfa_agent_tool.dart';

  /// The executor seam and the tool descriptor, shared by every pack.
  Library seamLibrary() {
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(SpecUrls.zorphyAnnotation))
        ..body.addAll([
          Class(
            (c) => c
              ..name = 'ZfaAgentToolExecutor'
              ..abstract = true
              ..modifier = ClassModifier.interface
              ..types.add(refer('O'))
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'execute'
                    ..returns = refer('Future<O>')
                    ..requiredParameters.addAll([
                      Parameter(
                        (p) => p
                          ..name = 'tool'
                          ..type = refer('String'),
                      ),
                      Parameter(
                        (p) => p
                          ..name = 'arguments'
                          ..type = refer('Map<String, Object?>'),
                      ),
                      Parameter(
                        (p) => p
                          ..name = 'ctx'
                          ..type = _zfaContext(),
                      ),
                    ]),
                ),
              ),
          ),
          Class(
            (c) => c
              ..name = 'ZfaAgentToolDescriptor'
              ..modifier = ClassModifier.final$
              ..fields.addAll([
                finalField(name: 'name', type: refer('String')),
                finalField(name: 'description', type: refer('String')),
                finalField(
                  name: 'decode',
                  type: refer(
                    'ZorphyIntentBase Function(Map<String, Object?>)',
                  ),
                ),
              ])
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..constant = true
                    ..optionalParameters.addAll([
                      for (final field in const [
                        'name',
                        'description',
                        'decode',
                      ])
                        Parameter(
                          (p) => p
                            ..name = field
                            ..named = true
                            ..required = true
                            ..toThis = true,
                        ),
                    ]),
                ),
              ),
          ),
        ]),
    );
  }

  /// The ephemeral use case that validates [tool]'s arguments and executes it.
  Library useCaseLibrary(AgentToolPackSpec pack, AgentToolSpec tool) {
    final intentUri = _uriOf(tool.intentPath, from: tool.useCasePath);
    final seamUri = _uriOf(seamPath, from: tool.useCasePath);
    final intentRef = refer(tool.intentName, intentUri);
    final executorRef = TypeReference(
      (t) => t
        ..symbol = 'ZfaAgentToolExecutor'
        ..url = seamUri
        ..types.add(refer(tool.outputType)),
    );
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(seamUri))
        ..directives.add(Directive.import(intentUri))
        ..body.add(
          Class(
            (c) => c
              ..name = tool.useCaseName
              ..modifier = ClassModifier.final$
              ..extend = TypeReference(
                (t) => t
                  ..symbol = 'ZfaUseCase'
                  ..url = SpecUrls.zuraffaCore
                  ..types.addAll([intentRef, refer(tool.outputType)]),
              )
              ..fields.add(finalField(name: '_executor', type: executorRef))
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..requiredParameters.add(
                      Parameter(
                        (p) => p
                          ..name = '_executor'
                          ..toThis = true,
                      ),
                    ),
                ),
              )
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'execute'
                    ..annotations.add(refer('override'))
                    ..returns = refer('Future<${tool.outputType}>')
                    ..requiredParameters.addAll([
                      Parameter(
                        (p) => p
                          ..name = 'intent'
                          ..type = intentRef,
                      ),
                      Parameter(
                        (p) => p
                          ..name = 'ctx'
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..body = Code(
                      "return _executor.execute('${tool.name}', "
                      'intent.toWire(), ctx);',
                    ),
                ),
              ),
          ),
        ),
    );
  }

  /// The `@ZorphyIntent` command library for [tool].
  Library intentLibrary(AgentToolSpec tool) {
    final stem = p.basenameWithoutExtension(tool.intentPath);
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zorphyAnnotation))
        ..directives.add(Directive.part('$stem.zorphy.dart'))
        ..body.add(
          Class(
            (c) => c
              ..name = '\$${tool.intentName}'
              ..abstract = true
              ..annotations.add(
                refer(
                  'ZorphyIntent',
                  SpecUrls.zorphyAnnotation,
                ).call(const [], {'replaySafe': literalBool(tool.replaySafe)}),
              )
              ..methods.addAll([
                for (final field in tool.arguments)
                  Method(
                    (m) => m
                      ..name = field.name
                      ..type = MethodType.getter
                      ..returns = refer(field.type),
                  ),
              ]),
          ),
        ),
    );
  }

  /// The neutral pack descriptor: the tool descriptors and the pack itself.
  /// The executor seam lives in [seamLibrary], emitted once per plan.
  Library packLibrary(AgentToolPackSpec pack) {
    final intentUris = <String, String>{
      for (final tool in pack.tools)
        tool.intentName: _uriOf(tool.intentPath, from: pack.path),
    };
    final seamUri = _uriOf(seamPath, from: pack.path);
    return Library(
      (b) => b
        ..directives.add(Directive.import(seamUri))
        ..directives.addAll([
          for (final uri in intentUris.values.toSet()) Directive.import(uri),
        ])
        ..body.add(
          Class(
            (c) => c
              ..name = pack.name
              ..abstract = true
              ..modifier = ClassModifier.final$
              ..fields.addAll([
                Field(
                  (f) => f
                    ..name = 'name'
                    ..static = true
                    ..modifier = FieldModifier.constant
                    ..type = refer('String')
                    ..assignment = literalString(pack.agent).code,
                ),
                Field(
                  (f) => f
                    ..name = 'description'
                    ..static = true
                    ..modifier = FieldModifier.constant
                    ..type = refer('String')
                    ..assignment = literalString(pack.description).code,
                ),
                Field(
                  (f) => f
                    ..name = 'tools'
                    ..static = true
                    ..modifier = FieldModifier.final$
                    ..type = TypeReference(
                      (t) => t
                        ..symbol = 'List'
                        ..types.add(refer('ZfaAgentToolDescriptor')),
                    )
                    ..assignment = literalList([
                      for (final tool in pack.tools)
                        refer('ZfaAgentToolDescriptor').call([], {
                          'name': literalString(tool.name),
                          'description': literalString(tool.description),
                          'decode': Method(
                            (m) => m
                              ..lambda = true
                              ..requiredParameters.add(
                                Parameter(
                                  (p) => p
                                    ..name = 'arguments'
                                    ..type = refer('Map<String, Object?>'),
                                ),
                              )
                              ..body = Code(
                                '${tool.intentName}.fromWire(arguments)'
                                '.getOrThrow()',
                              ),
                          ).closure,
                        }),
                    ]).code,
                ),
              ]),
          ),
        ),
    );
  }

  /// The test path paired with [tool]'s use case.
  String useCaseTestPath(AgentToolSpec tool) => _testPathFor(tool.useCasePath);

  /// The test path paired with [pack]'s descriptor library.
  String packTestPath(AgentToolPackSpec pack) => _testPathFor(pack.path);

  /// The paired scaffold for [tool]'s use case.
  Library useCaseTestLibrary(AgentToolPackSpec pack, AgentToolSpec tool) {
    final testPath = useCaseTestPath(tool);
    final useCaseUri = _uriOf(tool.useCasePath, from: testPath);
    final intentUri = _uriOf(tool.intentPath, from: testPath);
    final seamUri = _uriOf(seamPath, from: testPath);
    return Library(
      (b) => b
        ..directives.add(Directive.import('package:test/test.dart'))
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(seamUri))
        ..directives.add(Directive.import(intentUri))
        ..directives.add(Directive.import(useCaseUri))
        ..body.addAll([
          Class(
            (c) => c
              ..name = '_FakeExecutor'
              ..modifier = ClassModifier.final$
              ..implements.add(
                TypeReference(
                  (t) => t
                    ..symbol = 'ZfaAgentToolExecutor'
                    ..url = seamUri
                    ..types.add(refer(tool.outputType)),
                ),
              )
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'execute'
                    ..annotations.add(refer('override'))
                    ..returns = refer('Future<${tool.outputType}>')
                    ..requiredParameters.addAll([
                      Parameter(
                        (p) => p
                          ..name = 'tool'
                          ..type = refer('String'),
                      ),
                      Parameter(
                        (p) => p
                          ..name = 'arguments'
                          ..type = refer('Map<String, Object?>'),
                      ),
                      Parameter(
                        (p) => p
                          ..name = 'ctx'
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..body = const Code('throw UnimplementedError();'),
                ),
              ),
          ),
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..body = Block(
                (block) => block.statements.add(
                  refer('group').call([
                    literalString(tool.useCaseName),
                    Method(
                      (group) => group
                        ..body = Block(
                          (inner) => inner.statements.addAll([
                            refer('test').call([
                              literalString(
                                'extends the ZfaUseCase archetype over its '
                                'intent and output',
                              ),
                              Method(
                                (row) => row
                                  ..body = Block(
                                    (body) => body.statements.addAll([
                                      declareFinal(
                                            'proof',
                                            type: TypeReference(
                                              (t) => t
                                                ..symbol = 'List'
                                                ..types.add(
                                                  TypeReference(
                                                    (u) => u
                                                      ..symbol = 'ZfaUseCase'
                                                      ..url =
                                                          SpecUrls.zuraffaCore
                                                      ..types.addAll([
                                                        refer(tool.intentName),
                                                        refer(tool.outputType),
                                                      ]),
                                                  ),
                                                ),
                                            ),
                                          )
                                          .assign(
                                            literalList([
                                              refer(tool.useCaseName).call([
                                                refer('_FakeExecutor').call([]),
                                              ]),
                                            ]),
                                          )
                                          .statement,
                                      refer('expect').call([
                                        refer('proof'),
                                        refer('isNotEmpty'),
                                      ]).statement,
                                    ]),
                                  ),
                              ).closure,
                            ]).statement,
                            refer('test')
                                .call(
                                  [
                                    literalString(
                                      'executes the ${tool.name} tool through the '
                                      'executor',
                                    ),
                                    Method(
                                      (row) => row
                                        ..body = Block(
                                          (body) => body.statements.add(
                                            Code(
                                              '// TODO: construct '
                                              '${tool.useCaseName} with a fake '
                                              'ZfaAgentToolExecutor, call it with a\n'
                                              '// ${tool.intentName} and a '
                                              'ZfaContext, and assert the tool name\n'
                                              '// and arguments it forwards.\n',
                                            ),
                                          ),
                                        ),
                                    ).closure,
                                  ],
                                  {
                                    'skip': literalString(
                                      'scaffold: wire the generated use-case body',
                                    ),
                                  },
                                )
                                .statement,
                          ]),
                        ),
                    ).closure,
                  ]).statement,
                ),
              ),
          ),
        ]),
    );
  }

  /// The paired scaffold for [pack]'s descriptor library.
  Library packTestLibrary(AgentToolPackSpec pack) {
    final testPath = packTestPath(pack);
    final packUri = _uriOf(pack.path, from: testPath);
    return Library(
      (b) => b
        ..directives.add(Directive.import('package:test/test.dart'))
        ..directives.addAll([
          for (final tool in pack.tools)
            if (tool.arguments.every((argument) => _isNullable(argument.type)))
              Directive.import(_uriOf(tool.intentPath, from: testPath)),
        ])
        ..directives.add(Directive.import(packUri))
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..body = Block(
                (block) => block.statements.add(
                  refer('group').call([
                    literalString(pack.name),
                    Method(
                      (group) => group
                        ..body = Block(
                          (inner) => inner.statements.addAll([
                            refer('test').call([
                              literalString('declares one descriptor per tool'),
                              Method(
                                (row) => row
                                  ..body = Block(
                                    (body) => body.statements.add(
                                      refer('expect').call([
                                        refer(pack.name)
                                            .property('tools')
                                            .property('map')
                                            .call([
                                              Method(
                                                (map) => map
                                                  ..lambda = true
                                                  ..requiredParameters.add(
                                                    Parameter(
                                                      (p) => p..name = 'tool',
                                                    ),
                                                  )
                                                  ..body = const Code(
                                                    'tool.name',
                                                  ),
                                              ).closure,
                                            ]),
                                        literalList([
                                          for (final tool in pack.tools)
                                            literalString(tool.name),
                                        ]),
                                      ]).statement,
                                    ),
                                  ),
                              ).closure,
                            ]).statement,
                            for (final tool in pack.tools)
                              refer('test').call([
                                literalString(
                                  'decodes the ${tool.name} wire arguments',
                                ),
                                Method(
                                  (row) => row
                                    ..body = Block(
                                      (body) => body.statements.addAll([
                                        declareFinal('tool')
                                            .assign(
                                              refer(pack.name)
                                                  .property('tools')
                                                  .property('firstWhere')
                                                  .call([
                                                    Method(
                                                      (find) => find
                                                        ..lambda = true
                                                        ..requiredParameters.add(
                                                          Parameter(
                                                            (p) => p
                                                              ..name =
                                                                  'descriptor',
                                                          ),
                                                        )
                                                        ..body = Code(
                                                          'descriptor.name == '
                                                          "'${tool.name}'",
                                                        ),
                                                    ).closure,
                                                  ]),
                                            )
                                            .statement,
                                        // The empty wire map is the one input
                                        // every tool can be fed without
                                        // inventing a sample of each field
                                        // type: `fromWire` rejects it when a
                                        // declared argument is required and
                                        // non-nullable, and decodes it when
                                        // every argument is nullable.
                                        if (tool.arguments.every(
                                          (argument) =>
                                              _isNullable(argument.type),
                                        ))
                                          refer('expect').call([
                                            refer('tool')
                                                .property('decode')
                                                .call([literalMap(const {})]),
                                            refer('isA').call(
                                              const [],
                                              const {},
                                              [refer(tool.intentName)],
                                            ),
                                          ]).statement
                                        else
                                          refer('expect').call([
                                            Method(
                                              (throws) => throws
                                                ..lambda = true
                                                ..body = Code(
                                                  'tool.decode(const {})',
                                                ),
                                            ).closure,
                                            refer('throwsStateError'),
                                          ]).statement,
                                      ]),
                                    ),
                                ).closure,
                              ]).statement,
                          ]),
                        ),
                    ).closure,
                  ]).statement,
                ),
              ),
          ),
        ),
    );
  }

  /// The import URI of [path] as seen from [from] (both repo-relative).
  String _uriOf(String path, {required String from}) {
    final package = packageName;
    if (package != null && path.startsWith('lib/')) {
      return 'package:$package/${path.substring('lib/'.length)}';
    }
    return p.url.relative(path, from: p.url.dirname(from));
  }

  /// The paired test path for [source], following AGENTS.md rule 11.
  String _testPathFor(String source) {
    var relative = source;
    for (final prefix in const ['lib/src/', 'lib/']) {
      if (relative.startsWith(prefix)) {
        relative = relative.substring(prefix.length);
        break;
      }
    }
    final stem = relative.endsWith('.dart')
        ? relative.substring(0, relative.length - '.dart'.length)
        : relative;
    return 'test/${stem}_test.dart';
  }
}

/// The kernel context reference every emitted signature carries.
Reference _zfaContext() => refer('ZfaContext', SpecUrls.zuraffaCore);

/// A valid Dart identifier: a letter, then letters, digits or `_`.
final RegExp _identifier = RegExp(r'^[A-Za-z][A-Za-z0-9_]*$');

/// Whether a declared field type admits `null`, so a missing wire key is not
/// a decode failure.
bool _isNullable(String type) {
  final trimmed = type.trim();
  return trimmed.endsWith('?') || trimmed == 'dynamic';
}

/// `browser_open` → `BrowserOpen`; an already-PascalCase name is preserved.
String _pascal(String value) {
  final parts = value
      .split(RegExp(r'[_\-\s]+'))
      .where((part) => part.isNotEmpty);
  return [for (final part in parts) part[0].toUpperCase() + part.substring(1)]
      .join();
}
