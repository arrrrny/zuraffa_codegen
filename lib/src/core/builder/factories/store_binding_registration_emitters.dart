part of 'store_binding_factory.dart';

extension StoreBindingRegistrationEmitters on StoreBindingFactory {
  /// The `register<Entity>` DI unit that binds the descriptor and keeps the
  /// generated [mechanism] adapter on the container.
  ///
  /// The durable mechanisms hydrate the persisted rows with the adapter's own
  /// `load()` and fold a failed hydration through `Result`: a registration that
  /// silently serves an empty store is the failure this artifact exists to
  /// prevent, and a throw would be the one failure channel the epic forbids.
  ///
  /// An adapter a previous registration (or `run(storeAdapters:)`) already
  /// hydrated is REUSED, never rebuilt: two adapters over one set of rows is
  /// the defect zuraffa_codegen#393 closes.
  ///
  /// [sync] threads the outbox axis through the registration: the unit takes an
  /// optional `ZfaSyncOutbox<Entity, keyType>` (the principal-key type, never
  /// `Object`) and registers it on the container. When none is supplied the
  /// outbox is built from the container's outbox storage and the generated
  /// `<Entity>OutboxCodec`, so an app that wires itself through the
  /// registration never hand-writes the codec glue.
  Method registration(
    String entityType,
    StorePersistence mechanism, {
    bool sync = false,
    EntityKey key = const EntityKey.scalar(),
  }) {
    final arguments = mechanism.requiresRows
        ? 'container.requireStore(), $entityType.descriptor, rows: rows'
        : 'container.requireStore(), $entityType.descriptor';
    final adapterLines = <String>[
      'final adapter = ${mechanism.adapterClassName}<$entityType>(',
      '  $arguments',
      ');',
      if (mechanism.requiresRows) ...[
        'final hydrated = await adapter.load();',
        'final failure = hydrated.errorOrNull;',
        'if (failure != null) {',
        '  return Result<void, AppFailure>.err(failure);',
        '}',
      ],
      'container.registerStoreAdapter(adapter);',
    ];
    final lines = <String>[
      'container.registry.register($entityType.descriptor);',
      'if (container.storeAdapter<$entityType>($entityType.descriptor) == '
          'null) {',
      for (final line in adapterLines) '  $line',
      '}',
      if (sync) ...[
        'final syncOutbox = outbox ??',
        '    ZfaSyncOutbox<$entityType, ${key.type}>(',
        '      storage: container.outboxStorage,',
        '      codec: const ${entityType}OutboxCodec(),',
        '    );',
        'container.registerSyncOutbox($entityType.descriptor, syncOutbox);',
      ],
      if (mechanism.requiresRows) 'return Result<void, AppFailure>.ok(null);',
    ];
    // A list joined with newlines, not a StringBuffer: AGENTS rule 2 bans
    // StringBuffer anywhere under lib/ (code_builder is the only emitter), and
    // the join reproduces exactly the bytes the buffer accumulated.
    final docs = <String>[
      '/// Registers `$entityType` with [container]: the descriptor is bound and\n'
          '/// its `${mechanism.adapterClassName}<$entityType>` adapter is resolved\n'
          '/// once and kept on the container.\n'
          '///\n'
          '/// An adapter a previous registration (or `run(storeAdapters:)`)\n'
          '/// already hydrated is reused, never rebuilt.',
      if (mechanism.requiresRows)
        '///\n'
            '/// A failed hydration is returned as an `Err`, never thrown.',
      if (sync)
        '///\n'
            '/// The optional `outbox` enables the sync axis: it is registered on\n'
            '/// the container, and built from the generated\n'
            '/// `${entityType}OutboxCodec` when the caller supplies none.',
    ].join('\n');
    return Method(
      (b) => b
        ..name = 'register$entityType'
        ..returns = refer(
          mechanism.requiresRows ? 'Future<Result<void, AppFailure>>' : 'void',
        )
        ..modifier = mechanism.requiresRows ? MethodModifier.async : null
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'container'
              ..type = refer('ZfaContainer'),
          ),
        )
        ..optionalParameters.addAll([
          if (mechanism.requiresRows)
            Parameter(
              (p) => p
                ..name = 'rows'
                ..named = true
                ..required = true
                ..type = refer('PersistentStoreRows'),
            ),
          if (sync)
            Parameter(
              (p) => p
                ..name = 'outbox'
                ..named = true
                ..type = refer('ZfaSyncOutbox<$entityType, ${key.type}>?'),
            ),
        ])
        ..docs.add(docs.toString())
        ..body = Code(lines.join('\n')),
    );
  }

  /// The `<Entity>OutboxCodec` the sync axis binds an outbox with.
  ///
  /// It is a const-constructible tear-off bag: the key codec is the
  /// descriptor's own canonical principal-key codec and the patch codec is the
  /// generated `<Entity>Patch.fromWire` / `ZorphyPatch.toWire` pair, so neither
  /// half is hand-written wire logic.
  Class outboxCodec(String entityType, EntityKey key) {
    final patchType = '${entityType}Patch';
    final codecType = 'ZfaOutboxCodec<$entityType, ${key.type}>';
    // The outbox codec is generic over the typed key. For a composite key the
    // descriptor answers the components Map, which core's `zfaEncodePrincipalKey`
    // refuses (a record carries no components map it can read without
    // reflection) — so encodeKey rebuilds the map from the record and lets the
    // descriptor shape the wire. The scalar key keeps delegating to the shared
    // codec, whose wire is identical.
    final encodeKeyBody = key.composite
        ? Code(
            'return zfaEncodePrincipalKey(\n'
            '  $entityType.descriptor,\n'
            '  <String, Object?>{\n'
            '${key.components.map((c) => "    '$c': key.$c,").join('\n')}\n'
            '  },\n'
            ');',
          )
        : const Code('return _codec.encodeKey(key);');
    return Class(
      (b) => b
        ..name = '${entityType}OutboxCodec'
        ..modifier = ClassModifier.final$
        ..implements.add(refer(codecType))
        ..docs.add(
          '/// The outbox codec for `$entityType`: the descriptor\'s canonical\n'
          '/// principal-key codec and the generated `$patchType` wire codec,\n'
          '/// bound once so an outbox carries no hand-written key or patch\n'
          '/// logic.',
        )
        ..constructors.add(
          Constructor(
            (c) => c
              ..constant = true
              ..docs.add(
                '/// Creates the codec. It holds no state: every member is a\n'
                '/// generated tear-off.',
              ),
          ),
        )
        ..fields.add(
          Field(
            (f) => f
              ..name = '_codec'
              ..modifier = FieldModifier.final$
              ..static = true
              ..type = refer(codecType)
              ..assignment = Code(
                'zfaDescriptorOutboxCodec<$entityType, ${key.type}>(\n'
                '  $entityType.descriptor,\n'
                '  patchFromWire: $patchType.fromWire,\n'
                ')',
              ),
          ),
        )
        ..methods.addAll([
          Method(
            (m) => m
              ..name = 'encodeKey'
              ..annotations.add(refer('override'))
              ..returns = refer('Map<String, Object?>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'key'
                    ..type = refer(key.type),
                ),
              )
              ..body = encodeKeyBody,
          ),
          Method(
            (m) => m
              ..name = 'encodePatch'
              ..annotations.add(refer('override'))
              ..returns = refer('Map<String, Object?>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'patch'
                    ..type = refer('ZorphyPatch<$entityType>'),
                ),
              )
              ..body = const Code('return _codec.encodePatch(patch);'),
          ),
          Method(
            (m) => m
              ..name = 'decodeKey'
              ..annotations.add(refer('override'))
              ..returns = refer('ZorphyBoundaryResult<${key.type}>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'wire'
                    ..type = refer('Map<String, Object?>'),
                ),
              )
              ..body = const Code('return _codec.decodeKey(wire);'),
          ),
          Method(
            (m) => m
              ..name = 'decodePatch'
              ..annotations.add(refer('override'))
              ..returns = refer(
                'ZorphyBoundaryResult<ZorphyPatch<$entityType>>',
              )
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'wire'
                    ..type = refer('Map<String, Object?>'),
                ),
              )
              ..body = const Code('return _codec.decodePatch(wire);'),
          ),
        ]),
    );
  }
}
