/// Pure `code_builder` AST emitter for an `AppBootstrap` composition root
/// (action plan 24, #79).
///
/// [BootstrapAstEmitter] emits the class a durable application starts from: it
/// opens one durable storage backend, exposes the `ZfaTaskRegistry` the
/// registered durable tasks hydrate through, and the `ZfaTaskRunner` that
/// executes them. It is the emission half of the `zfa_generate_bootstrap` MCP
/// tool; [UseCaseAstEmitter] is the other half, producing the durable use
/// cases and their `register<Task>DurableTask` helpers this class calls.
///
/// Every class it names is real `zuraffa_core` surface:
///
///  * the storage backend (`SqliteDurableStorage` / `JsonlDurableStorage`
///    from [DurableStorageFactory], or core's `InMemoryTaskStorage`) is opened
///    through its own `static Future<T> open(File file)` seam;
///  * `ZfaTaskRegistry` is core's hydrator registry, and
///    `ZfaTaskRunner(storage:, registry:, ownerId:)` its executor;
///  * `resumeAll()` is the runner's crash-recovery entry, answering one
///    `ZfaTaskResumeOutcome` per interrupted task (Q26: recovery never
///    aborts startup).
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`),
/// byte-deterministic, and refuses an `*Impl` name with an [ArgumentError].
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';
import 'package:meta/meta.dart';
import 'package:zuraffa_codegen/src/factories/durable_storage_factory.dart';

/// The storage backend an [AppBootstrap] opens.
enum BootstrapStorageBackend {
  /// Table-partitioned single-file store (`SqliteDurableStorage`).
  sqlite,

  /// Append-only JSON-lines log (`JsonlDurableStorage`).
  jsonl,

  /// Core's volatile `InMemoryTaskStorage` — no file, no persistence.
  inMemory;

  /// The bootstrap backend that embeds the same source [backend] emits.
  static BootstrapStorageBackend fromDurable(DurableStorageBackend backend) =>
      switch (backend) {
        DurableStorageBackend.sqlite => BootstrapStorageBackend.sqlite,
        DurableStorageBackend.jsonl => BootstrapStorageBackend.jsonl,
      };
}

/// One durable task an [AppBootstrap] registers.
@immutable
final class BootstrapTaskRegistrationSpec {
  /// Creates a registration of [useCaseType] under [taskName].
  const BootstrapTaskRegistrationSpec({
    required this.taskName,
    required this.useCaseType,
    this.registerFunction,
    this.parameterName,
  });

  /// The task name the registry hydrates by (the use case's task name).
  final String taskName;

  /// The durable use case type whose `buildTask` the registry calls.
  final String useCaseType;

  /// The `register<Task>DurableTask` helper to call; defaults to
  /// `register<TaskName>DurableTask`, matching [UseCaseAstEmitter].
  final String? registerFunction;

  /// The constructor parameter receiving the use case; defaults to the
  /// lowerCamelCase of [useCaseType].
  final String? parameterName;

  /// The resolved helper name.
  String get resolvedRegisterFunction =>
      registerFunction?.trim() ?? 'register${_pascal(taskName)}DurableTask';

  /// The resolved parameter name.
  String get resolvedParameterName =>
      parameterName?.trim() ?? _camel(useCaseType);

  /// The `open()` parameter receiving this task's use-case FACTORY, which
  /// takes the bootstrap's own runner and builds the use case on it.
  String get factoryParameterName => 'create${_pascal(resolvedParameterName)}';

  static String _pascal(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  static String _camel(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    // `OrderCheckoutUseCase` -> `orderCheckoutUseCase`; an acronym-leading
    // type keeps its run of capitals (`HTTPClient` -> `httpClient`).
    var index = 1;
    while (index < trimmed.length &&
        trimmed[index].toUpperCase() == trimmed[index]) {
      index++;
    }
    if (index == 1) {
      return '${trimmed[0].toLowerCase()}${trimmed.substring(1)}';
    }
    final head = trimmed.substring(0, index - 1).toLowerCase();
    return '$head${trimmed.substring(index - 1)}';
  }
}

/// Specification for the `AppBootstrap` this emitter produces.
@immutable
final class BootstrapSpec {
  /// Creates a bootstrap spec.
  const BootstrapSpec({
    this.className = 'AppBootstrap',
    this.backend = BootstrapStorageBackend.sqlite,
    this.storageClassName,
    this.embedStorage = false,
    this.tasks = const <BootstrapTaskRegistrationSpec>[],
    this.imports = const <String>[],
  });

  /// The emitted class name; a PascalCase identifier without `Impl`.
  final String className;

  /// Which durable storage backend to open.
  final BootstrapStorageBackend backend;

  /// Overrides the default storage class for [backend].
  ///
  /// The override must itself expose `static Future<T> open(File file)`; the
  /// bootstrap calls that seam regardless of which class is named.
  final String? storageClassName;

  /// Prepends the backend's own emitted source ([DurableStorageFactory]) to
  /// the bootstrap library so the file is self-contained. Ignored for
  /// [BootstrapStorageBackend.inMemory] (core's class is never re-emitted).
  final bool embedStorage;

  /// The durable tasks to register.
  final List<BootstrapTaskRegistrationSpec> tasks;

  /// Extra URIs the emitted library imports (the durable use-case modules).
  final List<String> imports;

  /// The class [open] calls; an explicit [storageClassName] wins.
  String get resolvedStorageClassName {
    final explicit = storageClassName?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    return switch (backend) {
      BootstrapStorageBackend.sqlite => const DurableStorageFactory().className(
        DurableStorageBackend.sqlite,
      ),
      BootstrapStorageBackend.jsonl => const DurableStorageFactory().className(
        DurableStorageBackend.jsonl,
      ),
      BootstrapStorageBackend.inMemory => 'InMemoryTaskStorage',
    };
  }

  /// The [DurableStorageBackend] whose source [embedStorage] prepends, or
  /// `null` when nothing is embedded (not requested, or an in-memory backend).
  DurableStorageBackend? get embeddedBackend {
    if (!embedStorage) return null;
    return switch (backend) {
      BootstrapStorageBackend.sqlite => DurableStorageBackend.sqlite,
      BootstrapStorageBackend.jsonl => DurableStorageBackend.jsonl,
      BootstrapStorageBackend.inMemory => null,
    };
  }
}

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

  final DartFormatter? _formatter;

  /// Creates an emitter that formats output with [formatter].
  const BootstrapAstEmitter({DartFormatter? formatter})
    : _formatter = formatter;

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
    return (_formatter ??
            DartFormatter(languageVersion: DartFormatter.latestLanguageVersion))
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
        _processOwnerClass(),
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
  /// [ownerId] is the identity the bootstrap's durable seams lease under,
  /// read through the kernel's `IdempotencyOwnerService`. The host supplies
  /// it when a stable replica identity matters (a crashed process's successor
  /// resumes inside the old lease only when it presents the same owner); it
  /// defaults to this process's `pid`, never to a per-operation trace id.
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
    m.body = Block((body) {
      body.statements.addAll([
        declareFinal('storage').assign(storageExpression.awaited).statement,
        // ONE owner identity for the process (#347), read through the
        // kernel's owner port: the runner leases tasks under it, and any
        // other lease-holding seam of this bootstrap reads the same value.
        declareFinal('owner')
            .assign(
              refer('_ProcessOwner').call(<Expression>[
                refer('ownerId').ifNullThen(
                  refer('pid').property('toString').call(const <Expression>[]),
                ),
              ]),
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
                    'ownerId': refer('owner').property('ownerId'),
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
      ]);
    });
  });

  /// `resumeAll(ZfaContext)`: crash recovery, one [ZfaTaskResumeOutcome] per
  /// interrupted task.
  ///
  /// Takes the caller's [ZfaContext] rather than minting a root one, so the
  /// recovery sweep is cancelled, traced and clocked like any other dispatch
  /// (Q26: a single aborted task never aborts startup).
  Method _resumeAllMethod() => Method((m) {
    m
      ..name = 'resumeAll'
      ..returns = refer('Future<List<ZfaTaskResumeOutcome>>')
      ..requiredParameters.add(
        Parameter((p) {
          p
            ..name = 'context'
            ..type = refer('ZfaContext');
        }),
      )
      ..body = refer('runner')
          .property('resumeAll')
          .call(<Expression>[refer('context')])
          .returned
          .statement;
  });

  /// `resumeDue(ZfaContext, {ZfaPool? pool})`: the scheduled half of recovery,
  /// beside [resumeAll].
  ///
  /// A waiting task resumes only when its retry is due, and [pool] bounds how
  /// many resume at once: the same pool the application already sweeps with,
  /// so a retry storm cannot outgrow the concurrency budget.
  Method _resumeDueMethod() => Method((m) {
    m
      ..name = 'resumeDue'
      ..returns = refer('Future<List<ZfaTaskResumeOutcome>>')
      ..requiredParameters.add(
        Parameter((p) {
          p
            ..name = 'context'
            ..type = refer('ZfaContext');
        }),
      )
      ..optionalParameters.add(
        Parameter((p) {
          p
            ..name = 'pool'
            ..named = true
            ..type = refer('ZfaPool?');
        }),
      )
      ..body = refer('runner')
          .property('resumeDue')
          .call(
            <Expression>[refer('context')],
            <String, Expression>{'pool': refer('pool')},
          )
          .returned
          .statement;
  });

  /// `close()`: releases the storage handle. The in-memory backend holds
  /// nothing, so it closes to a no-op.
  Method _closeMethod(bool takesFile) => Method((m) {
    m
      ..name = 'close'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async;
    if (!takesFile) {
      m.body = const Code('');
      return;
    }
    m.body = refer('storage')
        .property('close')
        .call(const <Expression>[])
        .returned
        .statement;
  });

  /// The process-scoped owner the bootstrap's durable seams lease under
  /// (#347).
  ///
  /// One kernel port, one instance, one `ownerId`: the host supplies the
  /// identity through `open`; without one the process id stands in, so two
  /// processes never share an owner and a crashed process's successor can
  /// resume inside the old lease by presenting the same id.
  Class _processOwnerClass() => Class((c) {
    c
      ..docs.add('/// The identity this process leases durable work under.')
      ..name = '_ProcessOwner'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('IdempotencyOwnerService'))
      ..constructors.add(
        Constructor((constructor) {
          constructor
            ..constant = true
            ..requiredParameters.add(
              Parameter((parameter) {
                parameter
                  ..name = 'ownerId'
                  ..toThis = true;
              }),
            );
        }),
      )
      ..fields.add(
        Field((field) {
          field
            ..name = 'ownerId'
            ..annotations.add(refer('override'))
            ..modifier = FieldModifier.final$
            ..type = refer('String');
        }),
      );
  });
}
