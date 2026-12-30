/// Introspects Zorphy v3 archetype declarations and their generated
/// `<Entity>Fields` constants from source — without legacy v2 `.zorphy.dart`
/// files and without reflection.
///
/// The resolver reads the `@ZorphyEntity` / `@ZorphyValue` / `@ZorphyUnion` /
/// `@ZorphyState` / `@ZorphyIntent` annotation on a class to name what the class
/// IS, then reads the generated `abstract final class <Entity>Fields` of
/// `ZorphyField<T, V>` constants to recover each field's name, value type and
/// JSON pointer.
library;

import 'package:analyzer/dart/ast/ast.dart';

import 'file_parser.dart';

/// The five v3 archetypes a class can be annotated with.
enum ZorphyArchetype { entity, value, union, state, intent }

/// One field recovered from a generated `<Entity>Fields` class.
class ResolvedField {
  /// The field name, exactly as declared (e.g. `'id'`).
  final String name;

  /// The field's value type as written in `ZorphyField<T, V>` (e.g. `'String'`).
  final String valueType;

  /// The RFC 6901 JSON pointer the descriptor carries (e.g. `'/id'`).
  final String pointer;

  /// Creates a resolved field.
  const ResolvedField({
    required this.name,
    required this.valueType,
    required this.pointer,
  });
}

/// The full introspection of one archetype declaration.
class EntityIntrospection {
  /// The clean entity name — the annotated class name without its `$` prefix.
  final String entityName;

  /// Which archetype the class was annotated with.
  final ZorphyArchetype archetype;

  /// The principal-key field names in declaration order.
  ///
  /// Empty when the entity declares no key. One name is a scalar identity;
  /// several are the composite key zorphy describes as a record typedef.
  final List<String> principalKeyComponents;

  /// The principal-key field name for an entity, else `null`.
  ///
  /// The first component of [principalKeyComponents]: a scalar key is this
  /// whole declaration, while a composite key's full declaration is
  /// [principalKeyComponents].
  String? get principalKey =>
      principalKeyComponents.isEmpty ? null : principalKeyComponents.first;

  /// The replay-safety flag for an intent, else `null`.
  final bool? replaySafe;

  /// The wire discriminator field (defaults to `'kind'`).
  final String discriminator;

  /// The fields recovered from `<Entity>Fields`, in declaration order.
  final List<ResolvedField> fields;

  /// Whether a `<Entity>Fields` class was actually found. `false` distinguishes
  /// "the generated part was not supplied / not found" from an entity that
  /// genuinely declares no fields (which is `true` with an empty [fields]).
  final bool fieldsClassFound;

  /// Creates an introspection result.
  const EntityIntrospection({
    required this.entityName,
    required this.archetype,
    this.principalKeyComponents = const [],
    required this.replaySafe,
    required this.discriminator,
    required this.fields,
    this.fieldsClassFound = true,
  });

  /// The field addressed by [pointer] (e.g. `'/name'`), or `null`.
  ResolvedField? fieldByPointer(String pointer) {
    for (final field in fields) {
      if (field.pointer == pointer) return field;
    }
    return null;
  }
}

/// Parses archetype declarations and `<Entity>Fields` constants out of source.
abstract final class EntityFieldResolver {
  static const _archetypes = <String, ZorphyArchetype>{
    'ZorphyEntity': ZorphyArchetype.entity,
    'ZorphyValue': ZorphyArchetype.value,
    'ZorphyUnion': ZorphyArchetype.union,
    'ZorphyState': ZorphyArchetype.state,
    'ZorphyIntent': ZorphyArchetype.intent,
  };

  /// Resolves the single archetype declared in [source], or `null` when the
  /// library declares none.
  ///
  /// Pass [generatedSource] when the `<Entity>Fields` class lives in a separate
  /// generated part file (the v3 `build_to: source` layout); it is searched as a
  /// second compilation unit so an entity-only file still resolves its fields.
  static EntityIntrospection? resolve(
    String source, {
    String? generatedSource,
    Iterable<String> generatedSources = const [],
  }) {
    final all = resolveAll(
      source,
      generatedSource: generatedSource,
      generatedSources: generatedSources,
    );
    return all.isEmpty ? null : all.first;
  }

