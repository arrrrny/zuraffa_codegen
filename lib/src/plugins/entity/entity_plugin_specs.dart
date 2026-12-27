part of 'entity_plugin.dart';

extension _EntityPluginSpecs on EntityPlugin {
  Class _archetypeClass(EntitySpec entity, String annotationUri) => Class(
    (b) => b
      ..name = '\$${entity.name}'
      ..abstract = true
      ..annotations.add(_archetypeAnnotation(entity, annotationUri))
      ..implements.addAll([
        if (entity.implementsType != null) refer('\$${entity.implementsType}'),
      ])
      ..methods.addAll(
        _getters(entity.fields, annotationUri, entity.mockSeeds),
      ),
  );

  Class _intentClass(IntentSpec intent, String annotationUri) => Class(
    (b) => b
      ..name = '\$${intent.name}'
      ..abstract = true
      ..annotations.add(
        refer('ZorphyIntent', annotationUri).call([], {
          'replaySafe': literalBool(intent.replaySafe),
          if (intent.intentName != null)
            'name': literalString(intent.intentName!, raw: true),
        }),
      )
      ..methods.addAll(_getters(intent.fields, annotationUri)),
  );

  /// The archetype annotation with only the arguments the archetype accepts.
  ///
  /// `principalKey` belongs to `@ZorphyEntity` alone; `discriminator` is shared
  /// by every archetype; `explicitSubTypes` by every archetype except
  /// `@ZorphyUnion`, which declares only `discriminator` (zorphy_annotation
  /// 3.3.1); `replaySafe` is `@ZorphyIntent`'s required decision.
  Expression _archetypeAnnotation(EntitySpec entity, String annotationUri) {
    final args = <String, Expression>{
      if (entity.archetype == ZorphyArchetype.entity &&
          entity.principalKey != null)
        'principalKey': _principalKeyExpression(entity.principalKey!),
      if (entity.archetype == ZorphyArchetype.entity &&
          entity.schemaVersion != null)
        'schemaVersion': literalNum(entity.schemaVersion!),
      if (entity.archetype == ZorphyArchetype.entity &&
          entity.migrateWireName != null)
        'migrateWireName': refer('#${entity.migrateWireName}'),
      if (entity.archetype == ZorphyArchetype.intent) ...{
        'replaySafe': literalBool(entity.replaySafe),
        if (entity.intentName != null)
          'name': literalString(entity.intentName!, raw: true),
      },
      if (entity.discriminator != null)
        'discriminator': literalString(entity.discriminator!),
      if (entity.explicitSubTypes.isNotEmpty &&
          entity.archetype != ZorphyArchetype.union)
        'explicitSubTypes': literalList([
          for (final name in entity.explicitSubTypes) refer('\$$name'),
        ]),
    };
    return refer(
      _archetypeAnnotationName(entity.archetype),
      annotationUri,
    ).call([], args);
  }

  /// The `principalKey:` argument: one symbol, or the composite list.
  ///
  /// zorphy accepts a single `Symbol` or a `List<Symbol>`, and a composite
  /// identity must stay a list or the annotation silently declares a key of
  /// one field named after the whole list (zuraffa_codegen#537).
  Expression _principalKeyExpression(List<String> components) =>
      components.length == 1
      ? refer('#${components.single}')
      : literalList([for (final component in components) refer('#$component')]);

  static String _archetypeAnnotationName(ZorphyArchetype archetype) =>
      switch (archetype) {
        ZorphyArchetype.entity => 'ZorphyEntity',
        ZorphyArchetype.value => 'ZorphyValue',
        ZorphyArchetype.union => 'ZorphyUnion',
        ZorphyArchetype.state => 'ZorphyState',
        ZorphyArchetype.intent => 'ZorphyIntent',
      };

  List<Method> _getters(
    List<PatternField> fields,
    String annotationUri, [
    Map<String, MockSeed> mockSeeds = const {},
  ]) => [
    for (final field in fields)
      Method(
        (m) => m
          ..name = field.name
          ..type = MethodType.getter
          ..returns = refer(field.type)
          ..annotations.addAll([
            if (mockSeeds[field.name] != null)
              _mockAnnotation(mockSeeds[field.name]!, annotationUri),
          ]),
      ),
  ];

  /// The `@ZorphyMock(...)` annotation for [seed] (zuraffa_codegen#616).
  ///
  /// `example` is emitted whenever the spec supplied one, even `null`: the
  /// annotation's constructor distinguishes an absent argument from an
  /// explicit `null`, and a nullable field's seed may legitimately be `null`.
  Expression _mockAnnotation(MockSeed seed, String annotationUri) =>
      refer('ZorphyMock', annotationUri).call([], {
        if (seed.preset != null) 'preset': literalString(seed.preset!),
        if (seed.hasExample) 'example': _exampleExpression(seed.example),
      });

