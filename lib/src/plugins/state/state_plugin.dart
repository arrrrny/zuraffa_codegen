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

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/vpc_patterns.dart';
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
  /// under the feature directory. Without it the plugin is the registry's
  /// catalog-only entry and plans nothing.
  StatePlugin({this.target});

  /// The entity the state pair is built for, e.g. `'Product'`.
  final String? target;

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
    final feature = VpcFeature(entity: entity, feature: snakeCase(entity));
    final files = buildFiles(
      feature,
      directory: 'lib/src/features/${snakeCase(entity)}',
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
                '  AsyncSlice<$entity>.ready(data: entity, isRefreshing: false),\n'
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
    final activeType = _asyncSliceOf(refer(entity));
    final submitType = _asyncSliceOf(refer('void'));
    return Class(
      (b) => b
        ..name = '\$${feature.uiStateClass}'
        ..abstract = true
        ..annotations.add(refer('ZorphyState').call([]))
        ..methods.addAll([
          _getter('editDraft', draftType),
          _getter('activeSlice', activeType),
          _getter('submitSlice', submitType),
        ]),
    );
  }

  /// Emits the domain-state class as a standalone compilation unit.
  String emitDomainState(VpcFeature feature) =>
      CodeBuilderFactory.emit(libraryOf([domainStateClass(feature)], feature));

  /// Emits the UI-state class as a standalone compilation unit.
  String emitUiState(VpcFeature feature) =>
      CodeBuilderFactory.emit(libraryOf([uiStateClass(feature)], feature));

  /// A compilation unit holding [specs], with the Layer-1/Layer-3 imports every
  /// state part needs.
  ///
  /// The entity's own library is imported because both state roots name
  /// [feature]'s entity (arrrrny/zuraffa_codegen#509); `zuraffa` already
  /// exports the zorphy surface, so `zorphy_annotation` is not imported.
  Library libraryOf(Iterable<Spec> specs, VpcFeature feature) {
    final entityLibrary =
        '${_entityDir(feature)}/${snakeCase(feature.entity)}.dart';
    return Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.zuraffa),
          Directive.import(entityLibrary),
        ])
        ..body.addAll(specs),
    );
  }

  /// The entity directory relative to a feature state file:
  /// `lib/src/features/<feature>/` -> `lib/src/domain/entities/<entity>/`.
  static String _entityDir(VpcFeature feature) =>
      '../../domain/entities/${snakeCase(feature.entity)}';

  /// The colocated `.zfa.dart` part files this feature's state pair plans,
  /// keyed by their path under [directory].
  Map<String, String> buildFiles(
    VpcFeature feature, {
    required String directory,
  }) => {
    '$directory/${feature.feature}_domain_state.zfa.dart': emitDomainState(
      feature,
    ),
    '$directory/${feature.feature}_ui_state.zfa.dart': emitUiState(feature),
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