  /// Resolves every archetype declared in [source], in declaration order.
  ///
  /// [generatedSource] is an optional second compilation unit (the generated
  /// part file) searched for each `<Entity>Fields` class.
  static List<EntityIntrospection> resolveAll(
    String source, {
    String? generatedSource,
    Iterable<String> generatedSources = const [],
  }) {
    final unit = FileParser.parseString(source);
    final units = <CompilationUnit>[
      unit,
      if (generatedSource != null) FileParser.parseString(generatedSource),
      for (final generated in generatedSources)
        FileParser.parseString(generated),
    ];
    final out = <EntityIntrospection>[];
    for (final decl in unit.declarations) {
      if (decl is! ClassDeclaration) continue;
      final archetype = _archetypeOf(decl);
      if (archetype == null) continue;
      final entityName = _cleanName(decl.namePart.typeName.lexeme);
      final (fields, found) = _fieldsOf(units, entityName);
      out.add(
        EntityIntrospection(
          entityName: entityName,
          archetype: archetype,
          principalKeyComponents: _principalKeyComponentsOf(decl),
          replaySafe: _replaySafeOf(decl),
          discriminator: _discriminatorOf(decl),
          fields: fields,
          fieldsClassFound: found,
        ),
      );
    }
    return out;
  }

  // --- annotation readers ----------------------------------------------------

  static ZorphyArchetype? _archetypeOf(ClassDeclaration decl) {
    for (final annotation in decl.metadata) {
      final archetype = _archetypes[_simpleName(annotation.name)];
      if (archetype != null) return archetype;
    }
    return null;
  }

  /// The simple name of an annotation's constructor, dropping any import
  /// prefix — `@z.ZorphyEntity()` reads as `ZorphyEntity`.
  static String _simpleName(Identifier name) =>
      name is PrefixedIdentifier ? name.identifier.name : name.name;

  /// The principal-key field names, in declaration order.
  ///
  /// A single symbol (`principalKey: #id`) is one component; a list
  /// (`principalKey: [#sellerId, #sku]`) is a composite identity. A non-symbol
  /// expression declares nothing recoverable, so the list is empty.
  static List<String> _principalKeyComponentsOf(ClassDeclaration decl) {
    final value = _namedArg(decl, 'principalKey');
    final symbols = switch (value) {
      SymbolLiteral() => [value],
      ListLiteral() => [
        for (final element in value.elements)
          if (element is SymbolLiteral) element,
      ],
      _ => const <SymbolLiteral>[],
    };
    final out = <String>[];
    for (final symbol in symbols) {
      final components = symbol.components;
      if (components.isEmpty) continue;
      final lexeme = components.first.lexeme;
      out.add(lexeme.startsWith('#') ? lexeme.substring(1) : lexeme);
    }
    return out;
  }

  static bool? _replaySafeOf(ClassDeclaration decl) {
    final value = _namedArg(decl, 'replaySafe');
    if (value is BooleanLiteral) return value.value;
    return null;
  }

  static String _discriminatorOf(ClassDeclaration decl) {
    final value = _namedArg(decl, 'discriminator');
    if (value is StringLiteral) return value.stringValue ?? 'kind';
    return 'kind';
  }

  /// The expression bound to named argument [label] on the archetype annotation.
  static Expression? _namedArg(ClassDeclaration decl, String label) {
    for (final annotation in decl.metadata) {
      if (!_archetypes.containsKey(_simpleName(annotation.name))) continue;
      final arguments = annotation.arguments?.arguments;
      if (arguments == null) continue;
      for (final argument in arguments) {
        if (argument is NamedArgument && argument.name.lexeme == label) {
          return argument.argumentExpression;
        }
      }
    }
    return null;
  }

  static String _cleanName(String declared) =>
      declared.startsWith(r'$') ? declared.substring(1) : declared;

  // --- <Entity>Fields readers ----------------------------------------------

