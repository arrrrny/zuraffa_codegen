/// Emits one `<name>_<platform>` implementation package of a federated plugin
/// workspace (zuraffa_codegen#751).
///
/// Every implementation binds itself through `registerWith()` and wraps native
/// failures in the contract's typed failure, so no raw `PlatformException`
/// leaks past the platform boundary.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/transaction/file_operation.dart';
import '../emitter_support.dart';
import 'federated_plugin_spec.dart';

/// The emitted part of one federated plugin workspace.
final class FederatedPlatformEmitter {
  /// Creates the emitter for [spec].
  const FederatedPlatformEmitter({required this.spec, required this.platform});

  /// The workspace to emit.
  final FederatedPluginSpec spec;

  /// The platform this package implements.
  final FederatedPlatform platform;
  List<FileOperation> files() => [
    platformPubspec(platform),
    platformBarrel(platform),
    platformImplementation(platform),
    platformTest(platform),
  ];

  /// `packages/<name>_<platform>/pubspec.yaml`.
  FileOperation platformPubspec(FederatedPlatform platform) {
    final package = spec.platformPackage(platform);
    return _text(
      'packages/$package/pubspec.yaml',
      _yaml([
        'name: $package',
        'description: The ${platform.pascalName} implementation of '
            '${spec.packageName}.',
        'version: ${spec.version}',
        'environment:',
        '  sdk: ^3.14.0',
        if (spec.flutter) '  flutter: ">=3.35.0"',
        'resolution: workspace',
        'dependencies:',
        if (spec.flutter) ...['  flutter:', '    sdk: flutter'],
        '  ${spec.interfacePackage}: ^${spec.version}',
        if (spec.flutter && platform == FederatedPlatform.web) ...[
          '  flutter_web_plugins:',
          '    sdk: flutter',
        ],
        'dev_dependencies:',
        '  test: ^1.25.0',
        if (spec.flutter) ...['  flutter_test:', '    sdk: flutter'],
        if (spec.flutter) ...[
          'flutter:',
          '  plugin:',
          '    implements: ${spec.packageName}',
          '    platforms:',
          '      ${platform.pluginKey}:',
          if (platform == FederatedPlatform.android)
            '        package: ${spec.androidPackageId}',
          if (platform == FederatedPlatform.web) ...[
            '        pluginClass: ${spec.platformClassFor(platform)}',
            '        fileName: $package.dart',
          ] else
            '        dartPluginClass: ${spec.platformClassFor(platform)}',
        ],
      ]),
    );
  }

  /// `packages/<name>_<platform>/lib/<name>_<platform>.dart`.
  FileOperation platformBarrel(FederatedPlatform platform) {
    final package = spec.platformPackage(platform);
    return generatedFile(
      path: 'packages/$package/lib/$package.dart',
      spec: Library(
        (b) =>
            b..directives.add(Directive.export('src/${package}_platform.dart')),
      ),
    );
  }

  /// `.../lib/src/<name>_<platform>_platform.dart` — the implementation that
  /// binds itself in `registerWith()` and never lets a raw native error leak.
  FileOperation platformImplementation(FederatedPlatform platform) {
    final package = spec.platformPackage(platform);
    final type = spec.platformClassFor(platform);
    final flutterWeb = spec.flutter && platform == FederatedPlatform.web;
    return generatedFile(
      path: 'packages/$package/lib/src/${package}_platform.dart',
      spec: Library(
        (b) => b
          ..directives.addAll([
            if (spec.flutter)
              ...[
                'package:flutter/services.dart',
                if (flutterWeb)
                  'package:flutter_web_plugins/flutter_web_plugins.dart',
              ].map(Directive.import),
            Directive.import(
              'package:${spec.interfacePackage}/${spec.interfacePackage}.dart',
            ),
          ])
          ..body.add(
            Class(
              (c) => c
                ..name = type
                ..modifier = ClassModifier.final$
                ..extend = refer(spec.platformClass)
                ..methods.addAll([
                  _registerWith(spec, type, package, flutterWeb),
                  Method(
                    (m) => m
                      ..name = 'invoke'
                      ..modifier = MethodModifier.async
                      ..annotations.add(refer('override'))
                      ..returns = refer('Future<void>')
                      ..requiredParameters.add(
                        Parameter(
                          (p) => p
                            ..name = 'method'
                            ..type = refer('String'),
                        ),
                      )
                      ..optionalParameters.add(
                        Parameter(
                          (p) => p
                            ..name = 'arguments'
                            ..named = false
                            ..type = TypeReference(
                              (t) => t
                                ..symbol = 'Map'
                                ..types.addAll([
                                  refer('String'),
                                  refer('Object?'),
                                ])
                                ..isNullable = true,
                            ),
                        ),
                      )
                      ..body = _invoke(spec, type, package, flutterWeb),
                  ),
                  if (spec.flutter && !flutterWeb)
                    Method(
                      (m) => m
                        ..name = '_channel'
                        ..static = true
                        ..type = MethodType.getter
                        ..returns = refer('MethodChannel')
                        ..body = Code(
                          "return const MethodChannel('$package');",
                        ),
                    ),
                  if (!spec.flutter)
                    Method(
                      (m) => m
                        ..name = 'bind'
                        ..static = true
                        ..returns = refer('void')
                        ..requiredParameters.add(
                          Parameter(
                            (p) => p
                              ..name = 'handler'
                              ..type = refer(
                                'Future<void> Function('
                                'String, Map<String, Object?>?)',
                              ),
                          ),
                        )
                        ..body = Code('_handler = handler;'),
                    ),
                ])
                ..fields.addAll([
                  if (flutterWeb)
                    Field(
                      (f) => f
                        ..name = '_channel'
                        ..static = true
                        ..type = refer('MethodChannel?'),
                    ),
                  if (!spec.flutter)
                    Field(
                      (f) => f
                        ..name = '_handler'
                        ..static = true
                        ..type = refer(
                          'Future<void> Function(String, Map<String, Object?>?)?',
                        ),
                    ),
                ]),
            ),
          ),
      ),
    );
  }

