/// Pure `code_builder` AST emitter for standard and durable use cases.
library;

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart' as ast;
import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';

import '../../../proof/identity_determinism.dart';
import '../../../proof/proof_diagnostic.dart';
import '../shared/spec_library.dart';
import 'identity_expression_inspector.dart';
import 'usecase_emission_spec.dart';

/// Pure `code_builder` AST emitter for standard [ZfaUseCase] and durable
/// [ZfaDurableUseCase] subclasses, plus the `register<Task>DurableTask` registry
/// helper and `ZFA009` identity validation (zero `StringBuffer`).
///
/// The two entry points are deliberately separate:
///
///  * [validate] answers whether [spec] has a deterministic durable identity
///    without throwing, so a caller can report findings and continue;
///  * [emit] / [buildLibrary] refuse an invalid durable spec with
///    [UseCaseEmissionException], so a non-deterministic identity can never
///    reach a file on disk.
final class UseCaseAstEmitter {
  /// A PascalCase type identifier.
  static final RegExp _pascalIdentifierPattern = RegExp(
    r'^[A-Z][a-zA-Z0-9_]*$',
  );

  /// A lowerCamelCase member identifier.
  static final RegExp _camelIdentifierPattern = RegExp(
    r'^[a-z_$][a-zA-Z0-9_$]*$',
  );

  /// The synthetic location a spec-level finding is attributed to: the spec
  /// is not a file, but a [ProofDiagnostic] needs a path.
  static const String specLocation = '<usecase_spec>';

  final DartFormatter _formatter;

  /// Creates an emitter that formats output with [formatter].
  UseCaseAstEmitter({DartFormatter? formatter})
    : _formatter =
          formatter ??
          DartFormatter(languageVersion: DartFormatter.latestLanguageVersion);

  /// Validates [spec] and returns its `ZFA009` durable task identity findings
  /// without throwing.
  ///
  /// A standard (non-durable) use case has no durable identity, so it is
  /// always valid here. Structural problems are outside this seam: they raise
  /// [ArgumentError] from [emit] / [buildLibrary].
  List<ProofDiagnostic> validate(UseCaseEmissionSpec spec) {
    if (!spec.isDurable) return const <ProofDiagnostic>[];

    final diagnostics = <ProofDiagnostic>[];
    final customExpr = spec.identityExpression?.trim();
    final hasCustomExpr = customExpr != null && customExpr.isNotEmpty;
    final hasFields = spec.identityFields.isNotEmpty;

    if (!hasCustomExpr && !hasFields) {
      return <ProofDiagnostic>[
        _zfa009(
          'Durable task `${spec.resolvedTaskName}` is missing required durable '
              'identity fields or `identityExpression`.',
          "--> fix: provide non-empty `identityFields` (e.g., `['tenantId', "
              '`orderId`]`) or a deterministic `identityExpression` derived from '
              '`input`.',
        ),
      ];
    }

    if (hasFields) diagnostics.addAll(_validateIdentityFields(spec));
    if (hasCustomExpr) {
      diagnostics.addAll(
        _validateCustomIdentityExpression(
          taskName: spec.resolvedTaskName,
          expressionSource: customExpr,
        ),
      );
    }
    return List<ProofDiagnostic>.unmodifiable(diagnostics);
  }

