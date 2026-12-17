import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/type_import_resolution.dart';

/// The verdict value the resolver returns: what a caller reads to emit one
/// import per resolved library and to report the rest.
void main() {
  group('TypeImportResolution', () {
    test('empty resolves nothing and is complete', () {
      expect(TypeImportResolution.empty.imports, isEmpty);
      expect(TypeImportResolution.empty.importUris, isEmpty);
      expect(TypeImportResolution.empty.unresolved, isEmpty);
      expect(TypeImportResolution.empty.ambiguous, isEmpty);
      expect(TypeImportResolution.empty.isComplete, isTrue);
    });

    test('importUris deduplicates and sorts the resolved libraries', () {
      const resolution = TypeImportResolution(
        imports: {
          'RefreshListingIntent': 'package:shop_app/src/b/intent.dart',
          'Listing': 'package:shop_app/src/b/intent.dart',
          'FetchedDocument': 'package:shop_app/src/a/document.dart',
        },
      );

      expect(resolution.importUris, [
        'package:shop_app/src/a/document.dart',
        'package:shop_app/src/b/intent.dart',
      ]);
      expect(resolution.isComplete, isTrue);
    });

    test('an unresolved or ambiguous name makes the resolution incomplete', () {
      const unresolved = TypeImportResolution(
        imports: {},
        unresolved: ['Missing'],
      );
      const ambiguous = TypeImportResolution(
        imports: {},
        ambiguous: {
          'Two': ['package:shop_app/a.dart', 'package:shop_app/b.dart'],
        },
      );

      expect(unresolved.isComplete, isFalse);
      expect(ambiguous.isComplete, isFalse);
    });
  });
}
