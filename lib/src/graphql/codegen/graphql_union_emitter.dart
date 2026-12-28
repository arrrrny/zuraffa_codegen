import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/kernel_barrels.dart';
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
/// The root implements `<Union>GraphqlWire`, whose static `fromWire` is that
/// decoder. A field typed as the union in another Zorphy contract (an entity
/// carrying `price: SearchResultPrice`) then decodes through the interface:
/// zorphy routes any field type declaring a static `fromWire` returning a
/// `ZorphyBoundaryResult` through that codec (arrrrny/zorphy#1035), so the
/// GraphQL wire form (`__typename`) is what the entity codec accepts, never
/// the native Zorphy `kind` discriminator. The interface also declares
/// `toWire`, the encode half the entity codec calls on the field.
///
/// The decoder is a plain function rather than a static on the root: a static
/// body inside the spec is rewritten inconsistently by zorphy (the variant
/// reference keeps a `$` the generated class does not have), and a
/// redirecting factory to a variant spec does not analyze clean. Keeping the
/// spec minimal is what makes the emitted library `--fatal-infos` clean.
///
/// Output is 100% `package:code_builder`.
class GraphqlUnionEmitter {
  GraphqlUnionEmitter({required this.typeMapper, String? coreVersion})
    : annotationUri = zorphyAnnotationSurfaceUri(coreVersion);

  /// Maps member types to the Dart type strings the wrappers declare.
  final TypeMapper typeMapper;

  /// The URI the zophyy annotation surface is imported from: the kernel
  /// umbrella from dev.68 on, else `zorphy_annotation` (zuraffa#2621).
  final String annotationUri;

  /// Emits the `@ZorphyUnion` hierarchy and its GraphQL decoder for [union].
  Library emit(
    GraphQLUnionType union, {
    required String partName,
    Map<String, String> imports = const {},
  }) {
    final root = '\$${TypeMapper.className(union.name)}';
    final rootName = TypeMapper.className(union.name);
    final directiveUris = <String>{annotationUri, ...imports.values};
    return Library(
      (b) => b
        ..directives.addAll([
          for (final uri in directiveUris) Directive.import(uri),
        ])
        ..directives.add(Directive.part(partName))
        ..body.addAll([
          Class(
            (c) => c
              ..name = root
              ..abstract = true
              ..implements.add(refer(_wireType(rootName)))
              ..annotations.add(refer('ZorphyUnion', annotationUri).call([])),
          ),
          _wireCodec(rootName),
          for (final member in union.possibleTypes)
            _variantClass(root, member, annotationUri),
          _decoder(rootName, union.possibleTypes),
        ]),
    );
  }

  /// The GraphQL wire codec contract of [rootName]: the type a union-typed
  /// field declares, so the entity codec decodes the field through
  /// [fromWire] (the `__typename` decoder) instead of the native Zorphy
  /// discriminator.
  static String _wireType(String rootName) => '${rootName}GraphqlWire';

  /// `abstract interface class <X>GraphqlWire`
  ///
  /// The generated sealed root implements it, so a decoded value is a real
  /// Zorphy variant; the static `fromWire` is the GraphQL adapter and
  /// `toWire` is the encode half the field codec calls.
  static Class _wireCodec(String rootName) {
    final wireType = _wireType(rootName);
    return Class(
      (c) => c
        ..name = wireType
        ..abstract = true
        ..modifier = ClassModifier.interface
        ..methods.addAll([
          Method(
            (m) => m
              ..static = true
              ..name = 'fromWire'
              ..returns = refer('ZorphyBoundaryResult<$wireType>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'wire'
                    ..type = refer('Map<String, Object?>'),
                ),
              )
              ..optionalParameters.addAll([
                Parameter(
                  (p) => p
                    ..name = 'mode'
                    ..named = true
                    ..type = refer('ZorphyWireMode')
                    ..defaultTo = const Code('ZorphyWireMode.tolerant'),
                ),
                Parameter(
                  (p) => p
                    ..name = 'depth'
                    ..named = true
                    ..type = refer('int')
                    ..defaultTo = const Code('0'),
                ),
                Parameter(
                  (p) => p
                    ..name = 'maxDepth'
                    ..named = true
                    ..type = refer('int')
                    ..defaultTo = const Code('64'),
                ),
              ])
              ..lambda = true
              ..body = Code(
                'decode${rootName}FromGraphqlWire('
                'wire, mode: mode, depth: depth, maxDepth: maxDepth)',
              ),
          ),
          Method(
            (m) => m
              ..name = 'toWire'
              ..returns = refer('Map<String, Object?>')
              ..optionalParameters.addAll([
                Parameter(
                  (p) => p
                    ..name = 'depth'
                    ..named = true
                    ..type = refer('int')
                    ..defaultTo = const Code('0'),
                ),
                Parameter(
                  (p) => p
                    ..name = 'maxDepth'
                    ..named = true
                    ..type = refer('int')
                    ..defaultTo = const Code('64'),
                ),
              ]),
          ),
        ]),
    );
  }

  /// `decode<X>FromGraphqlWire(Map<String, Object?> wire, {mode, depth, maxDepth})`
  ///
  /// The body switches on `__typename`: a known member decodes through its
  /// `fromWire` and folds into the generated variant; a missing or unknown
  /// typename is a `BoundaryErr` naming the offending pointer.
  ///
  /// A wire without `__typename` is the native Zorphy shape the union's own
  /// `toWire` emits (`kind` plus the variant payload), so it falls back to the
  /// generated root's native decoder: `fromWire(toWire())` round-trips.
  ///
  /// `mode`, `depth` and `maxDepth` are forwarded into the member decode so
  /// strict mode and the recursion guard reach past the union boundary;
  /// `__typename` is stripped first because the member never declares it and
  /// strict mode would report it as an unknown field.
  static Method _decoder(String rootName, List<String> memberNames) {
    final concreteRoot = rootName;
    final lines = <String>[
      "final typename = wire['__typename'];",
      'if (typename == null) {',
      '  return $concreteRoot.fromWire('
          'wire, mode: mode, depth: depth, maxDepth: maxDepth);',
      '}',
      "final memberWire = Map<String, Object?>.of(wire)..remove('__typename');",
      'switch (typename) {',
      for (final member in memberNames) ...[
        "  case '$member':",
        '    return ${TypeMapper.className(member)}.fromWire('
            'memberWire, mode: mode, depth: depth + 1, maxDepth: maxDepth).fold(',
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
      // `typename` is non-null here: a null one took the native fallback
      // above, so a null-aware message would be dead code (--fatal-infos).
      "          actual: '\$typename',",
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
        ..optionalParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'mode'
              ..named = true
              ..type = refer('ZorphyWireMode')
              ..defaultTo = const Code('ZorphyWireMode.tolerant'),
          ),
          Parameter(
            (p) => p
              ..name = 'depth'
              ..named = true
              ..type = refer('int')
              ..defaultTo = const Code('0'),
          ),
          Parameter(
            (p) => p
              ..name = 'maxDepth'
              ..named = true
              ..type = refer('int')
              ..defaultTo = const Code('64'),
          ),
        ])
        ..body = Code(lines.join('\n')),
    );
  }

  /// The `@ZorphyValue` wrapper variant carrying the member entity.
  static Class _variantClass(String root, String member, String annotationUri) {
    final className = '$root\$${DartTypeNamer.className(member)}';
    return Class(
      (c) => c
        ..name = className
        ..abstract = true
        ..annotations.add(refer('ZorphyValue', annotationUri).call([]))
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
