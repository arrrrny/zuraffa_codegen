/// Emits the app-facing package of a federated plugin workspace
/// (zuraffa_codegen#751).
///
/// The facade package owns the plugin's public surface: its `ZfaModule`
/// lifecycle unit (whose `stop()` disposes the platform contract), its barrel,
/// its `api.txt` golden and its module test. A pure-Dart plugin additionally
/// gets the conditional-import platform selection the endorsed Flutter
/// registration replaces.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/transaction/file_operation.dart';
import '../emitter_support.dart';
import 'federated_plugin_spec.dart';

/// The emitted part of one federated plugin workspace.
final class FederatedAppEmitter {
  /// Creates the emitter for [spec].
  const FederatedAppEmitter({required this.spec});

  /// The workspace to emit.
  final FederatedPluginSpec spec;

  /// The app-facing package files.
  List<FileOperation> files() => [
    appPubspec(),
    appBarrel(),
    appModule(),
    appApiGolden(),
    appModuleTest(),
    if (!spec.flutter) ...appSelectionFiles(),
  ];

  /// `packages/<name>/pubspec.yaml`, carrying the endorsed `default_package`
  /// for every emitted platform implementation.
  FileOperation appPubspec() => _text(
    'packages/${spec.packageName}/pubspec.yaml',
    _yaml([
      'name: ${spec.packageName}',
      'description: ${_quoted(spec.resolvedDescription)}',
      'version: ${spec.version}',
      'repository: https://github.com/arrrrny/${spec.packageName}',
      'environment:',
      '  sdk: ^3.14.0',
      if (spec.flutter) '  flutter: ">=3.35.0"',
      'resolution: workspace',
      'dependencies:',
      if (spec.flutter) ...['  flutter:', '    sdk: flutter'],
      '  ${spec.interfacePackage}: ^${spec.version}',
      '  zuraffa_core: ${spec.coreVersion}',
      for (final platform in spec.dedupedPlatforms)
        '  ${spec.platformPackage(platform)}: ^${spec.version}',
      'dev_dependencies:',
      '  test: ^1.25.0',
      if (spec.flutter) ...['  flutter_test:', '    sdk: flutter'],
      if (spec.flutter) ..._endorsedPlatformsBlock(),
    ]),
  );

  List<String> _endorsedPlatformsBlock() => [
    'flutter:',
    '  plugin:',
    '    platforms:',
    for (final platform in spec.dedupedPlatforms) ...[
      '      ${platform.pluginKey}:',
      '        default_package: ${spec.platformPackage(platform)}',
    ],
  ];

  /// `packages/<name>/lib/<name>.dart` — the public barrel.
  FileOperation appBarrel() => generatedFile(
    path: 'packages/${spec.packageName}/lib/${spec.packageName}.dart',
    spec: Library(
      (b) => b
        ..directives.addAll([
          Directive.export('src/${spec.packageName}_module.dart'),
        ]),
    ),
  );

  /// `packages/<name>/lib/src/<name>_module.dart` — the `ZfaModule` facade with
  /// a `stop()` that disposes the platform contract.
  FileOperation appModule() => generatedFile(
    path:
        'packages/${spec.packageName}/lib/src/${spec.packageName}_module.dart',
    spec: Library(
      (b) => b
        ..directives.addAll([
          Directive.import('package:zuraffa_core/zuraffa_core.dart'),
          Directive.import(
            'package:${spec.interfacePackage}/${spec.interfacePackage}.dart',
          ),
          if (!spec.flutter)
            Directive.import('${spec.packageName}_platform_selection.dart'),
        ])
        ..body.add(_moduleClass()),
    ),
  );

