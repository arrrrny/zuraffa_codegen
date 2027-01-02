import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_slice_generator.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

void main() {
  test('imports only the member types the emitted contract names', () {
    final schema = SdlParser.parse(r'''
type Query { product: Product }
type Product { id: ID!, related(filter: Filter): [Product!]! }
input Filter { q: String }
''');
    final files = GraphqlSliceGenerator(schema: schema)
        .generate(const GraphqlSliceConfig(typeNames: {'Product', 'Filter'}));
    final product = files.firstWhere(
      (file) => file.path == 'types/product.dart',
    );
    final filter = files.firstWhere((file) => file.path == 'types/filter.dart');

    // The argument type is still generated (it stays in the closure) ...
    expect(filter.content, contains(r'abstract class $Filter'));
    // ... but the entity never names it, so it must not import it.
    expect(product.content, isNot(contains("import './filter.dart';")));
  });

  test('every generated slice file carries the canonical GENERATED header', () {
    final schema = SdlParser.parse(r'''
type Query { product(filter: Filter): Product }
type Product { id: ID!, status: Status }
input Filter { q: String }
enum Status { ACTIVE INACTIVE }
''');
    final files = GraphqlSliceGenerator(schema: schema).generate(
      GraphqlSliceConfig(
        documents: [
          GraphqlDocumentParser.parse(
            'query GetProduct { product { id status } }',
          ),
        ],
      ),
    );

    expect(files, isNotEmpty);
    for (final file in files) {
      expect(file.content, startsWith(generatedFileHeader), reason: file.path);
    }
  });

  test(
    'collapses the core umbrella import when the annotation surface is it',
    () {
      final schema = SdlParser.parse(r'''
type Query { product: Product }
type Product { id: ID!, price: Money! }
scalar Money
''');
      final files = GraphqlSliceGenerator(schema: schema).generate(
        const GraphqlSliceConfig(
          typeNames: {'Product'},
          coreVersion: '8.0.0-dev.69',
        ),
      );
      final product = files.firstWhere((f) => f.path == 'types/product.dart');
      expect(
        "import 'package:zuraffa_core/zuraffa_core.dart';"
            .allMatches(product.content)
            .length,
        1,
      );
    },
  );

  test(
    'strips the redundant zorphy_annotation import below dev.72 and keeps '
    'it for a ZorphyField file above dev.72',
    () {
      final schema = SdlParser.parse('''
type Query { discount: Discount plain: Plain }
type Discount { adjustmentSource: String!, amount: Money!, in: String! }
type Plain { amount: Money! }
scalar Money
''');
      const zorroImport =
          "import 'package:zorphy_annotation/zorphy_annotation.dart';";

      String discountAt(String coreVersion) => GraphqlSliceGenerator(
            schema: schema,
          ).generate(
            GraphqlSliceConfig(
              typeNames: {'Discount'},
              coreVersion: coreVersion,
            ),
          ).firstWhere((file) => file.path == 'types/discount.dart').content;

      // Below dev.72 the umbrella supplies every archetype including Field,
      // so the direct annotation import is redundant even for a ZorphyField
      // file: the import is stripped, the ZorphyField reference stays.
      final below = discountAt('8.0.0-dev.71');
      expect(below, contains("import 'package:zuraffa_core/zuraffa_core.dart';"));
      expect(below, contains('ZorphyField('));
      expect(below, isNot(contains(zorroImport)));

      // Above dev.72 the umbrella withholds Field, so a ZorphyField file keeps
      // the import it actually needs.
      final above = discountAt('8.0.0-dev.72');
      expect(above, contains(zorroImport));

      // Above dev.72, a file with no ZorphyField still strips.
      final plain = GraphqlSliceGenerator(schema: schema).generate(
        GraphqlSliceConfig(
          typeNames: {'Plain'},
          coreVersion: '8.0.0-dev.72',
        ),
      ).firstWhere((file) => file.path == 'types/plain.dart').content;
      expect(plain, contains("import 'package:zuraffa_core/zuraffa_core.dart';"));
      expect(plain, isNot(contains(zorroImport)));
    },
  );

  test('generated wire decoders are exempt from the ZFA004 purity rule', () {
    final schema = SdlParser.parse(r'''
type Query { activeOrder: ActiveOrderResult }
union ActiveOrderResult = Order | NoActiveOrderError
type Order { id: ID! }
type NoActiveOrderError { message: String! }
''');
    final files = GraphqlSliceGenerator(schema: schema)
        .generate(const GraphqlSliceConfig(typeNames: {'ActiveOrderResult'}));
    final union = files.firstWhere(
      (file) => file.path == 'types/active_order_result.dart',
    );

    // The file really is the generated wire plumbing the issue reports ...
    expect(union.content, contains('.fromWire('));
    expect(union.content, contains('.fromTrusted('));

    // ... and at a consumer's domain path it must not be graded as
    // hand-written: ZFA004 is the purity rule from the issue.
    final findings = const BoundaryHygieneAuditor().auditSource(
      source: union.content,
      filePath: 'lib/src/domain/entities/types/active_order_result.dart',
    );
    expect(
      findings.where((violation) => violation.rule == BoundaryRule.purity),
      isEmpty,
    );
  });

  test('an unknown typeName in typeNames is a hard ArgumentError', () {
    final schema = SdlParser.parse(
      'type Query { product: Product }\ntype Product { id: ID! }\n',
    );
    expect(
      () => GraphqlSliceGenerator(schema: schema)
          .generate(const GraphqlSliceConfig(typeNames: {'Product', 'Ghost'})),
      throwsArgumentError,
    );
  });

  test('a deprecated field does not pull its type into the slice', () {
    final schema = SdlParser.parse('''
type Query { product: Product }
type Product { id: ID!, old: LegacyType @deprecated }
type LegacyType { id: ID! }
''');
    final files = GraphqlSliceGenerator(schema: schema)
        .generate(const GraphqlSliceConfig(typeNames: {'Product'}));
    final paths = files.map((file) => file.path).toSet();
    // LegacyType is referenced only by the deprecated `old` field, which the
    // emitted contract omits, so it must not be generated into the slice.
    expect(paths, contains('types/product.dart'));
    expect(paths, isNot(contains('types/legacy_type.dart')));
  });

  test('the query root is not emitted as a generated entity', () {
    final schema = SdlParser.parse(
      'type Query { product: Product }\ntype Product { id: ID! }\n',
    );
    final files = GraphqlSliceGenerator(schema: schema)
        .generate(const GraphqlSliceConfig(typeNames: {'Query'}));
    final paths = files.map((file) => file.path).toSet();
    // The root is an operation root, not a generated entity type.
    expect(paths, isNot(contains('types/query.dart')));
  });
  test('typeNames null with documents still emits every generated type, '
      'not just the operation closure', () {
    final schema = SdlParser.parse(r'''
type Query { product: Product }
type Product { id: ID! }
type Orphaned { id: ID!, peer: Peer }
type Peer { id: ID! }
''');
    final files = GraphqlSliceGenerator(schema: schema).generate(
      GraphqlSliceConfig(
        documents: [
          GraphqlDocumentParser.parse('query GetProduct { product { id } }'),
        ],
      ),
    );
    final paths = {for (final file in files) file.path};

    // GraphqlSliceConfig.typeNames documents "null generates every
    // non-root type"; documents must not narrow that to the operation
    // closure and drop unreferenced types.
    expect(paths, contains('types/orphaned.dart'));
    expect(paths, contains('types/peer.dart'));
    expect(paths, contains('types/product.dart'));
  });

  test(
    'customFields insertion order does not change the emitted slice bytes',
    () {
      final schema = SdlParser.parse(r'''
type Query { a: A b: B }
type A { id: ID! customFields: JSON }
type B { id: ID! customFields: JSON }
scalar JSON
''');
      List<GraphqlGeneratedFile> generateIn(
        Map<String, Map<String, String>> customFields,
      ) => GraphqlSliceGenerator(schema: schema).generate(
        GraphqlSliceConfig(typeNames: {'A', 'B'}, customFields: customFields),
      );

      final alphabetical = generateIn({
        'A': {'alpha': 'String', 'beta': 'String'},
        'B': {'gamma': 'String'},
      });
      final reverse = generateIn({
        'B': {'gamma': 'String'},
        'A': {'beta': 'String', 'alpha': 'String'},
      });

      // Same paths, same order, same bytes, regardless of map insertion
      // order — the file set must be deterministic (AGENTS.md rule 3).
      expect(
        reverse.map((f) => [f.path, f.content]),
        alphabetical.map((f) => [f.path, f.content]),
      );
    },
  );
}
