part of 'di_bootstrap_factory.dart';

extension _DiBootstrapRuntimeEmitters on DiBootstrapFactory {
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
