part of 'plugin_from_step.dart';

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
  final rawGoldenDirectory = step.spec['goldenDirectory'];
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
    goldenDirectory: rawGoldenDirectory is String
        ? _relativePath(step, 'goldenDirectory', rawGoldenDirectory)
        : null,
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

/// [_positiveNumber] narrowed to a positive `int`.
///
/// A frame budget is a whole count: a positive fraction would truncate to 0
/// (zuraffa_codegen#2172), so a non-integer or non-positive value is a usage
/// error rather than a silently rounded-down budget.
int _positiveInt(MakeStep step, String key, Object? raw, int fallback) {
  if (raw == null) return fallback;
  if (raw is! int || raw <= 0) {
    throw CliUsageException(
      'step "${step.label}" has $key "$raw", which must be a positive integer',
    );
  }
  return raw;
}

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

/// `pool-task` from `PoolTask`.
String _kebab(String name) => snakeCase(name).replaceAll('_', '-');

/// The archetype specs one `entity:` step emits.
///
/// The step itself is the hierarchy ROOT; an optional `hierarchy` list adds
/// branches (each `implements` a node by name) that share the root's output
/// path unless they override it. A `value` root emits `@ZorphyValue` with its
/// `discriminator` / `explicitSubTypes` instead of `@ZorphyEntity` (#306).

/// The `zuraffa_tui` screen one `tui:` step declares.
///
/// The target names the screen; `widgets` is the widget contract id list the
/// emitted screen composes, and `outputDir` moves the scaffold out of
/// `lib/src/tui` when the consumer keeps its screens elsewhere (#1252).
TuiScreen _tuiScreen(MakeStep step) {
  return TuiScreen(
    name: _requireTarget(step),
    widgets: _stringList(step.spec['widgets']),
    outputDir: _tuiOutputDir(step),
  );
}

/// The package-relative screen directory a `tui:` step declares, or the
/// default `lib/src/tui`.
String _tuiOutputDir(MakeStep step) {
  final raw = step.spec['outputDir'];
  if (raw == null) return TuiScreen.defaultOutputDir;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has outputDir that is not a string',
    );
  }
  return _relativePath(step, 'outputDir', raw);
}
