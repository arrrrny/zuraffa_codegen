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
import '../../core/builder/shared/kernel_barrels.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';
import '../../make/type_library_resolver.dart';
import 'entity_specs.dart';

export 'entity_specs.dart';
import 'entity_test_emitter.dart';
import 'intent_test_emitter.dart';
part 'entity_plugin_specs.dart';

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

  /// Emits the paired test beside every reaction-intent codec library.
  final IntentTestEmitter _intentTestEmitter = const IntentTestEmitter();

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
              coreVersion: context.lockedCoreVersion,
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
                      _intentTarget(entity),
                ],
              ),
            ),
          ),
        // The reaction-intent codec decodes a wire map, so it is not a domain
        // declaration: it is emitted as its own library at the data boundary
        // that owns persistence, never beside the intents it encodes (ZFA004,
        // #1398). Each codec ships with the test pinning its round trip.
        for (final root in _codecRoots(entry.value)) ...[
          FileOperation.create(
            path: _codecPath(root),
            content: CodeBuilderFactory.emit(
              _codecLibrary(root, entry.key, packageName),
            ),
          ),
          FileOperation.create(
            path: _testEmitter.testPathFor(_codecPath(root)),
            content: CodeBuilderFactory.emit(
              _intentTestEmitter.codecTestLibrary(
                codecImport: _importUri(
                  _codecPath(root),
                  _testEmitter.testPathFor(_codecPath(root)),
                  packageName,
                ),
                intentImport: _importUri(
                  entry.key,
                  _testEmitter.testPathFor(_codecPath(root)),
                  packageName,
                ),
                flutter: flutter,
                root: _intentTarget(root),
                nodes: [
                  for (final entity in entry.value)
                    if (entity.archetype == ZorphyArchetype.intent &&
                        _hierarchyRootName(entity) == root.name)
                      _intentTarget(entity),
                ],
              ),
            ),
          ),
        ],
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

  /// The test target of one `@ZorphyIntent` node of [entity]'s hierarchy.
  IntentTestTarget _intentTarget(EntitySpec entity) => IntentTestTarget(
    name: entity.name,
    root: _hierarchyRootName(entity),
    discriminator: _hierarchyDiscriminator(entity),
    implementsType: entity.implementsType,
    intentName: entity.intentName,
    replaySafe: entity.replaySafe,
    fields: entity.fields,
    declaresSubTypes: entity.explicitSubTypes.isNotEmpty,
  );

  /// The intent families in [group] that own a reaction-intent codec.
  ///
  /// A family is a hierarchy sharing its root, and only a hierarchy whose ROOT
  /// is itself an intent declares the `intentName` / `toWire` / `fromWire`
  /// surface the codec delegates to. Insertion follows the declaration order
  /// of [group], so the output is deterministic.
  Iterable<EntitySpec> _codecRoots(List<EntitySpec> group) {
    final roots = <String, EntitySpec>{};
    for (final entity in group) {
      if (entity.archetype != ZorphyArchetype.intent) continue;
      final root = _hierarchyRoot(entity);
      if (root.archetype == ZorphyArchetype.intent) {
        roots.putIfAbsent(root.name, () => root);
      }
    }
    return roots.values;
  }

  /// The data-boundary library the reaction-intent codec for [root] lives in.
  ///
  /// The codec decodes a persisted wire map, so it belongs to the layer that
  /// owns persistence: keeping it beside the intent declarations put logic and
  /// a `.fromWire(...)` call into a pure domain library (ZFA004, #1398).
  String _codecPath(EntitySpec root) =>
      'lib/src/data/reaction/${snakeCase(root.name)}_reaction_intent_codec.dart';

  Library _library(
    String path,
    List<EntitySpec> group,
    List<String> imports, {
    String? coreVersion,
  }) {
    final annotationUri = zorphyAnnotationSurfaceUri(coreVersion);
    final classes = <Spec>[
      for (final entity in group) ...[
        _archetypeClass(entity, annotationUri),
        for (final intent in entity.intents)
          _intentClass(intent, annotationUri),
      ],
    ];
    return Library(
      (b) => b
        ..directives.addAll(
          // The annotation surface: the umbrella barrel from dev.68 (it
          // re-exports the zorphy surface, zuraffa_core#564), else the
          // annotation package. Importing the surface — and referencing the
          // annotations through it — keeps the redundant
          // `package:zorphy_annotation/...` import out; the allocator has no
          // annotation URI left to re-add.
          <Directive>[
            Directive.import(annotationUri),
            for (final uri in imports) Directive.import(uri),
          ],
        )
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

  /// The import URI by which the library at [from] reaches [target].
  ///
  /// A consumer package is imported by its package URI; without one (a bare
  /// plugin test, no pubspec) the relative path keeps the output analyzable.
  static String _importUri(String target, String from, String? packageName) =>
      packageName != null && p.isWithin('lib', target)
      ? _packageUriOf(target, packageName)
      : p.posix.relative(target, from: p.posix.dirname(from));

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
}
