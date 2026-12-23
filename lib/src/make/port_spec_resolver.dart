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
  final units = _unitsOf(path);
  final declaration = _classNamed(units, target);
  if (declaration == null || !_isPort(declaration)) return null;
  final members = _membersOf(declaration);
  final typeParameters = <String>{
    for (final member in members) ...member.typeParameters,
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

/// Whether [declaration] is a capability port: abstract, and carrying at least
/// one instance member whose type names `Result`.
bool _isPort(ClassDeclaration declaration) {
  if (declaration.abstractKeyword == null) return false;
  // A generic port would need its type parameters re-declared on the fake;
  // until that shape is specified, leave it on the entity path.
  if (declaration.namePart.typeName.next?.lexeme == '<') return false;
  for (final member in declaration.body.members) {
    if (member is MethodDeclaration) {
      if (member.isStatic || _isPrivate(member.name.lexeme)) continue;
      if (_namesResult(member.returnType)) return true;
    } else if (member is FieldDeclaration) {
      if (member.isStatic) continue;
      if (_namesResult(member.fields.type)) return true;
    }
  }
  return false;
}

bool _namesResult(TypeAnnotation? type) {
  if (type == null) return false;
  return _namedTypesIn(type.toSource()).contains('Result');
}

Set<String> _namedTypesIn(String source) {
  try {
    return UseCasePatterns.namedTypesIn(source);
  } on ZfaMisuseError {
    return const <String>{};
  }
}

bool _isPrivate(String name) => name.startsWith('_');

/// Every member the fake must implement, in declaration order.
List<PortMemberSpec> _membersOf(ClassDeclaration declaration) {
  final members = <PortMemberSpec>[];
  for (final member in declaration.body.members) {
    if (member is MethodDeclaration) {
      final name = member.name.lexeme;
      if (member.isStatic || _isPrivate(name)) continue;
      if (member.isGetter) {
        members.add(
          PortMemberSpec(
            name: name,
            kind: PortMemberKind.getter,
            returnType: member.returnType?.toSource(),
          ),
        );
      } else if (member.isSetter) {
        members.add(
          PortMemberSpec(
            name: name,
            kind: PortMemberKind.setter,
            parameters: _parametersOf(member.parameters),
          ),
        );
      } else {
        members.add(
          PortMemberSpec(
            name: name,
            kind: PortMemberKind.method,
            returnType: member.returnType?.toSource() ?? 'void',
            parameters: _parametersOf(member.parameters),
            typeParameters: [
              if (member.typeParameters case final list?)
                for (final parameter in list.typeParameters)
                  parameter.name.lexeme,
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
        members.add(
          PortMemberSpec(
            name: name,
            kind: PortMemberKind.getter,
            returnType: type,
          ),
        );
        if (!member.fields.isFinal && !member.fields.isConst) {
          members.add(PortMemberSpec(name: name, kind: PortMemberKind.setter));
        }
      }
    }
  }
  return members;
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

/// The declared type of [parameter], read from the source before its name.
///
/// Slicing before the name token keeps function-typed parameters
/// (`void Function(int) callback`) whole, which `parameter.type` alone does
/// not express; the modifiers `code_builder` renders itself (`required`,
/// `covariant`, `final`, `const`, `var`) are stripped from the slice.
String? _typeOf(FormalParameter parameter) {
  final name = parameter.name;
  if (name == null) return null;
  final source = parameter.toSource();
  final end = name.offset - parameter.offset;
  if (end <= 0 || end > source.length) return null;
  var type = source.substring(0, end).trim();
  for (final modifier in const [
    'required ',
    'covariant ',
    'final ',
    'const ',
    'var ',
  ]) {
    while (type.startsWith(modifier)) {
      type = type.substring(modifier.length).trimLeft();
    }
  }
  return type.isEmpty ? null : type;
}
