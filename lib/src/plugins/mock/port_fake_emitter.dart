/// Emits the scripted port fake.
///
/// A capability port is an interface, not a data entity: its methods answer
/// `Future<Result<…, AppFailure>>`, so a fake has to replay a cassette of typed
/// outcomes instead of delegating to a store. The emitted fake implements the
/// port exactly, records every call, and routes each outcome through the
/// kernel's `MockScenarioPolicy`; the driver (cassette, call log, scenario
/// driver) is emitted once per run by `MockScriptEmitter`, so the output is
/// self-contained.
///
/// Emission is 100% `package:code_builder` (AGENTS.md rule 2) and a pure
/// function of the [PortSpec]: declaration order in, byte-identical text out
/// (AGENTS.md rule 3).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

import 'port_spec.dart';

/// Emits `Fake<Port>` for one [PortSpec].
final class FakePortEmitter {
  /// Creates an emitter for [port].
  const FakePortEmitter({required this.port});

  /// The port the fake implements.
  final PortSpec port;

  /// Where the fake lands: a testing artifact, never a data source.
  String get fakePath => 'lib/src/testing/fakes/fake_${port.snakeName}.dart';

  /// Type name -> import URI the signatures need.
  Map<String, String> get _typeImports => port.imports;

  Reference _reference(String source) =>
      UseCasePatterns.typeReference(source, _typeImports);

  /// Renders a reference as source text.
  ///
  /// The rendered text is embedded in a `Code` body, so its imports are added
  /// as explicit directives from [PortSpec.imports] instead of being allocated
  /// by the library emitter.
  String _render(Reference reference) =>
      reference.accept(DartEmitter(useNullSafetySyntax: true)).toString();

  /// The `Result<…>` type inside [reference], when it is one (or a
  /// `Future`/`Stream` of one) **and its error channel is `AppFailure`**.
  ///
  /// The cassette carries an `AppFailure` (`MockThrow.failure`), so a `Result`
  /// with any other error type cannot be scripted: emitting
  /// `Result<T, E>.err(AppFailure)` would not assign when `E` is not a
  /// supertype of `AppFailure` (`argument_type_not_assignable`). Such a member
  /// is left unscripted instead of emitting code that cannot compile.
  Reference? _resultOf(Reference reference) {
    if (reference is! TypeReference) return null;
    if (reference.symbol == 'Result') {
      if (reference.types.length != 2) return null;
      final error = reference.types[1];
      return error is TypeReference && error.symbol == 'AppFailure'
          ? reference
          : null;
    }
    if (reference.symbol == 'Future' || reference.symbol == 'Stream') {
      return reference.types.length == 1
          ? _resultOf(reference.types.single)
          : null;
    }
    return null;
  }

  bool _isFuture(Reference reference) =>
      reference is TypeReference && reference.symbol == 'Future';

  bool _isStream(Reference reference) =>
      reference is TypeReference && reference.symbol == 'Stream';

  /// Whether [source] is exactly a `ZfaContext` (or `ZfaContext?`) at the top
  /// level — not a wrapper around it.
  ///
  /// `List<ZfaContext>` / `void Function(ZfaContext)` contain a `ZfaContext`
  /// but are not one; treating them as the abort context emits a nonexistent
  /// `x.abortFailure` (`undefined_getter`). Only a top-level `ZfaContext`
  /// parameter may carry the abort guard.
  bool _isZfaContextType(String source) {
    try {
      final reference = UseCasePatterns.typeReference(
        source,
        const <String, String>{},
      );
      return reference is TypeReference && reference.symbol == 'ZfaContext';
    } on ZfaMisuseError {
      return false;
    }
  }

  Reference _portReference() => refer(port.name);

  /// Whether [member] gets a cassette-backed method.
  bool _isScripted(PortMemberSpec member) {
    final result = _resultOf(_reference(member.returnType ?? 'void'));
    return result != null && !_resultNamesOwnTypeParameter(member, result);
  }

