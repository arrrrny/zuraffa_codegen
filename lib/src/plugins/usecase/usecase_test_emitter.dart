/// Emits the paired test scaffold for the use cases a `zfa make usecase` step
/// writes.
///
/// A codegen-mandated delivery is 100% generated output, tests included
/// (zuraffa_codegen#20, #27, #357). The scaffold pins the emitted archetype at
/// compile time and leaves one signposted behaviour test to wire, so a
/// generated-only consumer starts from a compiling test that fails loudly when
/// the base class or its generics drift, instead of hand-writing the file.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../../core/builder/patterns/usecase_patterns.dart';
import '../../core/builder/shared/spec_library.dart';

/// One generated use case the paired test scaffolds.
class UseCaseTestTarget {
  /// Creates a target for the use case named [name].
  ///
  /// [name] is the resolved class name (`NavigateUrlUseCase`), not the raw
  /// spec spelling: the file, the group and the archetype proof all name the
  /// same class.
  const UseCaseTestTarget({
    required this.name,
    required this.intentType,
    required this.outputType,
    required this.kind,
    this.durable = false,
  });

  /// The emitted class name, with exactly one `UseCase` suffix.
  final String name;

  /// The intent type `I` the use case is driven by.
  final String intentType;

  /// The success output type `O`.
  final String outputType;

  /// Which archetype the use case implements.
  final UseCaseKind kind;

  /// Whether the use case is the durable task shape.
  final bool durable;
}

/// Emits the `<use_case>_test.dart` paired with an emitted use-case library.
class UseCaseTestEmitter {
  /// Creates the emitter.
  const UseCaseTestEmitter();

  /// The test path paired with the use-case library at [useCasePath].
  ///
  /// AGENTS.md rule 11 pairs `lib/src/<path>.dart` with
  /// `test/<path>_test.dart`, so the scaffold lands exactly where the pairing
  /// gate looks. [testRoot] moves the mirror when a consumer declares a
  /// different test layout (zuraffa_codegen#1249).
  String testPathFor(String useCasePath, {String testRoot = 'test'}) {
    var relative = useCasePath;
    for (final prefix in const ['lib/src/', 'lib/']) {
      if (relative.startsWith(prefix)) {
        relative = relative.substring(prefix.length);
        break;
      }
    }
    final stem = relative.endsWith('.dart')
        ? relative.substring(0, relative.length - '.dart'.length)
        : relative;
    final root = testRoot.endsWith('/')
        ? testRoot.substring(0, testRoot.length - 1)
        : testRoot;
    return '$root/${stem}_test.dart';
  }

  /// The library emitted for the test paired with [useCasePath].
  ///
  /// [typeImports] maps each named type to the library that declares it, so the
  /// scaffold imports the intent and output from the same URIs the use case
  /// does. [packageName] is the consumer package name when it is known, so the
  /// use-case import is `package:<name>/<path>`; without it the import is
  /// relative, which needs no pubspec and is always valid from the paired
  /// test's own location. [testRoot] is the root the paired test is written
  /// under: the relative import is derived from the same path [testPathFor]
  /// answers, so a consumer-declared layout keeps the two in agreement
  /// (zuraffa_codegen#1249). [flutter] selects the test harness import: a
  /// Flutter package carries `flutter_test`, not the standalone `test`
  /// package, so importing `package:test/test.dart` there does not resolve
  /// (zuraffa_codegen#495, #518).
  Library emitLibrary({
    required String useCasePath,
    required List<UseCaseTestTarget> useCases,
    Map<String, String> typeImports = const <String, String>{},
    String? packageName,
    String testRoot = 'test',
    bool flutter = false,
  }) {
    final testPath = testPathFor(useCasePath, testRoot: testRoot);
    final useCaseUri = packageName != null && useCasePath.startsWith('lib/')
        ? 'package:$packageName/${useCasePath.substring('lib/'.length)}'
        : p.url.relative(useCasePath, from: p.url.dirname(testPath));
    final testImport = flutter
        ? 'package:flutter_test/flutter_test.dart'
        : 'package:test/test.dart';
    return Library(
      (b) => b
        ..directives.add(Directive.import(testImport))
        ..body.add(_main(useCases, useCaseUri, typeImports)),
    );
  }

