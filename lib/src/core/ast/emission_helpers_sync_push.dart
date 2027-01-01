part of 'emission_helpers.dart';

class _EmissionSyncPush {
  static Code _casBody({required bool asPersistent}) {
    final t = TypeReference((b) => b..symbol = 'T');
    final tNullable = TypeReference(
      (b) => b
        ..symbol = 'T'
        ..isNullable = true,
    );
    final appFailure = refer('AppFailure');
    final resultArgs = <Reference>[tNullable, appFailure];

    final failedMsg = EmissionPatterns.interpolatedStringSource("'", [
      'compareAndSet failed: ',
      refer('AppFailure')
          .property('from')
          .call([refer('error'), refer('stackTrace')])
          .property('message'),
    ]);
    final keyMsg = EmissionPatterns.interpolatedStringSource("'", [
      'compareAndSet under "',
      refer('key'),
      '" built a ',
      refer('_descriptor').property('typeName'),
      ' keyed elsewhere',
    ]);

    // The `AppFailure.storage` returns carry an interpolated message, which
    // code_builder 4.13 has no Expression node for: the whole return is an
    // exact Code leaf, with the message built by [interpolatedStringSource].
    // Proven byte-identical by the equivalence test.
    Code casErrReturn(String msg, String code) => Code(
      'return Result<T?, AppFailure>.err('
      'AppFailure.storage(message: $msg, code: \'$code\'));',
    );

    Expression storeCall(String member, List<Expression> args) =>
        refer('_store')
            .property(member)
            .call(args, const <String, Expression>{}, [t]);
    Expression upsert(Expression value) =>
        storeCall('upsert', [refer('_descriptor'), value]);
    Expression digestOf(Expression key) =>
        refer('zfaPrincipalKeyDigest').call([refer('_descriptor'), key]);
    // The in-memory read lambda is an arrow (`() => ...`), which code_builder's
    // public API cannot emit as an expression (toClosure gives block form and
    // Code is not an Expression), so the assignment is an exact Code leaf. It
    // carries no interpolation, so it is not an interpolation concern; the
    // equivalence test proves the bytes.
    final currentAssign = Code(
      'current = zfaUntracked(() => _store.read<T>(_descriptor, key));',
    );
    final digestOfReplacement = digestOf(
      refer('_descriptor')
          .property('zfaPrincipalKeyOf')
          .call([refer('replacement')]),
    );
    final keyMoved = refer('keyDigest').notEqualTo(digestOfReplacement);

    final unsupportedCatch = CatchSpec(
      refer('Object'),
      'error',
      'stackTrace',
      Block.of([casErrReturn(failedMsg, 'store.cas.unsupported')]),
    );
    final invalidCatch = CatchSpec(
      refer('Object'),
      'error',
      'stackTrace',
      Block.of([casErrReturn(failedMsg, 'store.cas.invalid')]),
    );
    final failedCatch = CatchSpec(
      refer('Object'),
      'error',
      'stackTrace',
      Block.of([casErrReturn(failedMsg, 'store.cas.failed')]),
    );

    final readTry = EmissionPatterns.tryCatch(
      body: Block.of([
        refer('keyDigest').assign(digestOf(refer('key'))).statement,
        currentAssign,
      ]),
      catches: [unsupportedCatch],
    );
    final buildTry = EmissionPatterns.tryCatch(
      body: Block.of([
        EmissionPatterns.guardReturn(
          refer('predicate').call([refer('current')]).negate(),
          EmissionPatterns.resultOk(resultArgs, literalNull),
        ),
        refer('replacement')
            .assign(refer('next').call([refer('current')]))
            .statement,
        EmissionPatterns.guardReturn(
          keyMoved,
          casErrReturn(keyMsg, 'store.cas.key'),
        ),
      ]),
      catches: [invalidCatch],
    );

    final prefix = <Code>[
      declareFinal('current', type: tNullable).statement,
      declareFinal('keyDigest', type: refer('String')).statement,
      readTry,
      declareFinal('replacement', type: t).statement,
      buildTry,
    ];

    final Block inner = asPersistent
        ? Block.of([
            ...prefix,
            EmissionPatterns.tryCatch(
              body: Block.of([
                Code(
                  '// Durable first: a refused write leaves the mirror untouched,\n'
                  '// so there is no pre-image to restore over a newer value.',
                ),
                Code('await _persist(replacement);'),
              ]),
              catches: [failedCatch],
            ),
            upsert(refer('replacement')).statement,
            refer('_notify').call(const []).statement,
            EmissionPatterns.resultOk(resultArgs, refer('replacement')),
          ])
        : Block.of([
            ...prefix,
            EmissionPatterns.tryCatch(
              body: Block.of([
                upsert(refer('replacement')).statement,
                refer('_notify').call(const []).statement,
                EmissionPatterns.resultOk(resultArgs, refer('replacement')),
              ]),
              catches: [
                CatchSpec(
                  refer('Object'),
                  'error',
                  'stackTrace',
                  Block.of([
                    Code(
                      '// Restore the pre-image: RAM must never hold a change the write\n'
                      '// refused. Nothing can interleave here, so the pre-image is exact.',
                    ),
                    // The bare `else` has no non-nullable condition in
                    // code_builder 4.13's Conditional, so the restore if/else is
                    // an exact Code leaf (no interpolation). Proven
                    // byte-identical by the equivalence test.
                    Code(
                      'if (current == null) {\n'
                      '  _store.delete<T>(_descriptor, key);\n'
                      '} else {\n'
                      '  _store.upsert<T>(_descriptor, current);\n'
                      '}',
                    ),
                    casErrReturn(failedMsg, 'store.cas.failed'),
                  ]),
                ),
              ],
            ),
          ]);

    if (!asPersistent) return inner;

    final closure = Method(
      (m) => m
        ..modifier = MethodModifier.async
        ..body = inner,
    ).closure;
    return Block.of([
      EmissionPatterns.tryCatch(
        body: Block.of([
          refer('_serialized')
              .call([refer('key'), closure])
              .awaited
              .returned
              .statement,
        ]),
        catches: [failedCatch],
      ),
    ]);
  }

  static Code syncRemotePatchesBody() => EmissionPatterns._syncPullBody();
  static Code syncPushBody() => EmissionPatterns._syncPushBody();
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
  static Expression _syncBoundary(
    Reference appFailure,
    Expression message,
    String code,
  ) => appFailure.property('boundaryViolation').call([], {
    'message': message,
    'violations': literalConstList(const [], refer('FieldViolation')),
    'code': literalString(code),
  });
  static Code _syncErrBoundaryLeaf(String msg, String code) => Code(
    'return Err<ZfaSyncPull<T, K>, AppFailure>('
    'AppFailure.boundaryViolation(message: $msg, '
    'violations: const <FieldViolation>[], code: \'$code\'));',
  );
  static Code _syncErrTimeoutLeaf(String msg) => Code(
    'return Err<ZfaSyncPull<T, K>, AppFailure>('
    'AppFailure.timeout(message: $msg));',
  );
}
