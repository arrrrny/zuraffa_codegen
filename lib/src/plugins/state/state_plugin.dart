/// The `@ZorphyState` emitters: normalized `DomainState` and patch-draft
/// `UiState` (ZCG-006 / issue #40).
///
/// The v8 state contract has two axes, and this plugin emits one class per
/// axis. Both follow the zorphy v3 archetype idiom — `@ZorphyState()` on an
/// `abstract class $<Name>` of getters, whose concrete class zorphy generates —
/// so the emitted part is the source of truth, not a hand-maintained mirror.
///
///  * **`$<Entity>DomainState`** carrying a `ZfaFeatureState<Entity>` —
///    normalized storage.
///    Its entities live in ID-keyed `AsyncSlice<T>` slices (`idle` /
///    `loading` / `ready` / `failed`), so one entity update fans out to every
///    view that keyed on that id.
///  * **`$<Entity>UiState`** — the transient axis. Its form draft is a single
///    `ZorphyPatch<Entity>?`, not one nullable mutable field per entity field,
///    so an edit is one patch (preview / commit / undo) rather than N setters.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/vpc_patterns.dart';
import '../../core/builder/shared/kernel_barrels.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// Emits the v8 state pair for one feature.
class StatePlugin extends ZuraffaCodegenPlugin {
  /// Creates a state plugin.
  ///
  /// [target] names the entity the state pair is built for; when set, [plan]
  /// emits the colocated `_domain_state.zfa.dart` / `_ui_state.zfa.dart` parts
  /// under the feature directory. [feature] overrides the directory stem the
  /// pair is colocated in, so a `controller` / `presenter` / `view` step's
  /// `feature` override and the state pair land in the same directory. Without
  /// a target the plugin is the registry's catalog-only entry and plans
  /// nothing.
  StatePlugin({
    this.target,
    this.entityPath,
    this.feature,
    this.outputRoot,
    this.intents = const [],
  });

  /// The intents the sibling controller dispatches.
  ///
  /// Each distinct intent slice becomes an `AsyncSlice<T>` getter on the UI
  /// state, typed by that intent's result, so a `bool`-returning use case
  /// settles `AsyncSlice<bool>` instead of colliding on the entity-typed
  /// `activeSlice` (zuraffa_codegen#639).
  final List<VpcIntent> intents;

  /// The package-relative root the state pair is written under.
  ///
  /// Defaults to [VpcFeature.defaultOutputRoot] (`lib/src/features`); a
  /// `zfa make state --spec '{"outputRoot": "lib/src/presentation"}'` step
  /// moves the pair beside a controller / view emitted under the same root
  /// (zuraffa_codegen#637).
  final String? outputRoot;

  /// The entity the state pair is built for, e.g. `'Product'`.
  final String? target;

  /// The feature directory stem, e.g. `product`.
  ///
  /// Defaults to the snake-case entity name; a step's `feature` override is
  /// threaded through here so the state pair is written beside the controller
  /// / view that import it.
  final String? feature;

  /// The entity library this state pair imports, relative to the package root.
  ///
  /// Defaults to [defaultEntityPath]; a `zfa make entity --spec
  /// '{"path": …}'` override is passed through here so the emitted import
  /// follows the entity instead of dangling on the default layout.
  final String? entityPath;

  /// The default entity library location for [entity].
  static String defaultEntityPath(String entity) =>
      VpcFeature.defaultEntityPath(entity);

  @override
  String get id => 'state';

  @override
  String get name =>
      'State plugin (normalized DomainState + patch-draft UiState)';

  @override
  Set<Capability> get provides => const {Capability.state};