  Class _moduleClass() => Class(
    (c) => c
      ..name = spec.moduleClass
      ..modifier = ClassModifier.final$
      ..extend = refer('ZfaModule', 'package:zuraffa_core/zuraffa_core.dart')
      ..constructors.add(Constructor((ctor) => ctor..constant = true))
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'id'
            ..type = MethodType.getter
            ..annotations.add(refer('override'))
            ..returns = refer('String')
            ..body = literalString(spec.packageName).code,
        ),
        Method(
          (m) => m
            ..name = 'start'
            ..modifier = MethodModifier.async
            ..annotations.add(refer('override'))
            ..returns = TypeReference(
              (t) => t
                ..symbol = 'Future'
                ..types.add(
                  TypeReference(
                    (r) => r
                      ..symbol = 'Result'
                      ..types.addAll([
                        refer('void'),
                        refer(
                          'AppFailure',
                          'package:zuraffa_core/zuraffa_core.dart',
                        ),
                      ]),
                  ),
                ),
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'context'
                  ..type = refer(
                    'ZfaContext',
                    'package:zuraffa_core/zuraffa_core.dart',
                  ),
              ),
            )
            ..body = Block.of([
              if (!spec.flutter) Code('register${spec.pascalName}Platform();'),
              Code('return const Ok<void, AppFailure>(null);'),
            ]),
        ),
        Method(
          (m) => m
            ..name = 'stop'
            ..modifier = MethodModifier.async
            ..annotations.add(refer('override'))
            ..returns = refer('Future<void>')
            ..body = Code('await ${spec.platformClass}.instance.dispose();'),
        ),
      ]),
  );

  /// `packages/<name>/api.txt` — the public surface golden.
  FileOperation appApiGolden() => _text(
    'packages/${spec.packageName}/api.txt',
    _yaml([
      '# Public API surface of package:${spec.packageName}. One export per line.',
      'src/${spec.packageName}_module.dart',
    ]),
  );

  /// `packages/<name>/test/<name>_module_test.dart` — the facade's lifecycle.
  FileOperation appModuleTest() => generatedFile(
    path:
        'packages/${spec.packageName}/test/${spec.packageName}_module_test.dart',
    spec: Library(
      (b) => b
        ..directives.addAll([
          Directive.import('package:test/test.dart'),
          Directive.import(
            'package:${spec.packageName}/${spec.packageName}.dart',
          ),
        ])
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..body = Code(
                "test('${spec.moduleClass} has a stable id', () {\n"
                '  expect(const ${spec.moduleClass}().id, '
                "'${spec.packageName}');\n"
                '});\n'
                "test('${spec.moduleClass}.stop disposes the platform', () "
                'async {\n'
                '  await const ${spec.moduleClass}().stop();\n'
                '});',
              ),
          ),
        ),
    ),
  );

  /// The pure-Dart runtime platform selection: one conditional import and the
  /// per-platform registration files.
  List<FileOperation> appSelectionFiles() => [
    generatedFile(
      path:
          'packages/${spec.packageName}/lib/src/${spec.packageName}_platform_selection.dart',
      spec: Library(
        (b) => b
          ..directives.add(
            Directive.import(
              '${spec.packageName}_platform_selection_stub.dart\''
              " if (dart.library.io) '${spec.packageName}_platform_selection_io.dart'"
              " if (dart.library.js_interop) '${spec.packageName}_platform_selection_web.dart",
            ),
          )
          ..body.add(
            Method(
              (m) => m
                ..name = 'register${spec.pascalName}Platform'
                ..returns = refer('void')
                ..body = Code('register${spec.pascalName}PlatformImpl();'),
            ),
          ),
      ),
    ),
    generatedFile(
      path:
          'packages/${spec.packageName}/lib/src/${spec.packageName}_platform_selection_stub.dart',
      spec: Library(
        (b) => b
          ..body.add(
            Method(
              (m) => m
                ..name = 'register${spec.pascalName}PlatformImpl'
                ..returns = refer('void')
                ..body = Block(),
            ),
          ),
      ),
    ),
    generatedFile(
      path:
          'packages/${spec.packageName}/lib/src/${spec.packageName}_platform_selection_io.dart',
      spec: Library(
        (b) => b
          ..directives.addAll([
            if (spec.platforms.any(_isIoPlatform)) Directive.import('dart:io'),
            for (final platform in spec.platforms)
              if (_isIoPlatform(platform))
                Directive.import(
                  'package:${spec.platformPackage(platform)}/'
                  '${spec.platformPackage(platform)}.dart',
                ),
          ])
          ..body.add(
            Method(
              (m) => m
                ..name = 'register${spec.pascalName}PlatformImpl'
                ..returns = refer('void')
                ..body = Block.of([
                  for (final platform in spec.platforms)
                    if (_isIoPlatform(platform))
                      Code(
                        'if (Platform.${platform.hostPredicate}) {\n'
                        '  ${spec.platformClassFor(platform)}.registerWith();\n'
                        '  return;\n'
                        '}',
                      ),
                ]),
            ),
          ),
      ),
    ),
    generatedFile(
      path:
          'packages/${spec.packageName}/lib/src/${spec.packageName}_platform_selection_web.dart',
      spec: Library(
        (b) => b
          ..directives.addAll([
            if (spec.platforms.contains(FederatedPlatform.web))
              Directive.import(
                'package:${spec.platformPackage(FederatedPlatform.web)}/'
                '${spec.platformPackage(FederatedPlatform.web)}.dart',
              ),
          ])
          ..body.add(
            Method(
              (m) => m
                ..name = 'register${spec.pascalName}PlatformImpl'
                ..returns = refer('void')
                ..body = Block.of([
                  if (spec.platforms.contains(FederatedPlatform.web))
                    Code(
                      '${spec.platformClassFor(FederatedPlatform.web)}'
                      '.registerWith();',
                    ),
                ]),
            ),
          ),
      ),
    ),
  ];

  static bool _isIoPlatform(FederatedPlatform platform) =>
      platform != FederatedPlatform.web;

  // ---------------------------------------------------------------------------
  // Platform interface package
  // ---------------------------------------------------------------------------

  /// The `_platform_interface` package files.
  /// A non-Dart file operation.
  static FileOperation _text(String path, String content) =>
      FileOperation.create(path: path, content: content);

  /// YAML lines with a trailing newline.
  static String _yaml(List<String> lines) => '${lines.join('\n')}\n';

  /// A YAML double-quoted scalar, escaping `\` and `"` so any description
  /// survives a round-trip through a YAML parser (issue #2159).
  static String _quoted(String value) {
    final escaped = value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    return '"$escaped"';
  }
}
