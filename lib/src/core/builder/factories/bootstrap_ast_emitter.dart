/// Pure `code_builder` AST emitter for an `AppBootstrap` composition root.
///
/// Split out of `di_bootstrap_factory.dart` (module-size ceiling): the emitter
/// turns a `BootstrapSpec` into source, while the factory owns the DI plan.
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../code_builder_factory.dart';
import 'bootstrap_specs.dart';
import 'durable_storage_factory.dart';
part 'bootstrap_ast_lifecycle_emitters.dart';
part 'bootstrap_ast_class_building.dart';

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
        .format(
          CodeBuilderFactory.applyBraceNormalization(
            '${library.accept(emitter)}',
          ),
        );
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
}
