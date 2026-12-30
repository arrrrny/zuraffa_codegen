import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// The emitted Layer 3 package holds itself to the same rules it enforces on
/// consumer apps (issue #233).
///
/// Two properties are pinned over the REAL emission, by AST, never by regex:
///
/// - No emitted source throws a raw `StateError` / `UnsupportedError`:
///   failures crossing a boundary are typed `AppFailure`s (or the kernel's
///   `ZfaMisuseError` for contract misuse), so a caller can project them.
/// - `ZuraffaBootstrap.run` takes no `bool` parameter: behaviour is selected
///   with policy values (`ZfaSingletonPolicy`, `ZfaRecoveryPolicy`), the same
///   rule `ZFA007` enforces on hand-written code.
void main() {
  const manifest = Manifest(
    coreVersion: '8.0.0-dev.6',
    publicSurface: ['Result', 'ZfaContext'],
    capabilities: [CapabilityDescriptor(name: 'clock')],
    bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
  );

  final emitted = <String, String>{
    for (final op in const ZuraffaPackageEmitter().emit(manifest))
      if (op.path.endsWith('.dart') && op.path.startsWith('lib/'))
        op.path: op.content!,
  };

  group('emitted Layer 3 contract', () {
    test('no emitted source throws StateError or UnsupportedError', () {
      final offenders = <String>[];
      for (final entry in emitted.entries) {
        final unit = parseString(
          content: entry.value,
          throwIfDiagnostics: false,
        ).unit;
        final scan = _RawThrowScan()..collect(unit);
        offenders.addAll(scan.found.map((t) => '${entry.key}: throw $t'));
      }
      expect(
        offenders,
        isEmpty,
        reason:
            'emitted Layer 3 code must fail with a typed AppFailure, never a '
            'raw exception:\n${offenders.join('\n')}',
      );
    });

    test('the emitted ZuraffaBootstrap.run takes no bool parameter', () {
      // #2020 moved the facade class into its own `facade.dart` part, so the
      // class is not in the root artifact — search every emitted artifact for
      // it and keep pinning the shape of its `run` (policy values, not bool).
      final bootstrapUnit =
          <CompilationUnit>[
            for (final entry in emitted.entries)
              if (entry.key.endsWith('.dart'))
                parseString(
                  content: entry.value,
                  throwIfDiagnostics: false,
                ).unit,
          ].firstWhere(
            (unit) => unit.declarations.any(
              (d) =>
                  d is ClassDeclaration &&
                  d.namePart.typeName.lexeme == 'ZuraffaBootstrap',
            ),
            orElse: () => fail('no emitted artifact declares ZuraffaBootstrap'),
          );
      final bootstrap = bootstrapUnit.declarations
          .whereType<ClassDeclaration>()
          .firstWhere((c) => c.namePart.typeName.lexeme == 'ZuraffaBootstrap');
      final run = bootstrap.body.members
          .whereType<MethodDeclaration>()
          .firstWhere((m) => m.name.lexeme == 'run');

      final bools = <String>[];
      for (final parameter
          in run.parameters?.parameters ?? const <FormalParameter>[]) {
        final type = parameter.type;
        if (type == null) continue;
        final text = type.toSource();
        if (text == 'bool' || text == 'bool?') {
          bools.add('${parameter.name?.lexeme ?? '?'}: $text');
        }
      }
      expect(
        bools,
        isEmpty,
        reason:
            'ZuraffaBootstrap.run must select behaviour with policy values, '
            'not booleans: ${bools.join(', ')}',
      );
    });
  });
}

/// Collects every `throw StateError(...)` / `throw UnsupportedError(...)`
/// (constructor call or tear-off) from one parsed compilation unit.
final class _RawThrowScan extends RecursiveAstVisitor<void> {
  final List<String> found = <String>[];

  void collect(CompilationUnit unit) => unit.accept(this);

  @override
  void visitThrowExpression(ThrowExpression node) {
    final name = _rawErrorName(node.expression);
    if (name != null) found.add(name);
    super.visitThrowExpression(node);
  }

  String? _rawErrorName(Expression expression) {
    const raw = <String>{'StateError', 'UnsupportedError'};
    switch (expression) {
      case MethodInvocation(:final methodName, :final target):
        if (raw.contains(methodName.name)) return methodName.name;
        if (target is SimpleIdentifier && raw.contains(target.name)) {
          return target.name;
        }
      case InstanceCreationExpression(:final constructorName):
        final name = constructorName.type.name.lexeme;
        if (raw.contains(name)) return name;
      case SimpleIdentifier(:final name):
        if (raw.contains(name)) return name;
    }
    return null;
  }
}