  /// `void main() { group(...); }`.
  Method _main(
    List<UseCaseTestTarget> useCases,
    String useCaseUri,
    Map<String, String> typeImports,
  ) => Method(
    (m) => m
      ..name = 'main'
      ..returns = refer('void')
      ..body = Block(
        (block) => block
          ..statements.addAll([
            for (final useCase in useCases)
              _group(useCase, useCaseUri, typeImports),
          ]),
      ),
  );

  /// One `group('<Name>', () { ... })` with the scaffold rows.
  Code _group(
    UseCaseTestTarget useCase,
    String useCaseUri,
    Map<String, String> typeImports,
  ) => refer('group').call([
    literalString(useCase.name),
    Method(
      (m) => m
        ..body = Block(
          (block) => block
            ..statements.addAll([
              if (_archetypeTest(useCase, useCaseUri, typeImports)
                  case final Code archetype)
                archetype
              else
                // A plain shell extends no archetype, but the paired test
                // still imports the class: reference it so the import is not
                // `unused_import` (zuraffa_codegen#1326).
                refer('expect')
                    .call([refer(useCase.name, useCaseUri), refer('isNotNull')])
                    .statement,
              _behaviourScaffold(useCase),
            ]),
        ),
    ).closure,
  ]).statement;

  /// The compile-time row: the class is the archetype over its intent/output.
  ///
  /// The declared list type accepts only the kernel base over the spec's
  /// intent and output while the literal names the emitted class, so a
  /// drifting base class or generic is a compile error in the generated test,
  /// not a silently passing string assertion.
  Code? _archetypeTest(
    UseCaseTestTarget useCase,
    String useCaseUri,
    Map<String, String> typeImports,
  ) {
    final baseSymbol = _baseSymbol(useCase);
    if (baseSymbol == null) return null;
    final archetype = TypeReference(
      (b) => b
        ..symbol = baseSymbol
        ..url = SpecUrls.zuraffaCore
        ..types.addAll([
          refer(useCase.intentType, typeImports[useCase.intentType]),
          refer(useCase.outputType, typeImports[useCase.outputType]),
        ]),
    );
    final proof =
        declareFinal(
          'proof',
          type: TypeReference(
            (b) => b
              ..symbol = 'List'
              ..types.add(archetype),
          ),
        ).assign(
          literalList(const <Expression>[], refer(useCase.name, useCaseUri)),
        );
    final archetypeLabel = useCase.durable ? 'durable' : useCase.kind.name;
    return refer('test').call([
      literalString(
        'extends the $archetypeLabel archetype over its intent and output',
      ),
      Method(
        (m) => m
          ..body = Block(
            (block) => block
              ..statements.addAll([
                proof.statement,
                refer('expect')
                    .call([refer('proof'), refer('isEmpty')])
                    .statement,
              ]),
          ),
      ).closure,
    ]).statement;
  }

  /// The behaviour row: a signposted TODO the consumer wires with fakes.
  Code _behaviourScaffold(UseCaseTestTarget useCase) => refer('test')
      .call(
        [
          literalString(
            'execute applies ${useCase.intentType} to ${useCase.outputType}',
          ),
          Method(
            (m) => m
              ..body = Block(
                (block) => block
                  ..statements.add(
                    Code(
                      '// TODO: construct ${useCase.name} with the fakes its\n'
                      '// dependencies need, call execute with a\n'
                      '// ${useCase.intentType} and a ZfaContext, and assert\n'
                      '// the ${useCase.outputType} it produces.\n',
                    ),
                  ),
              ),
          ).closure,
        ],
        {'skip': literalString('scaffold: wire the generated use-case body')},
      )
      .statement;

  /// The kernel base class the emitted use case extends, or `null` when the
  /// shell extends none ([UseCaseKind.plain]).
  String? _baseSymbol(UseCaseTestTarget useCase) {
    if (useCase.durable) return 'ZfaDurableUseCase';
    return switch (useCase.kind) {
      UseCaseKind.watch => 'ZfaStreamUseCase',
      UseCaseKind.sync => 'ZfaSyncUseCase',
      UseCaseKind.use => 'ZfaUseCase',
      UseCaseKind.background => 'ZfaBackgroundUseCase',
      UseCaseKind.plain => null,
    };
  }
}
