/// Pure `code_builder` AST emitter for an `AppBootstrap` composition root.
///
/// Split out of `di_bootstrap_factory.dart` (module-size ceiling): the emitter
/// turns a `BootstrapSpec` into source, while the factory owns the DI plan.
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';
import 'package:zuraffa_codegen/src/version.dart';

import 'bootstrap_specs.dart';
import 'durable_storage_factory.dart';
part 'bootstrap_ast_lifecycle_emitters.dart';

/// Pure `code_builder` AST emitter for an `AppBootstrap` composition root.
final class BootstrapAstEmitter {
  /// A PascalCase type identifier.
  static final RegExp _pascalIdentifierPattern = RegExp(
    r'^[A-Z][a-zA-Z0-9_]*$',
  );

  /// A lowerCamelCase member identifier.
  static final RegExp _camelIdentifierPattern = RegExp(
    r'^[a-z_$][a-zA-Z0-9_$]*$',
  );

  /// Parameter names the emitted bootstrap reserves: a task parameter using
  /// one collides with the storage field, the owner/runner/registry locals,
  /// the `open` parameters (`file`, `ownerId`) or the `registerTasks` flag
  /// and would emit a `duplicate_definition`.
  static final _reservedParameterNames = <String>{
    'storage',
    'registry',
    'runner',
    'owner',
    'ownerId',
    'file',
    'registerTasks',
  };

  final DartFormatter? formatter;

  /// Creates an emitter that formats output with [formatter].
  const BootstrapAstEmitter({this.formatter});