  @override
  Set<Capability> get dependsOn => const {
    Capability.entity,
    Capability.usecase,
  };

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final entity = target;
    if (entity == null) return const GenerationPlan();
    final feature = VpcFeature(
      entity: entity,
      feature: this.feature ?? snakeCase(entity),
      outputRoot: outputRoot,
      intents: intents,
    );
    final files = buildFiles(
      feature,
      directory: featureDirectory(feature),
      coreVersion: context.lockedCoreVersion,
    );
    return GenerationPlan(
      operations: [
        for (final entry in files.entries)
          FileOperation.create(path: entry.key, content: entry.value),
      ],
    );
  }

  /// The `@ZorphyState` domain-state root: an ID-keyed `AsyncSlice<T>`
  /// registry over [VpcFeature.entity].
  ///
  /// **It carries a [ZfaFeatureState] instead of extending one.** The kernel's
  /// normalized store is a `final` class with a descriptor-taking constructor
  /// (`ZfaFeatureState({required descriptor})`), so it cannot be a superclass
  /// of generated app code; it is composed as the `featureState` field, which
  /// zorphy carries through the generated concrete state. `sliceFor` reads a
  /// slice by id; `bindEntity` writes one through [put], keyed by the entity's
  /// principal key read from its `ZorphyEntityDescriptor` inside the store —
  /// the AOT-safe seam, never a `runtimeType` switch.
  Class domainStateClass(VpcFeature feature) {
    final entity = feature.entity;
    final sliceType = _asyncSliceOf(refer(entity));
    return Class(
      (b) => b
        ..name = '\$${feature.domainStateClass}'
        ..abstract = true
        ..annotations.add(refer('ZorphyState').call([]))
        ..methods.addAll([
          Method(
            (m) => m
              ..name = 'featureState'
              ..type = MethodType.getter
              ..returns = TypeReference(
                (t) => t
                  ..symbol = 'ZfaFeatureState'
                  ..types.add(refer(entity)),
              ),
          ),
          Method(
            (m) => m
              ..name = 'sliceFor'
              ..returns = _nullable(sliceType)
              ..requiredParameters.add(_positional('id', refer('String')))
              ..body = const Code('return featureState.get(id);'),
          ),
          Method(
            (m) => m
              ..name = 'bindEntity'
              ..returns = refer('void')
              ..requiredParameters.add(_positional('entity', refer(entity)))
              ..body = Code(
                'featureState.put(\n'
                '  entity,\n'
                // The concrete leaf, not the `AsyncSlice.ready` factory: the
                // factory redirects to it, so an explicit `isRefreshing:
                // false` reads as redundant to the analyzer although the
                // factory declares it required (zuraffa_codegen#643).
                '  AsyncSliceReady<$entity>(data: entity),\n'
                ');',
              ),
          ),
        ]),
    );
  }

  /// The `@ZorphyState` UI-state root: a `ZorphyPatch<Entity>?` draft plus the
  /// two transient `AsyncSlice` axes.
  Class uiStateClass(VpcFeature feature) {
    final entity = feature.entity;
    final draftType = _nullable(_zorphyPatchOf(refer(entity)));
    final slices = feature.slices;
    final submitType = _asyncSliceOf(refer('void'));
    // A slice named after a fixed getter owns that accessor; emitting the fixed
    // default alongside it would duplicate_definition in the emitted consumer
    // (issue #2162). The owning slice wins.
    final sliceNames = slices.map((slice) => slice.name).toSet();
    return Class(
      (b) => b
        ..name = '\$${feature.uiStateClass}'
        ..abstract = true
        ..annotations.add(refer('ZorphyState').call([]))
        ..methods.addAll([
          if (!sliceNames.contains('editDraft'))
            _getter('editDraft', draftType),
          // The entity-typed active slice stays the default for a feature
          // that names no intent slice; an intent that settles `activeSlice`
          // declares it with its own result type below.
          if (!sliceNames.contains('activeSlice'))
            _getter('activeSlice', _asyncSliceOf(refer(entity))),
          for (final slice in slices)
            _getter(slice.name, _asyncSliceOf(refer(slice.type))),
          if (!sliceNames.contains('submitSlice'))
            _getter('submitSlice', submitType),
        ]),
    );
  }

  /// The feature directory the state pair is colocated in.
  ///
  /// Delegates to [VpcFeature.directory] so the state pair and every sibling
  /// VPC artifact of the feature resolve the same path from the same field.
  static String featureDirectory(VpcFeature feature) => feature.directory;

  /// Emits the domain-state class as a standalone compilation unit.
  String emitDomainState(
    VpcFeature feature, {
    String? directory,
    String? coreVersion,
  }) => CodeBuilderFactory.emit(
    libraryOf(
      [domainStateClass(feature)],
      feature,
      directory: directory,
      part: zorphyPartOf(domainStateFile(feature)),
      coreVersion: coreVersion,
    ),
  );

  /// Emits the UI-state class as a standalone compilation unit.
  String emitUiState(
    VpcFeature feature, {
    String? directory,
    String? coreVersion,
  }) => CodeBuilderFactory.emit(
    libraryOf(
      [uiStateClass(feature)],
      feature,
      directory: directory,
      part: zorphyPartOf(uiStateFile(feature)),
      coreVersion: coreVersion,
    ),
  );

  /// The domain-state spec file name under the feature directory.
  static String domainStateFile(VpcFeature feature) =>
      '${feature.feature}_domain_state.zfa.dart';

  /// The UI-state spec file name under the feature directory.
  static String uiStateFile(VpcFeature feature) =>
      '${feature.feature}_ui_state.zfa.dart';

  /// The zorphy-generated sibling of the spec [file].
  ///
  /// zorphy appends `.zorphy.dart` to the part's file stem, so
  /// `product_domain_state.zfa.dart` generates
  /// `product_domain_state.zfa.zorphy.dart`.
  static String zorphyPartOf(String file) =>
      '${p.basenameWithoutExtension(file)}.zorphy.dart';

  /// A compilation unit holding [specs], with the Layer-1 imports every state
  /// part needs and the `part` declaration for zorphy's generated sibling.
  ///
  /// The pair names only Layer-1 symbols: the kernel surface
  /// (`ZfaFeatureState`, `AsyncSlice`, `AsyncSliceReady`) comes from
  /// `zuraffa_core`, and the zorphy annotations (`@ZorphyState`,
  /// `ZorphyPatch`) from `zorphy_annotation`. The runtime barrel re-exports
  /// the zorphy surface from dev.68 (zuraffa_core#564), where the direct
  /// import is redundant and omitted; older targets keep the explicit import
  /// (arrrrny/zuraffa_codegen#1915). The Layer-3 `zuraffa` umbrella is
  /// reserved for emitted code that names Layer-3 symbols, so a pure-kernel
  /// consumer never has to take it as a runtime dependency
  /// (arrrrny/zuraffa_codegen#775).
  ///
  /// The entity's own library is imported because both state roots name
  /// [feature]'s entity (arrrrny/zuraffa_codegen#509).
  ///
  /// [part] is the file zorphy generates beside this library: without the part
  /// directive the concrete state class is unreachable from the import
  /// (issue #546).
  Library libraryOf(
    Iterable<Spec> specs,
    VpcFeature feature, {
    String? directory,
    required String part,
    String? coreVersion,
  }) {
    final entityLibrary = p.posix.relative(
      entityPath ?? feature.entityPath ?? defaultEntityPath(feature.entity),
      from: directory ?? featureDirectory(feature),
    );
    return Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.zuraffaCore),
          if (!(coreVersion != null &&
              kernelReexportsZorphyAnnotation(coreVersion)))
            Directive.import(SpecUrls.zorphyAnnotation),
          Directive.import(entityLibrary),
          Directive.part(part),
        ])
        ..body.addAll(specs),
    );
  }

  /// The colocated `.zfa.dart` part files this feature's state pair plans,
  /// keyed by their path under [directory].
  Map<String, String> buildFiles(
    VpcFeature feature, {
    required String directory,
    String? coreVersion,
  }) => {
    '$directory/${domainStateFile(feature)}': emitDomainState(
      feature,
      directory: directory,
      coreVersion: coreVersion,
    ),
    '$directory/${uiStateFile(feature)}': emitUiState(
      feature,
      directory: directory,
      coreVersion: coreVersion,
    ),
  };

  static Method _getter(String name, Reference returns) => Method(
    (m) => m
      ..name = name
      ..type = MethodType.getter
      ..returns = returns,
  );

  static TypeReference _asyncSliceOf(Reference type) => TypeReference(
    (b) => b
      ..symbol = 'AsyncSlice'
      ..types.add(type),
  );

  static TypeReference _zorphyPatchOf(Reference type) => TypeReference(
    (b) => b
      ..symbol = 'ZorphyPatch'
      ..types.add(type),
  );

  static TypeReference _nullable(TypeReference type) => TypeReference(
    (b) => b
      ..symbol = type.symbol
      ..types.addAll(type.types)
      ..isNullable = true,
  );

  static Parameter _positional(String name, Reference type) => Parameter(
    (p) => p
      ..name = name
      ..type = type,
  );
}