  /// Whether [result] names one of [member]'s own type parameters.
  ///
  /// The cassette field is class-level, so a `Result` scoped to the method
  /// (`Future<Result<T, AppFailure>> find<T>()`) cannot be expressed there:
  /// the field would name a `T` that is not in scope. Such a member is left
  /// unscripted instead of emitting code that cannot compile.
  bool _resultNamesOwnTypeParameter(PortMemberSpec member, Reference result) {
    if (member.typeParameters.isEmpty) return false;
    final own = {for (final parameter in member.typeParameters) parameter.name};
    Set<String> named;
    try {
      named = UseCasePatterns.namedTypesIn(_render(result));
    } on ZfaMisuseError {
      return false;
    }
    return named.any(own.contains);
  }

  /// Members the emitter had to leave unscripted, with the reason.
  ///
  /// The make plan surfaces these; the emitted method also throws them.
  Iterable<String> get diagnostics sync* {
    for (final member in port.methods) {
      final result = _resultOf(_reference(member.returnType ?? 'void'));
      if (result == null) continue;
      if (_resultNamesOwnTypeParameter(member, result)) {
        yield '${port.fakeName}.${member.name}: not scripted — its Result type '
            'names the method type parameter '
            '${member.typeParameters.map((parameter) => parameter.name).join(', ')}';
      }
    }
  }

  /// The emitted `Fake<Port>` library.
  Library fakeLibrary() {
    final fields = <Field>[];
    final methods = <Method>[];
    final optionalParameters = <Parameter>[];
    final initializers = <Code>[];

    // Collision-aware names for the members the emitter invents, so a port that
    // itself declares `calls`/`policy` cannot shadow or duplicate them
    // (issue #2151).
    final memberNames = {for (final member in port.members) member.name};
    final allParamNames = <String>{
      for (final member in port.methods)
        for (final parameter in member.parameters) parameter.name,
    };
    final logField = memberNames.contains('calls') ? '_calls' : 'calls';
    final logReceiver =
        (memberNames.contains('calls') || allParamNames.contains('calls'))
        ? 'this.$logField'
        : logField;
    final policyParam = port.getters.any((getter) => getter.name == 'policy')
        ? 'scenarioPolicy'
        : 'policy';

    // Only scripted members reference the driver, the per-script cassettes and
    // the call log. A port with none of them would emit unused fields/parameters
    // (`unused_field`/`unused_parameter` under --fatal-infos), so they are
    // omitted entirely (issue #2151).
    final scripted = <PortMemberSpec>[];
    for (final member in port.methods) {
      final result = _resultOf(_reference(member.returnType ?? 'void'));
      if (result != null && !_resultNamesOwnTypeParameter(member, result)) {
        scripted.add(member);
      }
    }

    for (final getter in port.getters) {
      final mutable = port.hasSetterFor(getter);
      fields.add(
        Field((f) {
          f.name = getter.name;
          if (getter.returnType != null) {
            f.type = _reference(getter.returnType!);
          }
          if (!mutable) f.modifier = FieldModifier.final$;
          // A field implementing a port getter overrides the interface member
          // and needs @override under annotate_overrides (issue #2151).
          f.annotations.add(refer('override'));
        }),
      );
      optionalParameters.add(
        Parameter(
          (p) => p
            ..name = getter.name
            ..named = true
            ..required = true
            ..toThis = true,
        ),
      );
    }

    if (scripted.isNotEmpty) {
      fields.add(
        Field(
          (f) => f
            ..name = logField
            ..modifier = FieldModifier.final$
            ..type = refer('MockCallLog')
            ..assignment = Code('MockCallLog()'),
        ),
      );
      fields.add(
        Field(
          (f) => f
            ..name = '_driver'
            ..modifier = FieldModifier.final$
            ..type = refer('MockScenarioDriver'),
        ),
      );
    }

    for (final member in port.methods) {
      final returnType = _reference(member.returnType ?? 'void');
      final result = _resultOf(returnType);
      if (result == null || _resultNamesOwnTypeParameter(member, result)) {
        methods.add(_unscriptedMethod(member, returnType));
        continue;
      }
      final scriptType = TypeReference(
        (b) => b
          ..symbol = 'MockScript'
          ..types.add(result),
      );
      final scriptField = '_${member.name}Script';
      fields.add(
        Field(
          (f) => f
            ..name = scriptField
            ..modifier = FieldModifier.final$
            ..type = scriptType,
        ),
      );
      optionalParameters.add(
        Parameter(
          (p) => p
            ..name = member.name
            ..named = true
            ..type = TypeReference(
              (b) => b
                ..symbol = 'MockScript'
                ..types.add(result)
                ..isNullable = true,
            ),
        ),
      );
      initializers.add(
        Code(
          '$scriptField = ${member.name} ?? '
          'MockScript<${_render(result)}>('
          "port: '${port.name}', steps: const [])",
        ),
      );
      methods.add(
        _scriptedMethod(member, returnType, result, scriptField, logReceiver),
      );
    }

    // A setter with no matching getter cannot be satisfied by a field (there
    // is no field to make mutable), so it gets an explicit stub carrying its
    // declared parameter signature.
    for (final setter in port.members.where(
      (member) =>
          member.isSetter &&
          !port.getters.any((getter) => getter.name == member.name),
    )) {
      methods.add(_setterStub(setter));
    }

    if (scripted.isNotEmpty) {
      optionalParameters.add(
        Parameter(
          (p) => p
            ..name = policyParam
            ..named = true
            ..type = refer('MockScenarioPolicy')
            ..defaultTo = Code('MockScenarioPolicy.happyPath'),
        ),
      );
      initializers.insert(
        0,
        Code('_driver = MockScenarioDriver($policyParam)'),
      );
    }

    return Library((b) {
      b.directives.addAll(_fakeImports());
      b.body.add(
        Class((c) {
          c.name = port.fakeName;
          c.modifier = ClassModifier.final$;
          c.implements.add(_portReference());
          c.fields.addAll(fields);
          c.methods.addAll(methods);
          c.constructors.add(
            Constructor((ctor) {
              ctor.optionalParameters.addAll(optionalParameters);
              ctor.initializers.addAll(initializers);
            }),
          );
        }),
      );
    });
  }

