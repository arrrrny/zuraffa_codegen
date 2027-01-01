import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/app_composition_factory.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';

import '../support/emitted_facade_gate.dart';
import '../support/zuraffa_core_gate.dart';

/// Issue #1867 regression: the generated xray seed seam
/// (`zfaXraySeedStoreJson`) must seed a CONCRETE entity through the runtime's
/// concrete-aware path (`ZfaStore.seedFromWire`, zuraffa_core#558) without
/// collapsing the concrete mapper to the base type
/// (`'(Product) => String'` is not a subtype of
/// `'(ZorphyEntityBase<Object?>) => Object?'`).
///
/// Issue #2142 adds the companion: the generated xray query seam
/// (`zfaXrayQueryStoreJson`) must order a CONCRETE descriptor by WIRE values
/// (not the runtime `Field.getValue`, which throws the covariant-return
/// TypeError) and must REJECT a malformed `and`/`or` filter and an unknown
/// `orderBy` pointer instead of silently continuing.
///
/// The emitter generates a real app, materializes it in a throwaway package
/// against the resolved `zuraffa_core`, installs the generated seam with a
/// store holding concrete descriptors, seeds through the GENERATED probe, and
/// reads back asserting the concrete instances and the query verdicts survive.
/// The fixture entity/descriptor and the fake navigation are self-contained
/// (plain Dart, copied from zuraffa_core's test-double shape) because
/// zuraffa_core's key/polymorphic mixins live in its test support, not its
/// public API.
void main() {
  test(
    'generated xray seed path seeds a concrete entity with no base collapse',
    () async {
      await _runGeneratedApp(
        _concreteSeedTestSource,
        why: 'the generated xray seed path did not seed a concrete entity concretely',
      );
    },
  );

  test('generated xray query store orders a concrete descriptor by wire and '
      'rejects malformed filters/unknown pointers (#2142)', () async {
    await _runGeneratedApp(
      _concreteQueryTestSource,
      why:
          'the generated xray query store did not order by wire or reject '
          'malformed filters/unknown pointers on a concrete descriptor',
    );
  });
}

Future<void> _runGeneratedApp(String testSource, {required String why}) async {
  final project = Directory.systemTemp.createTempSync('zcg_xray_query_');
  addTearDown(() {
    if (project.existsSync()) project.deleteSync(recursive: true);
  });
  final facadeWorkspace = Directory.systemTemp.createTempSync(
    'zcg_xray_facade_',
  );
  addTearDown(() {
    if (facadeWorkspace.existsSync()) {
      facadeWorkspace.deleteSync(recursive: true);
    }
  });

  // 1. Generate a minimal app (which carries the xray seam) into the
  //    throwaway package, stamped for the resolved kernel.
  const manifest = AppManifest(
    name: 'zcg_xray_seed_concrete',
    persistence: StorePersistence.inMemory,
    capabilities: [],
    syncTransport: 'none',
    cachePolicy: 'none',
    tasks: [],
    routes: [AppRouteSpec(name: 'Home', path: '/')],
    plugins: [],
  );
  for (final operation
      in const AppCompositionFactory()
          .emit(manifest, coreVersion: resolvedCoreVersion())
          .operations) {
    final target = File(p.join(project.path, operation.path));
    target.parent.createSync(recursive: true);
    target.writeAsStringSync(operation.content!);
  }

  // 2. Resolve the emitted app against this checkout's layer line (zuraffa
  //    facade + zuraffa_core + the zorphy pair), exactly as the compiles-clean
  //    gate does, so the generated seam resolves.
  final roots = resolvedLayerLineRoots();
  if (roots == null) {
    fail('zuraffa / zuraffa_core not resolvable from package_config.json');
  }
  final emitted = emitFacade(
    workspace: facadeWorkspace,
    coreRoot: roots.zuraffaCore,
  );
  overrideLayerLine(
    project,
    zuraffaRoot: emitted.facade,
    zuraffaCoreRoot: roots.zuraffaCore,
  );
  final zorphy = resolvedZorphyRoots();
  if (zorphy == null) {
    fail('zorphy / zorphy_annotation not resolvable from package_config.json');
  }
  overrideZorphyPair(
    project,
    zorphyRoot: zorphy.zorphy,
    zorphyAnnotationRoot: zorphy.zorphyAnnotation,
  );

  // 3. Write the custom test and run it through the gate.
  File(p.join(project.path, 'test/generated_test.dart'))
      .writeAsStringSync(testSource);

  final environment = <String, String>{};
  final pubCache = Platform.environment['PUB_CACHE'];
  if (pubCache != null && pubCache.isNotEmpty) {
    environment['PUB_CACHE'] = pubCache;
  }
  _runStep(project, environment, [
    'pub',
    'get',
  ], why: 'the emitted app does not resolve');
  _runStep(
    project,
    environment,
    ['analyze', '--fatal-infos'],
    why: 'the generated seam + fixture do not analyze against the resolved kernel',
  );
  _runStep(project, environment, [
    'test',
    '-j',
    '2',
    'test/generated_test.dart',
  ], why: why);
}

