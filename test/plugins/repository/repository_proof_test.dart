import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// The store binding must pass `zfa proof check` on its own output
/// (zuraffa_codegen#231 acceptance).
///
/// The three codes the acceptance names are the ones this artifact can actually
/// get wrong:
///
///  * `ZFA005` — a use case or controller depending on a concrete datasource.
///    The data source's own field is `ZfaStoreAdapter<T>`, the interface, never
///    `SqliteStoreDataSource<T>`.
///  * `ZFA006` — a repository method that does not return `Result` with
///    `ZfaContext` last. Every one of the six keeps the contract's signature.
///  * `ZFA007` — a lifecycle boolean parameter. There is none.
///
/// `ZFA001` is asserted too, and it is why the concrete class is
/// `Store<Entity>DataSource` under `lib/src/data/datasources/` rather than the
/// issue's `Data<Entity>Repository`: a class implementing a `*Repository` that is
/// not named `*DataSource` inside a `datasources/` segment is exactly what
/// `ZFA001` rejects, and no other location passes it either.
void main() {
  const auditor = BoundaryHygieneAuditor();

  /// The codes the acceptance names, plus the class-shape rule that decides
  /// where the generated implementation lives.
  const forbidden = <String>{'ZFA001', 'ZFA005', 'ZFA006', 'ZFA007'};

  for (final MapEntry<String, String> golden in _goldens.entries) {
    test('${golden.key} raises no ZFA001/ZFA005/ZFA006/ZFA007', () {
      final source = File(
        'test/plugins/repository/fixtures/store_product/${golden.value}',
      ).readAsStringSync();

      final raised = auditor
          .auditSource(source: source, filePath: golden.key)
          .map((BoundaryViolation violation) => violation.code)
          .where(forbidden.contains)
          .toList();

      expect(raised, isEmpty, reason: 'raised $raised on ${golden.key}');
    });
  }
}

/// The three emitted files, keyed by the package path the auditor reads their
/// location from — the path is what `ZFA001` judges, so it must be the real one.
const Map<String, String> _goldens = <String, String>{
  'lib/src/domain/repositories/product_repository.dart':
      'src_domain_repositories_product_repository.dart.golden',
  'lib/src/data/datasources/store_product_data_source.dart':
      'src_data_datasources_store_product_data_source.dart.golden',
  'lib/src/di/product_registration.dart':
      'src_di_product_registration.dart.golden',
};
