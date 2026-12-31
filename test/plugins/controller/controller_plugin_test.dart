import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:code_builder/code_builder.dart'
    show FieldModifier, TypeReference;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/vpc_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';

/// `ControllerPlugin` + `VpcFactory` — the lean v8 controller emitter
/// (ZCG-006 / issue #40).
///
/// The contract under test:
///
///  * one `ZfaController<UiState, ZorphyIntentBase, Object>` subclass per
///    feature with a single `dispatch(ZorphyIntentBase, ZfaContext)` entry
///    point (the kernel's own contract, issue #272);
///  * the dispatch loop routes `@ZorphyIntent` commands through the feature's
///    `UseCase`s and writes the result into the `AsyncSlice` the intent names —
///    retiring the multi-method presenter boilerplate;
///  * emission is `package:code_builder` only and deterministic.
void main() {
  const feature = VpcFeature(
    entity: 'Product',
    feature: 'product',
    intents: [
      VpcIntent(
        name: 'LoadProduct',
        usecase: 'GetProductUseCase',
        resultType: 'Product',
        slice: 'activeSlice',
      ),
    ],
  );

  group('ControllerPlugin — descriptor', () {
    test('provides the ui capability and depends on state', () {
      final plugin = ControllerPlugin();
      expect(plugin.id, 'controller');
      expect(plugin.provides, contains(Capability.ui));
      expect(plugin.dependsOn, contains(Capability.state));
    });
  });

  group('ControllerPlugin — lean dispatch controller', () {
    test('emits a ZfaController subclass over the kernel axes', () {
      final source = ControllerPlugin().emitController(feature);

      expect(source, contains('final class ProductController'));
      expect(
        source,
        contains(
          'extends ZfaController<ProductUiState, ZorphyIntentBase, Object>',
        ),
      );
      expect(source, contains('ProductController('));
      expect(source, contains('ProductUiState initialUi'));
      // The pre-v8 super parameters are gone: the kernel base takes none.
      expect(source, isNot(contains('initialDomain')));
      expect(source, isNot(contains('runner:')));
    });

    test(
      'imports the Layer-1 kernel and zorphy, never the Layer-3 umbrella',
      () {
        final source = ControllerPlugin().emitController(feature);

        // The emitted controller names only Layer-1 symbols (`ZfaController`,
        // `ZfaSignal`, `ZfaContext`, `AsyncSlice`, `Result`, `AppFailure`) plus
        // zorphy's `ZorphyIntentBase`, so importing the Layer-3 `zuraffa`
        // umbrella would force a pure-kernel consumer to take it as a runtime
        // dependency (arrrrny/zuraffa_codegen#775).
        expect(
          source,
          contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
        );
        expect(
          source,
          contains(
            "import 'package:zorphy_annotation/zorphy_annotation.dart';",
          ),
        );
        expect(
          source,
          isNot(contains("import 'package:zuraffa/zuraffa.dart';")),
        );
      },
    );

    test('dispatches every @ZorphyIntent through its UseCase', () {
      final source = ControllerPlugin().emitController(feature);

      expect(source, contains('GetProductUseCase'));
      // The single dispatch entry point the kernel contract declares.
      expect(source, contains('Future<Result<Object?, AppFailure>> dispatch('));
      expect(source, isNot(contains('dispatchIntent')));
    });

    test('binds the dispatched intent value instead of a zero-arg pattern', () {
      final source = ControllerPlugin().emitController(feature);

      // `dispatch` receives the typed instance: the arm must bind it so the
      // handler gets `LoadProductIntent`, never the base `ZorphyIntentBase`
      // (zuraffa_codegen#639).
      expect(
        source,
        contains(
          'final LoadProductIntent typed => _runLoadProduct(typed, ctx),',
        ),
      );
      expect(source, isNot(contains('LoadProductIntent()')));
    });

    test('imports the use-case library the spec declares', () {
      const withPath = VpcFeature(
        entity: 'AgentSessionDocument',
        feature: 'agent',
        outputRoot: 'lib/src/presentation',
        intents: [
          VpcIntent(
            name: 'PromptAgent',
            usecase: 'PromptAgentUseCase',
            resultType: 'AgentSessionDocument',
            slice: 'activeSlice',
            usecasePath:
                'lib/src/domain/usecases/agent/prompt_agent_use_case.dart',
          ),
        ],
      );

      expect(
        ControllerPlugin().emitController(withPath),
        contains(
          "import '../../domain/usecases/agent/prompt_agent_use_case.dart';",
        ),
      );
    });

    test('imports the intents from the declared intents library', () {
      const separateIntents = VpcFeature(
        entity: 'AgentSessionDocument',
        feature: 'agent',
        outputRoot: 'lib/src/presentation',
        intentsPath: 'lib/src/domain/intents/agent_intents.dart',
        intents: [
          VpcIntent(
            name: 'PromptAgent',
            usecase: 'PromptAgentUseCase',
            resultType: 'AgentSessionDocument',
            slice: 'activeSlice',
            usecasePath:
                'lib/src/domain/usecases/agent/prompt_agent_use_case.dart',
          ),
        ],
      );

      expect(
        ControllerPlugin().emitController(separateIntents),
        allOf(
          contains("import '../../domain/intents/agent_intents.dart';"),
          // The result type is the entity, and the intents library does not
          // re-export it (zuraffa_codegen#646).
          contains(
            "import '../../domain/entities/agent_session_document/"
            "agent_session_document.dart';",
          ),
        ),
      );
    });

    test('imports a shared use-case library once for two intents', () {
      const shared = VpcFeature(
        entity: 'AgentSessionDocument',
        feature: 'agent',
        outputRoot: 'lib/src/presentation',
        intents: [
          VpcIntent(
            name: 'PromptAgent',
            usecase: 'PromptAgentUseCase',
            resultType: 'AgentSessionDocument',
            slice: 'activeSlice',
            usecasePath: 'lib/src/domain/usecases/agent/agent_use_cases.dart',
          ),
          VpcIntent(
            name: 'CancelAgent',
            usecase: 'CancelAgentUseCase',
            resultType: 'AgentSessionDocument',
            slice: 'activeSlice',
            usecasePath: 'lib/src/domain/usecases/agent/agent_use_cases.dart',
          ),
        ],
      );

      final source = ControllerPlugin().emitController(shared);
      expect(
        "import '../../domain/usecases/agent/agent_use_cases.dart';".allMatches(
          source,
        ),
        hasLength(1),
        reason: 'a duplicate import fails analyze on the generated controller',
      );
    });

    group('ControllerPlugin — entityImport gating (issue #2162)', () {
      test('does not import the entity library when no intent types it', () {
        const voidOnlySeparate = VpcFeature(
          entity: 'Product',
          feature: 'product',
          outputRoot: 'lib/src/presentation',
          intentsPath: 'lib/src/domain/intents/product_intents.dart',
          intents: [
            VpcIntent(
              name: 'ResetProduct',
              usecase: 'ResetProductUseCase',
              resultType: 'void',
              slice: 'resetSlice',
            ),
          ],
        );

        final source = ControllerPlugin().emitController(voidOnlySeparate);

        // The intents library is still imported — the command class is named.
        expect(
          source,
          contains("import '../../domain/intents/product_intents.dart';"),
        );
        // But the entity library is not: no intent result types Product, so the
        // entity import would be an unused_import (issue #2162).
        expect(
          source,
          isNot(
            contains("import '../../domain/entities/product/product.dart';"),
          ),
        );
      });

      test(
        'imports the entity library when a slice type names it composite',
        () {
          const composite = VpcFeature(
            entity: 'Product',
            feature: 'product',
            outputRoot: 'lib/src/presentation',
            intentsPath: 'lib/src/domain/intents/product_intents.dart',
            intents: [
              VpcIntent(
                name: 'ListProducts',
                usecase: 'ListProductsUseCase',
                resultType: 'List<Product>',
                slice: 'listSlice',
              ),
            ],
          );

          final source = ControllerPlugin().emitController(composite);

          expect(
            source,
            contains("import '../../domain/entities/product/product.dart';"),
            reason:
                'a composite type naming the entity still needs its library',
          );
        },
      );
    });

    test('derives the use-case import from the feature use-case root', () {
      const withRoot = VpcFeature(
        entity: 'AgentSessionDocument',
        feature: 'agent',
        outputRoot: 'lib/src/presentation',
        usecaseRoot: 'lib/src/domain/usecases/agent',
        intents: [
          VpcIntent(
            name: 'PromptAgent',
            usecase: 'PromptAgentUseCase',
            resultType: 'AgentSessionDocument',
            slice: 'activeSlice',
          ),
        ],
      );

      expect(
        ControllerPlugin().emitController(withRoot),
        contains(
          "import '../../domain/usecases/agent/prompt_agent_use_case.dart';",
        ),
      );
    });

    test('updates the AsyncSlice the intent names', () {
      final source = ControllerPlugin().emitController(feature);

      expect(source, contains('activeSlice'));
      expect(source, contains('AsyncSlice<Product>.loading()'));
      expect(source, contains('AsyncSlice<Product>.failed('));
      // The concrete leaf the `AsyncSlice.ready` factory redirects to: the
      // factory's `isRefreshing` reads as defaulted to the analyzer, so an
      // explicit `false` is avoid_redundant_argument_values (zuraffa_codegen#643).
      expect(source, contains('AsyncSliceReady<Product>(data: value)'));
      expect(source, isNot(contains('isRefreshing')));
    });

    test('a void result settles without a void assignment', () {
      const voidFeature = VpcFeature(
        entity: 'Product',
        feature: 'product',
        intents: [
          VpcIntent(
            name: 'ResetProduct',
            usecase: 'ResetProductUseCase',
            resultType: 'void',
            slice: 'resetSlice',
          ),
        ],
      );
      final source = ControllerPlugin().emitController(voidFeature);

      // `data: value` on a `void` slice is void_checks; `ok(value)` on an
      // `Object?` parameter is the same assignment one line down.
      expect(source, contains('AsyncSliceReady<void>(data: null)'));
      expect(source, contains('Result<Object?, AppFailure>.ok(null)'));
      expect(source, isNot(contains('AsyncSliceReady<void>(data: value)')));
      expect(source, isNot(contains('ok(value)')));
    });

    test('normalizes a raw use-case error at the dispatch boundary', () {
      final source = ControllerPlugin().emitController(feature);

      // The kernel assigns normalization to `dispatch`: a stray error from a
      // use case must become `Result.err` + a failed slice, never escape.
      expect(source, contains('on Object catch (error, stackTrace)'));
      expect(
        source,
        contains('final failure = AppFailure.from(error, stackTrace);'),
      );
      expect(
        source,
        contains('return Result<Object?, AppFailure>.err(failure);'),
      );

      final unit = parseString(content: source).unit;
      final collector = _CatchCollector();
      unit.accept(collector);
      final caught = collector.catchClauses.single.toSource();
      expect(caught, contains('AsyncSlice<Product>.failed('));
      expect(caught, contains('failure: failure'));
    });

    test('dispose releases the owned state signal', () {
      final source = ControllerPlugin().emitController(feature);

      // An empty dispose leaves the signal, its subscriber set and every
      // subscription reachable for as long as the controller is (a DI
      // singleton, a retained route) — the leak arrrrny/zuraffa_codegen#868
      // tracked and arrrrny/zuraffa_core#390 unblocked. The flag is set
      // before the signal dies so a racing dispatch sees it.
      expect(
        source,
        matches(
          RegExp(
            r'@override\s+void dispose\(\) \{\s*_disposed = true;\s*'
            r'_state\.dispose\(\);\s*\}',
          ),
        ),
      );
    });

    test('a disposed controller never touches its dead signal', () {
      final source = ControllerPlugin().emitController(feature);

      // `dispose()` kills `_state`, so a later dispatch must answer the
      // kernel's typed failure instead of throwing a raw `StateError`, and
      // the patch an in-flight dispatch resumes into must be skipped.
      expect(source, contains('bool _disposed = false;'));
      expect(source, contains('if (_disposed) return;'));
      expect(source, contains('AppFailure.policyDenied('));
      expect(source, contains("code: 'controller.disposed'"));
    });

    test('guards every slice write with a per-slice generation token', () {
      final source = ControllerPlugin().emitController(feature);

      // Two overlapping dispatches race: the slower, earlier call resumes
      // last and would overwrite the slice the newer call wrote. The token is
      // taken before the first await, and every write for the slice carries
      // it so _patchSlice can drop a stale one (issue #1219).
      expect(
        source,
        contains('final Map<String, int> _sliceGenerations = <String, int>{};'),
      );
      expect(source, contains('int _nextSliceGeneration(String slice)'));
      // The counter's exact body: the bump direction and the zero floor are
      // both load-bearing (a descending or unseeded counter still "works" at
      // runtime, so only the emitted text pins them).
      expect(
        source,
        contains('final int next = (_sliceGenerations[slice] ?? 0) + 1;'),
      );
      expect(source, contains('_sliceGenerations[slice] = next;'));
      expect(source, contains('return next;'));
      final token = source.indexOf(
        "final int generation = _nextSliceGeneration('activeSlice');",
      );
      expect(token, isNonNegative);
      expect(token, lessThan(source.indexOf('await')));
      expect(
        RegExp(r"_patchSlice\('activeSlice', generation, \(ui\) \{")
            .allMatches(source),
        hasLength(3),
        reason: 'loading, settled and failed writes must all be guarded',
      );
      expect(
        source,
        contains('if (_sliceGenerations[slice] != generation) return;'),
      );
      expect(source, contains('patchUiState(patch);'));
      // `patchUiState` keeps its one-argument public shape: a consumer's
      // controller test drives it after dispose, so the guard belongs to
      // `_patchSlice` beside it, never in that signature (issue #1219).
      expect(source, contains('void patchUiState('));
      expect(source, isNot(contains("patchUiState('")));
    });

    test('a shared slice serializes both intents through one counter', () {
      const shared = VpcFeature(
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
            name: 'CancelAgent',
            usecase: 'CancelAgentUseCase',
            resultType: 'AgentSessionDocument',
            slice: 'activeSlice',
          ),
        ],
      );
      final source = ControllerPlugin().emitController(shared);

      // The key is the slice, not the intent: a prompt and a cancel write the
      // same `activeSlice`, so the later dispatch must invalidate the earlier
      // one whatever handler it came from.
      expect(
        RegExp(r"final int generation = _nextSliceGeneration\('activeSlice'\);")
            .allMatches(source),
        hasLength(2),
      );
      expect(source, isNot(contains("_nextSliceGeneration('cancelSlice')")));
    });

    test('is deterministic', () {
      expect(
        ControllerPlugin().emitController(feature),
        equals(ControllerPlugin().emitController(feature)),
      );
    });

    test('parses as a valid Dart compilation unit', () {
      final result = parseString(
        content: ControllerPlugin().emitController(feature),
      );
      expect(result.errors, isEmpty);
      expect(
        result.unit.declarations.whereType<ClassDeclaration>(),
        isNotEmpty,
      );
    });
  });

  group('VpcFactory — controller shell', () {
    test('builds the controller class spec without hand-rolled strings', () {
      final spec = VpcFactory().controllerClass(
        className: 'ProductController',
        uiState: 'ProductUiState',
      );
      expect(spec.name, 'ProductController');
      expect(spec.extend?.symbol, 'ZfaController');
    });
  });

  group('ControllerPlugin — emitted declaration flags', () {
    // Each flag is load-bearing: flip it and the use-case wiring stops being a
    // required named parameter, or the runner field stops being an immutable
    // late final — either way the emitted controller no longer compiles.
    test('every use-case dependency is an initializing formal', () {
      final spec = ControllerPlugin().controllerClass(feature);
      final params = spec.constructors.single.requiredParameters;
      final useCaseParam = params.singleWhere(
        (p) => p.name == '_loadProductUseCase',
      );
      // A private named parameter is not callable from another library, so the
      // dependency is positional and initializes the field directly
      // (prefer_initializing_formals, zuraffa_codegen#643).
      expect(useCaseParam.named, isFalse);
      expect(useCaseParam.toThis, isTrue);
    });

    test('the use-case fields are final, not mutable', () {
      final spec = ControllerPlugin().controllerClass(feature);
      final field = spec.fields.singleWhere(
        (f) => f.name == '_loadProductUseCase',
      );
      expect(field.modifier, FieldModifier.final$);
      expect(field.late, isFalse);
    });

    test('the controller extends the generic base, not a bare one', () {
      final spec = ControllerPlugin().controllerClass(feature);
      final base = spec.extend! as TypeReference;
      expect(base.symbol, 'ZfaController');
      expect(base.types, hasLength(3));
    });
  });

  group(
    'ControllerPlugin — import shape follows the target kernel (issue #1915)',
    () {
      /// A make context rooted at a consumer whose `pubspec.lock` resolves
      /// `zuraffa_core` to [coreVersion] — the shape `make_runner.dart` builds.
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
          final plan = await ControllerPlugin(feature: feature)
              .plan(contextLockedTo('8.0.0-dev.68'));
          expect(plan.operations, hasLength(1));
          final content = plan.operations.single.content!;
          expect(
            content,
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
            content,
            contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
          );
        },
      );

      test(
        'keeps the direct zorphy import when the lock resolves dev.67',
        () async {
          final plan = await ControllerPlugin(feature: feature)
              .plan(contextLockedTo('8.0.0-dev.67'));
          final content = plan.operations.single.content!;
          expect(
            content,
            contains(
              "import 'package:zorphy_annotation/zorphy_annotation.dart';",
            ),
          );
        },
      );
    },
  );
}

/// Collects every `catch` clause in an emitted compilation unit so a test can
/// assert on the dispatch boundary's normalization block in isolation.
class _CatchCollector extends RecursiveAstVisitor<void> {
  final catchClauses = <CatchClause>[];

  @override
  void visitCatchClause(CatchClause node) {
    catchClauses.add(node);
    super.visitCatchClause(node);
  }
}
