/// The `entity` plugin: emits the v8 Zorphy archetype contracts and their
/// `@ZorphyIntent` command types for each requested entity.
///
/// Output is a plain annotated library with a `part '<stem>.zorphy.dart';`
/// directive and no legacy v2 `@Zorphy()` — zorphy's own build generates the
/// part from these annotations. The default path is
/// `lib/src/domain/entities/<snake>/<snake>.dart`; a caller-chosen [EntitySpec.path]
/// overrides it, and every spec sharing a path is emitted into ONE library, so a
/// polymorphic hierarchy (root + multi-level `implements` branches) is a single
/// file.
///
/// The emitted archetypes follow the zorphy 3.x contract (issue #122): the
/// abstract spec class carries the `$` prefix (`$Product`), declares abstract
/// getters rather than concrete fields, the library imports the annotations and
/// attaches the `.zorphy.dart` part, and every `@ZorphyIntent` states its
/// required `replaySafe` explicitly.
///
/// Issue #306 adds the value/union side: a `@ZorphyValue` hierarchy carries its
/// `discriminator` (`nodeType`), its `explicitSubTypes`, and multi-level
/// `implements $Parent` branches, and any archetype can be emitted at a
/// caller-chosen path.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../../core/ast/entity_field_resolver.dart' show ZorphyArchetype;
import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/common_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';
import '../../make/type_library_resolver.dart';
import 'entity_test_emitter.dart';
import 'intent_test_emitter.dart';

/// One `@ZorphyIntent` command type declared alongside an entity.
class IntentSpec {
  /// The intent class name.
  final String name;

  /// The intent's fields.
  final List<PatternField> fields;

  /// Whether replaying this intent is side-effect-safe.
  ///
  /// Emitted verbatim as `@ZorphyIntent(replaySafe: <value>)` — zorphy 3.x
  /// declares `replaySafe` required with no default, so the spec must decide it
  /// (issue #122). Defaults to `false`: a command is a mutation, so replaying
  /// it is not assumed safe.
  final bool replaySafe;

  /// The intent's DECLARED wire/identity name, emitted as `name: '<value>'`.
  ///
  /// `null` keeps zorphy's default (the generated class name). A declared name
  /// is the durable identity a replayed intent persists, so renaming the class
  /// does not invalidate stored intents (zorphy#844, issue #633).
  final String? intentName;

  /// Creates an intent spec.
  const IntentSpec({
    required this.name,
    required this.fields,
    this.replaySafe = false,
    this.intentName,
  });
}

/// One `@ZorphyMock` field hint (zuraffa_codegen#616).
///
/// Zorphy's mock seeder cannot produce a value for every field type, and its
/// documented remedy is a `@ZorphyMock` annotation on the field: a [preset]
/// name from `ZorphyMockPresets` (`email`, `uuid`, `price`, `url`) or a literal
/// [example]. [hasExample] distinguishes `example: null` from "no example":
/// `null` is a meaningful seed for a nullable field, and JSON cannot otherwise
/// tell the two apart.
class MockSeed {
  /// Creates a mock seed with an optional [preset] and/or [example].
  const MockSeed({this.preset, this.example, this.hasExample = false});

  /// A named seed preset (e.g. `email`), or `null`.
  final String? preset;

  /// A literal example value used verbatim, when [hasExample] is true.
  final Object? example;

  /// Whether [example] is present (so `null` is a seed, not an absence).
  final bool hasExample;
}

/// One Zorphy archetype to emit.
///
/// A hierarchy is expressed as several specs sharing a [path]: the root names
/// its [explicitSubTypes] and [discriminator], and each branch declares the
/// [implementsType] it extends. [archetype] picks the annotation
/// (`@ZorphyEntity` by default, `@ZorphyValue` for a polymorphic value
/// hierarchy), so one emitter covers the whole v3 archetype family instead of
/// only `@ZorphyEntity`.
class EntitySpec {
  /// The archetype class name, without the `$` prefix (e.g. `'UiNode'`).
  final String name;

