part of 'emission_helpers.dart';

class EmissionPatternsSyncCore {

  /// The `Err<...>` / `Ok<...>` result constructor type for the sync JSON
  /// transport, with its type arguments.
  static TypeReference _syncResultType(
    String symbol,
    Reference t,
    Reference k,
    Reference appFailure,
  ) => TypeReference(
    (b) => b
      ..symbol = symbol
      ..types.add(
        TypeReference(
          (b) => b
            ..symbol = 'ZfaSyncPull'
            ..types.addAll([t, k]),
        ),
      )
      ..types.add(appFailure),
  );

  static TypeReference _tRefSync() => TypeReference((b) => b..symbol = 'T');
  static TypeReference _kRefSync() => TypeReference((b) => b..symbol = 'K');

  /// The `AppFailure.boundaryViolation` value with a plain-string message and
  /// the canonical empty violations/code — AST, proven by the equivalence
  /// test.
  static Expression _syncBoundary(
    Reference appFailure,
    Expression message,
    String code,
  ) => appFailure.property('boundaryViolation').call([], {
    'message': message,
    'violations': literalConstList(const [], refer('FieldViolation')),
    'code': literalString(code),
  });

  /// The whole interpolated-message `Err<...>(AppFailure.boundaryViolation(...))`
  /// return as a Code leaf; the message is built by [interpolatedStringSource].
  static Code _syncErrBoundaryLeaf(String msg, String code) => Code(
    'return Err<ZfaSyncPull<T, K>, AppFailure>('
    'AppFailure.boundaryViolation(message: $msg, '
    'violations: const <FieldViolation>[], code: \'$code\'));',
  );

  /// The whole interpolated-message `Err<...>(AppFailure.timeout(...))` return
  /// as a Code leaf; the message is built by [interpolatedStringSource].
  static Code _syncErrTimeoutLeaf(String msg) => Code(
    'return Err<ZfaSyncPull<T, K>, AppFailure>('
    'AppFailure.timeout(message: $msg));',
  );