  /// A JSON-shaped example value as a const Dart literal.
  ///
  /// The spec payload is JSON, so the surface is exactly JSON's: null, bool,
  /// num, String, List and Map. Map keys recurse the same way, which keeps a
  /// non-string key (a YAML `--spec` can carry one) typed instead of
  /// stringified.
  Expression _exampleExpression(Object? value) {
    if (value == null) return literalNull;
    // `raw: true` runs code_builder's full escaper, so an arbitrary JSON
    // example ("cost $5", "C:\\tmp") stays a literal instead of becoming Dart
    // interpolation or an escape sequence.
    if (value is String) return literalString(value, raw: true);
    if (value is bool) return literalBool(value);
    if (value is num) return literalNum(value);
    if (value is List) return literalList(value.map(_exampleExpression));
    if (value is Map) {
      return literalMap({
        for (final entry in value.entries)
          _exampleExpression(entry.key): _exampleExpression(entry.value),
      });
    }
    throw ZfaMisuseError(
      'a @ZorphyMock example must be a JSON value, got ${value.runtimeType}',
      fixHint: 'use null, a bool, a number, a string, a list or a map',
    );
  }

  /// The library carrying [root]'s reaction-intent codec.
  ///
  /// [intentPath] is the library that declares the family, so the codec
  /// imports it; [packageName] selects the package URI when the consumer is
  /// known, else a relative import keeps the output analyzable without a
  /// pubspec.
  Library _codecLibrary(
    EntitySpec root,
    String intentPath,
    String? packageName,
  ) {
    final codecPath = _codecPath(root);
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(
          Directive.import(
            EntityPlugin._importUri(intentPath, codecPath, packageName),
          ),
        )
        ..body.add(_reactionIntentCodec(root)),
    );
  }

  /// The `ZfaReactionIntentCodec` for the intent family rooted at [root].
  ///
  /// The kernel's reaction bus persists an arbitrary intent through a codec
  /// before a dead-letter replay, so the codec is the one seam a replay
  /// trusts: it must round-trip the whole family and refuse a wire map whose
  /// identity is not the one it was persisted under. It delegates to the
  /// surface zorphy generates for a `@ZorphyIntent` family: the sealed root's
  /// discriminator dispatch (`fromWire`) and each leaf's `toWire` /
  /// `intentName`.
  Class _reactionIntentCodec(EntitySpec root) {
    final rootName = root.name;
    final intentParam = Parameter(
      (p) => p
        ..name = 'intent'
        ..type = refer('Object?'),
    );
    return Class(
      (b) => b
        ..name = '${rootName}ReactionIntentCodec'
        ..modifier = ClassModifier.final$
        ..implements.add(refer('ZfaReactionIntentCodec', SpecUrls.zuraffaCore))
        ..docs.add(
          '/// The [ZfaReactionIntentCodec] for the [$rootName] intent family.\n'
          '///\n'
          '/// A reaction intent crosses the dead-letter boundary as its wire\n'
          '/// map, so this codec is the seam a replay trusts: [encode] accepts\n'
          '/// any [$rootName] leaf, and [decode] rebuilds only through the\n'
          '/// sealed root, refusing a map whose identity does not match the\n'
          '/// name it was persisted under.',
        )
        ..constructors.add(Constructor((c) => c..constant = true))
        ..methods.addAll([
          Method(
            (m) => m
              ..name = 'intentName'
              ..annotations.add(refer('override'))
              ..returns = refer('String')
              ..requiredParameters.add(intentParam)
              ..body = Code(
                'if (intent is! $rootName) {\n'
                "  throw ArgumentError.value(intent, 'intent', 'is not a $rootName');\n"
                '}\n'
                'return intent.intentName;',
              ),
          ),
          Method(
            (m) => m
              ..name = 'encode'
              ..annotations.add(refer('override'))
              ..returns = refer('Map<String, Object?>')
              ..requiredParameters.add(intentParam)
              ..body = Code(
                'if (intent is! $rootName) {\n'
                "  throw ArgumentError.value(intent, 'intent', 'is not a $rootName');\n"
                '}\n'
                'return intent.toWire();',
              ),
          ),
          Method(
            (m) => m
              ..name = 'decode'
              ..annotations.add(refer('override'))
              ..returns = refer('Object?')
              ..requiredParameters.addAll([
                Parameter(
                  (p) => p
                    ..name = 'intentName'
                    ..type = refer('String'),
                ),
                Parameter(
                  (p) => p
                    ..name = 'wire'
                    ..type = refer('Map<String, Object?>'),
                ),
              ])
              ..body = Code(
                'final decoded = $rootName.fromWire(wire).valueOrNull;\n'
                'if (decoded == null) {\n'
                "  throw ArgumentError.value(wire, 'wire', 'is not a $rootName wire map');\n"
                '}\n'
                'if (decoded.intentName != intentName) {\n'
                '  throw ArgumentError.value(\n'
                '    intentName,\n'
                "    'intentName',\n"
                "    'does not match \${decoded.intentName}',\n"
                '  );\n'
                '}\n'
                'return decoded;',
              ),
          ),
        ]),
    );
  }
}