  /// The `registerWith` binding: web takes the `Registrar` and wires a
  /// registrar-bound `MethodChannel`; Flutter IO binds the static instance;
  /// pure-Dart binds the handler seam.
  static Method _registerWith(
    FederatedPluginSpec spec,
    String type,
    String package,
    bool flutterWeb,
  ) {
    if (flutterWeb) {
      return Method(
        (m) => m
          ..name = 'registerWith'
          ..static = true
          ..returns = refer('void')
          ..requiredParameters.add(
            Parameter(
              (p) => p
                ..name = 'registrar'
                ..type = refer('Registrar'),
            ),
          )
          ..body = Code(
            '${spec.platformClass}.instance = $type();\n'
            '  _channel = MethodChannel(\'$package\', const StandardMethodCodec(), registrar);',
          ),
      );
    }
    return Method(
      (m) => m
        ..name = 'registerWith'
        ..static = true
        ..returns = refer('void')
        ..body = Code('${spec.platformClass}.instance = $type();'),
    );
  }

  /// The `invoke` override. Web sends through the registrar-bound channel;
  /// Flutter IO through the constant channel; pure-Dart through the handler
  /// seam. The `PlatformException` clause binds no `stackTrace` it does not
  /// use; the generic clause keeps it for the mapper.
  static Code _invoke(
    FederatedPluginSpec spec,
    String type,
    String package,
    bool flutterWeb,
  ) {
    final channel = flutterWeb ? '_channel!' : '_channel';
    final flutterBody =
        'try {\n'
        '  await $channel.invokeMethod<void>(method, arguments);\n'
        '} on PlatformException catch (error) {\n'
        '  throw ${spec.pascalName}PlatformFailure(\n'
        '    code: error.code,\n'
        '    message: error.message ?? error.code,\n'
        '    cause: error,\n'
        '  );\n'
        '} on Object catch (error, stackTrace) {\n'
        '  throw ${spec.pascalName}PlatformFailureMapper.map(\n'
        '    error,\n'
        '    stackTrace,\n'
        '  );\n'
        '}';
    final body = switch ((spec.flutter, flutterWeb)) {
      (true, _) => flutterBody,
      (false, _) =>
        'final handler = _handler;\n'
            'if (handler == null) {\n'
            "  throw StateError('$type._handler is not bound');\n"
            '}\n'
            'try {\n'
            '  await handler(method, arguments);\n'
            '} on Object catch (error, stackTrace) {\n'
            '  throw ${spec.pascalName}PlatformFailureMapper.map(\n'
            '    error,\n'
            '    stackTrace,\n'
            '  );\n'
            '}',
    };
    return Code(body);
  }

  /// `packages/<name>_<platform>/test/<name>_<platform>_test.dart`.
  FileOperation platformTest(FederatedPlatform platform) {
    final package = spec.platformPackage(platform);
    final type = spec.platformClassFor(platform);
    final flutterWeb = spec.flutter && platform == FederatedPlatform.web;
    return generatedFile(
      path: 'packages/$package/test/${package}_test.dart',
      spec: Library(
        (b) => b
          ..directives.addAll([
            Directive.import('package:test/test.dart'),
            Directive.import(
              'package:${spec.interfacePackage}/${spec.interfacePackage}.dart',
            ),
            Directive.import('package:$package/$package.dart'),
            if (flutterWeb)
              Directive.import(
                'package:flutter_web_plugins/flutter_web_plugins.dart',
              ),
          ])
          ..body.add(
            Method(
              (m) => m
                ..name = 'main'
                ..body = Code(
                  "test('$type.registerWith installs the platform', () {\n"
                  '  ${flutterWeb ? "$type.registerWith(Registrar());" : '$type.registerWith();'}\n'
                  '  expect(${spec.platformClass}.instance, isA<$type>());\n'
                  '});',
                ),
            ),
          ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  /// A non-Dart file operation.
  static FileOperation _text(String path, String content) =>
      FileOperation.create(path: path, content: content);

  /// YAML lines with a trailing newline.
  static String _yaml(List<String> lines) => '${lines.join('\n')}\n';
}
