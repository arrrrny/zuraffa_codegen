part of 'di_bootstrap_factory.dart';

extension _DiBootstrapContainerEmitters on DiBootstrapFactory {
  /// The typed locator: a registry, a lazily-built store, the durable outbox
  /// storage handle, the reaction bus, the per-entity adapter/outbox maps and
  /// the adapter disposal list.
  ///
  /// [ZfaSingletonPolicy] decides whether `store` is built up front (`eager`)
  /// or on first `requireStore` resolve (`lazy`); when lazy, it starts `null`
  /// and `requireStore` builds and caches it. A store the caller handed to
  /// `run(store:)` is used as-is under either policy (zuraffa_codegen#521).
  ///
  /// The two maps are the registration surface (zuraffa_codegen#393): an
  /// adapter is held ONCE per entity type, keyed by its descriptor's stable
  /// `typeName`, so a composition root that hydrates an adapter in
  /// `run(storeAdapters:)` and a `register<Entity>` unit that would resolve the
  /// same entity share one handle instead of opening a second over the rows.
  void _configureContainer(ClassBuilder b) {
    b
      ..fields.addAll(<Field>[
        _finalField('parent', 'ZfaContainer?'),
        _finalField('registry', 'ZfaTypeRegistry'),
        Field(
          (f) => f
            ..name = '_store'
            ..type = refer('ZfaStore?'),
        ),
        _finalField('outboxStorage', 'ZfaOutboxStorage'),
        _finalField('reactionBus', 'ZfaReactionBus'),
        Field(
          (f) => f
            ..name = '_services'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<Type, Object>')
            ..assignment = const Code('<Type, Object>{}'),
        ),
        Field(
          (f) => f
            ..name = '_storeAdapters'
            ..modifier = FieldModifier.final$
            ..type = refer(
              'Map<String, ZfaStoreAdapter<ZorphyEntityBase<Object?>>>',
            )
            ..assignment = const Code(
              '<String, ZfaStoreAdapter<ZorphyEntityBase<Object?>>>{}',
            ),
        ),
        Field(
          (f) => f
            ..name = '_storeAdapterDisposals'
            ..modifier = FieldModifier.final$
            ..type = refer('List<ZfaStoreAdapter<ZorphyEntityBase<Object?>>>')
            ..assignment = const Code(
              '<ZfaStoreAdapter<ZorphyEntityBase<Object?>>>[]',
            ),
        ),
        Field(
          (f) => f
            ..name = '_syncOutboxes'
            ..modifier = FieldModifier.final$
            ..type = refer(
              'Map<String, ZfaSyncOutbox<ZorphyEntityBase<Object?>, Object?>>',
            )
            ..assignment = const Code(
              '<String, ZfaSyncOutbox<ZorphyEntityBase<Object?>, Object?>>{}',
            ),
        ),
        Field(
          (f) => f
            ..name = '_disposed'
            ..type = refer('bool')
            ..assignment = literalFalse.code,
        ),
        Field(
          (f) => f
            ..name = '_disposing'
            ..type = refer('bool')
            ..assignment = literalFalse.code,
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..optionalParameters.addAll(<Parameter>[
              _namedParam('registry', 'ZfaTypeRegistry'),
              _namedParam('store', 'ZfaStore?'),
              _namedParam('outboxStorage', 'ZfaOutboxStorage'),
              _namedParam('reactionBus', 'ZfaReactionBus'),
              Parameter(
                (p) => p
                  ..name = 'parent'
                  ..named = true
                  ..type = refer('ZfaContainer?'),
              ),
            ])
            ..initializers.addAll(<Code>[
              refer('registry').assign(refer('registry')).code,
              refer('_store').assign(refer('store')).code,
              refer('outboxStorage').assign(refer('outboxStorage')).code,
              refer('reactionBus').assign(refer('reactionBus')).code,
              refer('parent').assign(refer('parent')).code,
            ]),
        ),
      )
      ..constructors.add(
        Constructor((c) {
          c
            ..name = 'child'
            ..factory = true
            ..docs.add(
              '/// A profile-scoped child: resolves everything [parent] holds\n'
              '/// and registers into its own overlay, so one profile\'s\n'
              '/// bindings never leak into the root or a sibling profile.\n'
              '/// The child does not own the store: it is constructed with\n'
              '/// `store: null` so it follows the parent\'s store, and an\n'
              '/// explicit `child.store =` override still wins.',
            )
            ..requiredParameters.add(_param('parent', 'ZfaContainer'))
            ..body = const Code(
              'return ZfaContainer(\n'
              '  registry: parent.registry,\n'
              '  store: null,\n'
              '  outboxStorage: parent.outboxStorage,\n'
              '  reactionBus: parent.reactionBus,\n'
              '  parent: parent,\n'
              ');',
            );
        }),
      )
      ..methods.addAll(<Method>[
        _storeGetterMethod(),
        _storeSetterMethod(),
        _requireStoreMethod(),
        _registerServiceMethod(),
        _resolveServiceMethod(),
        _requireServiceMethod(),
        _unregisterServiceMethod(),
        _registerStoreAdapterMethod(),
        _storeAdapterMethod(),
        _registerSyncOutboxMethod(),
        _syncOutboxMethod(),
        _disposeContainerMethod(),
      ]);
  }

  /// The effective store: this scope's own, else the nearest ancestor's.
  Method _storeGetterMethod() => Method(
    (m) => m
      ..name = 'store'
      ..type = MethodType.getter
      ..returns = refer('ZfaStore?')
      ..docs.add(
        '/// The store this scope resolves: its own, else the nearest\n'
        "/// ancestor's.",
      )
      ..body = const Code('return _store ?? parent?.store;'),
  );

  /// Rebinds this scope's own store handle.
  Method _storeSetterMethod() => Method(
    (m) => m
      ..name = 'store'
      ..type = MethodType.setter
      ..returns = refer('void')
      ..requiredParameters.add(_param('value', 'ZfaStore?'))
      ..body = const Code('_store = value;'),
  );

  /// The guarded `requireStore` accessor — throws [ZfaMisuseError] when the
  /// store is resolved before bootstrap, and builds the store on first resolve
  /// when bootstrap deferred it ([ZfaSingletonPolicy] is `lazy`).
  Method _requireStoreMethod() => Method(
    (m) => m
      ..name = 'requireStore'
      ..returns = refer('ZfaStore')
      ..body = Code(_requireStoreBody().join('\n')),
  );

  List<String> _requireStoreBody() => [
    'if (registry.typeNames.isEmpty) {',
    '  throw const ZfaMisuseError(',
    "    'ZfaContainer.store was resolved before bootstrap',",
    "    fixHint: 'Call ZuraffaBootstrap.run before resolving the store',",
    '  );',
    '}',
    'final existing = store;',
    'if (existing != null) {',
    '  return existing;',
    '}',
    'final parent = this.parent;',
    'if (parent != null) {',
    '  // A profile child never owns a store: the root store is the',
    '  // family one.',
    '  return parent.requireStore();',
    '}',
    'return _store = ZfaStore(registry: registry);',
  ];

  /// `register` binds any service under its static type (ZFA016's general DI
  /// seam): repositories, domain services, profile-scoped collaborators.
  Method _registerServiceMethod() => Method(
    (m) => m
      ..name = 'register'
      ..types.add(_objectTypeParameter())
      ..returns = refer('void')
      ..docs.add('/// Binds [service] under its static type [T] in this scope.')
      ..requiredParameters.add(_param('service', 'T'))
      ..body = const Code('_services[T] = service;'),
  );

  /// `resolve` reads this scope's binding, then walks to its ancestors.
  Method _resolveServiceMethod() => Method(
    (m) => m
      ..name = 'resolve'
      ..types.add(_objectTypeParameter())
      ..returns = refer('T?')
      ..docs.add(
        '/// The service bound under [T] in this scope or an ancestor,\n'
        '/// or `null` when none is.',
      )
      ..body = const Code(
        'final own = _services[T];\n'
        'if (own is T) {\n'
        '  return own;\n'
        '}\n'
        'return parent?.resolve<T>();',
      ),
  );

  /// `require` is [resolve] with a typed misuse error instead of `null`.
  Method _requireServiceMethod() => Method(
    (m) => m
      ..name = 'require'
      ..types.add(_objectTypeParameter())
      ..returns = refer('T')
      ..docs.add('/// The service bound under [T], or a [ZfaMisuseError].')
      ..body = const Code(
        'final service = resolve<T>();\n'
        'if (service == null) {\n'
        '  throw ZfaMisuseError(\n'
        "    'ZfaContainer has no \$T service registered',\n"
        "    fixHint: 'Register it with ZfaContainer.register before resolving',\n"
        '  );\n'
        '}\n'
        'return service;',
      ),
  );

  /// `unregister` drops this scope's binding only; an ancestor's stays.
  Method _unregisterServiceMethod() => Method(
    (m) => m
      ..name = 'unregister'
      ..types.add(_objectTypeParameter())
      ..returns = refer('void')
      ..docs.add(
        "/// Removes this scope's binding for [T]; an ancestor's stays\n"
        '/// visible.',
      )
      ..body = const Code('_services.remove(T);'),
  );

  /// `registerStoreAdapter` keeps ONE adapter per entity type on the container,
  /// keyed by the descriptor's stable `typeName` (AOT-safe: no `runtimeType`).
  ///
  /// Every adapter it accepts is also appended to the disposal list: the map
  /// overwrites a second adapter registered under the same type name, and the
  /// overwritten one owns live handles too, so the disposal list is what keeps
  /// it reachable for `dispose()`. An adapter an ancestor scope already holds
  /// is BORROWED, never claimed: the owning scope releases it, so a child
  /// disposal cannot break the parent's resolved adapter (zuraffa#2540
  /// finding 2).
  Method _registerStoreAdapterMethod() => Method(
    (m) => m
      ..name = 'registerStoreAdapter'
      ..returns = refer('void')
      ..types.add(_entityTypeParameter())
      ..docs.add(
        '/// Registers [adapter] as the ONE adapter for its entity type.\n'
        '///\n'
        '/// An adapter an ancestor scope already holds is borrowed: the\n'
        '/// owning scope disposes it, never this one, and any adapter this\n'
        '/// scope had bound for the same descriptor is displaced and dropped\n'
        '/// from its own map (it stays owned here, so its disposal is queued).\n'
        '///\n'
        '/// Registration while this scope is draining (in `dispose`) is\n'
        '/// rejected: mutating the disposal list mid-iteration would\n'
        '/// concurrent-modify the reverse walk and leak the registration.',
      )
      ..requiredParameters.add(_param('adapter', 'ZfaStoreAdapter<T>'))
      ..body = const Code(
        'if (_disposing) {\n'
        '  throw ZfaMisuseError(\n'
        "    'ZfaContainer.registerStoreAdapter during dispose',\n"
        "    fixHint: 'Register adapters before dispose, not while it drains',\n"
        '  );\n'
        '}\n'
        'final previous = _storeAdapters[adapter.descriptor.typeName];\n'
        'if (identical(previous, adapter)) {\n'
        '  return;\n'
        '}\n'
        'if (identical(parent?.storeAdapter<T>(adapter.descriptor), adapter)) {\n'
        '  // The ancestor owns this adapter: borrow it and drop any adapter\n'
        '  // this scope bound for the same descriptor. The displaced adapter\n'
        '  // stays owned by this scope (its disposal stays queued here), and\n'
        '  // the parent-owned adapter is not enqueued for disposal here.\n'
        '  _storeAdapters.remove(adapter.descriptor.typeName);\n'
        '  return;\n'
        '}\n'
        '_storeAdapters[adapter.descriptor.typeName] = adapter;\n'
        '// A re-registration of an adapter already queued (for example restoring\n'
        '// one the borrow path displaced) must not queue it twice: one drain\n'
        '// disposes it once, in reverse registration order.\n'
        'if (!_storeAdapterDisposals.any((a) => identical(a, adapter))) {\n'
        '  _storeAdapterDisposals.add(adapter);\n'
        '}',
      ),
  );

  /// The adapter registered for [descriptor]'s entity type, or `null`.
  Method _storeAdapterMethod() => Method(
    (m) => m
      ..name = 'storeAdapter'
      ..types.add(_entityTypeParameter())
      ..returns = refer('ZfaStoreAdapter<T>?')
      ..docs.add(
        "/// The adapter registered for [descriptor]'s entity type, or `null`\n"
        '/// when nothing registered one yet.',
      )
      ..requiredParameters.add(
        _param('descriptor', 'ZorphyEntityDescriptor<T>'),
      )
      ..body = const Code(
        'final adapter = _storeAdapters[descriptor.typeName];\n'
        'if (adapter is ZfaStoreAdapter<T>) {\n'
        '  return adapter;\n'
        '}\n'
        'return parent?.storeAdapter<T>(descriptor);',
      ),
  );

  /// `registerSyncOutbox` keeps ONE outbox per entity type on the container.
  Method _registerSyncOutboxMethod() => Method(
    (m) => m
      ..name = 'registerSyncOutbox'
      ..returns = refer('void')
      ..types.addAll(<TypeReference>[
        _entityTypeParameter(bound: 'ZorphyEntityBase<K>'),
        _keyTypeParameter(),
      ])
      ..docs.add(
        "/// Registers [outbox] as the ONE sync outbox for [descriptor]'s\n"
        '/// entity type.',
      )
      ..requiredParameters.addAll(<Parameter>[
        _param('descriptor', 'ZorphyEntityDescriptor<T>'),
        _param('outbox', 'ZfaSyncOutbox<T, K>'),
      ])
      ..body = const Code('_syncOutboxes[descriptor.typeName] = outbox;'),
  );

  /// The sync outbox registered for [descriptor]'s entity type, or `null`.
  Method _syncOutboxMethod() => Method(
    (m) => m
      ..name = 'syncOutbox'
      ..types.addAll(<TypeReference>[
        _entityTypeParameter(bound: 'ZorphyEntityBase<K>'),
        _keyTypeParameter(),
      ])
      ..returns = refer('ZfaSyncOutbox<T, K>?')
      ..docs.add(
        "/// The sync outbox registered for [descriptor]'s entity type, or\n"
        '/// `null` when nothing registered one yet.',
      )
      ..requiredParameters.add(
        _param('descriptor', 'ZorphyEntityDescriptor<T>'),
      )
      ..body = const Code(
        'final outbox = _syncOutboxes[descriptor.typeName];\n'
        'if (outbox is ZfaSyncOutbox<T, K>) {\n'
        '  return outbox;\n'
        '}\n'
        'return parent?.syncOutbox<T, K>(descriptor);',
      ),
  );

  /// Releases this scope's registered adapters and bindings.
  ///
  /// One failing adapter does not skip the rest, but it is not swallowed
  /// either: the failed adapters stay queued, `_disposed` is not set, and the
  /// failures are rethrown as one aggregate, so a later `dispose()` retries the
  /// remainder instead of the drain being lost forever (zuraffa#2540
  /// finding 2). A `_disposing` guard makes an OVERLAPPING call a no-op while
  /// the drain is in flight, so the same adapters are never disposed twice
  /// concurrently; it is reset in a `finally` so an unexpected drain error
  /// cannot permanently disable disposal (the failed adapters stay queued for
  /// a retry), and `registerStoreAdapter` is rejected while the drain runs.
  /// The disposal list is walked in reverse registration
  /// order (the same LIFO guarantee the failure teardown gives), so an adapter
  /// a later registration replaced is released after its replacement. An
  /// ancestor scope is untouched, so a profile child is disposed before the
  /// root it resolves through.
  Method _disposeContainerMethod() => Method(
    (m) => m
      ..name = 'dispose'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Releases the resources this scope registered, then clears it.\n'
        '///\n'
        '/// One failing adapter does not skip the rest, but an incomplete\n'
        '/// drain keeps this scope retryable: the failed adapters stay\n'
        '/// queued and the failures are rethrown as one aggregate. An\n'
        '/// overlapping call returns immediately instead of draining the\n'
        '/// same adapters a second time. The in-flight guard is reset in a\n'
        '/// `finally`, so an unexpected drain error cannot permanently\n'
        '/// disable disposal, and `registerStoreAdapter` is rejected while\n'
        '/// the drain is in flight (mutating the list mid-iteration would\n'
        '/// concurrent-modify the reverse walk). Every registered adapter\n'
        '/// is disposed, including one a later registration replaced, in\n'
        '/// reverse registration order. An ancestor scope is untouched.',
      )
      ..body = const Code(
        'if (_disposed || _disposing) {\n'
        '  return;\n'
        '}\n'
        '_disposing = true;\n'
        'try {\n'
        '  final failed = <ZfaStoreAdapter<ZorphyEntityBase<Object?>>>[];\n'
        '  final failures = <Object>[];\n'
        '  for (final adapter in _storeAdapterDisposals.reversed) {\n'
        '    try {\n'
        '      await adapter.dispose();\n'
        '    } on Object catch (error) {\n'
        '      failed.add(adapter);\n'
        '      failures.add(error);\n'
        '    }\n'
        '  }\n'
        '  _storeAdapterDisposals\n'
        '    ..clear()\n'
        '    ..addAll(failed.reversed);\n'
        '  if (failures.isNotEmpty) {\n'
        '    throw AppFailure.storage(\n'
        "      message: 'ZfaContainer.dispose could not drain \${failures.length} store '\n"
        "          'adapter(s); they stay registered for a retry: '\n"
        '          "\${failures.join(\'; \')}",\n'
        '    );\n'
        '  }\n'
        '  _disposed = true;\n'
        '  _storeAdapters.clear();\n'
        '  _syncOutboxes.clear();\n'
        '  _services.clear();\n'
        '} finally {\n'
        '  // Reset the in-flight guard unconditionally: a drain that threw an\n'
        '  // unexpected error must not leave the container disabled, and the\n'
        '  // failed adapters stay queued for a retry.\n'
        '  _disposing = false;\n'
        '}\n',
      ),
  );

  /// The `T` type parameter of the general service registry.
  TypeReference _objectTypeParameter() => TypeReference(
    (t) => t
      ..symbol = 'T'
      ..bound = refer('Object'),
  );

  /// The `T` type parameter every container registration/resolve method
  /// carries, bounded by [bound].
  ///
  /// The default is `ZorphyEntityBase<Object?>`, the bound
  /// `ZfaStoreAdapter<T>` itself declares: a raw `ZorphyEntityBase` reads as
  /// `ZorphyEntityBase<dynamic>` and is not strict-raw-type clean
  /// (zuraffa_codegen#1225).
  TypeReference _entityTypeParameter({
    String bound = 'ZorphyEntityBase<Object?>',
  }) => TypeReference(
    (t) => t
      ..symbol = 'T'
      ..bound = refer(bound),
  );

  /// The principal-key type parameter `K` of the sync-outbox methods.
  TypeReference _keyTypeParameter() => TypeReference((t) => t..symbol = 'K');

  /// A required positional parameter of [type].
  Parameter _param(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..type = refer(type),
  );

  /// A required named parameter of [type].
  Parameter _namedParam(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..required = true
      ..type = refer(type),
  );
}
