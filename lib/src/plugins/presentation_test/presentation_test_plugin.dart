/// The presentation-test emitter (zuraffa_codegen#637).
///
/// The codegen mandate forbids a handwritten test for generated output, so
/// the test for a dynamic-UI screen is generated from the same declarative
/// spec as the screen: it parses the `UiScreenDocument` JSON, asserts the
/// document identity, proves every node carries a unique `contractId`, and
/// proves the codec registry covers exactly the document's ids.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';
import 'presentation_test_spec.dart';
import 'presentation_visual_test_emitter.dart';

/// Emits the test for one dynamic-UI presentation.
class PresentationTestPlugin extends ZuraffaCodegenPlugin {
  /// Creates a presentation-test plugin.
  ///
  /// Without a [spec] it is the registry's catalog-only entry and [plan]
  /// emits nothing.
  PresentationTestPlugin({this.spec});

  /// The test this plugin emits.
  final PresentationTestSpec? spec;

  @override
  String get id => 'test';

  @override
  String get name => 'Test plugin (generated presentation-artifact tests)';

  @override
  Set<Capability> get provides => const {};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final target = spec;
    if (target == null) return const GenerationPlan();
    return GenerationPlan(
      operations: [
        FileOperation.create(
          path: target.resolvedOutputPath,
          content: emitTest(
            target,
            packageName: GenerationContext.packageNameOf(context.pubspec),
          ),
        ),
      ],
    );
  }

  /// The generated test library.
  ///
  /// [packageName] is the consuming package's name: when the codec registry
  /// lives under `lib/`, the import is emitted as a `package:` URI, because a
  /// relative path into `lib/` is `avoid_relative_lib_imports` (the consuming
  /// repo's analysis gate, zuraffa_codegen#643).
  String emitTest(PresentationTestSpec spec, {String? packageName}) {
    if (spec.visual) {
      return const PresentationVisualTestEmitter().emit(
        spec,
        packageName: packageName,
      );
    }
    return _emitDocumentTest(spec, packageName: packageName);
  }

  String _emitDocumentTest(PresentationTestSpec spec, {String? packageName}) =>
      CodeBuilderFactory.emit(
        Library(
          (b) => b
            ..directives.addAll([
              Directive.import('dart:convert'),
              Directive.import('dart:io'),
              Directive.import('package:test/test.dart'),
              Directive.import(spec.registryImport(packageName: packageName)),
            ])
            ..body.add(
              Method(
                (m) => m
                  ..name = 'main'
                  ..returns = refer('void')
                  ..body = Code(_mainBody(spec)),
              ),
            ),
        ),
      );

  String _mainBody(PresentationTestSpec spec) =>
      '''
  group('${_stringLiteral(spec.groupName)}', () {
    late Map<String, Object?> screen;

    /// Every node's contractId mapped to its nodeType, in document order.
    Map<String, String> contractIdsByNodeType(
      Object? node,
      Map<String, String> into,
    ) {
      if (node is! Map<Object?, Object?>) return into;
      final contractId = node['contractId'];
      final nodeType = node['nodeType'];
      if (contractId is String && nodeType is String) {
        into[contractId] = nodeType;
      }
      for (final value in node.values) {
        if (value is List<Object?>) {
          for (final item in value) {
            contractIdsByNodeType(item, into);
          }
        } else {
          contractIdsByNodeType(value, into);
        }
      }
      return into;
    }

    setUpAll(() {
      screen = jsonDecode(
        File('${_stringLiteral(spec.screenPath)}').readAsStringSync(),
      ) as Map<String, Object?>;
    });

    test('is a v8 UiScreenDocument', () {
      expect(screen['schemaVersion'], ${spec.registryClass}.schemaVersion);
      expect(screen['screenId'], ${spec.registryClass}.screenId);
      expect(screen['root'], isA<Map<Object?, Object?>>());
    });

    test('every node carries a unique contractId', () {
      final seen = <String>{};
      var count = 0;
      void walk(Object? node) {
        if (node is! Map<Object?, Object?>) return;
        // Opaque data maps (node properties copied verbatim) are not nodes:
        // only a map that declares a nodeType carries a contractId.
        final nodeType = node['nodeType'];
        if (nodeType is String) {
          final contractId = node['contractId'];
          expect(
            contractId,
            isA<String>(),
            reason: 'node \$nodeType has no contractId',
          );
          expect(
            seen.add(contractId as String),
            isTrue,
            reason: 'duplicate contractId \$contractId',
          );
          count++;
        }
        for (final value in node.values) {
          if (value is List<Object?>) {
            for (final item in value) {
              walk(item);
            }
          } else {
            walk(value);
          }
        }
      }

      walk(screen['root']);
      expect(count, greaterThan(0));
    });

    test('the codec registry covers every contractId', () {
      final byContractId = contractIdsByNodeType(
        screen['root'],
        <String, String>{},
      );
      expect(${spec.registryClass}.codecs, equals(byContractId));
    });
  });''';

  /// [value] escaped for a single-quoted Dart string literal.
  ///
  /// A path or group name may contain `$` or `'`; spliced raw into the
  /// generated source they would interpolate or terminate the literal.
  static String _stringLiteral(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$');
}