  /// Emits formatted Dart source for [spec].
  ///
  /// Throws [UseCaseEmissionException] when [spec] is a durable use case with
  /// an invalid identity, and [ArgumentError] when it is structurally
  /// unusable (empty name, no phases, an `*Impl` dependency, ...).
  String emit(UseCaseEmissionSpec spec) {
    final library = buildLibrary(spec);
    final emitter = DartEmitter.scoped(
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    return _formatter.format('${library.accept(emitter)}');
  }

  /// Validates [spec] and constructs a pure `code_builder` [Library] AST.
  Library buildLibrary(UseCaseEmissionSpec spec) {
    _validateStructuralSpec(spec);

    final diagnostics = validate(spec);
    if (diagnostics.isNotEmpty) throw UseCaseEmissionException(diagnostics);

    // A durable file names only `durable.dart` + `zorphy_annotation` types:
    // `ZfaDurableUseCase`, `ZfaTask`, `ZfaTaskPhase`, `ZfaTaskRegistry` and
    // `ZorphyWireMode` all resolve without `runtime.dart`, so importing it
    // too would be an `unused_import` under `--fatal-infos`. A standard file
    // names `ZfaUseCase` and `ZfaContext`, which live in `runtime.dart`.
    final importUris = <String>{
      if (spec.isDurable) ...<String>[
        'package:zuraffa_core/durable.dart',
        SpecUrls.zorphyAnnotation,
      ] else
        'package:zuraffa_core/runtime.dart',
      ...spec.imports,
    };

    return Library(
      (b) => b
        ..comments.add('GENERATED CODE - DO NOT MODIFY BY HAND')
        ..directives.addAll(importUris.map(Directive.import))
        ..body.addAll(<Spec>[
          if (spec.isDurable) ...<Spec>[
            _buildDurableUseCaseClass(spec),
            _buildRegistryHelperFunction(spec),
          ] else
            _buildStandardUseCaseClass(spec),
        ]),
    );
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  void _validateStructuralSpec(UseCaseEmissionSpec spec) {
    final trimmedName = spec.name.trim();
    if (trimmedName.isEmpty ||
        !_pascalIdentifierPattern.hasMatch(trimmedName)) {
      throw ArgumentError.value(
        spec.name,
        'name',
        'UseCaseEmissionSpec.name "$trimmedName" must be a valid PascalCase identifier '
            '--> fix: pass a PascalCase name such as `FetchOrder` or '
            '`OrderCheckout`.',
      );
    }
    if (trimmedName.endsWith('Impl') ||
        spec.resolvedClassName.endsWith('Impl')) {
      throw ArgumentError.value(
        spec.name,
        'name',
        'UseCaseEmissionSpec.name "$trimmedName" must not use the forbidden `Impl` '
            'suffix --> fix: name the use case after its domain action (e.g. '
            '`FetchOrder`).',
      );
    }
    if (spec.inputType.trim().isEmpty) {
      throw ArgumentError.value(
        spec.inputType,
        'inputType',
        'UseCaseEmissionSpec.inputType must not be empty --> fix: specify a typed '
            'input model such as `FetchOrderInput`.',
      );
    }
    if (spec.outputType.trim().isEmpty) {
      throw ArgumentError.value(
        spec.outputType,
        'outputType',
        'UseCaseEmissionSpec.outputType must not be empty --> fix: specify a typed '
            'output model such as `OrderReceipt`.',
      );
    }

    final seenDepNames = <String>{};
    for (final dep in spec.dependencies) {
      final depType = dep.type.trim();
      final depName = dep.name.trim();
      if (depType.isEmpty) {
        throw ArgumentError.value(
          dep.type,
          'dependencies.type',
          'Dependency type must not be empty --> fix: specify an abstract '
              'repository or service interface type.',
        );
      }
      if (depType.endsWith('Impl') || _implTokenPattern.hasMatch(depType)) {
        throw ArgumentError.value(
          dep.type,
          'dependencies.type',
          'Dependency type "$depType" uses the forbidden `Impl` suffix '
              '--> fix: depend on an abstract repository or service interface '
              'instead of `*Impl`.',
        );
      }
      if (depName.isEmpty || !_camelIdentifierPattern.hasMatch(depName)) {
        throw ArgumentError.value(
          dep.name,
          'dependencies.name',
          'Dependency name "$depName" must be a valid lowerCamelCase '
              'identifier --> fix: pass a valid field identifier such as '
              '`orderRepository`.',
        );
      }
      if (!seenDepNames.add(depName)) {
        throw ArgumentError.value(
          dep.name,
          'dependencies',
          'Duplicate dependency parameter "$depName" --> fix: ensure '
              'dependency names are unique.',
        );
      }
    }

    if (!spec.isDurable) {
      final expr = spec.executeExpression?.trim() ?? '';
      if (expr.isEmpty) {
        throw ArgumentError.value(
          spec.executeExpression,
          'executeExpression',
          'Standard non-durable UseCaseEmissionSpec requires a non-empty '
              '`executeExpression` --> fix: provide `executeExpression` returning '
              '`Result<${spec.outputType}, AppFailure>`.',
        );
      }
      return;
    }

    if (spec.taskVersion < 1) {
      throw ArgumentError.value(
        spec.taskVersion,
        'taskVersion',
        'Durable taskVersion must be >= 1, got ${spec.taskVersion} --> fix: '
            'pass a positive integer `taskVersion` (default: 1).',
      );
    }
    if (spec.phases.isEmpty) {
      throw ArgumentError.value(
        spec.phases,
        'phases',
        'Durable UseCaseEmissionSpec "${spec.resolvedTaskName}" requires at least one '
            'phase --> fix: supply one or more `DurablePhaseSpec` entries in '
            '`phases`.',
      );
    }
    final seenPhases = <String>{};
    for (final phase in spec.phases) {
      if (phase.name.trim().isEmpty ||
          phase.inputType.trim().isEmpty ||
          phase.outputType.trim().isEmpty ||
          phase.executeExpression.trim().isEmpty) {
        throw ArgumentError.value(
          phase.name,
          'phases',
          'Each DurablePhaseSpec requires non-empty `name`, `inputType`, '
              '`outputType`, and `executeExpression` --> fix: populate all '
              'required phase fields.',
        );
      }
      if (!seenPhases.add(phase.name.trim())) {
        throw ArgumentError.value(
          phase.name,
          'phases',
          'Duplicate durable phase "${phase.name}" --> fix: give each phase a '
              'unique name.',
        );
      }
    }
  }

  /// An `*Impl` type token anywhere in a dependency type.
  static final RegExp _implTokenPattern = RegExp(
    r'\b[A-Za-z_][A-Za-z0-9_]*Impl\b',
  );

  List<ProofDiagnostic> _validateIdentityFields(UseCaseEmissionSpec spec) {
    final diagnostics = <ProofDiagnostic>[];
    final seenFields = <String>{};
    for (final rawField in spec.identityFields) {
      final field = rawField.trim();
      if (field.isEmpty || !_camelIdentifierPattern.hasMatch(field)) {
        diagnostics.add(
          _zfa009(
            'Durable task `${spec.resolvedTaskName}` has invalid identity field '
                '"$rawField".',
            '--> fix: supply valid non-empty property names from '
                '`${spec.inputType}` in `identityFields`.',
          ),
        );
      } else if (!seenFields.add(field)) {
        diagnostics.add(
          _zfa009(
            'Durable task `${spec.resolvedTaskName}` declares duplicate identity '
                'field "$field".',
            '--> fix: remove duplicate entries from `identityFields`.',
          ),
        );
      }
    }
    return diagnostics;
  }

  List<ProofDiagnostic> _validateCustomIdentityExpression({
    required String taskName,
    required String expressionSource,
  }) {
    // Parsed as a function body so both a bare map expression and a full
    // closure are syntactically valid in the same probe.
    final parsed = parseString(
      content:
          'Map<String, Object?> _zfaValidateIdentity(dynamic input) =>\n'
          '    $expressionSource;',
      throwIfDiagnostics: false,
    );
    if (parsed.errors.isNotEmpty) {
      return <ProofDiagnostic>[
        _zfa009(
          'Durable task `$taskName` has a syntactically invalid '
              '`identityExpression`: ${parsed.errors.first.message}.',
          '--> fix: supply a valid Dart `Map<String, Object?>` expression '
              'referencing `input`.',
        ),
      ];
    }

    final body = parsed.unit.declarations
        .whereType<ast.FunctionDeclaration>()
        .first
        .functionExpression
        .body;
    final inspector = IdentityExpressionAstInspector();
    body.accept(inspector);

    // Non-determinism is decided by the single shared ZFA009 detector, so the
    // emitter's `validate`, the proof-chain source seam and the boundary
    // auditor cannot drift. The wrapper's parameter is always `input`.
    inspector.nonDeterministicConstructs.addAll(
      scanIdentityDeterminism(
        body,
        intentParamNames: const <String>{'input'},
      ).map((finding) => finding.token),
    );

    if (inspector.returnsEmptyMap) {
      return <ProofDiagnostic>[
        _zfa009(
          'Durable task `$taskName` `extractIdentity` must return a non-empty '
              'identity map.',
          '--> fix: return a non-empty `Map<String, Object?>` containing '
              'deterministic identity fields from `input`.',
        ),
      ];
    }

    final diagnostics = <ProofDiagnostic>[];
    if (inspector.nonDeterministicConstructs.isNotEmpty) {
      final hits = inspector.nonDeterministicConstructs.join(', ');
      diagnostics.add(
        _zfa009(
          'Durable task `$taskName` `extractIdentity` must be deterministic '
              'across replays and restarts, but uses `$hits`.',
          '--> fix: derive `extractIdentity` strictly from immutable fields on '
              '`input` without `DateTime.now()`, `Random()`, `Uuid`, `Ulid`, '
              '`Stopwatch`, or `Object.hash*()`.',
        ),
      );
    }
    if (!inspector.referencesInput) {
      diagnostics.add(
        _zfa009(
          'Durable task `$taskName` `extractIdentity` does not reference '
              '`input` and would collapse distinct executions onto a static task '
              'identity.',
          '--> fix: reference one or more immutable fields on `input` inside '
              '`identityExpression`.',
        ),
      );
    }
    return diagnostics;
  }

  ProofDiagnostic _zfa009(String message, String fixHint) =>
      ProofDiagnostic.fromTrusted(
        code: 'ZFA009',
        severity: ProofSeverity.error,
        filePath: specLocation,
        line: 1,
        column: 1,
        message: message,
        fixHint: fixHint,
      );

  // ---------------------------------------------------------------------------
  // Standard ZfaUseCase
  // ---------------------------------------------------------------------------

  Class _buildStandardUseCaseClass(UseCaseEmissionSpec spec) {
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();

    // `ZfaUseCase` is an `abstract base class`: `base` forbids `implements`,
    // and `call` is the kernel's fixed template (cancellation checkpoint +
    // `Result` wrapping) that a subclass inherits, never overrides. A subclass
    // implements `execute` only, and signals failure by throwing a typed
    // `AppFailure`, which `call` converts into an `Err`.
    return Class(
      (c) => c
        ..modifier = ClassModifier.final$
        ..name = spec.resolvedClassName
        ..extend = TypeReference(
          (t) => t
            ..symbol = 'ZfaUseCase'
            ..types.addAll(<Reference>[refer(inputType), refer(outputType)]),
        )
        ..fields.addAll(_dependencyFields(spec.dependencies))
        ..constructors.add(
          Constructor(
            (ctor) => ctor
              ..constant = true
              ..initializers.add(const Code('super()'))
              ..optionalParameters.addAll(
                _dependencyParameters(spec.dependencies),
              ),
          ),
        )
        ..methods.add(_buildExecuteMethod(spec)),
    );
  }

  /// The `execute` override: the operation's body, as an expression.
  ///
  /// The emitter only decides how the expression is *returned*; the kernel's
  /// `call` owns cancellation and `Result` wrapping.
  Method _buildExecuteMethod(UseCaseEmissionSpec spec) {
    final expression = spec.executeExpression!.trim();
    return Method(
      (m) => m
        ..annotations.add(refer('override'))
        ..returns = TypeReference(
          (t) => t
            ..symbol = 'Future'
            ..types.add(refer(spec.outputType.trim())),
        )
        ..name = 'execute'
        ..modifier = MethodModifier.async
        ..requiredParameters.addAll(<Parameter>[
          Parameter(
            (p) => p
              ..type = refer(spec.inputType.trim())
              ..name = 'input',
          ),
          Parameter(
            (p) => p
              ..type = refer('ZfaContext')
              ..name = 'context',
          ),
        ])
        ..body = Block((b) => b.statements.add(Code('return $expression;'))),
    );
  }

  // ---------------------------------------------------------------------------
  // Durable ZfaDurableUseCase & registry helper
  // ---------------------------------------------------------------------------

  Class _buildDurableUseCaseClass(UseCaseEmissionSpec spec) {
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();

    return Class(
      (c) => c
        ..modifier = ClassModifier.final$
        ..name = spec.resolvedClassName
        ..extend = TypeReference(
          (t) => t
            ..symbol = 'ZfaDurableUseCase'
            ..types.addAll(<Reference>[refer(inputType), refer(outputType)]),
        )
        ..fields.addAll(_dependencyFields(spec.dependencies))
        ..constructors.add(
          Constructor(
            (ctor) => ctor
              ..constant = true
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..toSuper = true
                    ..name = 'runner',
                ),
              )
              ..optionalParameters.addAll(
                _dependencyParameters(spec.dependencies),
              ),
          ),
        )
        ..methods.add(_buildBuildTaskMethod(spec)),
    );
  }

