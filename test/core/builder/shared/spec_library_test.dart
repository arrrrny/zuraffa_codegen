import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

/// The typed `Reference` seam every emitter goes through, plus the canonical
/// package URIs it can name.
///
/// Every symbol a generated part references is resolved here, so a wrong URI
/// (or a Layer 2 source that names a Layer 3 import directly) is caught in one
/// place instead of at the consumer's compile.
void main() {
  group('SpecUrls', () {
    test('Layer 1 is the kernel barrel', () {
      expect(SpecUrls.zuraffaCore, 'package:zuraffa_core/zuraffa_core.dart');
    });

    test('the kernel testing surface keeps its own URI', () {
      expect(SpecUrls.zuraffaCoreTesting, 'package:zuraffa_core/testing.dart');
    });

    test('the zorphy annotations keep their own URI', () {
      expect(
        SpecUrls.zorphyAnnotation,
        'package:zorphy_annotation/zorphy_annotation.dart',
      );
    });

    test('the GraphQL runtime keeps its own URI', () {
      expect(
        SpecUrls.zuraffaGraphql,
        'package:zuraffa_graphql/zuraffa_graphql.dart',
      );
    });

    test('Layer 3 packages are the generated application packages', () {
      expect(SpecUrls.zuraffa, 'package:zuraffa/zuraffa.dart');
      expect(
        SpecUrls.zuraffaFlutter,
        'package:zuraffa_flutter/zuraffa_flutter.dart',
      );
    });

    test('the navigation runtime is declared once', () {
      expect(SpecUrls.goRouter, 'package:go_router/go_router.dart');
    });

    test('the TUI runtime is declared once', () {
      expect(SpecUrls.zuraffaTui, 'package:zuraffa_tui/zuraffa_tui.dart');
    });

    test('every URI is a package: URI', () {
      for (final uri in [
        SpecUrls.zuraffaCore,
        SpecUrls.zuraffaCoreTesting,
        SpecUrls.zorphyAnnotation,
        SpecUrls.zuraffaGraphql,
        SpecUrls.zuraffa,
        SpecUrls.zuraffaFlutter,
        SpecUrls.goRouter,
      ]) {
        expect(uri, startsWith('package:'));
        expect(uri, endsWith('.dart'));
      }
    });

    test('the URIs are distinct', () {
      expect({
        SpecUrls.zuraffaCore,
        SpecUrls.zuraffaCoreTesting,
        SpecUrls.zorphyAnnotation,
        SpecUrls.zuraffaGraphql,
        SpecUrls.zuraffa,
        SpecUrls.zuraffaFlutter,
        SpecUrls.goRouter,
      }, hasLength(7));
    });
  });

  group('SpecLibrary', () {
    test('zuraffaCore builds a Layer 1 reference', () {
      final ref = SpecLibrary.zuraffaCore('ZfaStore');
      expect(ref, isA<Reference>());
      expect(ref.symbol, 'ZfaStore');
      expect(ref.url, SpecUrls.zuraffaCore);
    });

    test('zuraffaCoreTesting builds a kernel testing-surface reference', () {
      final ref = SpecLibrary.zuraffaCoreTesting('MockScenarioPolicy');
      expect(ref.symbol, 'MockScenarioPolicy');
      expect(ref.url, SpecUrls.zuraffaCoreTesting);
    });

    test('zorphyAnnotation builds an annotation reference', () {
      final ref = SpecLibrary.zorphyAnnotation('ZorphyState');
      expect(ref.symbol, 'ZorphyState');
      expect(ref.url, SpecUrls.zorphyAnnotation);
    });

    test('zuraffa and zuraffaFlutter build Layer 3 references', () {
      expect(SpecLibrary.zuraffa('ZfaApp').url, SpecUrls.zuraffa);
      expect(
        SpecLibrary.zuraffaFlutter('ZfaWidget').url,
        SpecUrls.zuraffaFlutter,
      );
    });

    test('zorphyField is the typed ZorphyField reference', () {
      final ref = SpecLibrary.zorphyField();
      expect(ref.symbol, 'ZorphyField');
      expect(ref.url, SpecUrls.zorphyAnnotation);
    });

    test('every helper carries the symbol it was asked for', () {
      expect(SpecLibrary.zuraffaCore('ZfaSignal').symbol, 'ZfaSignal');
      expect(SpecLibrary.zuraffa('ZfaController').symbol, 'ZfaController');
      expect(SpecLibrary.zuraffaFlutter('ZfaView').symbol, 'ZfaView');
    });
  });
}
