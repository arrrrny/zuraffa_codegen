import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/kernel_barrels.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';

/// Emits v8 Zorphy contracts from GraphQL OBJECT and INPUT_OBJECT types.
///
/// A GraphQL `OBJECT` with an `id` field becomes an
/// `@ZorphyEntity(principalKey: #id)` abstract contract named `$<Type>`; an
/// object without one, and every
/// `INPUT_OBJECT`, becomes an `@ZorphyValue` DTO. Deprecated fields are
/// skipped. Output is 100% `package:code_builder`: the spec declares fields as
/// abstract getters and names the `<library>.zorphy.dart` part, so zorphy's
/// own builder generates the concrete classes, the boundary wire codec
/// (`fromWire` / `toWire`) and identity from these annotations.
class GraphqlEntityEmitter {
  GraphqlEntityEmitter({required this.typeMapper, this.coreVersion});

  /// Maps GraphQL types to the Dart type strings the fields declare.
  final TypeMapper typeMapper;

  /// The consumer's pinned `zuraffa_core` version, when known.
  final String? coreVersion;

  /// Emits the `@ZorphyEntity` / `@ZorphyValue` contract for an object type.
  ///
  /// [partName] is the generated part's file name (`<type>.zorphy.dart`);
  /// [imports] are the sibling generated libraries this contract references,
  /// keyed by URI. A referenced type that is not imported is a compile error
  /// in the generated package, so the orchestrator passes the whole closure.
  Library emitObject(
    GraphQLType type, {
    required String partName,
    Map<String, String> imports = const {},
  }) {
    final fields = switch (type) {
      GraphQLObjectType() => type.fields,
      GraphQLInterfaceType() => type.fields,
      _ => throw ArgumentError.value(
        type,
        'type',
        'only an object or interface type has fields',
      ),
    };
    // Deprecated fields are omitted from the members, so they must not drive
    // the annotation either: a deprecated `id` would otherwise be referenced
    // as principalKey while its getter is not emitted (the omitted-getter
    // compile error). Filter once and use the active fields for both.
    final activeFields = fields.where((field) => !field.isDeprecated).toList();
    final hasId = activeFields.any((field) => field.name == 'id');
    // `ZorphyField` (the per-member wireName annotation) is the one surface the
    // core umbrella hides from dev.72 (kernelZorphyAnnotationHidesField), so it
    // is the only reason this library needs the direct zorphy_annotation import.
    // When no active field renames its wire key, no ZorphyField is emitted and
    // ZorphyEntity/ZorphyValue are umbrella-re-exported, so the umbrella barrel
    // suffices and the direct import would be redundant (unnecessary_import
    // under --fatal-infos). Pick the URI from what is actually emitted.
    final usesZorphyField = activeFields.any(
      (field) => TypeMapper.wireName(field.name) != null,
    );
    final annotationUri = usesZorphyField
        ? zorphyRootAnnotationUri(coreVersion)
        : zorphyAnnotationSurfaceUri(coreVersion);
    return _library(
      typeName: type.name,
      partName: partName,
      imports: imports,
      annotationUri: annotationUri,
      annotation: hasId
          ? refer(
              'ZorphyEntity',
              annotationUri,
            ).call([], {'principalKey': refer('#id')})
          : refer('ZorphyValue', annotationUri).call([]),
      members: [
        for (final field in activeFields)
          _Member(
            name: TypeMapper.fieldName(field.name),
            wireName: TypeMapper.wireName(field.name),
            dartType: _dartType(field.type),
          ),
      ],
    );
  }

  /// Emits the `@ZorphyValue` DTO for an input object type.
  Library emitInput(
    GraphQLInputObjectType type, {
    required String partName,
    Map<String, String> imports = const {},
  }) => _library(
    typeName: type.name,
    partName: partName,
    imports: imports,
    annotationUri: zorphyRootAnnotationUri(coreVersion),
    annotation: refer(
      'ZorphyValue',
      zorphyRootAnnotationUri(coreVersion),
    ).call([]),
    members: [
      for (final field in type.inputFields)
        _Member(
          name: TypeMapper.fieldName(field.name),
          wireName: TypeMapper.wireName(field.name),
          dartType: _dartType(field.type),
        ),
    ],
  );

  Library _library({
    required String typeName,
    required String partName,
    required Map<String, String> imports,
    required String annotationUri,
    required Expression annotation,
    required List<_Member> members,
  }) {
    final className = '\$${TypeMapper.className(typeName)}';
    return Library(
      (b) => b
        ..directives.add(Directive.import(annotationUri))
        ..directives.addAll([
          for (final uri in typeMapper.packageImportsFor(
            members.map((member) => member.dartType),
          ))
            Directive.import(uri),
        ])
        ..directives.addAll([
          for (final uri in imports.values.toSet()) Directive.import(uri),
        ])
        ..directives.add(Directive.part(partName))
        ..body.add(
          Class(
            (c) => c
              ..name = className
              ..abstract = true
              ..annotations.add(annotation)
              ..methods.addAll([
                for (final member in members)
                  Method(
                    (m) => m
                      ..name = member.name
                      ..type = MethodType.getter
                      ..returns = refer(member.dartType)
                      ..annotations.addAll([
                        if (member.wireName case final String wireName)
                          refer(
                            'ZorphyField',
                            annotationUri,
                          ).call([], {'wireName': literalString(wireName)}),
                      ]),
                  ),
              ]),
          ),
        ),
    );
  }

  /// The Dart type of a GraphQL type position: scalars through [typeMapper],
  /// named composites upgraded to their generated Zorphy sigils.
  String _dartType(GraphQLType type) {
    if (type is GraphQLNonNullType) return _nonNull(type.ofType);
    if (type is GraphQLListType) return 'List<${_dartType(type.ofType)}>?';
    return '${_named(type)}?';
  }

  String _nonNull(GraphQLType type) {
    if (type is GraphQLNonNullType) return _nonNull(type.ofType);
    if (type is GraphQLListType) return 'List<${_dartType(type.ofType)}>';
    return _named(type);
  }

  String _named(GraphQLType type) {
    // Honor typeOverrides for named types (composites included) instead of
    // emitting the generated spec type when the consumer mapped it to their
    // own Dart type.
    final override = typeMapper.typeOverrides[type.name];
    if (override != null) return override;
    return switch (type) {
      GraphQLObjectType() ||
      GraphQLInputObjectType() ||
      GraphQLInterfaceType() => '\$${TypeMapper.className(type.name)}',
      // A union field is the zorphy sealed root (`<Union>`), not the wire
      // interface: the mock then seeds it from `<Union>MockData` and zorro
      // routes its decode through the union's interface wire codec (`__typename`),
      // so the sealed type keeps #1154's `__typename` decoding
      // (zuraffa_codegen#1328, arrrrny/zorphy#1241). Emitting `<Union>GraphqlWire`
      // instead loses assignability and mock seeding (zuraffa_vendure#54).
      GraphQLUnionType() => TypeMapper.className(type.name),
      GraphQLEnumType() => TypeMapper.className(type.name),
      _ => typeMapper.mapType(GraphQLNonNullType(ofType: type)),
    };
  }
}

/// One emitted contract member: its Dart name, Dart type and, when the Dart
/// name was rewritten, the GraphQL wire name it must keep.
class _Member {
  const _Member({required this.name, required this.dartType, this.wireName});

  final String name;
  final String dartType;
  final String? wireName;
}
