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

