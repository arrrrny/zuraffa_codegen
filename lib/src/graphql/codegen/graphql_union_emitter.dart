import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/spec_library.dart';
import '../mapping/dart_type_namer.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';

/// Emits v8 Zorphy sealed hierarchies from GraphQL UNION types.
///
/// A GraphQL `UNION` becomes an `@ZorphyUnion` abstract root named
/// `$$<Union>` with one `@ZorphyValue` wrapper variant per member, wired
/// together with redirecting factories (`factory $$Result.member($Member m)
/// = $Result$Member;`) and a `fromJson` factory that dispatches on
/// `__typename`. Output is 100% `package:code_builder`.
class GraphqlUnionEmitter {
  GraphqlUnionEmitter({required this.typeMapper});

  /// Maps member types to the Dart type strings the wrappers declare.
  final TypeMapper typeMapper;

  /// Emits the `@ZorphyUnion` hierarchy for a union type.
  Library emit(GraphQLUnionType union) {
    final rootName = '\$\$${TypeMapper.className(union.name)}';
    final classes = <Class>[
      Class(
        (c) => c
          ..name = rootName
          ..abstract = true
          ..annotations.add(
            refer('ZorphyUnion', SpecUrls.zorphyAnnotation).call([]),
          )
          ..constructors.addAll([
            Constructor((ctor) => ctor.constant = true),
            _fromJsonConstructor(rootName, union),
            for (final member in union.possibleTypes)
              _redirectingFactory(rootName, member),
          ]),
      ),
      for (final member in union.possibleTypes) _variantClass(rootName, member),
    ];
    return Library((b) => b.body.addAll(classes));
  }

  /// `factory $$X.fromJson(Map<String, dynamic> json) { … }` dispatching on
  /// `__typename`.
  static Constructor _fromJsonConstructor(
    String rootName,
    GraphQLUnionType union,
  ) => Constructor(
    (ctor) => ctor
      ..name = 'fromJson'
      ..factory = true
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'json'
            ..type = refer('Map<String, dynamic>'),
        ),
      )
      ..body = Block(
        (b) => b.statements.addAll([
          Code("final typename = json['__typename'] as String?;"),
          Code('if (typename == null) {'),
          Code(r"  throw ArgumentError('Missing __typename in union JSON');"),
          Code('}'),
          Code('switch (typename) {'),
          for (final member in union.possibleTypes) ...[
            Code("  case '$member':"),
            Code(
              '    return $rootName.${DartTypeNamer.fieldName(member)}'
              '(\$$member.fromJson(json));',
            ),
          ],
          Code('  default:'),
          Code(r"    throw ArgumentError('Unknown __typename: $typename');"),
          Code('}'),
        ]),
      ),
  );

  /// `factory $$X.member($Member member) = $X$Member;`
  static Constructor _redirectingFactory(String rootName, String member) {
    final fieldName = DartTypeNamer.fieldName(member);
    // Variant naming: `$<Union>$<Member>` — one generated-symbol `$` under
    // the union's `$$<Union>` root.
    final variantName =
        '${rootName.substring(1)}\$${DartTypeNamer.className(member)}';
    return Constructor(
      (ctor) => ctor
        ..name = fieldName
        ..factory = true
        ..redirect = refer(variantName)
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = fieldName
              ..type = refer('\$$member'),
          ),
        ),
    );
  }

  /// The `@ZorphyValue` wrapper variant carrying the member entity.
  static Class _variantClass(String rootName, String member) {
    final className =
        '${rootName.substring(1)}\$${DartTypeNamer.className(member)}';
    final fieldName = DartTypeNamer.fieldName(member);
    final memberType = refer('\$$member');
    return Class(
      (c) => c
        ..name = className
        ..abstract = true
        ..annotations.add(
          refer('ZorphyValue', SpecUrls.zorphyAnnotation).call([]),
        )
        ..implements.add(refer(rootName))
        ..constructors.add(
          Constructor(
            (ctor) => ctor
              ..constant = true
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = fieldName
                    ..toThis = true,
                ),
              ),
          ),
        )
        ..fields.add(
          Field(
            (f) => f
              ..name = fieldName
              ..modifier = FieldModifier.final$
              ..type = memberType,
          ),
        ),
    );
  }
}
