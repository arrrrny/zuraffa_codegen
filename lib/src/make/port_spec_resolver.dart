/// Reads an existing capability-port declaration into a [PortSpec].
///
/// `zfa make mock:<Port>` resolves the target through the consumer package's
/// type graph the same way every other make spec does
/// ([TypeLibraryResolver]), but a port is not a `@Zorphy*` archetype: the
/// entity reader answers nothing for it and the mock emitter would fall back to
/// an entity-backed data source. This resolver is the port half of that read:
/// it locates the declaring library (following `part` directives), decides
/// whether the declaration really is a capability port, recovers every
/// member's exact signature from the AST, and resolves the imports those
/// signatures need.
///
/// Everything is element-shaped, never a string match: a class is a candidate
/// only when the parsed AST declares the requested name, and a type is a port
/// member only when its parsed return type names `Result`
/// (`UseCasePatterns.namedTypesIn`, the same type parser the use-case emitter
/// uses).
library;

import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_spec.dart';

import 'package_config_lookup.dart';
import 'type_library_resolver.dart';

/// Kernel types a port signature may name, mapped to the library that serves
/// them.
///
/// [TypeLibraryResolver] searches the *app's* package graph, so a kernel type
/// (which lives in the pub cache) would come back unresolved; these are known
/// by contract, exactly as every other emitter references them through
/// [SpecUrls].
const Map<String, String> _kernelTypeUris = <String, String>{
  'AppFailure': SpecUrls.zuraffaCore,
  'Result': SpecUrls.zuraffaCore,
  'ZfaContext': SpecUrls.zuraffaCore,
  'ZfaDocument': SpecUrls.zuraffaCore,
  'ZfaQuery': SpecUrls.zuraffaCore,
  'ZfaSignal': SpecUrls.zuraffaCore,
  'ZfaStore': SpecUrls.zuraffaCore,
  'MockScenarioPolicy': SpecUrls.zuraffaCoreTesting,
};

/// Resolves every [targets] entry that is a capability port, keyed by name.
///
/// A target that is not declared, or is declared as anything but an abstract
/// capability port, is simply absent: the caller keeps the entity path for it.
Future<Map<String, PortSpec>> resolveMockPorts({
  required Iterable<String> targets,
  required String root,
}) async {
  final names = targets.toSet();
  if (names.isEmpty) return const <String, PortSpec>{};
  final resolver = TypeLibraryResolver(root: root);
  final targetResolution = await resolver.resolve(names);
  final shapes = <String, _PortShape>{};
  for (final target in names) {
    final uri = targetResolution.imports[target];
    if (uri == null) continue;
    final shape = _readPort(target, uri, root);
    if (shape != null) shapes[target] = shape;
  }
  if (shapes.isEmpty) return const <String, PortSpec>{};
  final referenced = <String>{
    for (final shape in shapes.values) ...shape.namedTypes,
  };
  final importResolution = referenced.isEmpty
      ? TypeImportResolution.empty
      : await resolver.resolve(referenced);
  return <String, PortSpec>{
    for (final entry in shapes.entries)
      entry.key: entry.value.toSpec(importResolution),
  };
}

/// One port declaration, read but not yet import-resolved.
final class _PortShape {
  _PortShape({
    required this.name,
    required this.uri,
    required this.members,
    required this.namedTypes,
  });

  final String name;
  final String uri;
  final List<PortMemberSpec> members;
  final Set<String> namedTypes;

  PortSpec toSpec(TypeImportResolution resolution) {
    final imports = <String, String>{
      for (final entry in resolution.imports.entries)
        if (entry.value != uri && namedTypes.contains(entry.key))
          entry.key: entry.value,
      for (final name in namedTypes) name: ?_kernelTypeUris[name],
    };
    return PortSpec(
      name: name,
      libraryUri: uri,
      members: members,
      imports: imports,
    );
  }
}

