import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_test_emitter.dart';

const _target = UseCaseTestTarget(
  name: 'NavigateUrlUseCase',
  intentType: 'NavigateUrlIntent',
  outputType: 'BrowserTabDocument',
  kind: UseCaseKind.use,
);

String emit({
  String useCasePath = 'lib/src/domain/usecases/navigate_url.dart',
  List<UseCaseTestTarget> useCases = const [_target],
  Map<String, String> typeImports = const {},
  String? packageName,
  String testRoot = 'test',
  bool flutter = false,
}) => CodeBuilderFactory.emit(
  const UseCaseTestEmitter().emitLibrary(
    useCasePath: useCasePath,
    useCases: useCases,
    typeImports: typeImports,
    packageName: packageName,
    testRoot: testRoot,
    flutter: flutter,
  ),
);

void main() {
  const emitter = UseCaseTestEmitter();

  group('UseCaseTestEmitter', () {
    test('pairs lib/src with the same path under test/', () {
      // AGENTS.md rule 11: lib/src/<path>.dart ↔ test/<path>_test.dart.
      expect(
        emitter.testPathFor('lib/src/domain/usecases/navigate_url.dart'),
        'test/domain/usecases/navigate_url_test.dart',
      );
      expect(
        emitter.testPathFor('lib/src/domain/usecases/checkout_order.dart'),
        'test/domain/usecases/checkout_order_test.dart',
      );
    });

    test('a package name makes the use-case import a package URI', () {
      final out = emit(packageName: 'browser_app');
      expect(
        out,
        contains(
          "import 'package:browser_app/src/domain/usecases/navigate_url.dart';",
        ),
      );
    });

    test('no package name falls back to a relative import', () {
      final out = emit();
      expect(
        out,
        contains(
          "import '../../../lib/src/domain/usecases/navigate_url.dart';",
        ),
      );
    });

    test('a declared test root moves the relative import with the file', () {
      // zuraffa_codegen#1249: the import is derived from the same paired path
      // the file is written to, so a consumer layout one directory deeper
      // gets one more `../` instead of an import that points a level short.
      final out = emit(testRoot: 'test/src');
      expect(
        out,
        contains(
          "import '../../../../lib/src/domain/usecases/navigate_url.dart';",
        ),
      );
    });

    test('pins the use archetype over the spec intent and output', () {
      final out = emit(
        typeImports: const {
          'NavigateUrlIntent':
              'package:browser_app/src/domain/intents/navigate_url_intent.dart',
          'BrowserTabDocument':
              'package:browser_app/src/domain/models/browser_tab_document.dart',
        },
      );
      expect(out, contains("group('NavigateUrlUseCase'"));
      expect(
        out,
        contains(
          'List<ZfaUseCase<NavigateUrlIntent, BrowserTabDocument>> proof',
        ),
      );
      expect(out, contains('<NavigateUrlUseCase>[];'));
      // A real assertion: `isA` reifies the list's element type at run time,
      // so it fails when the class stops implementing the archetype.
      expect(
        out.replaceAll(RegExp(r'\s+'), ''),
        contains(
          'isA<List<ZfaUseCase<NavigateUrlIntent,BrowserTabDocument>>>()',
        ),
      );
      expect(out, isNot(contains('expect(proof, isEmpty);')));
      // The named types are imported from the libraries the use case resolves,
      // never referenced bare.
      expect(
        out,
        contains(
          "import 'package:browser_app/src/domain/intents/navigate_url_intent.dart';",
        ),
      );
      expect(
        out,
        contains(
          "import 'package:browser_app/src/domain/models/browser_tab_document.dart';",
        ),
      );
      expect(out, contains("import 'package:zuraffa_core/zuraffa_core.dart';"));
    });

    test('each kind pins its own kernel base', () {
      for (final (kind, base) in const [
        (UseCaseKind.use, 'ZfaUseCase'),
        (UseCaseKind.sync, 'ZfaSyncUseCase'),
        (UseCaseKind.watch, 'ZfaStreamUseCase'),
      ]) {
        final out = emit(
          useCases: [
            UseCaseTestTarget(
              name: 'ActUseCase',
              intentType: 'ActIntent',
              outputType: 'ActOutput',
              kind: kind,
            ),
          ],
        );
        expect(
          out,
          contains('List<$base<ActIntent, ActOutput>> proof'),
          reason: 'kind ${kind.name} extends $base',
        );
      }
    });

    test('a durable use case pins the durable kernel base', () {
      final out = emit(
        useCases: const [
          UseCaseTestTarget(
            name: 'CheckoutOrderUseCase',
            intentType: 'CheckoutOrderIntent',
            outputType: 'CheckoutOrderOutput',
            kind: UseCaseKind.use,
            durable: true,
          ),
        ],
      );
      expect(
        out,
        contains(
          'List<ZfaDurableUseCase<CheckoutOrderIntent, '
          'CheckoutOrderOutput>>',
        ),
      );
      expect(out, contains('<CheckoutOrderUseCase>[];'));
      // The generated test text names the archetype it actually pins, not the
      // ephemeral kind label.
      expect(
        out,
        contains('extends the durable archetype over its intent and output'),
      );
    });

    test('emits no skipped TODO scaffold (zuraffa_codegen#1338)', () {
      // A skipped TODO asserts nothing and never runs: the scaffold either
      // asserts real behavior or is not generated.
      final out = emit();
      expect(out, isNot(contains('skip:')));
      expect(out, isNot(contains('TODO')));
      expect(out, isNot(contains("test('execute applies")));
    });

    test('imports flutter_test instead of test in a Flutter package '
        '(issue #518)', () {
      final out = emit(packageName: 'browser_app', flutter: true);
      expect(out, contains("import 'package:flutter_test/flutter_test.dart';"));
      expect(out, isNot(contains("import 'package:test/test.dart';")));
    });

    test('keeps package:test in a pure Dart package', () {
      final out = emit(packageName: 'browser_app');
      expect(out, contains("import 'package:test/test.dart';"));
      expect(out, isNot(contains('package:flutter_test')));
    });

    test('emission is deterministic', () {
      expect(emit(), equals(emit()));
    });
  });
}
