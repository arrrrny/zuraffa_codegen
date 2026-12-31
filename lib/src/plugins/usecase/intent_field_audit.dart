/// The intent-field cross-check (zuraffa_codegen#1338).
///
/// A phase `arguments` list names the expressions a port call receives, and
/// nothing used to compare them with the fields the intent actually declares:
/// an intent could accept `cartId` and `promoCode` while the generated mapping
/// passed only `promoCode`, silently dropping the first. The audit closes that
/// by reading the intent's declared fields from the consumer package (the
/// usecase plugin already resolves type names there) and requiring every one
/// of them to be read by the emitted mapping.
///
/// The intent is only known when its source resolves from the consumer package
/// root; a bare plugin test (no root) or an unresolvable type skips the check
/// rather than guessing a field set.
library;

import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:path/path.dart' as p;

import '../../core/ast/file_parser.dart';
import '../../make/package_config_lookup.dart';
import 'usecase_spec.dart';

/// What one use case reads from its intent.
final class IntentFieldUsage {
  /// Creates a usage record.
  const IntentFieldUsage({required this.wholeIntent, required this.named});

  /// Whether the whole intent is handed to a phase (a bare `intent`, or an
  /// inferred `stepInput` in the first phase), which reads every field.
  final bool wholeIntent;

  /// The intent fields named individually (`intent.<field>` /
  /// `stepInput.<field>`), plus a durable task's structural identity fields.
  final Set<String> named;
}

/// Cross-checks a use case's intent fields against what its mapping reads.
abstract final class IntentFieldAudit {
  /// Members every generated intent carries that are not payload fields: the
  /// archetype's own surface, never something a phase has to consume. Private
  /// members are excluded too — the generated mapping lives in another library
  /// and cannot read them (zuraffa_codegen#2211).
  static const Set<String> _frameworkGetters = {
    'intentName',
    'replaySafe',
    'kind',
    'hashCode',
    'copyWith',
    'runtimeType',
    'principalKey',
  };

  /// Whether [name] is payload a phase must consume: public and not a
  /// framework member.
  static bool _isPayload(String name) =>
      !name.startsWith('_') && !_frameworkGetters.contains(name);

  /// What [useCase] reads from its intent.
  ///
  /// An ephemeral use case has `intent` in scope in every phase; a durable one
  /// reads its task input as `stepInput` in the first phase, and its
  /// `identityFields` are consumed by `extractIdentity`. A phase with no
  /// explicit arguments is inferred to take `stepInput` (the intent itself in
  /// the first phase), which reads every field.
  static IntentFieldUsage usageOf(UseCaseSpec useCase) {
    // The streaming template hands the whole intent to its source call, and
    // the store-freshness template hands it to the port while reading one
    // field for the cache key: every field is reachable either way.
    var wholeIntent =
        useCase.streaming != null || useCase.storeFreshness != null;
    final named = <String>{if (useCase.durable) ...useCase.identityFields};
    for (var index = 0; index < useCase.phases.length; index++) {
      final arguments = useCase.phases[index].arguments;
      if (arguments == null) {
        if (index == 0) wholeIntent = true;
        continue;
      }
      for (final argument in arguments) {
        final expression = argument.expression;
        final unit = _parseExpressionProbe(expression);
        // An expression the parser rejects falls back to the textual scan, so
        // a malformed argument reads exactly as before (zuraffa_codegen#2303).
        ({bool whole, Set<String> fields}) read(String scope) => unit == null
            ? (
                whole: _referencesWhole(expression, scope),
                fields: _referencedFields(expression, scope),
              )
            : _scopeUse(unit, scope);
        if (!useCase.durable) {
          // `intent` stays in scope for every phase of an ephemeral use case.
          final intent = read('intent');
          wholeIntent |= intent.whole;
          named.addAll(intent.fields);
          // The wired body rewrites `stepInput` to `intent` in the first
          // phase, so it reads the same fields there (zuraffa_codegen#1338).
          if (index == 0) {
            final stepInput = read('stepInput');
            wholeIntent |= stepInput.whole;
            named.addAll(stepInput.fields);
          }
        } else if (index == 0) {
          final stepInput = read('stepInput');
          wholeIntent |= stepInput.whole;
          named.addAll(stepInput.fields);
        }
      }
    }
    return IntentFieldUsage(wholeIntent: wholeIntent, named: named);
  }

  /// The problems [useCase] has with its intent's fields.
  ///
  /// [typeImports] maps each named type to the library that declares it (the
  /// plugin's resolved map) and [projectRoot] is the consumer package root the
  /// `package:` URI is read against. Empty when the intent does not resolve,
  /// declares no fields, or every field is consumed.
  static List<String> problemsFor(
    UseCaseSpec useCase, {
    required Map<String, String> typeImports,
    required String projectRoot,
  }) {
    // A body extension owns its body: the consumer may consume the fields
    // there, and this generator cannot see it.
    if (useCase.bodyExtension) return const [];
    // The signposted stub has no mapping yet: it reads nothing by design, and
    // flagging every field would refuse the scaffold every make starts from.
    if (useCase.phases.isEmpty &&
        useCase.streaming == null &&
        useCase.storeFreshness == null) {
      return const [];
    }
    final uri = typeImports[useCase.intentType];
    if (uri == null) return const [];
    final path = PackageConfigLookup(projectRoot: projectRoot)
        .packageUriPath(Uri.parse(uri));
    if (path == null) return const [];
    final fields = _fieldsOf(path, useCase.intentType);
    if (fields.isEmpty) return const [];
    final usage = usageOf(useCase);
    if (usage.wholeIntent) return const [];
    final ignored = [
      for (final field in fields)
        if (!usage.named.contains(field)) field,
    ];
    if (ignored.isEmpty) return const [];
    return [
      'usecase "${useCase.name}" accepts ${useCase.intentType} '
          '${ignored.length == 1 ? 'field' : 'fields'} no phase reads: '
          '${ignored.join(', ')}',
    ];
  }

