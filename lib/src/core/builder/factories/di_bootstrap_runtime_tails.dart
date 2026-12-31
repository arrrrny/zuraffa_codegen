part of 'di_bootstrap_factory.dart';

extension _DiBootstrapRuntimeTailEmitters on DiBootstrapFactory {
  /// The cache pipeline (ZFC-009): the bootstrap's [CachePolicy] as the
  /// outermost [ZfaStoreCacheMiddleware], over the caller's own layers.
  ///
  /// A bootstrap without a cache policy answers the pipeline unchanged, so a
  /// host opts into caching by passing one to `run`.
  Method _cachePipelineMethod() => Method(
    (m) => m
      ..name = 'cachePipeline'
      ..types.add(refer('I'))
      ..types.add(refer('O'))
      ..returns = refer('ZfaPipeline<I, O>')
      ..requiredParameters.add(_param('decode', 'ZfaCacheDecoder<I>'))
      // Required rather than defaulted: a default value naming `I`/`O`
      // crashes the analyzer's manifest encoder (a type parameter inside a
      // const default), and an inferred `const []` would name them anyway.
      ..optionalParameters.add(
        _namedParam('middlewares', 'List<ZfaMiddleware<I, O>>'),
      )
      ..body = Code(_cachePipelineBody().join('\n')),
  );

  List<String> _cachePipelineBody() => [
    'final policy = cachePolicy;',
    'return ZfaPipeline<I, O>(',
    '  middlewares: <ZfaMiddleware<I, O>>[',
    '    if (policy != null)',
    '      ZfaStoreCacheMiddleware<I, O>(policy: policy, decode: decode),',
    '    ...middlewares,',
    '  ],',
    ');',
  ];

  /// The sync-worker seam (ZFC-013): one [ZfaSyncWorker] per outbox over the
  /// transport `run` was given.
  ///
  /// The transport is a raw [ZfaSyncTransport] on the bootstrap because the
  /// entity types are the host's; the type test here is what makes a mismatched
  /// transport a typed [AppFailure] instead of a cast error.
  Method _startSyncWorkerMethod() => Method(
    (m) => m
      ..name = 'startSyncWorker'
      ..types.add(
        TypeReference(
          (t) => t
            ..symbol = 'T'
            ..bound = refer('ZorphyEntityBase<K>'),
        ),
      )
      ..types.add(refer('K'))
      ..returns = refer('Result<ZfaSyncWorker<T, K>, AppFailure>')
      ..requiredParameters.addAll(<Parameter>[
        _param('outbox', 'ZfaSyncOutbox<T, K>'),
        _param('clock', 'ClockService'),
      ])
      ..optionalParameters.add(
        Parameter((p) {
          p
            ..name = 'policy'
            ..named = true
            ..type = refer('ZfaSyncDrainPolicy')
            ..defaultTo = Code('const ZfaSyncDrainPolicy.manual()');
        }),
      )
      ..body = Code(_startSyncWorkerBody().join('\n')),
  );

  List<String> _startSyncWorkerBody() => [
    'final transport = syncTransport;',
    'if (transport is! ZfaSyncTransport<T, K>) {',
    '  return Err<ZfaSyncWorker<T, K>, AppFailure>(',
    '    AppFailure.policyDenied(',
    "      message: 'No ZfaSyncTransport<T, K> configured for this outbox',",
    "      code: 'sync.transport_missing',",
    '    ),',
    '  );',
    '}',
    'return Ok<ZfaSyncWorker<T, K>, AppFailure>(',
    '  ZfaSyncWorker<T, K>(',
    '    outbox: outbox,',
    '    clock: clock,',
    '    transport: transport,',
    '    policy: policy,',
    '  ),',
    ');',
  ];

}
