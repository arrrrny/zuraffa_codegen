/// The `AppBootstrap` specification types.
///
/// Split out of `di_bootstrap_factory.dart` (module-size ceiling): the spec a
/// caller builds is independent of the DI plan that consumes it.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'durable_storage_factory.dart';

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