void _runStep(
  Directory project,
  Map<String, String> environment,
  List<String> step, {
  required String why,
}) {
  final result = Process.runSync(
    Platform.resolvedExecutable,
    step,
    workingDirectory: project.path,
    environment: environment,
    runInShell: false,
  );
  expect(
    result.exitCode,
    0,
    reason:
        '$why (`dart ${step.join(' ')}` in ${project.path})\n'
        '${result.stdout}\n${result.stderr}',
  );
}

// ---------------------------------------------------------------------------
// Generated-source pieces. The seed source is the ORIGINAL generated file
// (header + seed main) unchanged; the query source prepends the same header
// plus a small enum entity and the #2142 query main.
// ---------------------------------------------------------------------------

const String _generatedHeader = r'''
import 'dart:convert';

import 'package:test/test.dart';
// `zuraffa_core` re-exports the whole zorphy_annotation library, so the
// generated test needs no direct zorphy_annotation import — carrying one is an
// `unnecessary_import` that fails `--fatal-infos` (the sweep command's gate).
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zcg_xray_seed_concrete/src/xray/zfa_xray.dart';

/// A concrete entity (the issue's `Product` shape). `toWire` gets the
/// documented default via [_SeedPolymorphic]; the kernel never encodes an
/// entity through the base type in this path.
class _SeedProduct with _SeedPolymorphic implements ZorphyEntityBase<String> {
  const _SeedProduct({required this.id, required this.name, required this.price});

  final String id;
  final String name;
  final double price;

  _SeedProduct copyWith({String? id, String? name, double? price}) =>
      _SeedProduct(
        id: id ?? this.id,
        name: name ?? this.name,
        price: price ?? this.price,
      );

  @override
  bool operator ==(Object other) =>
      other is _SeedProduct &&
      other.id == id &&
      other.name == name &&
      other.price == price;

  @override
  int get hashCode => Object.hash(id, name, price);

  @override
  String toString() => '_SeedProduct($id, $name, $price)';
}

/// The wire default zorphy emits for a polymorphic base (see
/// `ZorphyPolymorphicDoubles`); inlined here because that mixin is test-only.
mixin _SeedPolymorphic implements ZorphyWireEncodable {
  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      const <String, Object?>{};
}

/// The single-key members `ZorphyEntityDescriptor` gained in zorphy_annotation
/// 3.3.3 (see zuraffa_core's `SingleKeyDescriptorDoubles`), inlined because
/// that mixin is test-only. Derived bodies route through [principalKeyOf].
mixin _SeedSingleKey<T extends ZorphyEntityBase<Object?>>
    implements ZorphySingleKeyDescriptor<T> {
  @override
  ZorphyDescriptorField<T, Object?> get principalKeyField;

  @override
  String get typeName;

  @override
  Object principalKeyOf(T entity);

  @override
  List<ZorphyDescriptorField<T, Object?>> get principalKeyFields => <ZorphyDescriptorField<T, Object?>>[
        principalKeyField,
      ];

  @override
  List<ZorphyIndex<T>> get indexes => <ZorphyIndex<T>>[];

  @override
  Map<String, Object?> encodeKey(T entity) =>
      <String, Object?>{principalKeyField.name: principalKeyOf(entity)};

  @override
  ZorphyBoundaryResult<Object?> decodeKey(Map<String, Object?> key) {
    final value = key[principalKeyField.name];
    if (value == null) {
      return BoundaryErr<Object?>(
        targetType: typeName,
        violations: <FieldViolation>[
          FieldViolation(
            path: '/${principalKeyField.name}',
            expected: principalKeyField.name,
            actual: 'null',
            code: 'missing_principal_key',
          ),
        ],
      );
    }
    return BoundaryOk<Object?>(value);
  }

  @override
  ZorphyBoundaryResult<void> validateKey(T entity) => const BoundaryOk<void>(null);

  @override
  String keyDigest(T entity) =>
      _keySegment(principalKeyField.name, principalKeyOf(entity));

  /// One identity segment of the generated digest: `name^@tag value`.
  ///
  /// Length-prefixed so `{'ab': 'c'}` and `{'a': 'bc'}` never collide, and
  /// tagged `=` / `~` so a null component cannot collide with the text
  /// `'~null'`. Mirrors the generator's private helper byte for byte; the null
  /// check lives here on the `Object?` parameter, not inline on the non-nullable
  /// `principalKeyOf` result (which throws rather than returns null).
  static String _keySegment(String field, Object? value) {
    final String text = value == null ? '' : value.toString();
    final String tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  @override
  Object? keyComponent(T entity, String field) {
    final encoded = encodeKey(entity);
    return encoded.containsKey(field) ? encoded[field] : null;
  }
}

/// The descriptor for [_SeedProduct] — the shape the code generator emits as
/// the entity's descriptor. Registered under typeName `Product` so the generated
/// seam queries it by that name.
class _SeedProductDescriptor with _SeedSingleKey<_SeedProduct>
    implements ZorphyEntityDescriptor<_SeedProduct> {
  const _SeedProductDescriptor();

  static final _SeedProductDescriptor instance = _SeedProductDescriptor();

  static final ZorphyDescriptorField<_SeedProduct, Object?> _id = ZorphyDescriptorField<_SeedProduct, Object?>(
    'id',
    (entity) => entity.id,
    (entity, value) => entity.copyWith(id: value as String),
  );

  static final ZorphyDescriptorField<_SeedProduct, Object?> _name =
      ZorphyDescriptorField<_SeedProduct, Object?>(
    'name',
    (entity) => entity.name,
    (entity, value) => entity.copyWith(name: value as String),
  );

  static final ZorphyDescriptorField<_SeedProduct, Object?> _price =
      ZorphyDescriptorField<_SeedProduct, Object?>(
    'price',
    (entity) => entity.price,
    (entity, value) => entity.copyWith(price: (value as num).toDouble()),
  );

  @override
  ZorphyBoundaryResult<void> validateKey(_SeedProduct entity) =>
      const BoundaryOk<void>(null);

  @override
  String get typeName => 'Product';

  @override
  int get schemaVersion => 1;

  @override
  Map<String, Object?> Function(Map<String, Object?> _, int _)?
  get migrateWire => null;

  @override
  ZorphyDescriptorField<_SeedProduct, Object?> get principalKeyField => _id;

  @override
  List<ZorphyDescriptorField<_SeedProduct, Object?>> get fields =>
      <ZorphyDescriptorField<_SeedProduct, Object?>>[_id, _name, _price];

  @override
  ZorphyPatch<_SeedProduct> diff(_SeedProduct previous, _SeedProduct next) =>
      _SeedPatch(<String, Object?>{
        'id': next.id,
        'name': next.name,
        'price': next.price,
      });

  @override
  _SeedProduct applyPatch(_SeedProduct entity, ZorphyPatch<_SeedProduct> patch) =>
      patch.apply(entity);

  @override
  Map<String, Object?> toWire(_SeedProduct entity) => <String, Object?>{
        'id': entity.id,
        'name': entity.name,
        'price': entity.price,
      };

  @override
  ZorphyBoundaryResult<_SeedProduct> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    final id = raw['id'];
    final name = raw['name'];
    final price = raw['price'];
    if (id is String && name is String && price is num) {
      return BoundaryOk<_SeedProduct>(
        _SeedProduct(id: id, name: name, price: price.toDouble()),
      );
    }
    return BoundaryErr<_SeedProduct>(
      targetType: 'Product',
      violations: const <FieldViolation>[],
    );
  }

  @override
  Object principalKeyOf(_SeedProduct entity) => entity.id;

  @override
  ZorphyDescriptorField<_SeedProduct, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.replaceFirst('/', '');
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  @override
  Set<String> conflictingPaths(
    ZorphyPatch<_SeedProduct> a,
    ZorphyPatch<_SeedProduct> b,
  ) =>
      a.conflictingPaths(b);

  @override
  ZorphyPatch<_SeedProduct> composePatches(
    ZorphyPatch<_SeedProduct> base,
    ZorphyPatch<_SeedProduct> next,
  ) =>
      base.compose(next);
}

/// A minimal patch over [_SeedProduct] (the test double for a generated
/// `<Entity>Patch`).
class _SeedPatch implements ZorphyPatch<_SeedProduct> {
  const _SeedPatch(this.changes);

  final Map<String, Object?> changes;

  @override
  bool get isEmpty => changes.isEmpty;

  @override
  bool get isNotEmpty => !isEmpty;

  @override
  Set<String> get changedPaths =>
      <String>{for (final key in changes.keys) '/$key'};

  @override
  _SeedProduct apply(_SeedProduct target) => _SeedProduct(
        id: changes['id'] as String? ?? target.id,
        name: changes['name'] as String? ?? target.name,
        price: (changes['price'] as num?)?.toDouble() ?? target.price,
      );

  @override
  ZorphyPatch<_SeedProduct> compose(covariant ZorphyPatch<_SeedProduct> next) =>
      next;

  @override
  ZorphyPatch<_SeedProduct> invert(_SeedProduct before) =>
      const _SeedPatch(<String, Object?>{});

  @override
  Map<String, Object?> toWire() => changes;
}

/// A minimal navigation port; the seed/query probes never navigate, so the
/// command members are never invoked (they answer a failed future if ever
/// touched) and the getters answer minimal valid state for the install bind.
class _FakeNavigation implements ZfaNavigationPort {
  @override
  ZfaRouteState get currentState => const ZfaRouteState(
        location: '/',
        path: '/',
        matchedLocation: '/',
      );

  @override
  List<ZfaRouteState> get windowStates => <ZfaRouteState>[];

  @override
  Stream<ZfaRouteState> get stateStream =>
      Stream<ZfaRouteState>.fromIterable(<ZfaRouteState>[]);

  @override
  Future<Result<void, AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) =>
      _unreachable();

  @override
  Future<Result<void, AppFailure>> pushNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) =>
      _unreachable();

  @override
  Future<Result<void, AppFailure>> replaceNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) =>
      _unreachable();

  @override
  Future<Result<void, AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) =>
      _unreachable();

  @override
  Future<Result<void, AppFailure>> openDeepLink(
    Uri uri, {
    required ZfaContext context,
  }) =>
      _unreachable();

  @override
  Future<Result<void, AppFailure>> pop(ZfaContext context) => _unreachable();

  @override
  Future<void> dispose() async {}

  Future<Result<void, AppFailure>> _unreachable() async =>
      throw UnimplementedError('the probe does not navigate');
}
''';

