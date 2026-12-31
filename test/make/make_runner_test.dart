import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';

import '../support/consumer_package.dart';
import '../support/file_matchers.dart';

/// `runMake` is the one seam behind the `zfa make` verb: atomic, chainable, and
/// capability-closed (zuraffa_codegen#124). These pin the dry-run planner, the
/// capability closure, and the JSON report without touching the disk.
MakeStep useCaseStep({String target = 'UpdateProduct', String? outputType}) {
  final resolvedOutput = outputType ?? target;
  return MakeStep(
    plugin: 'usecase',
    target: target,
    spec: {
      'intentType': '${target}Intent',
      'outputType': resolvedOutput,
      'identityFields': const ['id'],
      'phases': [
        {
          'name': 'run',
          'inputType': '${target}Intent',
          'outputType': resolvedOutput,
          'serviceField': '_service',
          'executeMethod': 'run',
        },
      ],
    },
  );
}

void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zfa_make_runner_'));
  tearDown(() => temp.deleteSync(recursive: true));

  test(
    'plans the entity and its paired test, writing nothing on a dry run',
    () async {
      final outcome = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
        dryRun: true,
      );
      expect(outcome.exitCode, ExitProtocol.success);
      expect(outcome.operations, hasLength(2));
      expect(
        outcome.operations.first.path,
        'lib/src/domain/entities/product/product.dart',
      );
      expect(
        outcome.operations.last.path,
        'test/domain/entities/product/product_test.dart',
      );
      expect(temp.listSync(), isEmpty, reason: 'a dry run writes nothing');
    },
  );

  test('a consumer-declared entity is referenced, never re-emitted', () async {
    // zuraffa_codegen#1249: the usecase's output entity already lives in the
    // consumer's flat v8 tree, so the closure must not synthesize a second
    // declaration under lib/src/domain/entities/.
    seedConsumerPackage(
      temp,
      types: [
        'UpdateProductIntent',
        'UpdateProduct',
        'UpdateProductRepository',
      ],
      libraryPath: 'lib/src/entities/update_product.dart',
    );
    final outcome = await runMake(
      steps: [useCaseStep()],
      root: temp.path,
      dryRun: true,
    );
    expect(outcome.exitCode, ExitProtocol.success);
    expect(
      outcome.diagnostics.join('\n'),
      contains(
        'reused existing entity:UpdateProduct declared at '
        'package:consumer_app/src/entities/update_product.dart '
        '(--with-deps)',
      ),
    );
    expect(
      outcome.diagnostics.join('\n'),
      isNot(contains('added transitive dependency entity:UpdateProduct')),
    );
    expect(
      outcome.operations.map((o) => o.path),
      isNot(
        contains('lib/src/domain/entities/update_product/update_product.dart'),
      ),
    );
    expect(
      outcome.operations.map((o) => o.path),
      isNot(
        contains(
          'test/domain/entities/update_product/update_product_test.dart',
        ),
      ),
    );
  });

  test('a declared port plans its scripted fake, not a data source', () async {
    // zuraffa_codegen#1435: `mock:<Port>` names an interface, so the closure
    // must not synthesize an entity for it and the emitter must plan the
    // scripted fake plus the shared driver.
    seedConsumerPackage(temp, types: const ['Placeholder']);
    final portFile = File('${temp.path}/lib/src/ports/http_transport.dart')
      ..createSync(recursive: true);
    portFile.writeAsStringSync('''
abstract interface class HttpTransport {
  Future<Result<String, AppFailure>> send(String request, {required ZfaContext context});
}
''');

    final outcome = await runMake(
      steps: [parseStepToken('mock:HttpTransport')],
      root: temp.path,
      dryRun: true,
    );

    expect(outcome.exitCode, ExitProtocol.success);
    expect(outcome.operations.map((operation) => operation.path), [
      'lib/src/testing/mock_script.dart',
      'lib/src/testing/fakes/fake_http_transport.dart',
    ]);
    expect(
      outcome.operations.map((operation) => operation.path),
      isNot(contains(contains('mock_http_transport_data_source'))),
    );
    expect(
      outcome.diagnostics.join('\n'),
      isNot(contains('reused existing entity:HttpTransport')),
    );
  });

  test('two port steps plan the shared driver once', () async {
    // The review of #1439: every step plans before the single transaction
    // commits, so a per-step driver plan stages the same path twice and the
    // atomic batch rolls back with `duplicate operation in one batch`.
    seedConsumerPackage(temp, types: const ['Placeholder']);
    for (final entry in {
      'http_transport': 'HttpTransport',
      'storage': 'Storage',
    }.entries) {
      File('${temp.path}/lib/src/ports/${entry.key}.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('''
abstract interface class ${entry.value} {
  Future<Result<String, AppFailure>> call();
}
''');
    }

    final outcome = await runMake(
      steps: [
        parseStepToken('mock:HttpTransport'),
        parseStepToken('mock:Storage'),
      ],
      root: temp.path,
      withDeps: false,
    );

    expect(outcome.exitCode, ExitProtocol.success);
    expect(
      outcome.operations.where(
        (operation) => operation.path == 'lib/src/testing/mock_script.dart',
      ),
      hasLength(1),
    );
    expect(
      outcome.operations.map((operation) => operation.path),
      contains('lib/src/testing/fakes/fake_storage.dart'),
    );
  });

  test('the closure reuses an entity that already exists on disk', () async {
    seedConsumerPackage(
      temp,
      types: [
        'UpdateProductIntent',
        'UpdateProduct',
        'UpdateProductRepository',
      ],
      libraryPath: 'lib/src/domain/entities/update_product/update_product.dart',
    );
    final entityPath =
        'lib/src/domain/entities/update_product/update_product.dart';
    final entityFile = File('${temp.path}/$entityPath');
    final before = entityFile.readAsStringSync();

    final outcome = await runMake(steps: [useCaseStep()], root: temp.path);

    expect(outcome.exitCode, ExitProtocol.success);
    expect(
      outcome.diagnostics.join('\n'),
      contains('reused existing entity:UpdateProduct (--with-deps)'),
    );
    expect(
      outcome.diagnostics.join('\n'),
      isNot(contains('added transitive dependency entity:UpdateProduct')),
    );
    expect(outcome.operations.map((o) => o.path), isNot(contains(entityPath)));
    expect(
      entityFile.readAsStringSync(),
      before,
      reason: 'the existing declaration is never rewritten',
    );
    expect(
      outcome.operations.map((o) => o.path),
      contains('test/domain/entities/update_product/update_product_test.dart'),
      reason: 'a half-generated entity still emits its missing paired test',
    );
  });

  test(
    'a reused entity emits its paired test from the declared principal key',
    () async {
      // arrrrny/zuraffa#2558: the capability closure synthesizes `entity:Cart`
      // with the `id` defaults, so when the entity already exists on disk the
      // paired test it still emits (#543) pinned `CartLenses.id` /
      // `CartFields.id` on a type that never declared `id`.
      const entityPath = 'lib/src/domain/entities/cart/cart.dart';
      seedConsumerPackage(
        temp,
        types: ['Cart', 'CartRepository'],
        libraryPath: entityPath,
      );
      File('${temp.path}/$entityPath').writeAsStringSync('''
import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'cart.zorphy.dart';

@ZorphyEntity(principalKey: #cartId)
abstract class \$Cart {
  String get cartId;
  String get name;
}
''');
      File('${temp.path}/lib/src/domain/entities/cart/cart.zorphy.dart')
          .writeAsStringSync('''
part of 'cart.dart';

final class Cart {}

final class CartFields {
  static const ZorphyField<Cart, String> cartId = ZorphyField<Cart, String>(
    name: 'cartId',
    jsonKey: 'cartId',
    pointer: '/cartId',
  );

  static const ZorphyField<Cart, String> name = ZorphyField<Cart, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: '/name',
  );
}
''');

      final outcome = await runMake(
        steps: [
          MakeStep(
            plugin: 'repository',
            target: 'Cart',
            spec: const {'store': true},
          ),
        ],
        root: temp.path,
      );

      expect(outcome.exitCode, ExitProtocol.success);
      expect(
        outcome.diagnostics.join('\n'),
        contains('reused existing entity:Cart'),
      );
      final pairedTest = outcome.operations.singleWhere(
        (operation) =>
            operation.path == 'test/domain/entities/cart/cart_test.dart',
      );
      expect(pairedTest.content, contains("'cartId'"));
      expect(pairedTest.content, contains('Cart.lenses.name'));
      expect(pairedTest.content, isNot(contains('Cart.lenses.id')));
      expect(pairedTest.content, isNot(contains('CartFields.id')));
      expect(pairedTest.content, isNot(contains('copyWith(id:')));
    },
  );

  test(
    'a reused entity with a composite principal key emits the record rows',
    () async {
      // The composite key is a record typedef: the paired test pins the count
      // and both ends of the declared order instead of `.single`.
      const entityPath = 'lib/src/domain/entities/listing/listing.dart';
      seedConsumerPackage(temp, types: ['Listing'], libraryPath: entityPath);
      File('${temp.path}/$entityPath').writeAsStringSync('''
part 'listing.zorphy.dart';

@ZorphyEntity(principalKey: [#sellerId, #sku])
abstract class \$Listing {
  String get sellerId;
  String get sku;
  String? get note;
}
''');
      // No `<Listing>Fields` class: the field surface falls back to the spec's
      // own getters, while the principal key still comes from the annotation.
      File('${temp.path}/lib/src/domain/entities/listing/listing.zorphy.dart')
          .writeAsStringSync('''
part of 'listing.dart';

final class Listing {}
''');

      final outcome = await runMake(
        steps: [
          MakeStep(
            plugin: 'repository',
            target: 'Listing',
            spec: const {'store': true},
          ),
        ],
        root: temp.path,
      );

      expect(outcome.exitCode, ExitProtocol.success);
      final pairedTest = outcome.operations.singleWhere(
        (operation) =>
            operation.path == 'test/domain/entities/listing/listing_test.dart',
      );
      expect(pairedTest.content, contains('principalKeyFields.length'));
      expect(pairedTest.content, contains('baseline.principalKey'));
      expect(pairedTest.content, contains("'sellerId'"));
      expect(pairedTest.content, contains("'sku'"));
      expect(pairedTest.content, isNot(contains('ListingFields.id')));
    },
  );

  test('a use case names its entity through outputType', () async {
    seedConsumerPackage(
      temp,
      types: ['UpdateProductIntent', 'Product', 'UpdateProductRepository'],
    );
    final outcome = await runMake(
      steps: [useCaseStep(outputType: 'Product')],
      root: temp.path,
      dryRun: true,
    );
    // The closure targeted Product (the outputType), found it already
    // declared, and left it alone.
    expect(
      outcome.diagnostics.join('\n'),
      contains('reused existing entity:Product declared at'),
    );
    expect(
      outcome.operations.map((o) => o.path),
      isNot(contains('lib/src/domain/entities/product/product.dart')),
    );
  });

  test('--only (withDeps: false) does not expand the closure', () async {
    seedConsumerPackage(
      temp,
      types: [
        'UpdateProductIntent',
        'UpdateProduct',
        'UpdateProductRepository',
      ],
    );
    final outcome = await runMake(
      steps: [useCaseStep()],
      root: temp.path,
      dryRun: true,
      withDeps: false,
    );
    expect(outcome.diagnostics.join('\n'), isNot(contains('transitive')));
  });

  test('a synthesized dependency inherits the output root', () async {
    seedConsumerPackage(
      temp,
      types: ['UpdateAgent', 'AgentIntent', 'Agent', 'AgentRepository'],
    );
    final outcome = await runMake(
      steps: [
        MakeStep(
          plugin: 'view',
          target: 'Agent',
          spec: const {
            'outputRoot': 'lib/src/presentation',
            'intents': [
              {
                'name': 'LoadAgent',
                'usecase': 'LoadAgentUseCase',
                'resultType': 'Agent',
                'slice': 'activeSlice',
              },
            ],
          },
        ),
      ],
      root: temp.path,
      dryRun: true,
    );
    final paths = outcome.operations.map((o) => o.path);
    expect(paths, contains('lib/src/presentation/agent/agent_view.zfa.dart'));
    expect(
      paths,
      contains('lib/src/presentation/agent/agent_ui_state.zfa.dart'),
      reason: "the closure's synthesized state follows the step's root",
    );
    expect(
      paths.where((path) => path.contains('lib/src/features/')),
      isEmpty,
      reason: 'no sibling may drift back to the default layout',
    );
  });

  test('a synthesized entity does not inherit VPC intents', () async {
    seedConsumerPackage(
      temp,
      types: [
        'UpdateAgent',
        'LoadAgent',
        'AgentIntent',
        'Agent',
        'AgentRepository',
      ],
    );
    final outcome = await runMake(
      steps: [
        MakeStep(
          plugin: 'view',
          target: 'Agent',
          spec: const {
            'intents': [
              {
                'name': 'LoadAgent',
                'usecase': 'LoadAgentUseCase',
                'resultType': 'Agent',
                'slice': 'activeSlice',
              },
            ],
          },
        ),
      ],
      root: temp.path,
    );
    expect(outcome.exitCode, ExitProtocol.success);
    // Agent is already declared by the consumer, so the closure never
    // re-emits an entity for it (zuraffa_codegen#1249) and the VPC intent
    // schema of the state step can never leak into one.
    expect(
      outcome.operations.map((o) => o.path),
      isNot(contains('lib/src/domain/entities/agent/agent.dart')),
    );
  });

  test(
    'a closure reuses an entity already on disk instead of re-emitting it',
    () async {
      // zuraffa_codegen#540: `repository:X --store --sync` needs a `fields`
      // spec for the outbox key type, and the capability closure then
      // synthesizes `entity:X` with fields to emit. When the entity was
      // already generated, that synthesized step re-plans the same files and
      // the atomic transaction rolls the whole run back on the conflict.
      final seeded = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
      );
      expect(seeded.exitCode, ExitProtocol.success);

      final outcome = await runMake(
        steps: [
          MakeStep(
            plugin: 'repository',
            target: 'Product',
            spec: const {
              'store': true,
              'sync': true,
              'persistence': 'sqlite',
              'fields': {'id': 'String'},
            },
          ),
        ],
        root: temp.path,
      );

      expect(outcome.exitCode, ExitProtocol.success);
      expect(
        outcome.diagnostics.join('\n'),
        contains('reused existing entity:Product'),
      );
      final paths = outcome.operations.map((o) => o.path);
      expect(
        paths,
        isNot(contains('lib/src/domain/entities/product/product.dart')),
        reason: 'an existing entity is reused, never re-emitted',
      );
      expect(
        paths,
        contains('lib/src/domain/repositories/product_repository.dart'),
      );
      expect(
        paths,
        contains('lib/src/data/datasources/store_product_data_source.dart'),
      );
    },
  );

  test(
    'a closure emits the missing half of a partially-present entity',
    () async {
      // zuraffa_codegen#543: the reuse check dropped the whole synthesized step
      // on the FIRST existing create target, so an entity whose paired test had
      // been deleted was reported as reused and its test never regenerated.
      final seeded = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
      );
      expect(seeded.exitCode, ExitProtocol.success);
      final pairedTest = File(
        '${temp.path}/test/domain/entities/product/product_test.dart',
      );
      expect(pairedTest.existsSync(), isTrue);
      pairedTest.deleteSync();

      final outcome = await runMake(
        steps: [
          MakeStep(
            plugin: 'repository',
            target: 'Product',
            spec: const {
              'store': true,
              'sync': true,
              'persistence': 'sqlite',
              'fields': {'id': 'String'},
            },
          ),
        ],
        root: temp.path,
      );

      expect(outcome.exitCode, ExitProtocol.success);
      expect(
        outcome.diagnostics.join('\n'),
        contains('reused existing entity:Product'),
      );
      expect(
        outcome.operations.map((o) => o.path),
        contains('test/domain/entities/product/product_test.dart'),
        reason: 'only the create targets already on disk are reused',
      );
      expect(pairedTest.existsSync(), isTrue);
    },
  );

  test(
    'a fully-reused closure step surfaces its diagnostics and skips Gate 1',
    () async {
      // zuraffa_codegen#547: a fully-reused step is a declared no-op, not an
      // empty plan: Gate 1 must not fire, and the plugin's own diagnostics
      // still reach the operator.
      final entityPath =
          'lib/src/domain/entities/update_product/update_product.dart';
      seedConsumerPackage(
        temp,
        types: [
          'UpdateProductIntent',
          'UpdateProduct',
          'UpdateProductRepository',
        ],
        libraryPath: entityPath,
      );

      final outcome = await runMake(
        steps: [useCaseStep()],
        root: temp.path,
        pluginResolver: _stubEntityResolver(
          GenerationPlan(
            operations: [
              FileOperation.create(
                path: entityPath,
                content: '// never written',
              ),
            ],
            diagnostics: const [
              'references "MysteryType", which no library under lib/ declares',
            ],
          ),
        ),
      );

      expect(outcome.exitCode, ExitProtocol.success);
      expect(
        outcome.diagnostics.join('\n'),
        contains('reused existing entity:UpdateProduct (--with-deps)'),
      );
      expect(
        outcome.diagnostics.join('\n'),
        contains('references "MysteryType"'),
        reason: 'a fully-reused step still reports what its plan found',
      );
      expect(
        outcome.operations.map((o) => o.path),
        isNot(contains(entityPath)),
        reason: 'reused artifacts are never re-emitted',
      );
    },
  );

  test('a fully-reused closure step reports no empty reason', () async {
    // zuraffa_codegen#547: `allowEmptyReason` describes a step that emitted
    // nothing, but a reused step's artifacts are on disk: the message would
    // be a lie.
    seedConsumerPackage(
      temp,
      types: [
        'UpdateProductIntent',
        'UpdateProduct',
        'UpdateProductRepository',
      ],
    );
    final entityPath =
        'lib/src/domain/entities/update_product/update_product.dart';
    File('${temp.path}/$entityPath')
      ..createSync(recursive: true)
      ..writeAsStringSync('// seeded by an earlier generation');

    final outcome = await runMake(
      steps: [useCaseStep()],
      root: temp.path,
      pluginResolver: _stubEntityResolver(
        GenerationPlan(
          operations: [
            FileOperation.create(path: entityPath, content: '// never written'),
          ],
          allowEmptyReason: 'no stateful slice in this target',
        ),
      ),
    );

    expect(outcome.exitCode, ExitProtocol.success);
    expect(
      outcome.diagnostics.join('\n'),
      isNot(contains('emitted nothing')),
      reason: 'reused artifacts were emitted, just not by this run',
    );
  });

  test(
    '--force re-emits an existing entity as an update instead of a conflict',
    () async {
      // zuraffa_codegen#731: adding a field to a generated entity must stay on
      // the generator path. The forced create becomes an update pinned to what
      // is on disk, so the batch commits and a rollback would restore the
      // previous declaration rather than delete it.
      final seeded = await runMake(
        steps: [
          MakeStep(
            plugin: 'entity',
            target: 'Product',
            spec: const {
              'fields': {'id': 'String'},
            },
          ),
        ],
        root: temp.path,
      );
      expect(seeded.exitCode, ExitProtocol.success);
      final entityPath = 'lib/src/domain/entities/product/product.dart';
      final entityFile = File('${temp.path}/$entityPath');
      final before = entityFile.readAsStringSync();

      final outcome = await runMake(
        steps: [
          MakeStep(
            plugin: 'entity',
            target: 'Product',
            spec: const {
              'fields': {'id': 'String', 'sku': 'String'},
            },
          ),
        ],
        root: temp.path,
        force: true,
      );

      expect(
        outcome.exitCode,
        ExitProtocol.success,
        reason: outcome.lines.join('\n'),
      );
      expect(outcome.lines.join('\n'), isNot(contains('conflict:')));
      expect(entityFile.readAsStringSync(), isNot(before));
      expect(entityFile.readAsStringSync(), contains('sku'));
      for (final operation in outcome.operations) {
        expect(
          operation.type,
          FileOperationType.update,
          reason:
              '${operation.path} existed, so a forced create must become an '
              'update: a create rollback deletes the file it overwrote',
        );
      }
      final entityOp = outcome.operations.singleWhere(
        (operation) => operation.path == entityPath,
      );
      expect(
        entityOp.previousContent,
        before,
        reason:
            'rollback restores previousContent; an update without the bytes '
            'it overwrote cannot restore the declaration',
      );
    },
  );

  test('--force keeps a create for a target that does not exist yet', () async {
    final seeded = await runMake(
      steps: [parseStepToken('entity:Product')],
      root: temp.path,
    );
    expect(seeded.exitCode, ExitProtocol.success);
    final pairedTest = File(
      '${temp.path}/test/domain/entities/product/product_test.dart',
    );
    pairedTest.deleteSync();

    final outcome = await runMake(
      steps: [parseStepToken('entity:Product')],
      root: temp.path,
      force: true,
    );

    expect(
      outcome.exitCode,
      ExitProtocol.success,
      reason: outcome.lines.join('\n'),
    );
    final regenerated = outcome.operations.singleWhere(
      (operation) =>
          operation.path == 'test/domain/entities/product/product_test.dart',
    );
    expect(regenerated.type, FileOperationType.create);
    expect(pairedTest.existsSync(), isTrue);
  });

  test(
    'an operator-named entity step still conflicts with an existing file',
    () async {
      final seeded = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
      );
      expect(seeded.exitCode, ExitProtocol.success);

      final outcome = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
      );

      expect(
        outcome.exitCode,
        isNot(ExitProtocol.success),
        reason: 'reuse is a closure behaviour, never an operator override',
      );
      expect(outcome.lines.join('\n'), contains('conflict:'));
    },
  );

  test(
    'dryRun=true computes exact planned writes without touching filesystem',
    () async {
      final planned = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
        dryRun: true,
      );
      expect(planned.exitCode, ExitProtocol.success);
      expect(temp.listSync(), isEmpty, reason: 'a dry run writes nothing');

      // The plan is exact: the creates carry the byte-for-byte content the
      // commit writes, at the same paths.
      final committed = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
      );
      expect(committed.exitCode, ExitProtocol.success);
      expect(planned.operations, hasLength(committed.operations.length));
      for (var i = 0; i < committed.operations.length; i++) {
        expect(planned.operations[i].path, committed.operations[i].path);
        expect(
          planned.operations[i].content,
          committed.operations[i].content,
          reason: 'the dry run plans the exact bytes the commit writes',
        );
      }
      for (final operation in planned.operations) {
        expect(
          File('${temp.path}/${operation.path}').readAsStringSync(),
          operation.content,
        );
      }
    },
  );

  test('existing file without force=true aborts with ConflictFailure and '
      'preserves original bytes', () async {
    final seeded = await runMake(
      steps: [parseStepToken('entity:Product')],
      root: temp.path,
    );
    expect(seeded.exitCode, ExitProtocol.success);

    final entityPath = 'lib/src/domain/entities/product/product.dart';
    final entityFile = File('${temp.path}/$entityPath');
    final before = entityFile.readAsStringSync();
    final treeBefore = _snapshot(temp.path);

    final outcome = await runMake(
      steps: [parseStepToken('entity:Product')],
      root: temp.path,
    );

    expect(
      outcome.exitCode,
      isNot(ExitProtocol.success),
      reason: 'a conflicting create aborts the run',
    );
    expect(outcome.lines.join('\n'), contains('conflict:'));
    // Atomic abort: the existing file keeps its bytes and nothing else was
    // written by the failed run.
    expect(entityFile.readAsStringSync(), before);
    expect(
      _snapshot(temp.path),
      treeBefore,
      reason: 'a conflicting run commits nothing, not even the paired test',
    );
  });

  test('orders a chain by capability, not argument order', () async {
    final outcome = await runMake(
      steps: [
        parseStepToken('repository:Product'),
        parseStepToken('entity:Product'),
      ],
      root: temp.path,
      dryRun: true,
    );
    expect(
      outcome.operations.first.path,
      'lib/src/domain/entities/product/product.dart',
      reason: 'the entity must be planned before the repository that uses it',
    );
  });

  test('a durable use case appends one UseCase suffix, not two', () async {
    // zuraffa_codegen#171: `_useCaseSpec` used to default the name to
    // `${target}UseCase`, and `UseCaseFactory.durableUseCase` appends `UseCase`
    // again — `usecase:UpdateProduct` emitted `class UpdateProductUseCaseUseCase`
    // and `registerUpdateProductUseCaseDurableTask`. A doubled suffix is a valid
    // identifier, so only an assertion on the emitted text catches it.
    seedConsumerPackage(
      temp,
      types: [
        'UpdateProductIntent',
        'UpdateProduct',
        'UpdateProductRepository',
      ],
    );
    final outcome = await runMake(
      steps: [useCaseStep()],
      root: temp.path,
      dryRun: true,
    );
    // Locate by directory, not by exact path: a doubled suffix renames the
    // file too (`update_product_use_case.dart`), and the assertion below must
    // be the thing that reports the bug.
    final useCase = outcome.operations.singleWhere(
      (operation) => operation.path.startsWith('lib/src/domain/usecases/'),
    );
    final content = useCase.content ?? '';
    expect(
      RegExp(
        r'^final class (\w+)',
        multiLine: true,
      ).firstMatch(content)?.group(1),
      'UpdateProductUseCase',
      reason: 'the step target already names the use case',
    );
    expect(
      RegExp(r'void (register\w*DurableTask)\(').firstMatch(content)?.group(1),
      'registerUpdateProductDurableTask',
    );
  });

  test('an ephemeral use case step needs no identity or phases', () async {
    seedConsumerPackage(
      temp,
      types: [
        'UpdateProductIntent',
        'UpdateProduct',
        'UpdateProductRepository',
      ],
    );
    final outcome = await runMake(
      steps: [
        MakeStep(
          plugin: 'usecase',
          target: 'UpdateProduct',
          spec: const {
            'intentType': 'UpdateProductIntent',
            'outputType': 'UpdateProduct',
          },
        ),
      ],
      root: temp.path,
      dryRun: true,
    );
    final paths = outcome.operations.map((operation) => operation.path);
    expect(paths, contains('lib/src/domain/usecases/update_product.dart'));
    expect(paths, contains('test/domain/usecases/update_product_test.dart'));
    final useCase = outcome.operations.firstWhere(
      (operation) =>
          operation.path == 'lib/src/domain/usecases/update_product.dart',
    );
    expect(
      useCase.content,
      contains('extends ZfaUseCase<UpdateProductIntent, UpdateProduct>'),
    );
    expect(useCase.content, isNot(contains('ZfaDurableUseCase')));
  });

  test('a use case outputType may be an SDK primitive', () async {
    // zuraffa_codegen#505: `bool` is declared by dart:core and the durable
    // wire codec encodes it, so the resolver must not report it as declared by
    // no library and the make must plan the use case.
    seedConsumerPackage(
      temp,
      types: ['UpdateProductIntent', 'UpdateProductRepository'],
    );
    final outcome = await runMake(
      steps: [
        MakeStep(
          plugin: 'usecase',
          target: 'UpdateProduct',
          spec: const {
            'intentType': 'UpdateProductIntent',
            'outputType': 'bool',
          },
        ),
      ],
      root: temp.path,
      dryRun: true,
    );
    final useCase = outcome.operations.singleWhere(
      (operation) =>
          operation.path == 'lib/src/domain/usecases/update_product.dart',
    );
    expect(
      useCase.content,
      contains('extends ZfaUseCase<UpdateProductIntent, bool>'),
    );
  });

  test('throws when no steps are given', () async {
    await expectLater(
      runMake(steps: const [], root: temp.path, check: false),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a commit writes the planned files', () async {
    final outcome = await runMake(
      steps: [parseStepToken('entity:Product')],
      root: temp.path,
    );
    expect(outcome.exitCode, ExitProtocol.success);
    expect(
      File('${temp.path}/lib/src/domain/entities/product/product.dart'),
      isFile,
    );
  });

  test(
    'state:Product --with-deps reuses a declared entity and builds the state',
    () async {
      seedConsumerPackage(
        temp,
        types: [
          'Product',
          'ProductIntent',
          'ProductRepository',
          'UpdateProduct',
        ],
      );
      final outcome = await runMake(
        steps: [parseStepToken('state:Product')],
        root: temp.path,
      );
      expect(outcome.exitCode, ExitProtocol.success);
      expect(
        outcome.diagnostics.join('\n'),
        contains('reused existing entity:Product declared at'),
      );
      final paths = outcome.operations.map((o) => o.path).toList();
      expect(
        paths,
        isNot(contains('lib/src/domain/entities/product/product.dart')),
        reason: 'the consumer already declares Product',
      );
      expect(
        paths,
        contains('lib/src/features/product/product_domain_state.zfa.dart'),
      );
      expect(
        paths,
        contains('lib/src/features/product/product_ui_state.zfa.dart'),
      );
      for (final operation in outcome.operations) {
        expect(
          File('${temp.path}/${operation.path}'),
          isFile,
          reason: 'a real commit writes ${operation.path}',
        );
      }
    },
  );

  test('a real make run receipts its .zfa.dart output, so proof finds none missing', () async {
    seedConsumerPackage(
      temp,
      types: ['Product', 'ProductIntent', 'ProductRepository', 'UpdateProduct'],
    );
    final outcome = await runMake(
      steps: [parseStepToken('state:Product')],
      root: temp.path,
    );
    expect(outcome.exitCode, ExitProtocol.success);
    expect(
      outcome.operations.map((operation) => operation.path),
      contains('lib/src/features/product/product_ui_state.zfa.dart'),
      reason: 'the run must exercise the .zfa.dart producer',
    );

    final proof = ProofChainRunner(root: temp.path).run();

    expect(
      proof.report,
      isNot(contains(ProofChainRunner.receiptMissingCode)),
      reason: proof.report,
    );
    expect(
      proof.exitCode,
      ProofChainRunner.exitClean,
      reason:
          'the proof must reach and pass the receipt phases, not stop at '
          'an earlier one: ${proof.report}',
    );
  });

  test(
    'a failing step in a 3-step chain leaves the tree byte-identical',
    () async {
      // Seed a file so the checksum has something to pin.
      final seed = File('${temp.path}/keep.txt')
        ..writeAsStringSync('untouched');
      final before = seed.readAsStringSync();

      await expectLater(
        runMake(
          steps: [
            parseStepToken('entity:Product'),
            parseStepToken('repository:Product'),
            // The third step is unwired and throws during planning, before the
            // single commit — so nothing from steps 1–2 reaches disk.
            parseStepToken('mystery:Product'),
          ],
          root: temp.path,
        ),
        throwsA(isA<CliUsageException>()),
      );

      expect(seed.readAsStringSync(), before);
      expect(
        File('${temp.path}/lib/src/domain/entities/product/product.dart'),
        isNot(isFile),
        reason: 'a failing chain commits nothing',
      );
    },
  );

  test('plans a package scaffold step', () async {
    final outcome = await runMake(
      steps: [
        MakeStep(
          plugin: 'package',
          spec: const {'name': 'demo', 'mode': 'zfa.package_mode'},
        ),
      ],
      root: temp.path,
      dryRun: true,
    );

    expect(outcome.exitCode, ExitProtocol.success);
    expect(outcome.operations.map((o) => o.path), [
      'lib/src/package/demo_package.dart',
    ]);
    expect(outcome.operations.single.content, contains('DemoPackage'));
  });

  test('duplicate entity steps with withDeps both emit', () async {
    // zuraffa_codegen#2030: the capability closure keyed steps by plugin, so a
    // second `entity:` step overwrote the first and was dropped while the run
    // still exited 0.
    final outcome = await runMake(
      steps: [parseStepToken('entity:Product'), parseStepToken('entity:Order')],
      root: temp.path,
    );
    expect(
      outcome.exitCode,
      ExitProtocol.success,
      reason: outcome.lines.join('\n'),
    );
    expect(
      File('${temp.path}/lib/src/domain/entities/product/product.dart'),
      isFile,
      reason: 'the first explicit entity step must not be dropped',
    );
    expect(
      File('${temp.path}/lib/src/domain/entities/order/order.dart'),
      isFile,
      reason: 'the second explicit entity step must still emit',
    );
  });

  test(
    'two usecase steps for distinct entities both emit with withDeps',
    () async {
      // zuraffa_codegen#2030: two `usecase:` steps share a plugin id, so the
      // closure overwrote the first and dropped it. The consumer types are
      // seeded so the usecases plan; the bug is the dropped usecase step.
      seedConsumerPackage(
        temp,
        types: [
          'CreateOrderIntent',
          'Order',
          'CreateOrderRepository',
          'GetProductIntent',
          'Product',
          'GetProductRepository',
        ],
      );
      final outcome = await runMake(
        steps: [
          MakeStep(
            plugin: 'usecase',
            target: 'CreateOrder',
            spec: const {
              'intentType': 'CreateOrderIntent',
              'outputType': 'Order',
            },
          ),
          MakeStep(
            plugin: 'usecase',
            target: 'GetProduct',
            spec: const {
              'intentType': 'GetProductIntent',
              'outputType': 'Product',
            },
          ),
        ],
        root: temp.path,
      );
      expect(
        outcome.exitCode,
        ExitProtocol.success,
        reason: outcome.lines.join('\n'),
      );
      expect(
        File('${temp.path}/lib/src/domain/usecases/create_order.dart'),
        isFile,
        reason: 'the first explicit usecase step must not be dropped',
      );
      expect(
        File('${temp.path}/lib/src/domain/usecases/get_product.dart'),
        isFile,
        reason: 'the second explicit usecase step must still emit',
      );
    },
  );

  test('single-step dependency closure is unchanged', () async {
    // zuraffa_codegen#2030 regression guard: a lone usecase still resolves its
    // entity through the capability closure and emits exactly once, reusing the
    // declared entity rather than duplicating it. (A synthesized entity is not
    // on disk for the usecase planner, so genuine single-step synthesis is
    // pinned by the existing repository-step test; this pins the usecase path.)
    seedConsumerPackage(
      temp,
      types: ['GetProductIntent', 'Product', 'GetProductRepository'],
    );
    final outcome = await runMake(
      steps: [
        MakeStep(
          plugin: 'usecase',
          target: 'GetProduct',
          spec: const {
            'intentType': 'GetProductIntent',
            'outputType': 'Product',
          },
        ),
      ],
      root: temp.path,
    );
    expect(
      outcome.exitCode,
      ExitProtocol.success,
      reason: outcome.lines.join('\n'),
    );
    expect(
      File('${temp.path}/lib/src/domain/usecases/get_product.dart'),
      isFile,
      reason: 'the lone usecase step still emits',
    );
    expect(
      outcome.diagnostics.join('\n'),
      contains('reused existing entity:Product'),
      reason: 'the single-step closure reuses the declared entity',
    );
    expect(
      outcome.operations.where(
        (operation) =>
            operation.path == 'lib/src/domain/entities/product/product.dart',
      ),
      isEmpty,
      reason: 'the declared entity is reused, not re-emitted',
    );
  });

  group('makeOutcomeJson', () {
    test('is machine-readable', () {
      const outcome = MakeOutcome(
        exitCode: 0,
        lines: ['ok'],
        operations: [],
        diagnostics: ['note'],
      );
      final json = makeOutcomeJson(outcome, check: false);
      expect(json, contains('"success": true'));
      expect(json, contains('"exitCode": 0'));
      expect(json, contains('"note"'));
    });
  });

  group('issue #2215 — make runner conflicts exit as ExitProtocol.conflict', () {
    test('a conflicting make exits ExitProtocol.conflict (4), not a generic '
        'failure', () async {
      final seeded = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
      );
      expect(seeded.exitCode, ExitProtocol.success);

      final outcome = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
      );

      expect(
        outcome.exitCode,
        ExitProtocol.conflict,
        reason: outcome.lines.join('\n'),
      );
      expect(outcome.lines.join('\n'), contains('conflict:'));
    });

    test(
      'a make that errors without conflicts still exits 1, not conflict',
      () async {
        // Negative control: a commit FORMAT error is a runtime failure with no
        // tree conflict; the new exit mapping must not classify it as a
        // conflict.
        final outcome = await runMake(
          steps: [parseStepToken('entity:Product')],
          root: temp.path,
          withDeps: false,
          pluginResolver: (step, {root, ports = const {}}) => _StubPlugin(
            plan: GenerationPlan(
              operations: [
                FileOperation.create(
                  path: 'lib/src/broken.dart',
                  content: 'this is not valid dart (',
                ),
              ],
            ),
          ),
        );

        expect(
          outcome.exitCode,
          ExitProtocol.failure,
          reason:
              'a format error is a failure, not a tree conflict: '
              '${outcome.lines.join('\n')}',
        );
        expect(outcome.exitCode, isNot(ExitProtocol.conflict));
        expect(outcome.lines.join('\n'), contains('error:'));
      },
    );
  });

  group(
    'issue #2215 — capability closure forwards the operator key surface',
    () {
      test(
        'repository:Order with principalKey/fields synthesizes the entity with '
        'them (issue #2215: the closure dropped them, leaving no fields)',
        () async {
          // The issue's own command: a fresh tree declares no Order, so the
          // closure synthesizes entity:Order from the repository step's spec —
          // and must carry principalKey/fields, not the id defaults.
          final outcome = await runMake(
            steps: [
              MakeStep(
                plugin: 'repository',
                target: 'Order',
                spec: const {
                  'store': true,
                  'principalKey': 'sku',
                  'fields': {'sku': 'int'},
                },
              ),
            ],
            root: temp.path,
          );

          expect(
            outcome.exitCode,
            ExitProtocol.success,
            reason: [...outcome.lines, ...outcome.diagnostics].join('\n'),
          );
          final entity = File(
            '${temp.path}/lib/src/domain/entities/order/order.dart',
          );
          expect(entity.existsSync(), isTrue);
          final source = entity.readAsStringSync();
          expect(
            source,
            contains('principalKey: #sku'),
            reason:
                'the synthesized entity must carry the operator principal key',
          );
          expect(source, contains('int'));
          expect(
            source,
            isNot(contains('principalKey: #id')),
            reason: 'the id default must not override the operator key',
          );
        },
      );
    },
  );

  group('issue #2215 — runMake forwards force into the session options', () {
    test('the session context carries force when runMake is forced (and not '
        'otherwise), which is what the DDA pipeline reads (issue #2215: '
        'GenerationOptions omitted force)', () async {
      GenerationContext? forced;
      final forcedOutcome = await runMake(
        steps: const [MakeStep(plugin: 'dda.durable')],
        root: _ddaConsumerTemp().path,
        force: true,
        pluginResolver: (step, {root, ports = const {}}) => _CapturingPlugin(
          inner: pluginFromStep(step, root: root, ports: ports),
          onContext: (context) => forced = context,
        ),
      );
      expect(
        forcedOutcome.exitCode,
        ExitProtocol.success,
        reason: [
          ...forcedOutcome.lines,
          ...forcedOutcome.diagnostics,
        ].join('\n'),
      );
      expect(
        forced,
        isNotNull,
        reason: 'the dda step must plan through the session runMake built',
      );
      expect(
        forced!.force,
        isTrue,
        reason:
            'runMake must build GenerationOptions(force: force) so the '
            'DDA pipeline plans forced operations',
      );

      // Negative control: not forced, the session is not forced.
      GenerationContext? plain;
      final plainOutcome = await runMake(
        steps: const [MakeStep(plugin: 'dda.durable')],
        root: _ddaConsumerTemp().path,
        force: false,
        pluginResolver: (step, {root, ports = const {}}) => _CapturingPlugin(
          inner: pluginFromStep(step, root: root, ports: ports),
          onContext: (context) => plain = context,
        ),
      );
      expect(plainOutcome.exitCode, ExitProtocol.success);
      expect(plain!.force, isFalse);
    });
  });

  test('two di steps in one run commit the merged composition '
      '(both modules wired)', () async {
    // A single `zfa make di:Product di:Order` batches both steps and
    // commits once. The second step must MERGE its module into the shared
    // composition instead of dropping it — the in-run merge is computed
    // but was never committed (review finding 1 on PR 2563).
    final outcome = await runMake(
      steps: [parseStepToken('di:Product'), parseStepToken('di:Order')],
      root: temp.path,
      withDeps: false,
    );
    expect(
      outcome.exitCode,
      ExitProtocol.success,
      reason: [...outcome.lines, ...outcome.diagnostics].join('\n'),
    );
    final composition = File('${temp.path}/lib/src/di/app_composition.dart');
    expect(composition.existsSync(), isTrue);
    final content = composition.readAsStringSync();
    expect(
      content,
      contains('ProductModule'),
      reason: 'the first di step module must be in the composition',
    );
    expect(
      content,
      contains('OrderModule'),
      reason:
          'the second di step module must be merged into the same '
          'composition — a single run must not drop it',
    );
  });

  test('two di steps in one run over an existing composition merge all three '
      'modules (update replacement, no duplicate path)', () async {
    // The composition already exists on disk (a prior run). One run with two
    // more di steps must UPDATE it and merge both new modules in — the
    // replacement swaps the pending update for the fully merged update
    // instead of adding a duplicate the transaction would reject, and the
    // earlier modules are preserved (review finding 1, update path).
    Directory('${temp.path}/lib/src/di').createSync(recursive: true);
    File('${temp.path}/lib/src/di/app_composition.dart').writeAsStringSync(
      'import \'package:zuraffa/zuraffa.dart\';\n'
      'import \'product_module.dart\';\n'
      '\n'
      'final class AppComposition {\n'
      '  final ZuraffaBootstrap bootstrap;\n'
      '  final ProductModule productModule;\n'
      '\n'
      '  AppComposition({\n'
      '    required this.bootstrap,\n'
      '    required this.productModule,\n'
      '  });\n'
      '\n'
      '  void registerDescriptors(ZfaTypeRegistry registry) {\n'
      '    productModule.registerProductModule(registry);\n'
      '  }\n'
      '}\n',
    );
    final outcome = await runMake(
      steps: [parseStepToken('di:Order'), parseStepToken('di:Invoice')],
      root: temp.path,
      withDeps: false,
    );
    expect(
      outcome.exitCode,
      ExitProtocol.success,
      reason: [...outcome.lines, ...outcome.diagnostics].join('\n'),
    );
    final content = File('${temp.path}/lib/src/di/app_composition.dart')
        .readAsStringSync();
    expect(
      content,
      contains('ProductModule'),
      reason: 'the earlier module is preserved',
    );
    expect(
      content,
      contains('OrderModule'),
      reason: 'the first new module is merged',
    );
    expect(
      content,
      contains('InvoiceModule'),
      reason: 'the second new module is merged',
    );
  });
}

/// Resolves the real plugins except for `entity`, which answers [plan].
///
/// A synthesized entity step always carries only `id: String`, so no real
/// emitter can produce the diagnostics / empty-reason shapes the runner must
/// handle on a fully-reused step (zuraffa_codegen#547).
MakePluginResolver _stubEntityResolver(GenerationPlan plan) =>
    (step, {root, ports = const {}}) => step.plugin == 'entity'
    ? _StubPlugin(plan: plan)
    : pluginFromStep(step, root: root, ports: ports);

/// A plugin with a fixed plan.
class _StubPlugin extends ZuraffaCodegenPlugin {
  _StubPlugin({required this._plan});

  final GenerationPlan _plan;

  @override
  String get id => 'entity';

  @override
  String get name => 'stub entity';

  @override
  Set<Capability> get provides => const {};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async => _plan;
}

/// A consumer package with one durable task declaration, for a `dda.durable`
/// make step (the shape test/make/dda_make_plugin_test.dart uses).
Directory _ddaConsumerTemp() {
  final temp = Directory.systemTemp.createTempSync('zfa_make_force_');
  addTearDown(() => temp.deleteSync(recursive: true));
  File('${temp.path}/pubspec.yaml')
      .writeAsStringSync('name: durable_consumer\n');
  File('${temp.path}/lib/src/domain/tasks/scrape_page.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''
@ZfaDurableTask(
  name: 'ScrapePage',
  version: 2,
  identity: [#target, #refreshKey],
)
final class ScrapePageTask {
  @ZfaPhase(name: 'fetch')
  Future<Result<FetchPhaseOutput, AppFailure>> fetch(
    ScrapePageIntent input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  @ZfaPhase(name: 'parse')
  Future<Result<ParsedPage, AppFailure>> parse(
    FetchPhaseOutput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''');
  return temp;
}

/// A plugin resolver wrapper that records the [GenerationContext] the runner
/// built for the session, so a test can pin the options `runMake` passes in.
class _CapturingPlugin extends ZuraffaCodegenPlugin {
  _CapturingPlugin({required this._inner, required this.onContext});

  final ZuraffaCodegenPlugin _inner;
  final void Function(GenerationContext) onContext;

  @override
  String get id => _inner.id;

  @override
  String get name => _inner.name;

  @override
  Set<Capability> get provides => _inner.provides;

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    onContext(context);
    return _inner.plan(context);
  }
}

/// The full on-disk tree under [root] as path → content, so a test can prove a
/// run committed nothing (or preserved everything) by comparing snapshots.
Map<String, String> _snapshot(String root) {
  final files = <String, String>{};
  void walk(String dir) {
    final entries = Directory(dir).listSync();
    entries.sort((a, b) => a.path.compareTo(b.path));
    for (final entity in entries) {
      if (entity is File) {
        files[entity.path.substring(root.length + 1)] = entity
            .readAsStringSync();
      } else if (entity is Directory) {
        walk(entity.path);
      }
    }
  }

  walk(root);
  return files;
}