/// Reads [target] from the library [uri] names under [root], or `null` when the
/// declaration is not a capability port.
_PortShape? _readPort(String target, String uri, String root) {
  final path = PackageConfigLookup(projectRoot: p.normalize(p.absolute(root)))
      .packageUriPath(Uri.parse(uri));
  if (path == null) return null;
  final file = File(path);
  if (!file.existsSync()) return null;
  final scope = _PortScope(root: root);
  final declaration = _classNamed(scope.unitsAt(path), target);
  if (declaration == null) return null;
  final shape = _shapeOf(declaration, path);
  if (shape == null) return null;
  final members = _membersOf(shape, scope);
  if (members == null || !_isPort(declaration, members)) return null;
  final typeParameters = <String>{
    for (final member in members)
      for (final parameter in member.typeParameters) parameter.name,
  };
  return _PortShape(
    name: target,
    uri: uri,
    members: members,
    namedTypes: {
      for (final member in members) ...{
        if (member.returnType case final type?) ..._namedTypesIn(type),
        for (final parameter in member.parameters)
          if (parameter.type case final type?) ..._namedTypesIn(type),
        for (final parameter in member.typeParameters)
          if (parameter.bound case final bound?) ..._namedTypesIn(bound),
      },
    }..removeAll(typeParameters),
  );
}

/// The library unit at [path] plus every part it names, in directive order.
List<CompilationUnit> _unitsOf(String path) {
  final unit = FileParser.parseString(File(path).readAsStringSync());
  final units = <CompilationUnit>[unit];
  for (final directive in unit.directives.whereType<PartDirective>()) {
    final part = directive.uri.stringValue;
    if (part == null) continue;
    final partFile = File(p.join(p.dirname(path), part));
    if (partFile.existsSync()) {
      units.add(FileParser.parseString(partFile.readAsStringSync()));
    }
  }
  return units;
}

/// The first class named [name] across [units].
ClassDeclaration? _classNamed(List<CompilationUnit> units, String name) {
  for (final unit in units) {
    for (final declaration in unit.declarations) {
      if (declaration is ClassDeclaration &&
          declaration.namePart.typeName.lexeme == name) {
        return declaration;
      }
    }
  }
  return null;
}

/// One class or mixin declaration, with the library path it came from.
final class _TypeShape {
  const _TypeShape({
    required this.name,
    required this.path,
    required this.members,
    required this.supertypes,
    required this.generic,
  });

  final String name;
  final String path;
  final List<ClassMember> members;
  final List<NamedType> supertypes;
  final bool generic;
}

/// The port's library plus every library its imports can name, read on demand.
///
/// A port can inherit members from a supertype declared in another library;
/// the fake `implements` the port and must implement those too, so the reader
/// follows the supertype chain through the same `package_config.json` the
/// target library was resolved from.
final class _PortScope {
  _PortScope({required String root})
    : _packages = PackageConfigLookup(
        projectRoot: p.normalize(p.absolute(root)),
      );

  final PackageConfigLookup _packages;
  final Map<String, List<CompilationUnit>> _units = {};
  final Map<String, String> _sources = {};

  /// The units of the library at [path] (the library plus its parts).
  List<CompilationUnit> unitsAt(String path) => _units[path] ??= _unitsOf(path);

  /// The raw source of the library at [path], read once.
  ///
  /// A prefixed export's prefix is not in the analyzer 14 AST (see
  /// [_hasExportPrefix]), so the walk reads the raw statement to detect it.
  String sourceAt(String path) =>
      _sources.putIfAbsent(path, () => File(path).readAsStringSync());

  /// Resolves [name], written with the optional [prefix], as seen from the
  /// library at [from].
  ///
  /// A name is visible from [from] when [from] declares or exports it, or when
  /// one of [from]'s direct imports declares or exports it. An export chain is
  /// followed transitively (a barrel), with a cycle guard and the directive's
  /// show/hide filtering; imports themselves are never followed transitively —
  /// a name is visible through an import only because that imported library
  /// declares or exports it.
  _TypeShape? resolve(String name, String? prefix, {required String from}) {
    final own = _resolveVisible(name, from, <String>{from});
    if (own != null) return own;
    for (final unit in unitsAt(from)) {
      for (final directive in unit.directives.whereType<ImportDirective>()) {
        if (directive.prefix?.name != prefix) continue;
        final uri = directive.uri.stringValue;
        if (uri == null) continue;
        final target = _pathOf(uri, from);
        if (target == null || !File(target).existsSync()) continue;
        final shape = _resolveVisible(name, target, <String>{target});
        if (shape != null) return shape;
      }
    }
    return null;
  }

