import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart' hide PatternField;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/cache/cache_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sqlite/sqlite_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

/// Compile-validity gate for every v8 emitter's output (review finding on #54).
///
/// The per-plugin tests only `contains(...)`-match the emitted string, so a
/// plugin that emits **invalid Dart** — a top-level `return this;`, a `final`
/// field no constructor initializes, a column accessor reading an undeclared
/// `row` — still passes green. This gate parses each emitted file and asserts
/// the structural invariants whose violation makes the output uncompilable.
///
/// **Why structural, not a live `dart analyze`.** The emitted files import
/// `package:zuraffa/zuraffa.dart` and reference app-level types (`Product`,
/// `PricingService`, …) that only exist in the consumer's Layer 3 package, so a
/// real analyzer run here would fail on unresolved imports rather than on the
/// defects under test. The invariants below are exactly the failures the review
/// called out, checked against the AST — the finding's stated fallback, widened
/// to cover all three bug classes.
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

Future<Map<String, String>> _emitAllPlugins(
  GenerationContext generation,
) async {
  final entity = _product();
  final plans = <String, Future<List<FileOperation>> Function()>{
    'mock': () => MockPlugin(
      entities: [entity],
      capabilities: ['Pricing'],
    ).plan(generation).then((p) => p.operations),
    'di': () =>
        DiPlugin(entities: [entity]).plan(generation).then((p) => p.operations),
    'di_mock': () => DiPlugin(
      entities: [entity],
      mockFirst: true,
    ).plan(generation).then((p) => p.operations),
    'cache': () =>
        CachePlugin(entities: [entity])
            .plan(generation)
            .then((p) => p.operations),
    'sync': () =>
        SyncPlugin(entities: [entity])
            .plan(generation)
            .then((p) => p.operations),
    'sqlite': () =>
        SqlitePlugin(entities: [entity])
            .plan(generation)
            .then((p) => p.operations),
    'strategy': () =>
        StrategyPlugin(entities: [entity])
            .plan(generation)
            .then((p) => p.operations),
    'usecase': () => UseCasePlugin(
      usecases: [
        UseCaseSpec(
          name: 'AddToCart',
          outputType: 'Cart',
          intentType: 'AddToCartIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository'],
          durable: true,
          identityFields: const ['cartId'],
          phases: const [
            DurablePhase(
              name: 'add',
              inputType: 'AddToCartIntent',
              outputType: 'Cart',
              serviceField: '_cartRepository',
              executeMethod: 'save',
            ),
          ],
        ),
      ],
    ).plan(generation).then((p) => p.operations),
    'service': () => ServicePlugin(
      services: [
        ServiceSpec(
          capability: 'Camera',
          methods: [
            ServiceMethodSpec(
              name: 'capture',
              inputs: [const PatternField(name: 'photoId', type: 'String')],
              outputType: 'Photo',
              kind: ServiceReturnKind.future,
            ),
            ServiceMethodSpec(
              name: 'observe',
              inputs: [const PatternField(name: 'photoId', type: 'String')],
              outputType: 'Photo',
              kind: ServiceReturnKind.stream,
            ),
          ],
        ),
      ],
    ).plan(generation).then((p) => p.operations),
  };

  final emitted = <String, String>{};
  for (final entry in plans.entries) {
    final operations = await entry.value();
    for (final op in operations) {
      emitted['${entry.key}:${op.path}'] = op.content!;
    }
  }
  return emitted;
}

void main() {
  group('emitted Dart is structurally compilable (all v8 plugins)', () {
    late Map<String, String> emitted;

    setUpAll(() async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      emitted = await _emitAllPlugins(generation);
    });

    test('every plugin emits at least one file', () {
      expect(emitted, isNotEmpty);
    });

    test('only durable task-registry helpers live at library scope', () {
      // A durable use case legitimately needs two top-level helpers: the
      // registration hook the Layer 3 bootstrap calls for `resumeAll`
      // (ZFC-022 #25), and the private wire normalizer every identity entry
      // runs through (#1363). Anything else at library scope still means an
      // instance member leaked out of its class.
      final helper = RegExp(
        r'^(register\w+DurableTask|_zfaIdentityWireValue)$',
      );
      for (final entry in emitted.entries) {
        // A generated TEST file legitimately has a top-level `main`; the
        // invariant is about production libraries leaking instance members.
        if (entry.key.endsWith('_test.dart')) continue;
        final unit = _parseClean(entry.key, entry.value);
        final topLevelFunctions = unit.declarations
            .whereType<FunctionDeclaration>()
            .map((f) => f.name.lexeme)
            .toList();
        for (final name in topLevelFunctions) {
          expect(
            name,
            matches(helper),
            reason:
                '${entry.key} emits unexpected top-level function "$name" — '
                'only `register<Name>DurableTask` belongs at library scope',
          );
        }
      }
    });

    test(
      'every non-late `final` instance field is initialized by a constructor '
      '(or inline)',
      () {
        for (final entry in emitted.entries) {
          final unit = _parseClean(entry.key, entry.value);
          for (final declaration
              in unit.declarations.whereType<ClassDeclaration>()) {
            final offenders = _uninitializedFinalFields(declaration);
            expect(
              offenders,
              isEmpty,
              reason:
                  '${entry.key} — ${_className(declaration)} has final '
                  'field(s) $offenders no constructor initializes',
            );
          }
        }
      },
    );

    test('every index target (`x[...]`) names a declared field/param/local '
        '(catches an undefined `row`)', () {
      for (final entry in emitted.entries) {
        final unit = _parseClean(entry.key, entry.value);
        for (final declaration
            in unit.declarations.whereType<ClassDeclaration>()) {
          final inScope = _classLocalNames(declaration);
          final undefined = _undefinedIndexTargets(declaration, inScope);
          expect(
            undefined,
            isEmpty,
            reason:
                '${entry.key} — ${_className(declaration)} indexes '
                'undeclared name(s) $undefined',
          );
        }
      }
    });
  });
}

