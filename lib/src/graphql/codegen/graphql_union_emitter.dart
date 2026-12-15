import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/spec_library.dart';
import '../mapping/dart_type_namer.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';

/// Emits v8 Zorphy sealed hierarchies from GraphQL UNION and INTERFACE types.
///
/// A GraphQL `UNION` becomes an `@ZorphyUnion` abstract root named
/// `$$<Union>` with one `@ZorphyValue` wrapper variant per member, wired
/// together with redirecting factories (`factory $$Result.member($Member m)
/// = $Result$Member;`). The root also carries [fromGraphqlWire], which
/// dispatches on GraphQL's `__typename` and decodes the member through its
/// generated `fromWire` boundary codec, folding each outcome into a
/// `ZorphyBoundaryResult<$$Union>`.
///
/// A GraphQL `INTERFACE` is the same hierarchy (its implementers are the
/// variants), because an interface position on the wire is exactly a
/// polymorphic decode. Output is 100% `package:code_builder`.
class GraphqlUnionEmitter {
  GraphqlUnionEmitter({required this.typeMapper});

  /// Maps member types to the Dart type strings the wrappers declare.
  final TypeMapper typeMapper;

  /// Emits the `@ZorphyUnion` hierarchy for a union type.
  Library emit(
    GraphQLUnionType union, {
    required String partName,
    Map<String, String> imports = const {},
  }) => _emit(
    rootName: union.name,
    memberNames: union.possibleTypes,
    partName: partName,
    imports: imports,
  );

  /// Emits the `@ZorphyUnion` hierarchy for an interface type.
  Library emitInterface(
    GraphQLInterfaceType type, {
    required String partName,
    Map<String, String> imports = const {},
  }) => _emit(
    rootName: type.name,
    memberNames: type.possibleTypes,
    partName: partName,
    imports: imports,
  );

  Library _emit({
    required String rootName,
    required List<String> memberNames,
    required String partName,
    required Map<String, String> imports,
  }) {
    final root = '\$\$${TypeMapper.className(rootName)}';
    final classes = <Class>[
      Class(
        (c) => c
          ..name = root
          ..abstract = true
          ..annotations.add(
            refer('ZorphyUnion', SpecUrls.zorphyAnnotation).call([]),
          )
          ..methods.add(_fromGraphqlWire(root, memberNames))
          ..constructors.add(Constructor((ctor) => ctor.constant = true))
          ..constructors.addAll([
            for (final member in memberNames) _redirectingFactory(root, member),
          ]),
      ),
      for (final member in memberNames) _variantClass(root, member),
    ];
    return Library(
      (b) => b
        ..directives.add(Directive.part(partName))
        ..directives.add(Directive.import(SpecUrls.zorphyAnnotation))
        ..directives.addAll([
          for (final uri in imports.values.toSet()) Directive.import(uri),
        ])
        ..body.addAll(classes),
    );
  }

  /// `static ZorphyBoundaryResult<$$X> fromGraphqlWire(Map<String, Object?> wire)`
  ///
  /// The body switches on `__typename`: a known member decodes through its
  /// `fromWire` and folds into the root's variant factory; a missing or
  /// unknown typename is a [BoundaryErr] naming the offending pointer.
  static Method _fromGraphqlWire(String root, List<String> memberNames) {
    final lines = <String>[
      "final typename = wire['__typename'];",
      'switch (typename) {',
      for (final member in memberNames) ...[
        "  case '$member':",
        '    return \$$member.fromWire(wire).fold(',
        '      (value) => BoundaryOk<$root>($root.${DartTypeNamer.fieldName(member)}(value)),',
        '      (error) => BoundaryErr<$root>(',
        '        targetType: \'$root\',',
        '        violations: error.violations,',
        '      ),',
        '    );',
      ],
      '  default:',
      '    return BoundaryErr<$root>(',
      "      targetType: '$root',",
      '      violations: <FieldViolation>[',
      '        FieldViolation(',
      "          path: '/__typename',",
      "          expected: 'a known member of $root',",
      "          actual: typename == null ? 'null' : '\$typename',",
      '        ),',
      '      ],',
      '    );',
      '}',
    ];
    return Method(
      (m) => m
        ..name = 'fromGraphqlWire'
        ..static = true
        ..returns = refer('ZorphyBoundaryResult<$root>')
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'wire'
              ..type = refer('Map<String, Object?>'),
          ),
        )
        ..body = Code(lines.join('\n')),
    );
  }

  /// `factory $$X.member($Member member) = $X$Member;`
  static Constructor _redirectingFactory(String root, String member) {
    final fieldName = DartTypeNamer.fieldName(member);
    // Variant naming: `$<Union>$<Member>` — one generated-symbol `$` under
    // the union's `$$<Union>` root.
    final variantName =
        '${root.substring(1)}\$${DartTypeNamer.className(member)}';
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
  static Class _variantClass(String root, String member) {
    final className =
        '${root.substring(1)}\$${DartTypeNamer.className(member)}';
    final fieldName = DartTypeNamer.fieldName(member);
    return Class(
      (c) => c
        ..name = className
        ..abstract = true
        ..annotations.add(
          refer('ZorphyValue', SpecUrls.zorphyAnnotation).call([]),
        )
        ..implements.add(refer(root))
        ..methods.add(
          Method(
            (m) => m
              ..name = fieldName
              ..type = MethodType.getter
              ..returns = refer('\$$member'),
          ),
        ),
    );
  }
}