  /// Emits formatted Dart source for [spec].
  ///
  /// Throws [ArgumentError] when [spec] is structurally unusable: an empty or
  /// non-PascalCase [BootstrapSpec.className], an `*Impl` name anywhere, a
  /// malformed task registration, or a duplicate task name.
  String emit(BootstrapSpec spec) {
    final library = buildLibrary(spec);
    final emitter = DartEmitter.scoped(
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    return (formatter ??
            DartFormatter(
              languageVersion: sdkLanguageVersion(emittedSdkConstraint),
            ))
        .format('${library.accept(emitter)}');
  }

  /// Validates [spec] and constructs the pure `code_builder` [Library].
  ///
  /// With `embedStorage` the backend's storage class is merged into the SAME
  /// library (its directives unioned ahead of every declaration), never
  /// concatenated as a second formatted library: Dart requires all directives
  /// before any declaration.
  Library buildLibrary(BootstrapSpec spec) {
    final className = _validateClassName(spec.className);
    final storageClassName = _validateStorageClassName(
      spec.resolvedStorageClassName,
    );
    final tasks = _validateTasks(spec.tasks);
    final embedded = spec.embeddedBackend;

    // `dart:io` is named by `open(File)` and by the runner's process owner id;
    // an in-memory bootstrap still names `pid`, so the import is never unused.

    // One import per URI: the embedded backend shares `dart:io` and
    // `durable.dart` with the bootstrap, and a duplicate is a warning under
    // `--fatal-infos`. A linked set keeps first-seen emission order.
    final importUris = <String>{
      if (embedded != null) ...DurableStorageFactory.importUrisFor(embedded),
      'dart:io',
      // `resumeAll` names `ZfaTaskRecoveryOutcome` and the runner takes a
      // `ZfaContext`, which only the runtime kernel exports; `durable.dart`
      // stays isolated from it by contract, so the bootstrap imports both.
      'package:zuraffa_core/durable.dart',
      'package:zuraffa_core/runtime.dart',
      ...spec.imports,
    };

    return Library((lib) {
      lib.directives.addAll(importUris.map(Directive.import));
      lib.body.addAll([
        if (embedded != null) ..._embeddedStorageClasses(embedded),
        _buildClass(className, storageClassName, spec.backend, tasks),
      ]);
    });
  }

  /// The storage backend's own declarations, merged in ahead of the bootstrap.
  List<Spec> _embeddedStorageClasses(DurableStorageBackend backend) =>
      const DurableStorageFactory().buildLibrary(backend).body.toList();

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  String _validateClassName(String className) {
    final name = className.trim();
    if (name.isEmpty || !_pascalIdentifierPattern.hasMatch(name)) {
      throw ArgumentError.value(
        className,
        'className',
        'Bootstrap className "$className" must be a PascalCase identifier '
            '--> fix: use a name such as `AppBootstrap`.',
      );
    }
    _rejectImpl(name, 'className');
    return name;
  }

  String _validateStorageClassName(String storageClassName) {
    final name = storageClassName.trim();
    if (name.isEmpty || !_pascalIdentifierPattern.hasMatch(name)) {
      throw ArgumentError.value(
        storageClassName,
        'storageClassName',
        'Storage className "$storageClassName" must be a PascalCase '
            'identifier --> fix: use `SqliteDurableStorage`, '
            '`JsonlDurableStorage` or a class exposing '
            '`static Future<T> open(File file)`.',
      );
    }
    _rejectImpl(name, 'storageClassName');
    return name;
  }

  void _rejectImpl(String name, String field) {
    if (name.endsWith('Impl')) {
      throw ArgumentError.value(
        name,
        field,
        '$field "$name" must not end with Impl (ZFA002) '
        '--> fix: name the class after its infrastructure or strategy.',
      );
    }
  }

  List<
    ({
      String taskName,
      String useCaseType,
      String helper,
      String param,
      String factory,
    })
  >
  _validateTasks(List<BootstrapTaskRegistrationSpec> tasks) {
    final seen = <String>{};
    final seenRegistrations = <({String param, String factory})>{};
    final validated =
        <
          ({
            String taskName,
            String useCaseType,
            String helper,
            String param,
            String factory,
          })
        >[];
    for (final task in tasks) {
      final taskName = task.taskName.trim();
      final useCaseType = task.useCaseType.trim();
      final helper = task.resolvedRegisterFunction;
      final param = task.resolvedParameterName;
      if (taskName.isEmpty || !_pascalIdentifierPattern.hasMatch(taskName)) {
        throw ArgumentError.value(
          task.taskName,
          'taskName',
          'Durable task name "${task.taskName}" must be a PascalCase '
              'identifier.',
        );
      }
      if (useCaseType.isEmpty ||
          !_pascalIdentifierPattern.hasMatch(useCaseType)) {
        throw ArgumentError.value(
          task.useCaseType,
          'useCaseType',
          'Durable use case type "${task.useCaseType}" must be a PascalCase '
              'identifier.',
        );
      }
      _rejectImpl(useCaseType, 'useCaseType');
      if (!_camelIdentifierPattern.hasMatch(helper)) {
        throw ArgumentError.value(
          task.registerFunction,
          'registerFunction',
          'Register helper "$helper" must be a valid Dart function name.',
        );
      }
      if (!_camelIdentifierPattern.hasMatch(param)) {
        throw ArgumentError.value(
          task.parameterName,
          'parameterName',
          'Parameter name "$param" must be a valid lowerCamelCase identifier.',
        );
      }
      if (!seen.add(taskName)) {
        throw ArgumentError.value(
          task.taskName,
          'tasks',
          'Durable task "$taskName" is registered more than once.',
        );
      }
      final factory = task.factoryParameterName;
      if (!_camelIdentifierPattern.hasMatch(factory)) {
        throw ArgumentError.value(
          task.parameterName,
          'parameterName',
          'Factory parameter name "$factory" must be a valid lowerCamelCase '
              'identifier.',
        );
      }
      if (_reservedParameterNames.contains(param)) {
        throw ArgumentError.value(
          param,
          'parameterName',
          'Parameter name "$param" is reserved: it collides with an emitted '
              'bootstrap identifier (the storage field, the owner/runner/'
              'registry locals, the `open` parameters or `registerTasks`) '
              '--> fix: use a name such as `${taskName}UseCase` instead.',
        );
      }
      if (!seenRegistrations.add((param: param, factory: factory))) {
        throw ArgumentError.value(
          param,
          'parameterName',
          'Task "$taskName" collides with an existing registration: the '
              'parameter "$param" / factory "$factory" pair is already used '
              '--> fix: give each task a unique parameter name.',
        );
      }
      validated.add((
        taskName: taskName,
        useCaseType: useCaseType,
        helper: helper,
        param: param,
        factory: factory,
      ));
    }
    return validated;
  }

  // ---------------------------------------------------------------------------
  // Class
  // ---------------------------------------------------------------------------

  Class _buildClass(
    String className,
    String storageClassName,
    BootstrapStorageBackend backend,
    List<
      ({
        String taskName,
        String useCaseType,
        String helper,
        String param,
        String factory,
      })
    >
    tasks,
  ) {
    final takesFile = backend != BootstrapStorageBackend.inMemory;
    final registrations = <Code>[
      for (final task in tasks)
        refer(task.helper)
            .call([refer('registry'), refer(task.param)])
            .statement,
    ];
    return Class((b) {
      b
        ..name = className
        ..modifier = ClassModifier.final$
        ..fields.addAll([
          Field((f) {
            f
              ..name = 'registry'
              ..modifier = FieldModifier.final$
              ..type = refer('ZfaTaskRegistry');
          }),
          Field((f) {
            f
              ..name = 'runner'
              ..modifier = FieldModifier.final$
              ..type = refer('ZfaTaskRunner');
          }),
          for (final task in tasks)
            Field((f) {
              f
                ..name = task.param
                ..modifier = FieldModifier.final$
                ..type = refer(task.useCaseType);
            }),
        ])
        ..fields.add(
          Field((f) {
            f
              ..name = 'storage'
              ..modifier = FieldModifier.final$
              ..type = refer(storageClassName);
          }),
        )
        ..constructors.add(
          Constructor((c) {
            c
              ..name = '_'
              // One positional parameter per registered task's use case:
              // `open` has already BUILT each one on this bootstrap's runner,
              // so the constructor only stores them.
              ..requiredParameters.addAll([
                Parameter((p) {
                  p
                    ..name = 'storage'
                    ..toThis = true;
                }),
                Parameter((p) {
                  p
                    ..name = 'registry'
                    ..toThis = true;
                }),
                // `open` mints the runner the use cases were built on and
                // hands it in, so this bootstrap, its use cases and the
                // recovery sweep all share ONE runner.
                Parameter((p) {
                  p
                    ..name = 'runner'
                    ..toThis = true;
                }),
                for (final task in tasks)
                  Parameter((p) {
                    p
                      ..name = task.param
                      ..type = refer(task.useCaseType)
                      ..toThis = true;
                  }),
              ])
              ..optionalParameters.addAll([
                Parameter((p) {
                  p
                    ..name = 'registerTasks'
                    ..type = refer('bool')
                    ..named = true
                    ..defaultTo = const Code('true');
                }),
              ])
              ..body = Block((body) {
                body.statements.addAll([
                  if (registrations.isNotEmpty)
                    const Code('if (registerTasks) {'),
                  ...registrations,
                  if (registrations.isNotEmpty) const Code('}'),
                ]);
              });
          }),
        )
        ..methods.add(
          _openMethod(className, storageClassName, takesFile, tasks),
        )
        ..methods.add(_resumeAllMethod())
        ..methods.add(_resumeDueMethod())
        ..methods.add(_closeMethod(takesFile));
    });
  }

  /// `static Future<T> open(...)`: the one way a bootstrap is built.
  ///
  /// Mirrors the storage backends' own `open` seam. A file-backed backend
  /// requires the `File` it persists to; the in-memory backend opens nothing.
  ///
  /// [ownerId] is the identity the bootstrap's durable seams lease under.
  /// The host supplies it when a stable replica identity matters (a crashed
  /// process's successor resumes inside the old lease only when it presents
  /// the same owner); it defaults to this process's `pid`, never to a
  /// per-operation trace id.
  ///
  /// Every registered task is a required FACTORY `UseCase Function(ZfaTaskRunner
  /// runner)`. The bootstrap mints the runner first and builds each use case on
  /// it, so a direct call and the crash-recovery sweep share one storage; a use
  /// case bound to some other runner could not be expressed here.
  Method _openMethod(
    String className,
    String storageClassName,
    bool takesFile,
    List<
      ({
        String taskName,
        String useCaseType,
        String helper,
        String param,
        String factory,
      })
    >
    tasks,
  ) => Method((m) {
    m
      ..name = 'open'
      ..static = true
      ..returns = refer('Future<$className>')
      ..modifier = MethodModifier.async;
    if (takesFile) {
      m.requiredParameters.add(
        Parameter((p) {
          p
            ..name = 'file'
            ..type = refer('File');
        }),
      );
    }
    m.optionalParameters.addAll([
      Parameter((p) {
        p
          ..name = 'ownerId'
          ..type = refer('String?')
          ..named = true;
      }),
      for (final task in tasks)
        Parameter((p) {
          p
            ..name = task.factory
            ..type = FunctionType(
              (f) => f
                ..returnType = refer(task.useCaseType)
                ..requiredParameters.add(refer('ZfaTaskRunner')),
            )
            ..named = true
            ..required = true;
        }),
      Parameter((p) {
        p
          ..name = 'registerTasks'
          ..type = refer('bool')
          ..named = true
          ..defaultTo = const Code('true');
      }),
    ]);
    final storageExpression = takesFile
        ? refer(storageClassName).property('open').call([refer('file')])
        : refer(storageClassName).call(const <Expression>[]);
    // Everything below the storage open runs after the single-owner lock is
    // taken, so a failure there must release it before the error escapes.
    final postOpen = <Code>[
      // ONE owner identity for the process (#347): the runner leases tasks
      // under it, and any other lease-holding seam of this bootstrap reads
      // the same string. A private `IdempotencyOwnerService` implementation
      // emitted here was a `ZFA002` finding (arrrrny/zuraffa_codegen#1179).
      declareFinal('owner')
          .assign(
            refer('ownerId').ifNullThen(
              refer('pid').property('toString').call(const <Expression>[]),
            ),
          )
          .statement,
      // The registry and the runner are minted here, once, so every use
      // case is built on — and every registration lands on — this pair.
      declareFinal('registry')
          .assign(refer('ZfaTaskRegistry').call(const <Expression>[]))
          .statement,
      declareFinal('runner')
          .assign(
            refer('ZfaTaskRunner')
                .call(const <Expression>[], <String, Expression>{
                  'storage': refer('storage'),
                  'registry': refer('registry'),
                  'ownerId': refer('owner'),
                }),
          )
          .statement,
      // Each use case is constructed ON the bootstrap's runner, so a direct
      // call and the recovery sweep write to and read from one storage.
      for (final task in tasks)
        declareFinal(task.param)
            .assign(refer(task.factory).call([refer('runner')]))
            .statement,
      refer(className)
          .property('_')
          .call(
            <Expression>[
              refer('storage'),
              refer('registry'),
              refer('runner'),
              for (final task in tasks) refer(task.param),
            ],
            <String, Expression>{'registerTasks': refer('registerTasks')},
          )
          .returned
          .statement,
    ];
    m.body = Block((body) {
      body.statements.addAll([
        declareFinal('storage').assign(storageExpression.awaited).statement,
        // The storage open sits OUTSIDE the guard: a failure while opening
        // has no lock to release. When a file is involved, every step that
        // can throw after the open — the factory builds and the bootstrap
        // construction, whose registerTasks body registers the tasks — is
        // wrapped so it closes the storage and rethrows, never leaking the
        // lock. The in-memory backend has no file lock, so it stays
        // unguarded (unchanged).
        if (takesFile)
          Try((t) {
            t.body = Block((b) => b.statements.addAll(postOpen));
            t.catches.add(
              Catch(
                (c) => c
                  ..on = refer('Object')
                  ..body = Block(
                    (b) => b.statements.addAll([
                      const Code('await storage.close();'),
                      const Code('rethrow;'),
                    ]),
                  ),
              ),
            );
          }),
        if (!takesFile) ...postOpen,
      ]);
    });
  });
}