  /// The `remotePatches` body: pull the envelope, validate it, and fold the
  /// entries into a patch map. Interpolated messages go through
  /// [interpolatedStringSource] in Code leaves; the arrow `_send` callback and
  /// the spread-map target are exact leaves (code_builder 4.13 has no public
  /// arrow-closure Expression builder and its map helper forces const); the
  /// rest is AST.
  static Code _syncPullBody() {
    final t = _tRefSync();
    final k = _kRefSync();
    final appFailure = refer('AppFailure');
    final errType = _syncResultType('Err', t, k, appFailure);
    Code errOf(Expression v) => errType.call([v]).returned.statement;
    Expression boundary(Expression msg, String code) =>
        _syncBoundary(appFailure, msg, code);
    Code errBoundaryPlain(Expression msg, String code) =>
        _syncPullErrFrom(errType, boundary(msg, code));
    Code errBoundaryInterp(String msg, String code) =>
        _syncErrBoundaryLeaf(msg, code);
    Code errTimeoutInterp(String msg) => _syncErrTimeoutLeaf(msg);

    final timeoutMsg = EmissionPatterns.interpolatedStringSource("'", [
      'sync pull timed out after ',
      refer('_timeout').property('inSeconds'),
      's',
    ]);
    final invalidJsonMsg = EmissionPatterns.interpolatedStringSource("'", [
      'sync pull answered invalid JSON: ',
      refer('error'),
    ]);
    final patchCorruptMsg = EmissionPatterns.interpolatedStringSource("'", [
      'sync pull patch is corrupt: ',
      refer('error'),
    ]);

    final target = Code(
      'final target = cursor == null\n'
      '    ? _endpoint\n'
      '    : _endpoint.replace(\n'
      '        queryParameters: <String, Object>{\n'
      '          ..._endpoint.queryParametersAll,\n'
      "          'cursor': <String>[cursor],\n"
      '        },\n'
      '      );',
    );

    final sendGet = Code(
      'response = await _send('
      '(headers) => _dispatch('
      'http.Request(\'GET\', target), '
      'headers: headers,'
      '));',
    );

    final decodedDecl = declareFinal(
      'decoded',
      type: refer('Object?'),
    ).statement;
    final decodedTry = EmissionPatterns.tryCatch(
      body: Block.of([
        refer('decoded')
            .assign(
              refer('jsonDecode').call([
                refer('utf8')
                    .property('decode')
                    .call([refer('response').property('bodyBytes')]),
              ]),
            )
            .statement,
      ]),
      catches: [
        CatchSpec(
          refer('FormatException'),
          'error',
          '',
          Block.of([errBoundaryInterp(invalidJsonMsg, 'sync.pull.body')]),
        ),
      ],
    );

    final loop = ForInLoop(
      (f) => f
        ..variable = declareFinal('element')
        ..object = refer('elements')
        ..body = Block.of([
          Conditional(
            (b) => b.branches.add(
              Branch(
                (br) => br
                  ..condition = Condition.expression(
                    refer('element').isNotA(refer('Map')),
                  )
                  ..body = Block.of([
                    errBoundaryPlain(
                      literalString('sync pull entry is not a JSON object'),
                      'sync.pull.entry',
                    ),
                  ]),
              ),
            ),
          ),
          declareFinal('entry')
              .assign(
                TypeReference(
                  (b) => b
                    ..symbol = 'Map'
                    ..types.addAll([refer('String'), refer('Object?')]),
                ).property('from').call([refer('element')]),
              )
              .statement,
          declareFinal('key')
              .assign(refer('entry').index(literalString('key')))
              .statement,
          declareFinal(
            'decodedKey',
            type: TypeReference(
              (b) => b
                ..symbol = 'K'
                ..isNullable = true,
            ),
          ).statement,
          EmissionPatterns.tryCatch(
            body: Block.of([
              refer('decodedKey')
                  .assign(refer('_keyFromWire').call([refer('key')]))
                  .statement,
            ]),
            catches: [
              CatchSpec(
                refer('Object'),
                '',
                '',
                Block.of([
                  errOf(refer('_keyFailure').call([refer('key')])),
                ]),
              ),
            ],
          ),
          Conditional(
            (b) => b.branches.add(
              Branch(
                (br) => br
                  ..condition = Condition.expression(
                    refer('decodedKey').equalTo(literalNull),
                  )
                  ..body = Block.of([
                    errOf(refer('_keyFailure').call([refer('key')])),
                  ]),
              ),
            ),
          ),
          declareFinal(
            'patch',
            type: TypeReference(
              (b) => b
                ..symbol = 'ZorphyPatch'
                ..types.add(t),
            ),
          ).statement,
          EmissionPatterns.tryCatch(
            body: Block.of([
              refer('patch')
                  .assign(
                    refer('_decodePatch')
                        .call([refer('entry').index(literalString('patch'))]),
                  )
                  .statement,
            ]),
            catches: [
              CatchSpec(
                refer('Object'),
                'error',
                '',
                Block.of([
                  errBoundaryInterp(patchCorruptMsg, 'sync.pull.patch'),
                ]),
              ),
            ],
          ),
          Conditional(
            (b) => b.branches.add(
              Branch(
                (br) => br
                  ..condition = Condition.expression(
                    refer('patches')
                        .property('containsKey')
                        .call([refer('decodedKey')]),
                  )
                  ..body = Block.of([
                    errBoundaryPlain(
                      literalString('sync pull entry repeats a key'),
                      'sync.pull.duplicate',
                    ),
                  ]),
              ),
            ),
          ),
          refer('patches')
              .index(refer('decodedKey'))
              .assign(refer('patch'))
              .statement,
        ]),
    );

    return Block.of([
      target,
      declareFinal('response', type: refer('http.Response')).statement,
      EmissionPatterns.tryCatch(
        body: Block.of([sendGet]),
        catches: [
          CatchSpec(
            refer('TimeoutException'),
            '',
            '',
            Block.of([errTimeoutInterp(timeoutMsg)]),
          ),
          CatchSpec(
            refer('Object'),
            'error',
            'stackTrace',
            Block.of([
              errOf(
                refer('AppFailure')
                    .property('from')
                    .call([refer('error'), refer('stackTrace')]),
              ),
            ]),
          ),
        ],
      ),
      declareFinal('failure')
          .assign(refer('_statusFailure').call([refer('response')]))
          .statement,
      Conditional(
        (b) => b.branches.add(
          Branch(
            (br) => br
              ..condition = Condition.expression(
                refer('failure').notEqualTo(literalNull),
              )
              ..body = Block.of([errOf(refer('failure'))]),
          ),
        ),
      ),
      decodedDecl,
      decodedTry,
      Conditional(
        (b) => b.branches.add(
          Branch(
            (br) => br
              ..condition = Condition.expression(
                refer('decoded').isNotA(refer('Map')),
              )
              ..body = Block.of([
                errBoundaryPlain(
                  literalString('sync pull answered a non-object body'),
                  'sync.pull.body',
                ),
              ]),
          ),
        ),
      ),
      declareFinal('envelope')
          .assign(
            TypeReference(
              (b) => b
                ..symbol = 'Map'
                ..types.addAll([refer('String'), refer('Object?')]),
            ).property('from').call([refer('decoded')]),
          )
          .statement,
      declareFinal('next')
          .assign(refer('envelope').index(literalString('cursor')))
          .statement,
      Conditional(
        (b) => b.branches.add(
          Branch(
            (br) => br
              ..condition = Condition.expression(
                refer('next')
                    .notEqualTo(literalNull)
                    .and(refer('next').isNotA(refer('String'))),
              )
              ..body = Block.of([
                errBoundaryPlain(
                  literalString('sync pull cursor is not a string'),
                  'sync.pull.cursor',
                ),
              ]),
          ),
        ),
      ),
      declareFinal('elements')
          .assign(refer('envelope').index(literalString('entries')))
          .statement,
      Conditional(
        (b) => b.branches.add(
          Branch(
            (br) => br
              ..condition = Condition.expression(
                refer('elements').isNotA(refer('List')),
              )
              ..body = Block.of([
                errBoundaryPlain(
                  literalString('sync pull answered a non-list entries'),
                  'sync.pull.body',
                ),
              ]),
          ),
        ),
      ),
      declareFinal('patches')
          .assign(
            literalMap(
              const {},
              refer('K'),
              TypeReference(
                (b) => b
                  ..symbol = 'ZorphyPatch'
                  ..types.add(t),
              ),
            ),
          )
          .statement,
      loop,
      Code(
        'return Ok<ZfaSyncPull<T, K>, AppFailure>('
        'ZfaSyncPull<T, K>(patches: patches, cursor: next as String?));',
      ),
    ]);
  }