const String _seedMain = r'''
void main() {
  group('xray concrete seed regression (#1867)', () {
    test('seeding a concrete entity through the generated xray seed path keeps '
        'it concrete (no base collapse)', () {
      final store = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
          _SeedProductDescriptor.instance,
        ]),
      );
      zfaXrayInstall(
        store: store,
        navigation: _FakeNavigation(),
      );

      final answer = jsonDecode(
        zfaXraySeedStoreJson(
          '{"store":"Product","records":[{"id":"p1","name":"lamp","price":9.99}]}',
        ),
      ) as Map<String, Object?>;
      expect(answer['failure'], isNull, reason: '$answer');
      expect(answer['seeded'], 1);

      // The exact collapse the issue reports: reading back through the
      // CONCRETE descriptor must yield a concrete _SeedProduct with its
      // concrete values — not a base-typed entity.
      final read = store.read(_SeedProductDescriptor.instance, 'p1');
      expect(read, isA<_SeedProduct>());
      expect(read, _SeedProduct(id: 'p1', name: 'lamp', price: 9.99));
    });
  });
}
''';

/// A second concrete entity carrying an ENUM field, used only by the #2142
/// query source: ordering by it must go through the wire value (the enum name
/// string), not the raw enum, which fails `Comparable` on the concrete
/// descriptor.
const String _enumDoubles = r'''

enum _SeedLevel { cheap, mid, pricy }

class _SeedEnum with _SeedPolymorphic implements ZorphyEntityBase<String> {
  const _SeedEnum({required this.id, required this.level});

  final String id;
  final _SeedLevel level;

  _SeedEnum copyWith({String? id, _SeedLevel? level}) =>
      _SeedEnum(id: id ?? this.id, level: level ?? this.level);

  @override
  bool operator ==(Object other) =>
      other is _SeedEnum && other.id == id && other.level == level;

  @override
  int get hashCode => Object.hash(id, level);

  @override
  String toString() => '_SeedEnum($id, $level)';
}

class _SeedEnumDescriptor with _SeedSingleKey<_SeedEnum>
    implements ZorphyEntityDescriptor<_SeedEnum> {
  const _SeedEnumDescriptor();

  static final _SeedEnumDescriptor instance = _SeedEnumDescriptor();

  static final ZorphyDescriptorField<_SeedEnum, Object?> _id =
      ZorphyDescriptorField<_SeedEnum, Object?>('id', (entity) => entity.id, (entity, value) => entity.copyWith(id: value as String));

  static final ZorphyDescriptorField<_SeedEnum, Object?> _level =
      ZorphyDescriptorField<_SeedEnum, Object?>('level', (entity) => entity.level, (entity, value) => entity.copyWith(level: value as _SeedLevel));

  @override
  ZorphyBoundaryResult<void> validateKey(_SeedEnum entity) =>
      const BoundaryOk<void>(null);

  @override
  String get typeName => 'Enum';

  @override
  int get schemaVersion => 1;

  @override
  Map<String, Object?> Function(Map<String, Object?> _, int _)?
  get migrateWire => null;

  @override
  ZorphyDescriptorField<_SeedEnum, Object?> get principalKeyField => _id;

  @override
  List<ZorphyDescriptorField<_SeedEnum, Object?>> get fields =>
      <ZorphyDescriptorField<_SeedEnum, Object?>>[_id, _level];

  @override
  ZorphyPatch<_SeedEnum> diff(_SeedEnum previous, _SeedEnum next) =>
      _SeedEnumPatch(<String, Object?>{'id': next.id, 'level': next.level.name});

  @override
  _SeedEnum applyPatch(_SeedEnum entity, ZorphyPatch<_SeedEnum> patch) =>
      patch.apply(entity);

  @override
  Map<String, Object?> toWire(_SeedEnum entity) => <String, Object?>{
        'id': entity.id,
        'level': entity.level.name,
      };

  @override
  ZorphyBoundaryResult<_SeedEnum> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    final id = raw['id'];
    final level = raw['level'];
    if (id is String && level is String) {
      for (final candidate in _SeedLevel.values) {
        if (candidate.name == level) {
          return BoundaryOk<_SeedEnum>(_SeedEnum(id: id, level: candidate));
        }
      }
    }
    return BoundaryErr<_SeedEnum>(
      targetType: 'Enum',
      violations: const <FieldViolation>[],
    );
  }

  @override
  Object principalKeyOf(_SeedEnum entity) => entity.id;

  @override
  ZorphyDescriptorField<_SeedEnum, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.replaceFirst('/', '');
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  @override
  Set<String> conflictingPaths(
    ZorphyPatch<_SeedEnum> a,
    ZorphyPatch<_SeedEnum> b,
  ) =>
      a.conflictingPaths(b);

  @override
  ZorphyPatch<_SeedEnum> composePatches(
    ZorphyPatch<_SeedEnum> base,
    ZorphyPatch<_SeedEnum> next,
  ) =>
      base.compose(next);
}

/// A minimal patch over [_SeedEnum] (the test double for a generated
/// `<Entity>Patch`).
class _SeedEnumPatch implements ZorphyPatch<_SeedEnum> {
  const _SeedEnumPatch(this.changes);

  final Map<String, Object?> changes;

  @override
  bool get isEmpty => changes.isEmpty;

  @override
  bool get isNotEmpty => !isEmpty;

  @override
  Set<String> get changedPaths =>
      <String>{for (final key in changes.keys) '/$key'};

  @override
  _SeedEnum apply(_SeedEnum target) => _SeedEnum(
        id: changes['id'] as String? ?? target.id,
        level: _SeedLevel.values.firstWhere(
          (l) => l.name == changes['level'],
          orElse: () => target.level,
        ),
      );

  @override
  ZorphyPatch<_SeedEnum> compose(covariant ZorphyPatch<_SeedEnum> next) =>
      next;

  @override
  ZorphyPatch<_SeedEnum> invert(_SeedEnum before) =>
      const _SeedEnumPatch(<String, Object?>{});

  @override
  Map<String, Object?> toWire() => changes;
}
''';