  List<Directive> _fakeImports() {
    final uris = <String>{
      port.libraryUri,
      SpecUrls.zuraffaCoreTesting,
      // The empty-scenario branch answers with a typed AppFailure, so the
      // kernel core library is needed even when no signature names it.
      if (port.methods.any(_isScripted)) SpecUrls.zuraffaCore,
      for (final uri in _typeImports.values) uri,
    }.toList()..sort();
    return [
      for (final uri in uris) Directive.import(uri),
      Directive.import('../mock_script.dart'),
    ];
  }

  Parameter _parameterFor(PortParameterSpec parameter) => Parameter((p) {
    p.name = parameter.name;
    if (parameter.type != null) p.type = _reference(parameter.type!);
    p.named = parameter.named;
    // `required` is a named-parameter modifier in code_builder; a required
    // positional parameter is rendered by position alone.
    p.required = parameter.named && parameter.required;
    if (parameter.defaultValue != null) {
      p.defaultTo = Code(parameter.defaultValue!);
    }
  });

  Method _unscriptedMethod(PortMemberSpec member, Reference returnType) =>
      _method(member, returnType, (m) {
        m.body = Code(
          "throw UnimplementedError('${port.fakeName}.${member.name} is not "
          "scripted');",
        );
      });

  /// A setter-only member: the fake has no field to make mutable, so it
  /// implements the setter explicitly and fails loudly instead of not
  /// implementing the port at all.
  Method _setterStub(PortMemberSpec member) => Method((m) {
    m.name = member.name;
    m.type = MethodType.setter;
    m.annotations.add(refer('override'));
    final parameter = member.parameters.isNotEmpty
        ? member.parameters.first
        : const PortParameterSpec(name: 'value', named: false, required: true);
    m.requiredParameters.add(_parameterFor(parameter));
    m.body = Code(
      "throw UnimplementedError('${port.fakeName}.${member.name} is not "
      "scripted');",
    );
  });

  Method _method(
    PortMemberSpec member,
    Reference returnType,
    void Function(MethodBuilder) body,
  ) => Method((m) {
    m.name = member.name;
    m.returns = returnType;
    m.annotations.add(refer('override'));
    for (final parameter in member.typeParameters) {
      m.types.add(
        TypeReference((b) {
          b.symbol = parameter.name;
          // An override must keep the declared bound: `find<T extends num>`
          // re-emitted as `find<T>()` is an invalid override.
          if (parameter.bound case final bound?) b.bound = _reference(bound);
        }),
      );
    }
    for (final parameter in member.parameters) {
      final built = _parameterFor(parameter);
      if (parameter.named || !parameter.required) {
        m.optionalParameters.add(built);
      } else {
        m.requiredParameters.add(built);
      }
    }
    body(m);
  });