  /// Resolves [name] as visible from the library at [path]: its declarations
  /// first, then the libraries its exports reach (transitively through
  /// `export` directives, honoring show/hide and guarded against cycles).
  /// Imports are not followed here — visibility through an import comes from
  /// the imported library itself, never from a chain of imports.
  _TypeShape? _resolveVisible(String name, String path, Set<String> visited) {
    for (final unit in unitsAt(path)) {
      final shape = _shapeNamed(unit, name, path);
      if (shape != null) return shape;
    }
    for (final unit in unitsAt(path)) {
      for (final directive in unit.directives.whereType<ExportDirective>()) {
        final uri = directive.uri.stringValue;
        if (uri == null) continue;
        final target = _pathOf(uri, path);
        if (target == null || !File(target).existsSync()) continue;
        if (!_isExported(directive, name, sourceAt(path))) continue;
        if (!visited.add(target)) continue; // cycle guard
        final shape = _resolveVisible(name, target, visited);
        if (shape != null) return shape;
      }
    }
    return null;
  }

  /// Whether the export at [directive] re-exposes [name] unqualified, honoring
  /// its `show`/`hide` combinators. A prefixed export (`export 'x.dart' as p;`)
  /// exposes the name only as `p.<name>` and never unqualified, so it is not
  /// followed — the import path resolves prefixed references directly.
  bool _isExported(ExportDirective directive, String name, String raw) {
    if (_hasExportPrefix(directive, raw)) return false;
    for (final combinator in directive.combinators) {
      switch (combinator) {
        case ShowCombinator():
          if (!combinator.shownNames.map((n) => n.name).contains(name)) {
            return false;
          }
        case HideCombinator():
          if (combinator.hiddenNames.map((n) => n.name).contains(name)) {
            return false;
          }
      }
    }
    return true;
  }

  /// Whether [directive] carries the `as` prefix (`export 'x.dart' as p;`).
  ///
  /// analyzer 14 detaches a prefixed export's prefix from the
  /// [ExportDirective] — its span ends before `as p` and its `toSource` omits
  /// it — so the prefix is read from the raw statement: after `export` and the
  /// URI string literal, a prefixed export's next keyword is `as`.
  bool _hasExportPrefix(ExportDirective directive, String raw) {
    // Skip `export` and whitespace, then the URI string literal.
    var i = directive.offset + 'export'.length;
    i = _skipRawSpace(raw, i);
    if (i >= raw.length) return false;
    final quote = raw[i];
    if (quote != '\'' && quote != '"') return false;
    i++;
    while (i < raw.length) {
      if (raw[i] == '\\') {
        i += 2;
      } else if (raw[i] == quote) {
        i++;
        break;
      } else {
        i++;
      }
    }
    i = _skipRawSpace(raw, i);
    final start = i;
    while (i < raw.length && _isRawIdentifierChar(raw[i])) {
      i++;
    }
    return raw.substring(start, i) == 'as';
  }

  int _skipRawSpace(String raw, int i) {
    while (i < raw.length &&
        (raw[i] == ' ' || raw[i] == '\t' || raw[i] == '\n' || raw[i] == '\r')) {
      i++;
    }
    return i;
  }

  bool _isRawIdentifierChar(String char) =>
      char == '_' || char == '\$' || RegExp(r'[A-Za-z0-9]').hasMatch(char);

  String? _pathOf(String uri, String from) {
    final parsed = Uri.tryParse(uri);
    switch (parsed?.scheme) {
      case 'package':
        return _packages.packageUriPath(parsed!);
      case 'file':
        return p.normalize(parsed!.toFilePath());
      case '':
        return p.normalize(p.join(p.dirname(from), uri));
      default:
        // `dart:` (and any other SDK scheme) is not a file this reader can
        // walk; an unresolvable supertype keeps the target on the entity path.
        return null;
    }
  }
}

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