  /// The principal-key field names, in declaration order.
  ///
  /// One name becomes `#<name>`; several become the composite-key list
  /// `[#a, #b]` zorphy supports for an entity whose identity spans fields
  /// (issue #537). Only emitted for [ZorphyArchetype.entity]; a value
  /// archetype has no identity, so it is omitted there even when supplied.
  final List<String>? principalKey;

  /// The archetype's fields.
  final List<PatternField> fields;

  /// The command types declared with the entity.
  final List<IntentSpec> intents;

  /// Which v3 archetype annotation the class carries.
  final ZorphyArchetype archetype;

  /// The caller-chosen output path, or `null` for the legacy entity path.
  ///
  /// A hierarchy is one library: a branch is emitted at its ROOT's resolved
  /// path, so a branch's own path never splits `implements $Parent` or
  /// `explicitSubTypes: [$Child]` across compilation units.
  final String? path;

  /// The wire discriminator field, emitted when non-null.
  final String? discriminator;

  /// Subtype names the generator cannot infer, emitted as `$<name>` literals.
  final List<String> explicitSubTypes;

  /// The parent archetype this class `implements`, without the `$` prefix.
  final String? implementsType;

  /// Whether replaying this archetype is side-effect-safe.
  ///
  /// Used only by [ZorphyArchetype.intent] — zorphy requires the argument
  /// there and has no default. [IntentSpec] carries the same decision for the
  /// command types emitted alongside an entity.
  final bool replaySafe;

  /// The intent's DECLARED wire/identity name, emitted as `name: '<value>'`.
  ///
  /// Used only by [ZorphyArchetype.intent]. `null` keeps zorphy's default (the
  /// generated class name); a declared name is the durable identity a replayed
  /// intent persists (zorphy#844, issue #633).
  final String? intentName;

  /// Extra library URIs this archetype's library imports.
  ///
  /// A field may name a type declared outside the emitted library; the
  /// emitter resolves the ones it can find under `lib/` itself, and this list
  /// carries the rest (a package type, a relative sibling path) so the
  /// emitted file compiles instead of naming an undefined class (#498).
  final List<String> imports;

  /// The entity's wire-envelope schema version, emitted as
  /// `schemaVersion: <n>` on `@ZorphyEntity` (#525).
  ///
  /// Entity-only: the other archetypes do not declare a wire version. `null`
  /// leaves zorphy's default of `1`.
  final int? schemaVersion;

  /// The upcaster function the descriptor's `migrateWire` resolves to,
  /// emitted as `migrateWireName: #<name>` on `@ZorphyEntity` (#525).
  ///
  /// The emitter also imports `lib/migrations/<entity>_migrate.dart`, where
  /// `zfa entity migrate` writes that function, so the symbol resolves from
  /// the entity library. Entity-only, like [schemaVersion].
  final String? migrateWireName;

  /// `@ZorphyMock` hints per field name (zuraffa_codegen#616).
  ///
  /// Zorphy's mock seeder only knows the types in its own generation surface;
  /// a required field of any other type makes the paired entity test's seed
  /// throw. The seeder's documented remedy is a `@ZorphyMock` annotation on
  /// the field, which this map emits on that field's getter.
  final Map<String, MockSeed> mockSeeds;

  /// Creates an entity spec.
  const EntitySpec({
    required this.name,
    this.principalKey,
    this.fields = const [],
    this.intents = const [],
    this.archetype = ZorphyArchetype.entity,
    this.path,
    this.discriminator,
    this.explicitSubTypes = const [],
    this.implementsType,
    this.replaySafe = false,
    this.intentName,
    this.imports = const [],
    this.schemaVersion,
    this.migrateWireName,
    this.mockSeeds = const {},
  });

