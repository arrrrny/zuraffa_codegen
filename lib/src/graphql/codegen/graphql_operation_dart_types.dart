part of 'graphql_operation_emitter.dart';

extension _GraphqlOperationDartTypes on GraphqlOperationEmitter {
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
    // Honor typeOverrides for named types (input objects, enums included)
    // instead of emitting the generated spec type.
    final override = typeMapper.typeOverrides[type.name];
    if (override != null) return override;
    return switch (type) {
      GraphQLInputObjectType() => '\$${TypeMapper.className(type.name)}',
      GraphQLEnumType() => TypeMapper.className(type.name),
      _ => typeMapper.mapType(GraphQLNonNullType(ofType: type)),
    };
  }

  /// Applies [type]'s wrapper chain around the [named] Dart type.
  String _wrap(GraphQLType type, String named) {
    if (type is GraphQLNonNullType) return _wrapNonNull(type.ofType, named);
    if (type is GraphQLListType) return 'List<${_wrap(type.ofType, named)}>?';
    return '$named?';
  }

  String _wrapNonNull(GraphQLType type, String named) {
    if (type is GraphQLNonNullType) return _wrapNonNull(type.ofType, named);
    if (type is GraphQLListType) return 'List<${_wrap(type.ofType, named)}>';
    return named;
  }

  Class _valueClass(
    String name,
    List<_Getter> getters,
    Set<String> memberTypes,
  ) {
    memberTypes.addAll(getters.map((getter) => getter.dartType));
    return Class(
      (c) => c
        ..name = name
        ..abstract = true
        ..annotations.add(
          refer(
            'ZorphyValue',
            zorphyAnnotationSurfaceUri(coreVersion),
          ).call([]),
        )
        ..methods.addAll([
          for (final getter in getters)
            Method(
              (m) => m
                ..name = getter.name
                ..type = MethodType.getter
                ..returns = refer(getter.dartType)
                ..annotations.addAll([
                  if (getter.wireName case final String wireName)
                    refer(
                      'ZorphyField',
                      zorphyAnnotationSurfaceUri(coreVersion),
                    ).call([], {'wireName': literalString(wireName)}),
                ]),
            ),
        ]),
    );
  }
}
