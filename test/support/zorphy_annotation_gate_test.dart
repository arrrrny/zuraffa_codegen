import 'package:test/test.dart';

import 'zorphy_annotation_gate.dart';

/// The Layer 0 allowlist audit (zuraffa_codegen#734): the `show` list the
/// Layer 3 facade re-exports from `zorphy_annotation` is not trusted by hand,
/// it is checked against the package's pinned public surface.
void main() {
  group('parseZorphyAnnotationApiTxt', () {
    test('collects top-level entries and ignores nested members', () {
      const source = '''
environment:
  sdk: ^3.13.0
package:zorphy_annotation/zorphy_annotation.dart:
  AlwaysMatch (class<TEntity> extends Filter<TEntity>):
    new (const constructor: AlwaysMatch<TEntity> Function())
    matches (method: bool Function(TEntity))
  ZorphyEntity (class extends Object):
    new (const constructor: ZorphyEntity Function({String? name}))
    name (getter: String?)
  zorphyCollectionEquals (function: bool Function(Object?, Object?))
''';

      expect(parseZorphyAnnotationApiTxt(source), <String>{
        'AlwaysMatch',
        'ZorphyEntity',
        'zorphyCollectionEquals',
      });
    });

    test('an environment key is not a symbol', () {
      // `  sdk: ^3.13.0` sits at the same indentation as an entry but is not
      // `name (signature)`.
      expect(
        parseZorphyAnnotationApiTxt('environment:\n  sdk: ^3.13.0\n'),
        isEmpty,
      );
    });
  });

  group('auditZorphyAnnotationAllowlist', () {
    test('names every entry the surface does not export', () {
      expect(
        auditZorphyAnnotationAllowlist(
          allowlist: <String>['ZorphyEntity', 'ZorphyGone', 'ZorphyTypo'],
          surface: <String>{'ZorphyEntity', 'ZorphyPatch'},
        ),
        <String>['ZorphyGone', 'ZorphyTypo'],
      );
    });

    test('a fully exported allowlist has no finding', () {
      expect(
        auditZorphyAnnotationAllowlist(
          allowlist: <String>['ZorphyEntity'],
          surface: <String>{'ZorphyEntity', 'ZorphyPatch'},
        ),
        isEmpty,
      );
    });
  });
}
