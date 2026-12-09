/// A runnable tour of the `zuraffa_codegen` public surface.
///
/// The generator's job is to turn `zuraffa_core` descriptors into Dart source.
/// This program exercises the one surface that does that without writing to a
/// project on disk — the symbol catalog ([ZfaCatalog]) — and prints exactly the
/// JSON `dart run zuraffa_codegen:zfa catalog --json` prints.
///
/// Every step also *checks* its result, so the program is a test as much as a
/// demo: it exits non-zero the moment the catalog stops behaving the way this
/// file claims.
///
///     cd example && dart pub get && dart run
library;

import 'dart:io';

import 'package:zuraffa_codegen/zuraffa_codegen.dart';

/// The entity this tour describes: the shape a `@ZorphyEntity` class resolves
/// to, with its principal key and fields.
// #region entity
final ZfaEntitySymbol _product = ZfaEntitySymbol.fromTrusted(
  name: 'Product',
  principalKey: 'id',
  fields: [
    ZfaFieldSymbol.fromTrusted(name: 'id', valueType: 'String'),
    ZfaFieldSymbol.fromTrusted(name: 'name', valueType: 'String'),
    ZfaFieldSymbol.fromTrusted(name: 'price', valueType: 'double'),
  ],
);
// #endregion entity

void main() {
  // 1. The registry: every built-in emitter the generator ships with, with
  //    empty inputs. It fixes the contractIds and capabilities a consumer can
  //    rely on; the symbols come from the resolved input below.
  final registry = zfaDefaultRegistry();

  // 2. The symbols a build resolves for one entity and one typed route.
  // #region catalog
  final catalog = ZfaCatalog.fromSymbols(
    registry: registry,
    input: ZfaCatalogInput(
      entities: [_product],
      routes: [
        ZfaRouteSymbol.fromTrusted(
          className: 'ProductDetailView',
          path: '/products/:id',
        ),
      ],
    ),
  );
  // #endregion catalog

  // 3. The catalog is the discoverability surface an agent reads to learn what
  //    a build can emit — here, as indented JSON.
  stdout.writeln(catalog.toJsonString());

  _check(registry, catalog);
}

/// Reports a broken invariant: the tour fails loudly instead of passing
/// vacuously.
Never _fail(String message) => throw StateError(message);

/// Asserts the invariants this example documents, then reports the outcome.
void _check(PluginRegistry registry, ZfaCatalog catalog) {
  if (registry.plugins.isEmpty) {
    _fail('the default registry registered no plugins');
  }

  // One contractId per plugin, sorted and unique: the determinism the golden
  // tests pin for emitted source starts here.
  final ids = catalog.contractIds;
  if (ids.isEmpty || ids.toSet().length != ids.length) {
    _fail('contractIds must be a non-empty, duplicate-free set');
  }
  final sortedIds = [...ids]..sort();
  if (sortedIds.join(',') != ids.join(',')) {
    _fail('contractIds must be sorted (deterministic output)');
  }

  // `<Entity>Repository` and the three data sources are derived from the entity
  // name, never declared separately — so they must appear for `Product`.
  final entity = catalog.entities.single;
  if (entity['name'] != 'Product' || entity['principalKey'] != 'id') {
    _fail('expected the Product entity keyed by id, got $entity');
  }
  const derived = [
    'ProductRepository',
    'LocalProductDataSource',
    'MockProductDataSource',
    'RemoteProductDataSource',
  ];
  for (final symbol in derived) {
    if (!catalog.repositories.contains(symbol) &&
        !catalog.datasources.contains(symbol)) {
      _fail('$symbol was not derived from the Product entity');
    }
  }

  final route = catalog.routes.single;
  if (route['className'] != 'ProductDetailView' ||
      route['path'] != '/products/:id') {
    _fail('expected the ProductDetailView route, got $route');
  }

  // Same input in, byte-identical output out: the catalog is rebuilt from
  // scratch and compared to the run above, exactly as the generator's golden
  // tests compare emitted source.
  final rebuilt = ZfaCatalog.fromSymbols(
    registry: registry,
    input: ZfaCatalogInput(
      entities: [_product],
      routes: [
        ZfaRouteSymbol.fromTrusted(
          className: 'ProductDetailView',
          path: '/products/:id',
        ),
      ],
    ),
  );
  if (rebuilt.toJsonString() != catalog.toJsonString()) {
    _fail('the same input produced two different catalogs');
  }

  stdout.writeln('');
  stdout.writeln(
    'ALL CHECKS PASSED — zuraffa_codegen $packageVersion, '
    '${catalog.contractIds.length} plugins, '
    '${catalog.repositories.length} repositories, '
    '${catalog.datasources.length} data sources.',
  );
}