String _className(ClassDeclaration classDecl) =>
    classDecl.namePart.typeName.lexeme;

/// Parses [content] and fails the calling test with a readable message if the
/// emitted text is not even syntactically valid Dart — the most basic
/// "emits invalid Dart" failure, kept distinct from the structural invariants.
CompilationUnit _parseClean(String key, String content) {
  final result = parseString(content: content, throwIfDiagnostics: false);
  expect(
    result.errors,
    isEmpty,
    reason:
        '$key does not parse as Dart:\n'
        '${result.errors.map((e) => '  ${e.message} @ ${e.offset}').join('\n')}',
  );
  return result.unit;
}

/// Names of `final`, non-`late`, non-`static` fields no constructor (or inline
/// initializer) initializes — the shape that does not compile.
List<String> _uninitializedFinalFields(ClassDeclaration classDecl) {
  final offenders = <String>[];
  for (final member in classDecl.body.members.whereType<FieldDeclaration>()) {
    if (member.isStatic) continue;
    final isFinal = member.fields.keyword?.lexeme == 'final';
    final isLate = member.fields.lateKeyword != null;
    if (!isFinal || isLate) continue;
    for (final variable in member.fields.variables) {
      final name = variable.name.lexeme;
      if (variable.initializer != null) continue;
      if (!_initializedByConstructor(classDecl, name)) offenders.add(name);
    }
  }
  return offenders;
}

/// Whether some constructor of [classDecl] initializes field [name] — via a
/// `this.<name>` field-formal or a `<name> = …` field initializer.
bool _initializedByConstructor(ClassDeclaration classDecl, String name) {
  for (final member
      in classDecl.body.members.whereType<ConstructorDeclaration>()) {
    for (final parameter in member.parameters.parameters) {
      if (parameter is FieldFormalParameter && parameter.name.lexeme == name) {
        return true;
      }
    }
    for (final initializer in member.initializers) {
      if (initializer is ConstructorFieldInitializer &&
          initializer.fieldName.token.lexeme == name) {
        return true;
      }
    }
  }
  return false;
}

/// Every name a class body brings into scope: its fields, every method /
/// constructor parameter, and every local variable declared within it.
Set<String> _classLocalNames(ClassDeclaration classDecl) {
  final names = <String>{};
  for (final member in classDecl.body.members) {
    if (member is FieldDeclaration) {
      for (final variable in member.fields.variables) {
        names.add(variable.name.lexeme);
      }
    } else if (member is MethodDeclaration) {
      for (final parameter
          in member.parameters?.parameters ?? const <FormalParameter>[]) {
        final token = parameter.name;
        if (token != null) names.add(token.lexeme);
      }
    } else if (member is ConstructorDeclaration) {
      for (final parameter in member.parameters.parameters) {
        final token = parameter.name;
        if (token != null) names.add(token.lexeme);
      }
    }
  }
  _walk(classDecl, (node) {
    if (node is VariableDeclaration) names.add(node.name.lexeme);
  });
  return names;
}

/// Simple identifiers used as the target of an `x[...]` index that are not in
/// [inScope] — a reference to a field/param/local that was never declared.
List<String> _undefinedIndexTargets(
  ClassDeclaration classDecl,
  Set<String> inScope,
) {
  final undefined = <String>[];
  _walk(classDecl, (node) {
    if (node is IndexExpression) {
      final target = node.target;
      if (target is SimpleIdentifier &&
          !inScope.contains(target.token.lexeme)) {
        undefined.add(target.token.lexeme);
      }
    }
  });
  return undefined;
}

void _walk(AstNode node, void Function(AstNode) visit) {
  visit(node);
  for (final child in node.childEntities.whereType<AstNode>()) {
    _walk(child, visit);
  }
}
