part of 'port_spec_resolver.dart';

_TypeShape? _shapeNamed(CompilationUnit unit, String name, String path) {
  for (final declaration in unit.declarations) {
    final shape = _shapeOf(declaration, path);
    if (shape != null && shape.name == name) return shape;
  }
  return null;
}

_TypeShape? _shapeOf(CompilationUnitMember declaration, String path) {
  switch (declaration) {
    case ClassDeclaration():
      return _TypeShape(
        name: declaration.namePart.typeName.lexeme,
        path: path,
        members: declaration.body.members,
        supertypes: [
          if (declaration.extendsClause case final clause?) clause.superclass,
          if (declaration.withClause case final clause?) ...clause.mixinTypes,
          if (declaration.implementsClause case final clause?)
            ...clause.interfaces,
        ],
        generic: declaration.namePart.typeName.next?.lexeme == '<',
      );
    case MixinDeclaration():
      return _TypeShape(
        name: declaration.name.lexeme,
        path: path,
        members: declaration.body.members,
        supertypes: [
          if (declaration.onClause case final clause?)
            ...clause.superclassConstraints,
          if (declaration.implementsClause case final clause?)
            ...clause.interfaces,
        ],
        generic: declaration.typeParameters != null,
      );
    default:
      return null;
  }
}

/// Whether [declaration] is a capability port: abstract, non-generic, and
/// carrying at least one instance member whose type names `Result`.
///
/// [members] is the full contract ([_membersOf]), so a `Result` member
/// inherited from a supertype is enough to recognize the port.
bool _isPort(ClassDeclaration declaration, List<PortMemberSpec> members) {
  if (declaration.abstractKeyword == null) return false;
  // A generic port would need its type parameters re-declared on the fake;
  // until that shape is specified, leave it on the entity path.
  if (declaration.namePart.typeName.next?.lexeme == '<') return false;
  return members.any(
    (member) => member.returnType != null && _namesResult(member.returnType),
  );
}

bool _namesResult(String? source) =>
    source != null && _namedTypesIn(source).contains('Result');

Set<String> _namedTypesIn(String source) {
  try {
    return UseCasePatterns.namedTypesIn(source);
  } on ZfaMisuseError {
    return const <String>{};
  }
}

bool _isPrivate(String name) => name.startsWith('_');

/// Every member the fake must implement, in declaration order: the
/// declaration's own members, then each supertype's.
///
/// The fake `implements` the port, so inherited interface members are part of
/// the contract. Returns `null` when a supertype cannot be read faithfully
/// (unresolvable, or generic, where every inherited signature would need its
/// type arguments substituted).
List<PortMemberSpec>? _membersOf(_TypeShape declaration, _PortScope scope) {
  final members = <PortMemberSpec>[];
  final collected = <String>{};
  final visited = <String>{};

  bool visit(_TypeShape shape) {
    if (!visited.add('${shape.path}#${shape.name}')) return true;
    if (shape.generic) return false;
    for (final member in _ownMembersOf(shape.members)) {
      if (collected.add('${member.kind.name}:${member.name}')) {
        members.add(member);
      }
    }
    for (final supertype in shape.supertypes) {
      final name = supertype.name.lexeme;
      // Every class has Object; it contributes nothing to implement.
      if (name == 'Object') continue;
      if (supertype.typeArguments != null) return false;
      final resolved = scope.resolve(
        name,
        supertype.importPrefix?.name.lexeme,
        from: shape.path,
      );
      if (resolved == null || !visit(resolved)) return false;
    }
    return true;
  }

  return visit(declaration) ? members : null;
}

/// The members declared directly by [members] (no supertype walk).
List<PortMemberSpec> _ownMembersOf(List<ClassMember> members) {
  final specs = <PortMemberSpec>[];
  for (final member in members) {
    // An operator (`operator []`) is not a regular method: emitting it as one
    // produces an invalid fake declaration, so it is left out of the contract.
    if (member is MethodDeclaration && member.isOperator) continue;
    if (member is MethodDeclaration) {
      final name = member.name.lexeme;
      if (member.isStatic || _isPrivate(name)) continue;
      if (member.isGetter) {
        specs.add(
          PortMemberSpec(
            name: name,
            kind: PortMemberKind.getter,
            returnType: member.returnType?.toSource(),
          ),
        );
      } else if (member.isSetter) {
        specs.add(
          PortMemberSpec(
            name: name,
            kind: PortMemberKind.setter,
            parameters: _parametersOf(member.parameters),
          ),
        );
      } else {
        specs.add(
          PortMemberSpec(
            name: name,
            kind: PortMemberKind.method,
            returnType: member.returnType?.toSource() ?? 'void',
            parameters: _parametersOf(member.parameters),
            typeParameters: [
              if (member.typeParameters case final list?)
                for (final parameter in list.typeParameters)
                  PortTypeParameterSpec(
                    name: parameter.name.lexeme,
                    bound: parameter.bound?.toSource(),
                  ),
            ],
          ),
        );
      }
    } else if (member is FieldDeclaration) {
      if (member.isStatic) continue;
      final type = member.fields.type?.toSource();
      for (final variable in member.fields.variables) {
        final name = variable.name.lexeme;
        if (_isPrivate(name)) continue;
        specs.add(
          PortMemberSpec(
            name: name,
            kind: PortMemberKind.getter,
            returnType: type,
          ),
        );
        if (!member.fields.isFinal && !member.fields.isConst) {
          specs.add(PortMemberSpec(name: name, kind: PortMemberKind.setter));
        }
      }
    }
  }
  return specs;
}