  Method _scriptedMethod(
    PortMemberSpec member,
    Reference returnType,
    Reference result,
    String scriptField,
    String logReceiver,
  ) {
    final resultSource = _render(result);
    final arguments =
        '<String, Object?>{'
        '${member.parameters.map((parameter) => "'${parameter.name}': "
            "${parameter.name}").join(', ')}}';
    PortParameterSpec? context;
    var contextNullable = false;
    for (final parameter in member.parameters) {
      if (parameter.type == null) continue;
      // Only a top-level ZfaContext is the abort context; a List<ZfaContext> or
      // a void Function(ZfaContext) parameter is not.
      if (!_isZfaContextType(parameter.type!)) continue;
      context = parameter;
      final reference = _reference(parameter.type!);
      contextNullable =
          reference is TypeReference && (reference.isNullable ?? false);
      break;
    }

    // Disambiguate the emitted locals when a port parameter reuses those names
    // (issue #2151): a parameter named `abort`/`step` would otherwise collide
    // with the guard/replay local declared in the same scope.
    final methodParamNames = {for (final p in member.parameters) p.name};
    final localAbort = methodParamNames.contains('abort') ? '_abort' : 'abort';
    final localStep = methodParamNames.contains('step') ? '_step' : 'step';

    final record =
        '$logReceiver.add(\n'
        '  MockCall(\n'
        "    port: '${port.name}',\n"
        "    operation: '${member.name}',\n"
        '    arguments: $arguments,\n'
        '  ),\n'
        ');';

    final replay =
        'final $localStep = $scriptField.next();\nreturn switch ($localStep) {\n  MockReturn<$resultSource>(:final value) => value,\n  MockThrow<$resultSource>(:final failure) => $resultSource.err(failure),\n};';

    // Async/stream methods replay through the async driver; sync methods through
    // the synchronous driver so the scenario policy still applies (#2151).
    final nominal =
        '''_driver.run<$resultSource>(
  port: '${port.name}',
  nominal: () async {
    $replay
  },
  onFailure: (failure) => $resultSource.err(failure),
  onEmpty: () => $resultSource.err(
    AppFailure.notFound(
      message: 'scenario empty for ${port.name}.${member.name}',
      code: 'port.empty',
    ),
  ),
)''';

    final nominalSync =
        '''_driver.runSync<$resultSource>(
  port: '${port.name}',
  nominal: () {
    $replay
  },
  onFailure: (failure) => $resultSource.err(failure),
  onEmpty: () => $resultSource.err(
    AppFailure.notFound(
      message: 'scenario empty for ${port.name}.${member.name}',
      code: 'port.empty',
    ),
  ),
)''';

    return _method(member, returnType, (m) {
      if (_isFuture(returnType)) {
        m.modifier = MethodModifier.async;
        m.body = Code(
          '${_abortGuard(context, contextNullable, localAbort, 'return $resultSource.err($localAbort);')}'
          '$record\n'
          'return $nominal;',
        );
      } else if (_isStream(returnType)) {
        m.modifier = MethodModifier.asyncStar;
        m.body = Code(
          '${_abortGuard(context, contextNullable, localAbort, 'yield $resultSource.err($localAbort);\nreturn;')}'
          '$record\n'
          'yield await $nominal;',
        );
      } else {
        m.body = Code(
          '${_abortGuard(context, contextNullable, localAbort, 'return $resultSource.err($localAbort);')}'
          '$record\n'
          'return $nominalSync;',
        );
      }
    });
  }

  String _abortGuard(
    PortParameterSpec? context,
    bool nullable,
    String localName,
    String onAbort,
  ) {
    if (context == null) return '';
    final accessor = nullable
        ? '${context.name}?.abortFailure'
        : '${context.name}.abortFailure';
    return 'final $localName = $accessor;\n'
        'if ($localName != null) {\n'
        '  $onAbort\n'
        '}\n';
  }
}