  Method _buildBuildTaskMethod(UseCaseEmissionSpec spec) {
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();
    final taskTypeRef = TypeReference(
      (t) => t
        ..symbol = 'ZfaTask'
        ..types.addAll(<Reference>[refer(inputType), refer(outputType)]),
    );

    final taskInvocation = InvokeExpression.newOf(
      taskTypeRef,
      const <Expression>[],
      <String, Expression>{
        'name': literalString(spec.resolvedTaskName),
        'version': literalNum(spec.taskVersion),
        'input': refer('input'),
        'extractIdentity': _buildExtractIdentity(spec),
        'encodeInitialInput': _wrapClosure(
          paramName: 'value',
          expressionOrClosure:
              spec.encodeInitialInputExpression?.trim() ?? 'value.toWire()',
        ),
        'decodeFinalOutput': _wrapClosure(
          paramName: 'wire',
          expressionOrClosure:
              spec.decodeFinalOutputExpression?.trim() ??
              '$outputType.fromWire(wire, mode: ZorphyWireMode.strict)'
                  '.getOrThrow()',
        ),
        'phases': literalList(
          spec.phases.map(_buildTaskPhase).toList(growable: false),
          TypeReference(
            (t) => t
              ..symbol = 'ZfaTaskPhase'
              ..types.addAll(<Reference>[refer('Object?'), refer('Object?')]),
          ),
        ),
      },
    );

    return Method(
      (m) => m
        ..annotations.add(refer('override'))
        ..returns = taskTypeRef
        ..name = 'buildTask'
        ..lambda = true
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..type = refer(inputType)
              ..name = 'input',
          ),
        )
        ..body = taskInvocation.code,
    );
  }

  Expression _buildExtractIdentity(UseCaseEmissionSpec spec) {
    final customExpr = spec.identityExpression?.trim();
    if (customExpr != null && customExpr.isNotEmpty) {
      return _wrapClosure(paramName: 'input', expressionOrClosure: customExpr);
    }

    final sortedFields = <String>{
      for (final f in spec.identityFields) f.trim(),
    }.toList()..sort();
    final mapEntries = <Expression, Expression>{
      for (final field in sortedFields)
        literalString(field): refer('input').property(field),
    };

    return Method(
      (m) => m
        ..requiredParameters.add(Parameter((p) => p..name = 'input'))
        ..lambda = true
        ..body = literalMap(mapEntries, refer('String'), refer('Object?')).code,
    ).closure;
  }

  Expression _buildTaskPhase(DurablePhaseSpec phase) {
    final phaseInputType = phase.inputType.trim();
    final phaseOutputType = phase.outputType.trim();

    return InvokeExpression.newOf(
      TypeReference(
        (t) => t
          ..symbol = 'ZfaTaskPhase'
          ..types.addAll(<Reference>[
            refer(phaseInputType),
            refer(phaseOutputType),
          ]),
      ),
      const <Expression>[],
      <String, Expression>{
        'name': literalString(phase.name.trim()),
        'decodeInput': _wrapClosure(
          paramName: 'wire',
          expressionOrClosure:
              phase.decodeInputExpression?.trim() ??
              '$phaseInputType.fromWire(wire, mode: ZorphyWireMode.strict)'
                  '.getOrThrow()',
        ),
        'encodeInput': _wrapClosure(
          paramName: 'value',
          expressionOrClosure:
              phase.encodeInputExpression?.trim() ?? 'value.toWire()',
        ),
        'decodeOutput': _wrapClosure(
          paramName: 'wire',
          expressionOrClosure:
              phase.decodeOutputExpression?.trim() ??
              '$phaseOutputType.fromWire(wire, mode: ZorphyWireMode.strict)'
                  '.getOrThrow()',
        ),
        'encodeOutput': _wrapClosure(
          paramName: 'value',
          expressionOrClosure:
              phase.encodeOutputExpression?.trim() ?? 'value.toWire()',
        ),
        'execute': _wrapPhaseExecute(phase.executeExpression),
      },
    );
  }

  /// Emits a phase's `execute` callback over `(phaseInput, runtime)`.
  ///
  /// [executeExpression] is either a closure the caller wrote (it contains
  /// `=>`, so it is passed through verbatim, choosing its own parameter names)
  /// or the *body* of one, which is wrapped as an `async` lambda so the phase
  /// satisfies `Future<Result<O, AppFailure>> Function(I, ZfaPhaseRuntime)`.
  /// Emitting a body verbatim would hand a `Result` to a `Future` slot.
  Expression _wrapPhaseExecute(String executeExpression) {
    final trimmed = executeExpression.trim();
    if (trimmed.contains('=>')) {
      return CodeExpression(Code(trimmed));
    }
    return Method(
      (m) => m
        ..requiredParameters.addAll(<Parameter>[
          Parameter((p) => p..name = 'phaseInput'),
          Parameter((p) => p..name = 'runtime'),
        ])
        ..modifier = MethodModifier.async
        ..lambda = true
        ..body = Code(trimmed),
    ).closure;
  }

  Method _buildRegistryHelperFunction(UseCaseEmissionSpec spec) {
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();

    final registerCall = refer('registry')
        .property('register')
        .call(
          const <Expression>[],
          <String, Expression>{
            'taskName': literalString(spec.resolvedTaskName),
            'decodeInitialInput': _wrapClosure(
              paramName: 'wire',
              expressionOrClosure:
                  spec.decodeInitialInputExpression?.trim() ??
                  '$inputType.fromWire(wire, mode: ZorphyWireMode.strict)'
                      '.getOrThrow()',
            ),
            'buildTask': refer('useCase').property('buildTask'),
          },
          <Reference>[refer(inputType), refer(outputType)],
        );

    return Method(
      (m) => m
        ..returns = refer('void')
        ..name = spec.resolvedRegistryHelperName
        ..requiredParameters.addAll(<Parameter>[
          Parameter(
            (p) => p
              ..type = refer('ZfaTaskRegistry')
              ..name = 'registry',
          ),
          Parameter(
            (p) => p
              ..type = refer(spec.resolvedClassName)
              ..name = 'useCase',
          ),
        ])
        ..body = Block((b) => b.statements.add(registerCall.statement)),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared builders
  // ---------------------------------------------------------------------------

  List<Field> _dependencyFields(List<UseCaseDependencySpec> dependencies) =>
      dependencies
          .map(
            (dep) => Field(
              (f) => f
                ..modifier = FieldModifier.final$
                ..type = refer(dep.type.trim())
                ..name = dep.name.trim(),
            ),
          )
          .toList(growable: false);

  List<Parameter> _dependencyParameters(
    List<UseCaseDependencySpec> dependencies,
  ) => dependencies
      .map(
        (dep) => Parameter(
          (p) => p
            ..toThis = true
            ..name = dep.name.trim()
            ..named = true
            ..required = true,
        ),
      )
      .toList(growable: false);

  /// Emits [expressionOrClosure] as a closure over [paramName].
  ///
  /// A string that already contains `=>` is a closure the caller wrote and is
  /// passed through verbatim; anything else is the *body* and is wrapped.
  /// This is what keeps `(input) => {…}` from becoming
  /// `(input) => (input) => {…}`.
  Expression _wrapClosure({
    required String paramName,
    required String expressionOrClosure,
  }) {
    if (expressionOrClosure.contains('=>')) {
      return CodeExpression(Code(expressionOrClosure));
    }
    return Method(
      (m) => m
        ..requiredParameters.add(Parameter((p) => p..name = paramName))
        ..lambda = true
        ..body = Code(expressionOrClosure),
    ).closure;
  }
}