  /// Every payload field the intent library at [path] declares for
  /// [intentType], following its `part` directives.
  static Set<String> _fieldsOf(String path, String intentType) {
    final library = File(path);
    if (!library.existsSync()) return const {};
    final units = <CompilationUnit>[
      FileParser.parseString(library.readAsStringSync()),
    ];
    final directory = p.dirname(path);
    for (final directive in units.first.directives) {
      if (directive is! PartDirective) continue;
      final part = directive.uri.stringValue;
      if (part == null) continue;
      final file = File(p.normalize(p.join(directory, part)));
      if (file.existsSync()) {
        units.add(FileParser.parseString(file.readAsStringSync()));
      }
    }
    final declarations = <ClassDeclaration>[
      for (final unit in units)
        for (final declaration in unit.declarations)
          if (declaration is ClassDeclaration) declaration,
    ];
    // The abstract `$Name` spec and its concrete `Name` sibling both declare
    // the same payload; a union intent adds its variants, which are separate
    // classes extending or implementing the base (directly or through
    // another variant).
    final intentClasses = <String>{intentType, '\$$intentType'};
    var grew = true;
    while (grew) {
      grew = false;
      for (final declaration in declarations) {
        final name = declaration.namePart.typeName.lexeme;
        if (intentClasses.contains(name)) continue;
        final supertypes = <String>[
          if (declaration.extendsClause != null)
            declaration.extendsClause!.superclass.name.lexeme,
          for (final type
              in declaration.implementsClause?.interfaces ??
                  const <NamedType>[])
            type.name.lexeme,
          for (final type
              in declaration.withClause?.mixinTypes ?? const <NamedType>[])
            type.name.lexeme,
        ];
        if (!supertypes.any(intentClasses.contains)) continue;
        intentClasses.add(name);
        grew = true;
      }
    }
    final fields = <String>{};
    for (final declaration in declarations) {
      final name = declaration.namePart.typeName.lexeme;
      if (!intentClasses.contains(name)) continue;
      for (final member in declaration.body.members) {
        if (member is FieldDeclaration && !member.isStatic) {
          for (final variable in member.fields.variables) {
            final field = variable.name.lexeme;
            if (_isPayload(field)) fields.add(field);
          }
        } else if (member is MethodDeclaration &&
            member.isGetter &&
            !member.isStatic) {
          final getter = member.name.lexeme;
          if (_isPayload(getter)) fields.add(getter);
        }
      }
    }
    return fields;
  }

  /// The textual scan, used only when [expression] is not valid Dart (the
  /// parser probe rejects it), so a malformed argument reads exactly as
  /// before instead of silently reading nothing.
  static bool _referencesWhole(String expression, String scope) =>
      RegExp('\\b$scope\\b(?![.\\w])').hasMatch(expression);

  static Set<String> _referencedFields(String expression, String scope) => {
    for (final match in RegExp(
      '\\b$scope\\.([A-Za-z_\$][A-Za-z0-9_\$]*)',
    ).allMatches(expression))
      match.group(1)!,
  };

  /// What [expression] references through [scope], read from the analyzer AST.
  ///
  /// A `scope` word inside a string literal or comment is not a reference,
  /// and `scope.<field>` is a property access rather than a whole-value
  /// read (zuraffa_codegen#2303). [unit] is the parsed expression; the caller
  /// falls back to the textual scan when it is null.
  static ({bool whole, Set<String> fields}) _scopeUse(
    CompilationUnit unit,
    String scope,
  ) {
    final collector = _ScopeCollector(scope);
    unit.accept(collector);
    return (whole: collector.whole, fields: collector.fields);
  }

  /// Parses [expression] as a Dart expression by wrapping it in a synthetic
  /// method body; null when it does not parse, so the caller falls back.
  /// The semicolon on its own line keeps a trailing line comment from
  /// swallowing it.
  static CompilationUnit? _parseExpressionProbe(String expression) {
    try {
      return FileParser.parseStrict(
        'void _zfaExpressionProbe() {\n'
        '$expression\n'
        ';\n'
        '}\n',
      );
    } on FileParserException {
      return null;
    }
  }
}

/// Collects the [scope] references of one parsed expression (zuraffa_codegen#2303):
/// a bare reference marks the whole intent, a `scope.<field>` property access
/// adds the field, and a `scope` that is only a call target / method name / property
/// prefix is not a reference.
class _ScopeCollector extends RecursiveAstVisitor<void> {
  _ScopeCollector(this.scope);

  final String scope;
  bool whole = false;
  final fields = <String>{};

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.prefix.name == scope) {
      fields.add(node.identifier.name);
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.name != scope) {
      return;
    }
    final parent = node.parent;
    if (parent is PrefixedIdentifier && parent.prefix == node) {
      return;
    }
    if (parent is MethodInvocation &&
        (node == parent.target || node == parent.methodName)) {
      return;
    }
    whole = true;
    super.visitSimpleIdentifier(node);
  }
}
