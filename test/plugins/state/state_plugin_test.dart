import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:code_builder/code_builder.dart' show DartEmitter;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';

/// `StatePlugin` — the v8 normalized `DomainState` + patch-draft `UiState`
/// emitter (ZCG-006 / issue #40).
///
/// The contract under test:
///
///  * `DomainState` is a `@ZorphyState` container carrying a kernel
///    `ZfaFeatureState`, holding its entities as ID-keyed `AsyncSlice<T>`
///    slices rather than one mutable field per UseCase.
///  * `UiState` holds a `ZorphyPatch<Entity>` draft instead of duplicated
///    mutable form fields, so a form edit is one patch, not N setters.
///  * Both are emitted through `package:code_builder` only — the bytes are
///    deterministic and parse as valid Dart.
void main() {
  const feature = VpcFeature(entity: 'Product', feature: 'product');

  group('StatePlugin — descriptor', () {
    test('provides the state capability and depends on entity + usecase', () {
      final plugin = StatePlugin();
      expect(plugin.id, 'state');
      // Exact, not `isNotEmpty`: the name is the catalog label surfaced by the
      // capability report, and a non-empty check survives any edit to it.
      expect(
        plugin.name,
        'State plugin (normalized DomainState + patch-draft UiState)',
      );
      expect(plugin.provides, contains(Capability.state));
      expect(plugin.dependsOn, contains(Capability.entity));
      expect(plugin.dependsOn, contains(Capability.usecase));
    });
  });

  group('StatePlugin — normalized DomainState', () {
    test('emits an ID-slice DomainState composing ZfaFeatureState', () {
      final source = StatePlugin().emitDomainState(feature);
      final unit = parseString(content: source).unit;

      expect(source, contains('class \$ProductDomainState'));
      // The kernel store is a `final` class: composed, never extended.
      expect(source, isNot(contains('extends ZfaFeatureState')));
      expect(source, contains('ZfaFeatureState<Product> get featureState'));
      expect(source, contains('@ZorphyState()'));
      // Two-axis v8 shape: the class is an ID-slice registry, not one mutable
      // field per UseCase.
      expect(source, contains('AsyncSlice<Product>? sliceFor(String id)'));
      expect(source, contains('return featureState.get(id);'));
      expect(unit.declarations.whereType<ClassDeclaration>(), isNotEmpty);
      expect(
        source,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      // The entity's own library (arrrrny/zuraffa_codegen#509): the state
      // part names Product, so it must import it.
      expect(
        source,
        contains("import '../../domain/entities/product/product.dart';"),
      );
      // `@ZorphyState` and `ZorphyPatch` are zorphy_annotation symbols, and
      // the kernel barrel does not re-export them: the annotations library is
      // imported explicitly (arrrrny/zuraffa_codegen#775).
      expect(
        source,
        contains("import 'package:zorphy_annotation/zorphy_annotation.dart';"),
      );
    });

    test('binds a ready slice through the kernel feature state', () {
      final source = StatePlugin().emitDomainState(feature);
      // Normalized writes go through ZfaFeatureState.put(entity, slice), which
      // keys by the entity's principal key read from its ZorphyEntityDescriptor
      // internally — never by rewriting a whole list field, never by a
      // runtimeType switch.
      expect(source, contains('void bindEntity('));
      expect(source, contains('featureState.put('));
      // The concrete leaf, not the `AsyncSlice.ready` factory: the factory
      // redirects to it, so an explicit `isRefreshing: false` is
      // avoid_redundant_argument_values (zuraffa_codegen#643).
      expect(source, contains('AsyncSliceReady<Product>(data: entity)'));
    });

    test('declares the part its concrete state class is generated into', () {
      expect(
        StatePlugin().emitDomainState(feature),
        contains("part 'product_domain_state.zfa.zorphy.dart';"),
      );
      expect(
        StatePlugin().emitUiState(feature),
        contains("part 'product_ui_state.zfa.zorphy.dart';"),
      );
    });

    test('is deterministic — same descriptor, same bytes', () {
      expect(
        StatePlugin().emitDomainState(feature),
        equals(StatePlugin().emitDomainState(feature)),
      );
    });

    test('declares the zorphy part so the concrete state is reachable', () {
      // zorphy generates the concrete `ProductDomainState` beside the spec as
      // `product_domain_state.zfa.zorphy.dart`; without the part directive the
      // class is unreachable from the import (issue #546).
      expect(
        StatePlugin().emitDomainState(feature),
        contains("part 'product_domain_state.zfa.zorphy.dart';"),
      );
    });

    test('parses as a valid Dart compilation unit', () {
      expect(
        parseString(content: StatePlugin().emitDomainState(feature)).errors,
        isEmpty,
      );
    });
  });

  group('StatePlugin — patch-draft UiState', () {
    test('holds a nullable ZorphyPatch draft, not mutable form fields', () {
      final source = StatePlugin().emitUiState(feature);

      expect(source, contains('class \$ProductUiState'));
      expect(source, contains('@ZorphyState()'));
      expect(source, contains('ZorphyPatch<Product>? get editDraft'));
      // The retired v7 shape: one nullable mutable field per entity field.
      expect(source, isNot(contains('String? name')));
    });

    test('exposes the transient axes as AsyncSlice getters', () {
      final source = StatePlugin().emitUiState(feature);
      expect(source, contains('AsyncSlice<Product> get activeSlice'));
      expect(source, contains('AsyncSlice<void> get submitSlice'));
      // The UI state names Product too, so it carries the same entity import
      // (arrrrny/zuraffa_codegen#509): asserting it only on the domain state
      // would pass a regression that splits the shared libraryOf.
      expect(
        source,
        contains("import '../../domain/entities/product/product.dart';"),
      );
    });

    test('never emits a duplicate mutator alongside the getters', () {
      final source = StatePlugin().emitUiState(feature);
      // A `@ZorphyState` abstract root declares getters only; zorphy generates
      // the concrete class and its copyWith, so a hand-written setter here
      // would both drift from generated code and re-introduce mutable fields.
      expect(source, isNot(contains('setDraft')));
      expect(source, isNot(contains(' = ')));
    });

    test('declares the zorphy part so the concrete state is reachable', () {
      expect(
        StatePlugin().emitUiState(feature),
        contains("part 'product_ui_state.zfa.zorphy.dart';"),
      );
    });

    test('parses as a valid Dart compilation unit', () {
      expect(
        parseString(content: StatePlugin().emitUiState(feature)).errors,
        isEmpty,
      );
    });
  });

  group('StatePlugin — per-intent UiState slices', () {
    const withIntents = VpcFeature(
      entity: 'AgentSessionDocument',
      feature: 'agent',
      intents: [
        VpcIntent(
          name: 'PromptAgent',
          usecase: 'PromptAgentUseCase',
          resultType: 'AgentSessionDocument',
          slice: 'activeSlice',
        ),
        VpcIntent(
          name: 'ApproveTool',
          usecase: 'ApproveToolUseCase',
          resultType: 'bool',
          slice: 'approveSlice',
        ),
      ],
    );

    test('declares one AsyncSlice getter per distinct intent slice', () {
      final source = StatePlugin().emitUiState(withIntents);

      expect(
        source,
        contains('AsyncSlice<AgentSessionDocument> get activeSlice'),
      );
      // A bool-returning use case settles AsyncSlice<bool>, never the
      // entity-typed activeSlice (zuraffa_codegen#639).
      expect(source, contains('AsyncSlice<bool> get approveSlice'));
      expect(source, contains('AsyncSlice<void> get submitSlice'));
      expect(
        source,
        contains('ZorphyPatch<AgentSessionDocument>? get editDraft'),
      );
    });

    test('declares a slice once when two intents settle it', () {
      const shared = VpcFeature(
        entity: 'Product',
        feature: 'product',
        intents: [
          VpcIntent(
            name: 'Load',
            usecase: 'LoadUseCase',
            resultType: 'Product',
            slice: 'activeSlice',
          ),
          VpcIntent(
            name: 'Reload',
            usecase: 'ReloadUseCase',
            resultType: 'Product',
            slice: 'activeSlice',
          ),
        ],
      );

      final source = StatePlugin().emitUiState(shared);
      expect(
        'AsyncSlice<Product> get activeSlice'.allMatches(source),
        hasLength(1),
      );
    });

    test('keeps the default activeSlice when no intent names one', () {
      final source = StatePlugin().emitUiState(feature);
      expect(source, contains('AsyncSlice<Product> get activeSlice'));
    });
  });

  group('StatePlugin — fixed-getter vs slice collision (issue #2162)', () {
    // The UI state declares fixed `editDraft` / `submitSlice` getters AND one
    // getter per intent slice. A slice named after a fixed getter used to emit
    // both, producing `duplicate_definition` in the emitted consumer. The guard
    // resolves the collision in favour of the owning slice.

    test(
      'a slice named submitSlice emits one submitSlice getter, not a duplicate',
      () {
        const feature = VpcFeature(
          entity: 'Product',
          feature: 'product',
          intents: [
            VpcIntent(
              name: 'SubmitProduct',
              usecase: 'SubmitProductUseCase',
              resultType: 'void',
              slice: 'submitSlice',
            ),
          ],
        );

        final source = StatePlugin().emitUiState(feature);

        expect(
          'AsyncSlice<void> get submitSlice'.allMatches(source).length,
          1,
          reason:
              'the slice owns submitSlice; the fixed default must not repeat',
        );
        expect(
          parseString(content: source).errors,
          isEmpty,
          reason: 'no duplicate_definition may reach the emitted consumer',
        );
      },
    );

    test('a slice named editDraft emits one editDraft getter, not a duplicate', () {
      const feature = VpcFeature(
        entity: 'Product',
        feature: 'product',
        intents: [
          VpcIntent(
            name: 'EditProduct',
            usecase: 'EditProductUseCase',
            resultType: 'Product',
            slice: 'editDraft',
          ),
        ],
      );

      final source = StatePlugin().emitUiState(feature);

      expect(
        'get editDraft'.allMatches(source).length,
        1,
        reason:
            'the slice owns editDraft; the fixed draft getter must not repeat',
      );
      expect(source, contains('AsyncSlice<Product> get editDraft'));
      expect(parseString(content: source).errors, isEmpty);
    });
  });

  group('StatePlugin — emitted imports', () {
    test('imports the Layer-1 kernel, zorphy and the entity library', () {
      // Exact list, not contains: a duplicate URI is an analyze info the
      // consumer sees. The Layer-3 `zuraffa` umbrella is deliberately absent:
      // the emitted pair names only Layer-1 symbols plus the zorphy
      // annotations, so a pure-kernel consumer must not be forced onto the
      // umbrella (arrrrny/zuraffa_codegen#775). `zorphy_annotation` is imported
      // explicitly by default because the pinned dev.67 kernel does not re-export
      // the zorphy surface (`@ZorphyState`, `ZorphyPatch`); for a target kernel
      // that does (dev.68+, zuraffa_core#564) the emitter omits it as redundant
      // (arrrrny/zuraffa_codegen#1915). That is measured by
      // `test/plugins/state/state_compiles_clean_test.dart`, not assumed
      // (arrrrny/zuraffa_codegen#546).
      final sources = <String, String>{
        StatePlugin().emitDomainState(feature):
            "part 'product_domain_state.zfa.zorphy.dart';",
        StatePlugin().emitUiState(feature):
            "part 'product_ui_state.zfa.zorphy.dart';",
      };
      for (final entry in sources.entries) {
        final source = entry.key;
        final imports = RegExp(
          r"^import '([^']+)';$",
          multiLine: true,
        ).allMatches(source).map((match) => match.group(1)!).toList();
        expect(imports, [
          'package:zorphy_annotation/zorphy_annotation.dart',
          'package:zuraffa_core/zuraffa_core.dart',
          '../../domain/entities/product/product.dart',
        ]);
        // The part directive IS required: without it the concrete state class
        // zorphy generates beside this library is unreachable (#546).
        expect(
          source,
          contains(entry.value),
          reason: 'the state library must declare the part it parents',
        );
      }
    });
  });

  group('StatePlugin — plan', () {
    test(
      'plans the colocated part files under the feature directory',
      () async {
        final files = StatePlugin().buildFiles(
          feature,
          directory: 'lib/src/features/product',
        );

        expect(files.keys, [
          'lib/src/features/product/product_domain_state.zfa.dart',
          'lib/src/features/product/product_ui_state.zfa.dart',
        ]);
        expect(files.values, everyElement(contains('@ZorphyState()')));
        expect(files.values.every((s) => !s.contains('StringBuffer')), isTrue);
      },
    );

    test(
      'plans under the snake-cased feature directory of its target',
      () async {
        final generation = GenerationContext.create(
          fileSystem: InMemoryFileSystem(),
        );
        final plan = await StatePlugin(target: 'Product').plan(generation);

        // The directory is the plugin's routing contract, not a detail of
        // `buildFiles`: a corrupted separator silently writes the parts outside
        // `lib/`, where nothing imports them.
        expect(plan.operations.map((o) => o.path), [
          'lib/src/features/product/product_domain_state.zfa.dart',
          'lib/src/features/product/product_ui_state.zfa.dart',
        ]);
        expect(
          plan.operations.map((o) => o.content),
          everyElement(contains('@ZorphyState()')),
        );
      },
    );

    test('derives the entity import from the actual output directory', () {
      final source = StatePlugin().emitDomainState(
        feature,
        directory: 'lib/src/features/product/nested',
      );

      expect(
        source,
        contains("import '../../../domain/entities/product/product.dart';"),
      );
    });

    test('follows a caller-chosen entity path instead of the default', () {
      final source = StatePlugin(
        entityPath: 'lib/src/domain/model/product.dart',
      ).emitDomainState(feature);

      expect(source, contains("import '../../domain/model/product.dart';"));
    });

    test('honors a feature-level entity path in libraryOf (issue #2162)', () {
      const withFeaturePath = VpcFeature(
        entity: 'Product',
        feature: 'product',
        entityPath: 'lib/src/domain/model/product.dart',
      );

      final source = StatePlugin().emitDomainState(withFeaturePath);

      expect(
        source,
        contains("import '../../domain/model/product.dart';"),
        reason: 'libraryOf must prefer feature.entityPath over the default',
      );
      expect(
        source,
        isNot(contains("import '../../domain/entities/product/product.dart';")),
        reason: 'the default entity path must not also be imported',
      );
    });

    test('plans nothing without a target', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await StatePlugin().plan(generation);
      expect(plan.operations, isEmpty);
    });
  });

  group('StatePlugin — emitted declaration flags', () {
    test('the domain-state root is an abstract @ZorphyState class', () {
      final spec = StatePlugin().domainStateClass(feature);
      // zorphy generates the concrete class from the abstract root, so a
      // concrete emission here would be a second, drifting definition.
      expect(spec.abstract, isTrue);
      expect(spec.name, '\$ProductDomainState');
      expect(spec.name, startsWith('\$'));
    });

    test('the ui-state root is an abstract @ZorphyState class', () {
      final spec = StatePlugin().uiStateClass(feature);
      expect(spec.abstract, isTrue);
      expect(spec.name, '\$ProductUiState');
      expect(spec.name, startsWith('\$'));
    });

    test('both roots carry the ZorphyState annotation', () {
      for (final spec in [
        StatePlugin().domainStateClass(feature),
        StatePlugin().uiStateClass(feature),
      ]) {
        expect(
          spec.annotations.map((a) => a.accept(DartEmitter()).toString()),
          contains('ZorphyState()'),
        );
      }
    });
  });

  group(
    'StatePlugin — import shape follows the target kernel (issue #1915)',
    () {
      /// A make context rooted at a consumer whose `pubspec.lock` resolves
      /// `zuraffa_core` to [coreVersion] — the shape `make_runner.dart` builds,
      /// so the emission under test sees the same target kernel a real build does.
      GenerationContext contextLockedTo(String coreVersion) {
        final fs = InMemoryFileSystem()
          ..seed(
            'pubspec.lock',
            'packages:\n'
                '  zuraffa_core:\n'
                '    dependency: "direct main"\n'
                '    description:\n'
                '      name: zuraffa_core\n'
                '    source: hosted\n'
                '    version: "$coreVersion"\n',
          );
        return GenerationContext.create(fileSystem: fs);
      }

      test(
        'drops the redundant zorphy import when the lock resolves dev.68+',
        () async {
          final plan = await StatePlugin(target: 'Product')
              .plan(contextLockedTo('8.0.0-dev.68'));
          for (final operation in plan.operations) {
            expect(
              operation.content!,
              isNot(
                contains(
                  "import 'package:zorphy_annotation/zorphy_annotation.dart';",
                ),
              ),
              reason:
                  'zuraffa_core dev.68+ re-exports the zorphy surface from the '
                  'runtime barrel, so the direct import is redundant '
                  '(arrrrny/zuraffa_codegen#1915)',
            );
            expect(
              operation.content!,
              contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
            );
          }
        },
      );

      test(
        'keeps the direct zorphy import when the lock resolves dev.67',
        () async {
          final plan = await StatePlugin(target: 'Product')
              .plan(contextLockedTo('8.0.0-dev.67'));
          for (final operation in plan.operations) {
            expect(
              operation.content!,
              contains(
                "import 'package:zorphy_annotation/zorphy_annotation.dart';",
              ),
            );
          }
        },
      );
    },
  );
}
