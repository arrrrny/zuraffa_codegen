import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/theme_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_operation_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';
import 'package:zuraffa_codegen/src/plugins/agent_tools/agent_tools_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/theme/theme_plugin.dart';

/// A `pubspec.lock` pinning [coreVersion] as the consumer's `zuraffa_core`.
String _lockFor(String coreVersion) =>
    '''
name: repro
version: 0.0.0
environment:
  sdk: '>=3.0.0 <4.0.0'
packages:
  zuraffa_core:
    dependency: "direct main"
    description:
      name: zuraffa_core
      source: hosted
    source: hosted
    version: "$coreVersion"
  zorphy_annotation:
    dependency: "direct main"
    description:
      name: zorphy_annotation
      source: hosted
    source: hosted
    version: "3.11.7"
''';

const _directZorro =
    "import 'package:zorphy_annotation/zorphy_annotation.dart';";
const _coreBarrel = 'package:zuraffa_core/zuraffa_core.dart';

GenerationContext _contextFor(String coreVersion) => GenerationContext.create(
  fileSystem: InMemoryFileSystem()
    ..seed('pubspec.lock', _lockFor(coreVersion))
    ..seed(
      'pubspec.yaml',
      'name: repro\nenvironment:\n  sdk: ">=3.0.0 <4.0.0"\n',
    ),
);

// --- fixtures, mirrored from the per-plugin tests ---

const _productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
  final int price;
}
''';

const _productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
  static const ZorphyField<Product, int> price =
      ZorphyField<Product, int>(name: 'price', pointer: '/price');
}
''';

EntityDescriptor _product() => EntityDescriptor.fromIntrospection(
  EntityFieldResolver.resolve(_productSource, generatedSource: _productFields)!,
)!;

const _pack = AgentToolPackSpec(
  name: 'Pack',
  agent: 'agent',
  description: 'd',
  tools: [
    AgentToolSpec(
      name: 'browser_open',
      description: 'Open a URL.',
      arguments: [PatternField(name: 'url', type: 'String')],
      outputType: 'String',
      replaySafe: true,
    ),
  ],
);

const _themeSpec = ThemeSpec(
  tokens: [
    PatternField(name: 'primary', type: 'int'),
    PatternField(name: 'background', type: 'int'),
  ],
);

const _feature = VpcFeature(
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

/// Plans [plugin] under a kernel pinned to [coreVersion] and returns every
/// emitted file's contents keyed by path.
Future<Map<String, String>> _emit(
  ZuraffaCodegenPlugin plugin,
  String coreVersion,
) async {
  final plan = await plugin.plan(_contextFor(coreVersion));
  return {for (final op in plan.operations) op.path: op.content ?? ''};
}

// --- factory emitters (graphql / durable_usecase): they pick the zorro URI
/// from [coreVersion] via the same version-aware helpers the chokepoint uses,
/// so they are gated by construction; these cases pin that.

const _graphqlOperation = r'''
query GetProduct($id: ID!) {
  product(id: $id) {
    id
    title
  }
}
''';

String _emitGraphql(String coreVersion) {
  final schema = SdlParser.parse(_graphqlSdl);
  final document = GraphqlDocumentParser.parse(_graphqlOperation);
  final operation = document.operation();
  return GraphqlOperationEmitter(
        schema: schema,
        typeMapper: TypeMapper(),
        coreVersion: coreVersion,
      )
      .emit(
        operation,
        fragments: document.fragments,
        partName: 'operation.zorphy.dart',
      )
      .accept(DartEmitter())
      .toString();
}

const _graphqlSdl = r'''
schema {
  query: Query
}

type Query {
  product(id: ID!): Product
}

type Product {
  id: ID!
  title: String!
}
''';

String _emitDurable(String coreVersion) => CodeBuilderFactory.emit(
  DurableUseCaseFactory.durableUseCase(
    name: 'UpdateProduct',
    inputType: 'UpdateProductInput',
    outputType: 'Product',
    version: 2,
    identityFields: const ['id'],
    dependencies: const ['ProductRepository'],
    phases: const [
      DurablePhase(
        name: 'execute',
        inputType: 'UpdateProductInput',
        outputType: 'Product',
        serviceField: '_productRepository',
        executeMethod: 'update',
      ),
    ],
    coreVersion: coreVersion,
  ),
);

void main() {
  group('sibling emitters drop the redundant zorphy_annotation import on dev.68+ kernels (#2008 sweep)', () {
    final siblings = <String, ZuraffaCodegenPlugin Function()>{
      'sync': () => SyncPlugin(entities: [_product()]),
      'strategy': () => StrategyPlugin(entities: [_product()]),
      'theme': () => ThemePlugin(spec: _themeSpec),
      'controller': () => ControllerPlugin(feature: _feature),
      'state': () => StatePlugin(
        target: 'Product',
        feature: 'product',
        intents: _feature.intents,
      ),
      'agent_tools': () => AgentToolsPlugin(packs: const [_pack]),
    };

    siblings.forEach((name, build) {
      test(
        '$name: a dev.69 kernel emits no redundant direct zorphy_annotation import',
        () async {
          final files = await _emit(build(), '8.0.0-dev.69');
          expect(files, isNotEmpty, reason: '$name emitted nothing');
          for (final entry in files.entries) {
            expect(
              entry.value.contains(_directZorro),
              isFalse,
              reason:
                  '${entry.key} still imports the redundant '
                  'package:zorphy_annotation on a dev.69 kernel ($name)',
            );
          }
        },
      );

      test(
        '$name: a dev.67 kernel keeps the direct zorphy_annotation import (guard)',
        () async {
          final files = await _emit(build(), '8.0.0-dev.67');
          expect(
            files.values.any((c) => c.contains(_directZorro)),
            isTrue,
            reason:
                '$name on a dev.67 kernel must still import zorro_annotation '
                'directly — the umbrella barrel does not re-export it below dev.68',
          );
        },
      );
    });
  });

  group(
    'graphql operation emitter gates the zorro import on the core version',
    () {
      test('a dev.69 kernel routes the zorro archetype import through the core barrel', () async {
        final code = _emitGraphql('8.0.0-dev.69');
        expect(code, isNotEmpty);
        expect(
          code,
          isNot(contains(_directZorro)),
          reason:
              'the dev.69 graphql operation still imports the direct '
              'package:zorphy_annotation',
        );
        expect(code, contains(_coreBarrel));
      });

      test(
        'a dev.67 kernel keeps the direct zorro annotation import',
        () async {
          final code = _emitGraphql('8.0.0-dev.67');
          expect(
            code,
            contains(_directZorro),
            reason:
                'a dev.67 kernel needs the direct zorro import; the gate '
                'must not strip it',
          );
        },
      );
    },
  );

  group(
    'durable use case factory gates the zorro import on the core version',
    () {
      test(
        'a dev.69 kernel routes the zorro import through the core barrel',
        () async {
          final out = _emitDurable('8.0.0-dev.69');
          expect(out, isNotEmpty);
          expect(
            out,
            isNot(contains(_directZorro)),
            reason:
                'the dev.69 durable use case still imports the direct '
                'package:zorphy_annotation',
          );
          expect(out, contains(_coreBarrel));
        },
      );

      test(
        'a dev.67 kernel keeps the direct zorro annotation import',
        () async {
          final out = _emitDurable('8.0.0-dev.67');
          expect(
            out,
            contains(_directZorro),
            reason:
                'a dev.67 kernel needs the direct zorro import; the gate '
                'must not strip it',
          );
        },
      );
    },
  );
}
