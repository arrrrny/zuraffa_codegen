part of 'plugin_from_step.dart';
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
/// The typed route one `route:` step declares.
///
/// The target names the feature; `className` defaults to `<Target>View` and
/// the path to `/<target-kebab>`. Path/query parameters are `{name: Type}`
/// maps, `guards` a list of guard class names, `guardImports` the
/// `{Guard: package URI}` map that makes each guard resolvable in the emitted
/// library (required for every declared guard), and `tabs` nested routes with
/// their own `className` / `path` / parameters.
RouteSpec _routeSpec(MakeStep step) {
  final target = _requireTarget(step);
  final className = _trimmed(step.spec['className']) ?? '${target}View';
  final rawTabs = step.spec['tabs'];
  if (rawTabs != null && rawTabs is! List) {
    throw CliUsageException(
      'step "${step.label}" has "tabs" that is not a list',
    );
  }
  final guards = _stringList(step.spec['guards']);
  final guardImports = _stringMap(
    step,
    step.spec['guardImports'],
    'guardImports',
  );
  _requireGuardImports(step, guards, guardImports);
  return RouteSpec(
    className: className,
    path: _trimmed(step.spec['path']) ?? '/${_kebab(target)}',
    pathParameters: _stringMap(
      step,
      step.spec['pathParameters'],
      'pathParameters',
    ),
    queryParameters: _stringMap(
      step,
      step.spec['queryParameters'],
      'queryParameters',
    ),
    guards: guards,
    guardImports: guardImports,
    argsSchema: _trimmed(step.spec['argsSchema']),
    tabs: [
      for (final tab in (rawTabs as List? ?? const [])) _tabRoute(step, tab),
    ],
  );
}
/// One nested `tabs[]` route of a [RouteSpec].
RouteSpec _tabRoute(MakeStep step, Object? raw) {
  if (raw is! Map) {
    throw CliUsageException(
      'step "${step.label}" has a tabs entry that is not an object',
    );
  }
  final className = _trimmed(raw['className']);
  if (className == null) {
    throw CliUsageException(
      'step "${step.label}" has a tabs entry without a "className"',
    );
  }
  final guards = _stringList(raw['guards']);
  final guardImports = _stringMap(
    step,
    raw['guardImports'],
    'tabs.guardImports',
  );
  _requireGuardImports(step, guards, guardImports);
  return RouteSpec(
    className: className,
    path: _trimmed(raw['path']) ?? '/${_kebab(className)}',
    pathParameters: _stringMap(
      step,
      raw['pathParameters'],
      'tabs.pathParameters',
    ),
    queryParameters: _stringMap(
      step,
      raw['queryParameters'],
      'tabs.queryParameters',
    ),
    guards: guards,
    guardImports: guardImports,
  );
}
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