const String _queryMain = r'''
void main() {
  group('xray concrete query store regression (#2142)', () {
    test('orders a concrete descriptor by wire orderBy and rejects malformed '
        'and/or filters and unknown orderBy pointers', () {
      final store = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
          _SeedProductDescriptor.instance,
          _SeedEnumDescriptor.instance,
        ]),
      );
      zfaXrayInstall(store: store, navigation: _FakeNavigation());

      // Seed three concrete Products (distinct prices) and three concrete
      // Enums (distinct levels) through the generated seed probe.
      final seeded = jsonDecode(zfaXraySeedStoreJson(
        '{"store":"Product","records":['
        '{"id":"p1","name":"a","price":30},'
        '{"id":"p2","name":"b","price":10},'
        '{"id":"p3","name":"c","price":20}]}',
      )) as Map<String, Object?>;
      expect(seeded['failure'], isNull, reason: '$seeded');
      expect(seeded['seeded'], 3);

      final seededEnum = jsonDecode(zfaXraySeedStoreJson(
        '{"store":"Enum","records":['
        '{"id":"t1","level":"pricy"},'
        '{"id":"t2","level":"cheap"},'
        '{"id":"t3","level":"mid"}]}',
      )) as Map<String, Object?>;
      expect(seededEnum['failure'], isNull, reason: '$seededEnum');
      expect(seededEnum['seeded'], 3);

      // 1. orderBy over a CONCRETE descriptor must sort by the WIRE price and
      //    must not throw the covariant-return TypeError.
      final asc = jsonDecode(zfaXrayQueryStoreJson(
        '{"store":"Product","orderBy":[{"field":"/price","descending":false}]}',
      )) as Map<String, Object?>;
      expect(asc['failure'], isNull, reason: 'orderBy asc threw: ${asc['failure']}');
      final ascPrices = (asc['records'] as List)
          .map((r) => (r as Map)['value']['price'] as num)
          .toList();
      expect(ascPrices, [10, 20, 30]);

      // 2. descending orderBy.
      final desc = jsonDecode(zfaXrayQueryStoreJson(
        '{"store":"Product","orderBy":[{"field":"/price","descending":true}]}',
      )) as Map<String, Object?>;
      expect(desc['failure'], isNull, reason: 'orderBy desc threw: ${desc['failure']}');
      final descPrices = (desc['records'] as List)
          .map((r) => (r as Map)['value']['price'] as num)
          .toList();
      expect(descPrices, [30, 20, 10]);

      // 3. An ENUM-typed field must order by its wire value (the name string),
      //    not the raw enum, and must not throw on the concrete descriptor.
      //    Expected order is computed from the wire values so the assertion
      //    does not hardcode the wire spelling.
      final plainEnum = jsonDecode(zfaXrayQueryStoreJson(
        '{"store":"Enum"}',
      )) as Map<String, Object?>;
      expect(plainEnum['failure'], isNull, reason: 'plain enum read threw: ${plainEnum['failure']}');
      final byLevel = <String, String>{};
      for (final r in plainEnum['records'] as List) {
        final m = r as Map;
        byLevel[m['key'] as String] = (m['value'] as Map)['level'] as String;
      }
      final expectedEnumOrder = byLevel.keys.toList()
        ..sort((a, b) => byLevel[a]!.compareTo(byLevel[b]!));
      final enumSorted = jsonDecode(zfaXrayQueryStoreJson(
        '{"store":"Enum","orderBy":[{"field":"/level","descending":false}]}',
      )) as Map<String, Object?>;
      expect(enumSorted['failure'], isNull, reason: 'enum orderBy threw: ${enumSorted['failure']}');
      final enumIds = (enumSorted['records'] as List)
          .map((r) => (r as Map)['key'] as String)
          .toList();
      expect(enumIds, expectedEnumOrder,
          reason: 'enum orderBy must follow the wire order, got $enumIds want $expectedEnumOrder');

      // 4. A malformed and/or filter must be REJECTED with xray.request.where,
      //    not vacuously match every record.
      final badAnd = jsonDecode(zfaXrayQueryStoreJson(
        '{"store":"Product","where":[{"op":"and","filters":["bad"]}]}',
      )) as Map<String, Object?>;
      expect(badAnd['failure'], isNotNull,
          reason: 'malformed and/or must not vacuously match: $badAnd');
      expect((badAnd['failure'] as Map)['code'], 'xray.request.where');

      // 5. An unknown orderBy pointer must be REJECTED with
      //    xray.request.orderBy, not silently skipped.
      final unknown = jsonDecode(zfaXrayQueryStoreJson(
        '{"store":"Product","orderBy":[{"field":"/nope"}]}',
      )) as Map<String, Object?>;
      expect(unknown['failure'], isNotNull,
          reason: 'unknown orderBy must be rejected: $unknown');
      expect((unknown['failure'] as Map)['code'], 'xray.request.orderBy');

      // 6. Negative control: a valid where with no orderBy still returns the
      //    right records and no failure (unaffected behavior unchanged).
      final filtered = jsonDecode(zfaXrayQueryStoreJson(
        '{"store":"Product","where":[{"field":"/price","op":"gt","value":15}]}',
      )) as Map<String, Object?>;
      expect(filtered['failure'], isNull, reason: 'valid where threw: ${filtered['failure']}');
      final filteredPrices = (filtered['records'] as List)
          .map((r) => (r as Map)['value']['price'] as num)
          .toList();
      expect(filteredPrices, containsAll(<num>[20, 30]));
      expect(filteredPrices, isNot(contains(10)));
    });
  });
}
''';

final String _concreteSeedTestSource = '$_generatedHeader\n$_seedMain';

final String _concreteQueryTestSource =
    '$_generatedHeader\n$_enumDoubles\n$_queryMain';