  /// The `push` body: encode every patch into the request body, POST it, and
  /// answer the status. Interpolated messages go through
  /// [interpolatedStringSource] in Code leaves; the arrow `_send` callback is
  /// an exact leaf; the rest is AST.
  static Code _syncPushBody() {
    final appFailure = refer('AppFailure');
    final errType = TypeReference(
      (b) => b
        ..symbol = 'Err'
        ..types.add(refer('void'))
        ..types.add(appFailure),
    );
    Code errOf(Expression v) => errType.call([v]).returned.statement;
    Code errBoundaryInterp(String msg, String code) =>
        _syncErrBoundaryPushLeaf(msg, code);
    Code errTimeoutInterp(String msg) => _syncErrTimeoutPushLeaf(msg);

    final keyEncodeMsg = EmissionPatterns.interpolatedStringSource("'", [
      'sync push key could not be encoded: ',
      refer('error'),
    ]);
    final patchEncodeMsg = EmissionPatterns.interpolatedStringSource("'", [
      'sync push patch could not be encoded: ',
      refer('error'),
    ]);
    final timeoutMsg = EmissionPatterns.interpolatedStringSource("'", [
      'sync push timed out after ',
      refer('_timeout').property('inSeconds'),
      's',
    ]);

    final bodyMapType = TypeReference(
      (b) => b
        ..symbol = 'Map'
        ..types.addAll([refer('String'), refer('Object?')]),
    );
    final bodyDecl = declareFinal('body')
        .assign(literalList(const [], bodyMapType))
        .statement;

    final loop = ForInLoop(
      (f) => f
        ..variable = declareFinal('entry')
        ..object = refer('patches').property('entries')
        ..body = Block.of([
          declareFinal('encodedKey', type: refer('Object?')).statement,
          EmissionPatterns.tryCatch(
            body: Block.of([
              refer('encodedKey')
                  .assign(
                    refer('_encodeKey').call([refer('entry').property('key')]),
                  )
                  .statement,
            ]),
            catches: [
              CatchSpec(
                refer('Object'),
                'error',
                '',
                Block.of([errBoundaryInterp(keyEncodeMsg, 'sync.push.key')]),
              ),
            ],
          ),
          declareFinal('encodedPatch', type: refer('Object?')).statement,
          EmissionPatterns.tryCatch(
            body: Block.of([
              refer('encodedPatch')
                  .assign(
                    refer('_encodePatch')
                        .call([refer('entry').property('value')]),
                  )
                  .statement,
            ]),
            catches: [
              CatchSpec(
                refer('Object'),
                'error',
                '',
                Block.of([
                  errBoundaryInterp(patchEncodeMsg, 'sync.push.patch'),
                ]),
              ),
            ],
          ),
          refer('body').property('add').call([
            literalMap(
              {'key': refer('encodedKey'), 'patch': refer('encodedPatch')},
              refer('String'),
              refer('Object?'),
            ),
          ]).statement,
        ]),
    );

    final sendPost = Code(
      'response = await _send('
      '(headers) => _dispatch('
      'http.Request(\'POST\', _endpoint)'
      '..headers.addAll(<String, String>{'
      '\'content-type\': \'application/json\','
      '\'idempotency-key\': idempotencyKey,'
      '})'
      '..body = jsonEncode(body),'
      'headers: headers,'
      '));',
    );

    return Block.of([
      bodyDecl,
      loop,
      declareFinal('response', type: refer('http.Response')).statement,
      EmissionPatterns.tryCatch(
        body: Block.of([sendPost]),
        catches: [
          CatchSpec(
            refer('TimeoutException'),
            '',
            '',
            Block.of([errTimeoutInterp(timeoutMsg)]),
          ),
          CatchSpec(
            refer('Object'),
            'error',
            'stackTrace',
            Block.of([
              errOf(
                refer('AppFailure')
                    .property('from')
                    .call([refer('error'), refer('stackTrace')]),
              ),
            ]),
          ),
        ],
      ),
      declareFinal('failure')
          .assign(refer('_statusFailure').call([refer('response')]))
          .statement,
      Code('if (failure != null) return Err<void, AppFailure>(failure);'),
      Code('return const Ok<void, AppFailure>(null);'),
    ]);
  }

  /// The push-interpolated boundaryViolation return as a Code leaf (the push
  /// transport uses `Err<void, AppFailure>`).
  static Code _syncErrBoundaryPushLeaf(String msg, String code) => Code(
    'return Err<void, AppFailure>('
    'AppFailure.boundaryViolation(message: $msg, '
    'violations: const <FieldViolation>[], code: \'$code\'));',
  );

  /// The push-interpolated timeout return as a Code leaf.
  static Code _syncErrTimeoutPushLeaf(String msg) => Code(
    'return Err<void, AppFailure>('
    'AppFailure.timeout(message: $msg));',
  );

  /// `return Err<...>(<value>);` for the pull transport (AST constructor).
  static Code _syncPullErrFrom(TypeReference errType, Expression value) =>
      errType.call([value]).returned.statement;
}