  /// The file this archetype is emitted to: [path] when given, else the legacy
  /// `lib/src/domain/entities/<snake>/<snake>.dart` location.
  String get outputPath =>
      path ??
      'lib/src/domain/entities/${snakeCase(name)}/${snakeCase(name)}.dart';
}

/// Emits Zorphy archetype contracts and `@ZorphyIntent` command types.
///
/// **The `zfa make` half of the archetype boundary (#734).** `zorphy create`
/// (Layer 0) scaffolds a `$<Name>` spec and its part for a hand-written
/// library; this plugin emits the same archetype contract, its paired test and
/// the `@ZorphyIntent` command types into a *generated* application from
/// [EntitySpec] descriptors, so an app never hand-writes one. `zfa entity`
/// owns neither: it writes only the migration upcaster for an existing entity.
class EntityPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [entities].
  ///
  /// [root] is the consumer package a field type is resolved against; when
  /// omitted (a bare plugin test) only the spec's explicit [EntitySpec.imports]
  /// are emitted, the behaviour before #498.
  EntityPlugin({required this.entities, this.root});

  /// The entities to emit.
  final List<EntitySpec> entities;

  /// The consumer package root, or `null` to skip type resolution.
  final String? root;

  /// Emits the paired test beside every `@ZorphyEntity` library.
  final EntityTestEmitter _testEmitter = const EntityTestEmitter();

  @override
  String get id => 'entity';

  @override
  String get name => 'Entity Plugin';

  @override
  Set<Capability> get provides => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    // One library per output path: a hierarchy is several specs that must land
    // in the same compilation unit (the emitted `implements $Parent` and
    // `explicitSubTypes: [$Child]` are bare identifiers, so a split hierarchy
    // would not compile), while unrelated entities keep their own files. The
    // ROOT's path owns the hierarchy.
    final byPath = <String, List<EntitySpec>>{};
    for (final entity in entities) {
      byPath
          .putIfAbsent(_hierarchyPath(entity), () => <EntitySpec>[])
          .add(entity);
    }
    final pubspec = context.pubspec;
    final packageName = GenerationContext.packageNameOf(pubspec);
    final flutter = GenerationContext.isFlutterPackage(pubspec);
    final typeImports = await _importsByPath(byPath, packageName);
    final operations = <FileOperation>[
      for (final entry in byPath.entries) ...[
        FileOperation.create(
          path: entry.key,
          content: CodeBuilderFactory.emit(
            _library(
              entry.key,
              entry.value,
              typeImports.imports[entry.key] ?? const <String>[],
            ),
          ),
        ),
        // A codegen-mandated delivery is generated output, tests included
        // (#357): the entity library ships with the test that pins its
        // generated Zorphy surface, and an intent hierarchy ships with the
        // boundary test that pins its replay contract (#633). Value/union
        // libraries keep their own coverage; the principal key and patch are
        // entity-only concerns.
        if (entry.value.any(
          (entity) =>
              entity.archetype == ZorphyArchetype.entity ||
              entity.archetype == ZorphyArchetype.intent,
        ))
          FileOperation.create(
            path: _testEmitter.testPathFor(entry.key),
            content: CodeBuilderFactory.emit(
              _testEmitter.emitLibrary(
                entityPath: entry.key,
                packageName: packageName,
                flutter: flutter,
                entities: [
                  for (final entity in entry.value)
                    if (entity.archetype == ZorphyArchetype.entity)
                      EntityTestTarget(
                        name: entity.name,
                        principalKey: entity.principalKey,
                        fields: entity.fields,
                        schemaVersion: entity.schemaVersion,
                        migrateWireName: entity.migrateWireName,
                      ),
                ],
                intents: [
                  for (final entity in entry.value)
                    if (entity.archetype == ZorphyArchetype.intent)
                      IntentTestTarget(
                        name: entity.name,
                        root: _hierarchyRootName(entity),
                        discriminator: _hierarchyDiscriminator(entity),
                        implementsType: entity.implementsType,
                        intentName: entity.intentName,
                        replaySafe: entity.replaySafe,
                        fields: entity.fields,
                        declaresSubTypes: entity.explicitSubTypes.isNotEmpty,
                      ),
                ],
              ),
            ),
          ),
      ],
    ];
    return GenerationPlan(
      operations: operations,
      diagnostics: typeImports.diagnostics,
    );
  }

  /// The output path of [entity]'s hierarchy root.
  ///
  /// The `implements` chain is followed by name to the topmost spec declared in
  /// [entities]; that root's [EntitySpec.outputPath] is the library every node
  /// of the hierarchy is emitted to. A parent that is not part of this request
  /// (a type from another library) stops the walk, keeping the node's own path.
  String _hierarchyPath(EntitySpec entity) => _hierarchyRoot(entity).outputPath;

  /// The topmost spec of [entity]'s `implements` chain declared in this
  /// request.
  ///
  /// A parent outside the request (a type from another library) stops the
  /// walk, so the node itself is its own root then.
  EntitySpec _hierarchyRoot(EntitySpec entity) {
    final byName = <String, EntitySpec>{
      for (final candidate in entities) candidate.name: candidate,
    };
    var current = entity;
    final seen = <String>{entity.name};
    while (true) {
      final parentName = current.implementsType;
      if (parentName == null) break;
      final parent = byName[parentName];
      if (parent == null || !seen.add(parent.name)) break;
      current = parent;
    }
    return current;
  }

  /// The class name of [entity]'s hierarchy root.
  String _hierarchyRootName(EntitySpec entity) => _hierarchyRoot(entity).name;

  /// The wire discriminator [entity]'s hierarchy root declares.
  ///
  /// A branch usually leaves it `null`; the root's declaration is the
  /// hierarchy's one discriminator, and zorphy's default (`kind`) applies when
  /// the root declares none.
  String _hierarchyDiscriminator(EntitySpec entity) =>
      _hierarchyRoot(entity).discriminator ?? 'kind';

  Library _library(String path, List<EntitySpec> group, List<String> imports) {
    final classes = <Spec>[
      for (final entity in group) ...[
        _archetypeClass(entity),
        for (final intent in entity.intents) _intentClass(intent),
      ],
    ];
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zorphyAnnotation))
        ..directives.addAll([for (final uri in imports) Directive.import(uri)])
        ..directives.add(
          Directive.part('${p.basenameWithoutExtension(path)}.zorphy.dart'),
        )
        ..body.addAll(classes),
    );
  }

  /// The import URIs each emitted library needs, keyed by output path, plus
  /// the diagnostics for referenced types that no import can satisfy.
  ///
  /// A field type declared under the consumer package's `lib/` is resolved to
  /// its declaring library (#498), so a sibling entity becomes a real import
  /// instead of an undefined class in the generated part. Explicit
  /// [EntitySpec.imports] come first (declared order, deduplicated), then the
  /// resolved URIs, sorted, so the output is deterministic.
  ///
  /// A name no library under `lib/` declares is reported as a diagnostic
  /// instead of being dropped silently: the emitted part would name an
  /// undefined class (the original #498 failure) and the user would only learn
  /// it from `dart analyze` on the output. The fix is the spec `imports` escape
  /// hatch, so the diagnostic points at it.
  Future<({Map<String, List<String>> imports, List<String> diagnostics})>
  _importsByPath(
    Map<String, List<EntitySpec>> byPath,
    String? packageName,
  ) async {
    final projectRoot = root;
    final requested = <String>{
      for (final group in byPath.values) ..._referencedTypeNames(group),
    };
    final resolution = projectRoot == null || requested.isEmpty
        ? null
        : await TypeLibraryResolver(root: projectRoot).resolve(requested);

    final out = <String, List<String>>{};
    final diagnostics = <String>[];
    for (final entry in byPath.entries) {
      final group = entry.value;
      final referenced = _referencedTypeNames(group);
      final explicit = <String>[for (final entity in group) ...entity.imports];
      // The resolver answers package URIs while a spec may list an import
      // relatively (the documented escape-hatch form), so a raw string check
      // would never let a relative import select an ambiguous declaration.
      final explicitForms = <String>{
        for (final uri in explicit) ..._uriForms(uri, entry.key, packageName),
      };
      final seen = <String>{SpecUrls.zorphyAnnotation};
      final uris = <String>[];
      for (final uri in explicit) {
        if (seen.add(uri)) uris.add(uri);
      }
      // A named upcaster (`migrateWireName`) is a symbol the entity library
      // must see: `zfa entity migrate` writes it to
      // `lib/migrations/<entity>_migrate.dart`, so the library imports it
      // (#525).
      for (final entity in group) {
        // `migrateWireName` is emitted on `@ZorphyEntity` alone, so a
        // value/union/state/intent spec carrying it must not import the
        // upcaster: the import would have no reference (#525).
        if (entity.archetype != ZorphyArchetype.entity ||
            entity.migrateWireName == null) {
          continue;
        }
        final uri = _migrationUri(entity.name, entry.key, packageName);
        if (seen.add(uri)) uris.add(uri);
      }

      // A type declared by this very library (its archetypes or intents) is
      // local: importing the file into itself would not compile.
      final local = <String>{
        for (final entity in group) ...[
          entity.name,
          for (final intent in entity.intents) intent.name,
        ],
      };
      final ownUri = packageName == null || !p.isWithin('lib', entry.key)
          ? null
          : _packageUriOf(entry.key, packageName);
      final resolved = <String>[];
      for (final name in referenced.difference(local)) {
        final ambiguous = resolution?.ambiguous[name];
        if (ambiguous != null) {
          final chosen = ambiguous.where(explicitForms.contains).toSet();
          if (chosen.length != 1) {
            throw ZfaMisuseError(
              'entity "${group.map((entity) => entity.name).join(', ')}" '
              'references "$name", which ${ambiguous.length} libraries '
              'declare: ${ambiguous.join(', ')}',
              fixHint:
                  'keep one declaration under lib/, or add exactly one of '
                  'those URIs to the spec "imports" list to choose it',
            );
          }
          resolved.add(chosen.single);
          continue;
        }
        final uri = resolution?.imports[name];
        if (uri == null ||
            uri == ownUri ||
            seen.contains(uri) ||
            explicitForms.contains(uri)) {
          continue;
        }
        resolved.add(uri);
      }
      resolved.sort();
      for (final uri in resolved) {
        if (!explicitForms.contains(uri) && seen.add(uri)) uris.add(uri);
      }
      final owners = group.map((entity) => entity.name).join(', ');
      for (final name in resolution?.unresolved ?? const <String>[]) {
        if (local.contains(name) || !referenced.contains(name)) continue;
        diagnostics.add(
          'entity "$owners" references "$name", which no library under lib/ '
          'declares: add its declaring import to the spec "imports" list',
        );
      }
      out[entry.key] = uris;
    }
    return (imports: out, diagnostics: diagnostics);
  }

  /// The import that makes [entity]'s named upcaster resolvable from the
  /// library at [libraryPath].
  ///
  /// `zfa entity migrate` writes the upcaster to
  /// `lib/migrations/<entity>_migrate.dart`; with a package name the import is
  /// the package URI, otherwise it is the relative path from the entity
  /// library (#525).
  static String _migrationUri(
    String entity,
    String libraryPath,
    String? packageName,
  ) {
    final stem = '${snakeCase(entity)}_migrate.dart';
    if (packageName != null && p.posix.isWithin('lib', libraryPath)) {
      return 'package:$packageName/migrations/$stem';
    }
    final target = p.posix.join('lib', 'migrations', stem);
    return p.posix.relative(target, from: p.posix.dirname(libraryPath));
  }

  /// Every form [uri] is recognized by: as written, plus the package URI a
  /// relative import resolves to inside this package.
  ///
  /// The resolver reports package URIs, while a spec may list an import
  /// relatively (`../navigation_state/navigation_state.dart`), so matching an
  /// explicit import against a resolution needs both spellings of the same
  /// library.
  static Set<String> _uriForms(
    String uri,
    String libraryPath,
    String? packageName,
  ) {
    final forms = <String>{uri};
    if (packageName == null || uri.startsWith('package:')) return forms;
    final parsed = Uri.tryParse(uri);
    if (parsed == null || parsed.hasScheme) return forms;
    final target = p.posix.normalize(
      p.posix.join(p.posix.dirname(libraryPath), uri),
    );
    if (!p.isWithin('lib', target)) return forms;
    forms.add(_packageUriOf(target, packageName));
    return forms;
  }

  /// The package URI of the library at [path], e.g.
  /// `package:shop_app/src/domain/entities/navigation_state/...`.
  static String _packageUriOf(String path, String packageName) =>
      'package:$packageName/'
      '${p.posix.joinAll(p.split(p.relative(path, from: 'lib')))}';

  /// Every type name the fields of [group] reference.
  ///
  /// The type is read as written (`NavigationState?`,
  /// `Map<String, NavigationState>`) and every identifier is kept:
  /// [TypeLibraryResolver] answers which of them a library declares, so SDK
  /// and package types simply stay unresolved and are not imported.
  static Set<String> _referencedTypeNames(Iterable<EntitySpec> group) => {
    for (final entity in group)
      for (final field in [
        ...entity.fields,
        for (final intent in entity.intents) ...intent.fields,
      ])
        for (final match in _typeName.allMatches(field.type))
          if (_isTypeName(match.group(0)!)) match.group(0)!,
  };

  static final RegExp _typeName = RegExp(r'[A-Za-z_$][A-Za-z0-9_$]*');

  /// Whether [name] is a type identifier: Dart type names are capitalized,
  /// so `int`, `bool` and `dynamic` never enter the resolution request.
  static bool _isTypeName(String name) {
    final code = name.codeUnitAt(0);
    return code >= 0x41 && code <= 0x5A;
  }

  Class _archetypeClass(EntitySpec entity) => Class(
    (b) => b
      ..name = '\$${entity.name}'
      ..abstract = true
      ..annotations.add(_archetypeAnnotation(entity))
      ..implements.addAll([
        if (entity.implementsType != null) refer('\$${entity.implementsType}'),
      ])
      ..methods.addAll(_getters(entity.fields, entity.mockSeeds)),
  );

  Class _intentClass(IntentSpec intent) => Class(
    (b) => b
      ..name = '\$${intent.name}'
      ..abstract = true
      ..annotations.add(
        refer('ZorphyIntent', SpecUrls.zorphyAnnotation).call([], {
          'replaySafe': literalBool(intent.replaySafe),
          if (intent.intentName != null)
            'name': literalString(intent.intentName!, raw: true),
        }),
      )
      ..methods.addAll(_getters(intent.fields)),
  );

  /// The archetype annotation with only the arguments the archetype accepts.
  ///
  /// `principalKey` belongs to `@ZorphyEntity` alone; `discriminator` is shared
  /// by every archetype; `explicitSubTypes` by every archetype except
  /// `@ZorphyUnion`, which declares only `discriminator` (zorphy_annotation
  /// 3.3.1); `replaySafe` is `@ZorphyIntent`'s required decision.
  Expression _archetypeAnnotation(EntitySpec entity) {
    final args = <String, Expression>{
      if (entity.archetype == ZorphyArchetype.entity &&
          entity.principalKey != null)
        'principalKey': _principalKeyExpression(entity.principalKey!),
      if (entity.archetype == ZorphyArchetype.entity &&
          entity.schemaVersion != null)
        'schemaVersion': literalNum(entity.schemaVersion!),
      if (entity.archetype == ZorphyArchetype.entity &&
          entity.migrateWireName != null)
        'migrateWireName': refer('#${entity.migrateWireName}'),
      if (entity.archetype == ZorphyArchetype.intent) ...{
        'replaySafe': literalBool(entity.replaySafe),
        if (entity.intentName != null)
          'name': literalString(entity.intentName!, raw: true),
      },
      if (entity.discriminator != null)
        'discriminator': literalString(entity.discriminator!),
      if (entity.explicitSubTypes.isNotEmpty &&
          entity.archetype != ZorphyArchetype.union)
        'explicitSubTypes': literalList([
          for (final name in entity.explicitSubTypes) refer('\$$name'),
        ]),
    };
    return refer(
      _archetypeAnnotationName(entity.archetype),
      SpecUrls.zorphyAnnotation,
    ).call([], args);
  }

  /// The `principalKey:` argument: one symbol, or the composite list.
  ///
  /// zorphy accepts a single `Symbol` or a `List<Symbol>`, and a composite
  /// identity must stay a list or the annotation silently declares a key of
  /// one field named after the whole list (zuraffa_codegen#537).
  Expression _principalKeyExpression(List<String> components) =>
      components.length == 1
      ? refer('#${components.single}')
      : literalList([for (final component in components) refer('#$component')]);

  static String _archetypeAnnotationName(ZorphyArchetype archetype) =>
      switch (archetype) {
        ZorphyArchetype.entity => 'ZorphyEntity',
        ZorphyArchetype.value => 'ZorphyValue',
        ZorphyArchetype.union => 'ZorphyUnion',
        ZorphyArchetype.state => 'ZorphyState',
        ZorphyArchetype.intent => 'ZorphyIntent',
      };

  List<Method> _getters(
    List<PatternField> fields, [
    Map<String, MockSeed> mockSeeds = const {},
  ]) => [
    for (final field in fields)
      Method(
        (m) => m
          ..name = field.name
          ..type = MethodType.getter
          ..returns = refer(field.type)
          ..annotations.addAll([
            if (mockSeeds[field.name] != null)
              _mockAnnotation(mockSeeds[field.name]!),
          ]),
      ),
  ];

  /// The `@ZorphyMock(...)` annotation for [seed] (zuraffa_codegen#616).
  ///
  /// `example` is emitted whenever the spec supplied one, even `null`: the
  /// annotation's constructor distinguishes an absent argument from an
  /// explicit `null`, and a nullable field's seed may legitimately be `null`.
  Expression _mockAnnotation(MockSeed seed) =>
      refer('ZorphyMock', SpecUrls.zorphyAnnotation).call([], {
        if (seed.preset != null) 'preset': literalString(seed.preset!),
        if (seed.hasExample) 'example': _exampleExpression(seed.example),
      });

  /// A JSON-shaped example value as a const Dart literal.
  ///
  /// The spec payload is JSON, so the surface is exactly JSON's: null, bool,
  /// num, String, List and Map. Map keys recurse the same way, which keeps a
  /// non-string key (a YAML `--spec` can carry one) typed instead of
  /// stringified.
  Expression _exampleExpression(Object? value) {
    if (value == null) return literalNull;
    // `raw: true` runs code_builder's full escaper, so an arbitrary JSON
    // example ("cost $5", "C:\\tmp") stays a literal instead of becoming Dart
    // interpolation or an escape sequence.
    if (value is String) return literalString(value, raw: true);
    if (value is bool) return literalBool(value);
    if (value is num) return literalNum(value);
    if (value is List) return literalList(value.map(_exampleExpression));
    if (value is Map) {
      return literalMap({
        for (final entry in value.entries)
          _exampleExpression(entry.key): _exampleExpression(entry.value),
      });
    }
    throw ZfaMisuseError(
      'a @ZorphyMock example must be a JSON value, got ${value.runtimeType}',
      fixHint: 'use null, a bool, a number, a string, a list or a map',
    );
  }
}
