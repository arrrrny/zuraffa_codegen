import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/spec_library.dart';
import '../mapping/dart_type_namer.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';

/// Emits v8 Zorphy sealed hierarchies from GraphQL UNION types.
///
/// A GraphQL `UNION` becomes an `@ZorphyUnion` abstract root named
/// `$<Union>` with one `@ZorphyValue` wrapper variant per member
/// (`$<Union>$<Member>` carrying the member entity), so zorphy generates the
/// concrete sealed hierarchy. Beside the archetypes the library carries the
/// GraphQL decoder `decode<Union>FromGraphqlWire`, which dispatches on
/// GraphQL's `__typename` and decodes the member through its generated
/// `fromWire` boundary codec, folding each outcome into a
/// `ZorphyBoundaryResult<<Union>>`.
///
/// The decoder is a plain function rather than a static on the root: a static
/// body inside the spec is rewritten inconsistently by zorphy (the variant
/// reference keeps a `$` the generated class does not have), and a
/// redirecting factory to a variant spec does not analyze clean. Keeping the
/// spec minimal is what makes the emitted library `--fatal-infos` clean.
///
/// Output is 100% `package:code_builder`.
class GraphqlUnionEmitter {
  GraphqlUnionEmitter({required this.typeMapper});

  /// Maps member types to the Dart type strings the wrappers declare.
  final TypeMapper typeMapper;

  /// Emits the `@ZorphyUnion` hierarchy and its GraphQL decoder for [union].
  Library emit(
    GraphQLUnionType union, {
    required String partName,
    Map<String, String> imports = const {},
  }) {
    final root = '\$${TypeMapper.className(union.name)}';
    final rootName = TypeMapper.className(union.name);
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zorphyAnnotation))
        ..directives.addAll([
          for (final uri in imports.values.toSet()) Directive.import(uri),
        ])
        ..directives.add(Directive.part(partName))
        ..body.addAll([
          Class(
            (c) => c
              ..name = root
              ..abstract = true
              ..annotations.add(
                refer('ZorphyUnion', SpecUrls.zorphyAnnotation).call([]),
              ),
          ),
          for (final member in union.possibleTypes) _variantClass(root, member),
          _decoder(rootName, union.possibleTypes),
        ]),
    );
  }

  /// `decode<X>FromGraphqlWire(Map<String, Object?> wire)`
  ///
  /// The body switches on `__typename`: a known member decodes through its
  /// `fromWire` and folds into the generated variant; a missing or unknown
  /// typename is a `BoundaryErr` naming the offending pointer.
  static Method _decoder(String rootName, List<String> memberNames) {
    final concreteRoot = rootName;
    final lines = <String>[
      "final typename = wire['__typename'];",
      'switch (typename) {',
      for (final member in memberNames) ...[
        "  case '$member':",
        '    return ${TypeMapper.className(member)}.fromWire(wire).fold(',
        '      (value) => BoundaryOk<$concreteRoot>('
            '$concreteRoot${TypeMapper.className(member)}.fromTrusted('
            '${DartTypeNamer.fieldName(member)}: value)),',
        '      (error) => BoundaryErr<$concreteRoot>(',
        "        targetType: '$concreteRoot',",
        '        violations: error.violations,',
        '      ),',
        '    );',
      ],
      '  default:',
      '    return BoundaryErr<$concreteRoot>(',
      "      targetType: '$concreteRoot',",
      '      violations: <FieldViolation>[',
      '        FieldViolation(',
      "          path: '/__typename',",
      "          expected: 'a known member of $concreteRoot',",
      "          actual: typename == null ? 'null' : '\$typename',",
      '        ),',
      '      ],',
      '    );',
      '}',
    ];
    return Method(
      (m) => m
        ..name = 'decode${rootName}FromGraphqlWire'
        ..returns = refer('ZorphyBoundaryResult<$concreteRoot>')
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

  /// The `@ZorphyValue` wrapper variant carrying the member entity.
  static Class _variantClass(String root, String member) {
    final className = '$root\$${DartTypeNamer.className(member)}';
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
              ..name = DartTypeNamer.fieldName(member)
              ..type = MethodType.getter
              ..returns = refer('\$$member'),
          ),
        ),
    );
  }
}