List<PortParameterSpec> _parametersOf(FormalParameterList? list) {
  if (list == null) return const <PortParameterSpec>[];
  final parameters = <PortParameterSpec>[];
  for (final parameter in list.parameters) {
    final name = parameter.name?.lexeme;
    if (name == null) continue;
    parameters.add(
      PortParameterSpec(
        name: name,
        type: _typeOf(parameter),
        named: parameter.isNamed,
        required: parameter.isRequired,
        defaultValue: parameter.defaultClause?.value.toSource(),
      ),
    );
  }
  return parameters;
}

/// The declared type of [parameter], read from the AST rather than sliced
/// out of the source text.
///
/// The AST node carries the type itself, so an annotation (`@deprecated`) or
/// a modifier (`required`) around the parameter never leaks into the result,
/// and a function-typed parameter keeps its full `Function` type. A
/// `DefaultFormalParameter` is unwrapped to the parameter it defaults and a
/// `FunctionTypedFormalParameter` contributes its function type directly.
String? _typeOf(FormalParameter parameter) {
  final type = parameter.type;
  if (type == null) return null;
  final typeSource = type.toSource();
  // A function-typed parameter written in declaration style
  // (`void onProgress(int count)`) is parsed by the analyzer as a plain
  // `void` type with the function's parameter list trailing the name; the
  // type node alone drops that list, so rebuild the function type from the
  // declaration. A plain parameter never has a list trailing its name.
  if (!typeSource.contains('Function') && _hasTrailingParamList(parameter)) {
    return _functionTypeFromDeclaration(parameter);
  }
  return typeSource;
}

/// Whether the parameter source continues past the name with a parameter list
/// — the declaration-style function-type shape `void onProgress(int count)`.
bool _hasTrailingParamList(FormalParameter parameter) {
  final name = parameter.name;
  if (name == null) return false;
  final after = parameter.toSource().substring(
    name.offset - parameter.offset + name.length,
  );
  return after.trimLeft().startsWith('(');
}

/// Rebuilds the function type of a declaration-style parameter
/// (`void onProgress(int count)` → `void Function(int)`) by parsing the
/// source as a function declaration and rendering its parameter list with
/// the grouping (`[...]`, `{...}`) and `required` markers intact, while
/// dropping the names a function type cannot carry on positional parameters.
String _functionTypeFromDeclaration(FormalParameter parameter) {
  final unit = FileParser.parseString('${parameter.toSource()} {}');
  for (final declaration in unit.declarations) {
    if (declaration is FunctionDeclaration) {
      final returnType = declaration.returnType?.toSource() ?? 'void';
      final parameters = declaration.functionExpression.parameters;
      if (parameters != null) {
        return '$returnType Function${_renderFunctionTypeParameters(parameters)}';
      }
    }
  }
  return parameter.type?.toSource() ?? 'void';
}

/// Renders a rebuilt function type's parameter list, preserving the named
/// (`{...}`), optional (`[...]`) and required-positional grouping and the
/// `required` markers. Positional parameters are rendered unnamed (a function
/// type's positional parameters carry no name) and without defaults, which a
/// function type cannot declare; named parameters keep their names, which a
/// named group requires.
String _renderFunctionTypeParameters(FormalParameterList parameters) {
  final requiredPositional = <String>[];
  final optionalPositional = <String>[];
  final named = <String>[];
  for (final parameter in parameters.parameters) {
    final type = parameter.type?.toSource() ?? 'Object?';
    if (parameter.isNamed) {
      final name = parameter.name;
      named.add(
        '${parameter.isRequired ? 'required ' : ''}$type ${name?.lexeme ?? ''}',
      );
    } else if (parameter.isOptional) {
      optionalPositional.add(type);
    } else {
      requiredPositional.add(type);
    }
  }
  final parts = <String>[
    ...requiredPositional,
    if (optionalPositional.isNotEmpty) '[${optionalPositional.join(', ')}]',
    if (named.isNotEmpty) '{${named.join(', ')}}',
  ];
  return '(${parts.join(', ')})';
}