  /// Returns the recovered fields and whether a `<Entity>Fields` class was found
  /// in any of [units], so "not found" is distinguishable from "no fields".
  static (List<ResolvedField>, bool) _fieldsOf(
    List<CompilationUnit> units,
    String entityName,
  ) {
    ClassDeclaration? fieldsClass;
    for (final unit in units) {
      for (final decl in unit.declarations) {
        if (decl is ClassDeclaration &&
            decl.namePart.typeName.lexeme == '${entityName}Fields') {
          fieldsClass = decl;
          break;
        }
      }
      if (fieldsClass != null) break;
    }
    if (fieldsClass == null) return (const [], false);

    final out = <ResolvedField>[];
    for (final member in fieldsClass.body.members) {
      if (member is! FieldDeclaration || member.isStatic != true) continue;
      final list = member.fields;
      for (final variable in list.variables) {
        final type = _fieldValueType(list.type, variable.initializer);
        // `all` (a `List<ZorphyField<…>>`) and a composite key's `key`
        // (`<Entity>KeyField`) are descriptor helpers, not fields: only a
        // `ZorphyField<T, V>` names a value the entity declares.
        if (type == null) continue;
        final pointer =
            _pointerOf(variable.initializer) ?? '/${variable.name.lexeme}';
        out.add(
          ResolvedField(
            name: variable.name.lexeme,
            valueType: type,
            pointer: pointer,
          ),
        );
      }
    }
    return (out, true);
  }

  /// The `V` of `ZorphyField<T, V>` from the declared type, falling back to the
  /// initializer's explicit type arguments. Handles both the `const`-keyword
  /// form (`InstanceCreationExpression`) and the idiomatic const-less form
  /// (`MethodInvocation`, e.g. `ZorphyField<User, String>(...)`).
  ///
  /// Returns `null` unless the member really declares a `ZorphyField`: any
  /// other static 2-type-argument field in a `<Entity>Fields` class
  /// (`MapEntry<String, int>`, a tuple, a domain helper) is not a value the
  /// entity declares and must not be emitted as a [ResolvedField].
  static String? _fieldValueType(
    TypeAnnotation? declared,
    Expression? initializer,
  ) {
    if (!_isZorphyField(declared, initializer)) return null;
    final fromDeclared = _secondTypeArg(declared);
    if (fromDeclared != null) return fromDeclared;
    return _secondTypeArgFromList(_typeArgumentsOf(initializer));
  }

  /// Whether the member's declared type or initializer constructs a
  /// `ZorphyField`, optionally import-prefixed (`z.ZorphyField<…>`).
  static bool _isZorphyField(
    TypeAnnotation? declared,
    Expression? initializer,
  ) {
    if (declared is NamedType) {
      return _isZorphyFieldName(declared.name.lexeme);
    }
    return switch (initializer) {
      InstanceCreationExpression(:final constructorName) => _isZorphyFieldName(
        constructorName.type.name.lexeme,
      ),
      MethodInvocation(:final methodName) => _isZorphyFieldName(
        methodName.name,
      ),
      _ => false,
    };
  }

  /// Whether [name] denotes `ZorphyField`, allowing an import prefix
  /// (`z.ZorphyField`).
  static bool _isZorphyFieldName(String name) =>
      name == 'ZorphyField' || name.endsWith('.ZorphyField');

  static TypeArgumentList? _typeArgumentsOf(Expression? initializer) {
    if (initializer is InstanceCreationExpression) {
      return initializer.constructorName.type.typeArguments;
    }
    if (initializer is MethodInvocation) return initializer.typeArguments;
    return null;
  }

  static String? _secondTypeArg(TypeAnnotation? type) {
    if (type is! NamedType) return null;
    return _secondTypeArgFromList(type.typeArguments);
  }

  /// The source of the second type argument (`V`), preserving generics and
  /// nullability (`List<String>`, `String?`) via [AstNode.toSource].
  static String? _secondTypeArgFromList(TypeArgumentList? typeArguments) {
    final args = typeArguments?.arguments;
    if (args == null || args.length < 2) return null;
    return args[1].toSource();
  }

  /// The `pointer:` named argument of the `ZorphyField(...)` initializer,
  /// handling both `InstanceCreationExpression` and `MethodInvocation`.
  static String? _pointerOf(Expression? initializer) {
    final arguments = switch (initializer) {
      InstanceCreationExpression() => initializer.argumentList.arguments,
      MethodInvocation() => initializer.argumentList.arguments,
      _ => null,
    };
    if (arguments == null) return null;
    for (final argument in arguments) {
      if (argument is NamedArgument && argument.name.lexeme == 'pointer') {
        final value = argument.argumentExpression;
        if (value is StringLiteral) return value.stringValue;
      }
    }
    return null;
  }
}
