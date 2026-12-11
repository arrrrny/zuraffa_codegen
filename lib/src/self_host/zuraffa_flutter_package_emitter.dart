/// The deterministic `package:zuraffa_flutter` Layer 3 emitter (ZCG-011 /
/// issue #45).
///
/// [ZuraffaFlutterPackageEmitter] is a pure function of a [Manifest] to
/// the file set of the `zuraffa_flutter` package: a pubspec that depends on
/// Flutter and the sibling `zuraffa` facade (never a tool-time package), a
/// barrel that re-exports `zuraffa` plus each bridge widget, and one Flutter
/// widget per bridge. The bridge symbols are disjoint from the core surface and
/// the capability adapters (the zero-symbol-collision invariant, BUG-1173 /
/// spec 014). Emission is 100% `package:code_builder` for Dart (zero
/// `StringBuffer`) and byte-deterministic.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/core/transaction/source_formatter.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The Flutter widgets runtime the bridge widgets are built on.
const String _flutterWidgets = 'package:flutter/widgets.dart';

/// Emits the `zuraffa_flutter` Layer 3 package from a [Manifest].
final class ZuraffaFlutterPackageEmitter {
  /// Creates an emitter.
  const ZuraffaFlutterPackageEmitter();

  /// The canonical `zuraffa_flutter` repository URL the emitted pubspec
  /// declares.
  ///
  /// `dart pub publish --dry-run` exits 65 when neither `homepage` nor
  /// `repository` is present, and the emitted pubspec is emitter-owned: a
  /// hand-added field is reverted by the next emit (issue #267 /
  /// `arrrrny/zuraffa#2332`).
  static const String _repositoryUrl =
      'https://github.com/arrrrny/zuraffa_flutter';

  /// The runtime-only versioned adapters the Flutter facade depends on (never
  /// a tool-time package). `flutter` and `zuraffa` are emitted separately.
  static const Map<String, String> runtimeDependencies = <String, String>{
    'go_router': '^14.0.0',
  };

  /// Plans every file of the `zuraffa_flutter` package, in sorted path order.
  List<FileOperation> emit(Manifest manifest) {
    final files = <String, String>{
      'pubspec.yaml': _pubspec(manifest.coreVersion),
      'lib/zuraffa_flutter.dart': _barrel(manifest),
    };
    for (final bridge in manifest.bridges) {
      final path = 'lib/src/bridges/${bridge.moduleStem}.dart';
      files[path] = _bridge(manifest, bridge);
    }
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The `zuraffa_flutter` pubspec: Flutter + the `zuraffa` facade + runtime
  /// adapters, and no tool-time package.
  String _pubspec(String coreVersion) {
    final lines = <String>[
      'name: zuraffa_flutter',
      'description: Layer 3 Flutter facade generated from zuraffa_core by '
          'zuraffa_codegen.',
      'version: $coreVersion',
      'repository: $_repositoryUrl',
      'environment:',
      '  sdk: $emittedSdkConstraint',
      '  flutter: \'>=3.0.0\'',
      'dependencies:',
      '  flutter:',
      '    sdk: flutter',
    ];
    final deps = <String, String>{
      ...runtimeDependencies,
      // Exact pin, never a caret (#2388): this facade is EMITTED from one
      // zuraffa version, and a caret lets pub pair it with a newer zuraffa
      // whose interface it does not implement. Same rule as the Dart facade's
      // `zuraffa_core` pin.
      'zuraffa': coreVersion,
    };
    for (final name in deps.keys.toList()..sort()) {
      lines.add('  $name: ${deps[name]}');
    }
    return '${lines.join('\n')}\n';
  }

  /// The `zuraffa_flutter` barrel: the `zuraffa` facade plus each bridge.
  String _barrel(Manifest manifest) {
    final library = CodeBuilderFactory.buildLibrary(
      directives: [
        Directive.export(SpecUrls.zuraffa),
        for (final bridge in manifest.bridges)
          Directive.export('src/bridges/${bridge.moduleStem}.dart'),
      ],
    );
    return _withHeader(manifest, CodeBuilderFactory.emit(library));
  }

  /// One Flutter bridge widget, e.g. `CleanView`.
  String _bridge(Manifest manifest, WidgetBridgeDescriptor bridge) {
    final spec = Library((lib) {
      lib.directives.add(Directive.import(_flutterWidgets));
      lib.body.add(
        Class((b) {
          b.name = bridge.widgetClass;
          b.modifier = ClassModifier.final$;
          b.extend = refer('StatelessWidget');
          b.docs.add('/// ${bridge.widgetClass} bridge widget (Layer 3).');
          b.constructors.add(
            Constructor((c) {
              c.constant = true;
              c.optionalParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'builder'
                    ..toThis = true
                    ..named = true
                    ..required = true,
                ),
              );
            }),
          );
          b.fields.add(
            Field((f) {
              f.name = 'builder';
              f.type = refer('WidgetBuilder');
              f.modifier = FieldModifier.final$;
            }),
          );
          b.methods.add(
            Method((m) {
              m.name = 'build';
              m.returns = refer('Widget');
              m.annotations.add(refer('override'));
              m.requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'context'
                    ..type = refer('BuildContext'),
                ),
              );
              m.body = Code('return builder(context);');
            }),
          );
        }),
      );
    });
    return _withHeader(manifest, CodeBuilderFactory.emit(spec));
  }

  /// Prepends the `proof.v2` provenance header to [source].
  String _withHeader(Manifest manifest, String source) =>
      '${_header(manifest.coreVersion)}\n\n$source';

  /// The two-line `proof.v2` provenance header.
  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa_flutter | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}
