part of 'emission_helpers.dart';

Code _casBody({required bool asPersistent}) {
  final t = TypeReference((b) => b..symbol = 'T');
  final tNullable = TypeReference(
    (b) => b
      ..symbol = 'T'
      ..isNullable = true,
  );
  final appFailure = refer('AppFailure');
  final resultArgs = <Reference>[tNullable, appFailure];

  final failedMsg = interpolatedStringSource("'", [
    'compareAndSet failed: ',
    refer('AppFailure')
        .property('from')
        .call([refer('error'), refer('stackTrace')])
        .property('message'),
  ]);
  final keyMsg = interpolatedStringSource("'", [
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

  final readTry = tryCatch(
    body: Block.of([
      refer('keyDigest').assign(digestOf(refer('key'))).statement,
      currentAssign,
    ]),
    catches: [unsupportedCatch],
  );
  final buildTry = tryCatch(
    body: Block.of([
      guardReturn(
        refer('predicate').call([refer('current')]).negate(),
        resultOk(resultArgs, literalNull),
      ),
      refer('replacement')
          .assign(refer('next').call([refer('current')]))
          .statement,
      guardReturn(keyMoved, casErrReturn(keyMsg, 'store.cas.key')),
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
          tryCatch(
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
          resultOk(resultArgs, refer('replacement')),
        ])
      : Block.of([
          ...prefix,
          tryCatch(
            body: Block.of([
              upsert(refer('replacement')).statement,
              refer('_notify').call(const []).statement,
              resultOk(resultArgs, refer('replacement')),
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
    tryCatch(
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

// --- compareAndSet bodies (issue #2501, AC3): the read-check-write arms
// with the interpolated AppFailure.storage messages, rebuilt as AST. ---
/// The `compareAndSet` body of the in-memory adapter: one synchronous
/// read-check-write section, and a pre-image restore that cannot race
/// because nothing can interleave with it. The interpolated
/// `AppFailure.storage` messages are built by [interpolatedStringSource];
/// the rest is AST. Proven byte-identical by
/// test/core/ast/emission_helpers_cas_test.dart.
Code casInMemoryBody() => _casBody(asPersistent: false);

/// The `compareAndSet` body of a mechanism-backed adapter: the same section
/// inside the per-key mutation chain, with the durable write ordered before
/// the publish (a refused write leaves the mirror untouched, so there is no
/// pre-image to restore). Proven byte-identical by
/// test/core/ast/emission_helpers_cas_test.dart.
Code casPersistentBody() => _casBody(asPersistent: true);

/// The `push` body: encode every patch into the request body, POST it, and
/// answer the status. Interpolated messages go through
/// [interpolatedStringSource] in Code leaves; the arrow `_send` callback is
/// an exact leaf; the rest is AST.
Code _syncPushBody() {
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

  final keyEncodeMsg = interpolatedStringSource("'", [
    'sync push key could not be encoded: ',
    refer('error'),
  ]);
  final patchEncodeMsg = interpolatedStringSource("'", [
    'sync push patch could not be encoded: ',
    refer('error'),
  ]);
  final timeoutMsg = interpolatedStringSource("'", [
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
        tryCatch(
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
        tryCatch(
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
              Block.of([errBoundaryInterp(patchEncodeMsg, 'sync.push.patch')]),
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
    tryCatch(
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
Code _syncErrBoundaryPushLeaf(String msg, String code) => Code(
  'return Err<void, AppFailure>('
  'AppFailure.boundaryViolation(message: $msg, '
  'violations: const <FieldViolation>[], code: \'$code\'));',
);

/// The push-interpolated timeout return as a Code leaf.
Code _syncErrTimeoutPushLeaf(String msg) => Code(
  'return Err<void, AppFailure>('
  'AppFailure.timeout(message: $msg));',
);

Code syncPushBody() => _syncPushBody();

/// Renders a single expression to its exact source text via the repo emitter.
String _renderExpr(Expression e) {
  final lib = Library(
    (b) => b.body.add(
      Method(
        (m) => m
          ..name = '__expr'
          ..returns = refer('Object?')
          ..body = Block.of([e.returned.statement]),
      ),
    ),
  );
  final out = CodeBuilderFactory.emit(lib);
  final start = out.indexOf('return ');
  if (start < 0) throw StateError('no return in render:\n$out');
  final bodyStart = start + 'return '.length;
  final end = out.lastIndexOf(';');
  if (end < bodyStart) throw StateError('no terminator in render:\n$out');
  return out.substring(bodyStart, end).trim();
}

/// `Result<typeArgs>.<selector>(arguments)` — the static `ok`/`err` factory
/// on the parameterized `Result` type.
Expression _resultStatic(
  String selector,
  List<Reference> typeArgs,
  List<Expression> arguments,
) => TypeReference(
  (b) => b
    ..symbol = 'Result'
    ..types.addAll(typeArgs),
).property(selector).call(arguments);

// --- null-aware builders (code_builder 4.13 has no `?.`/`??` nodes) ---
// The null-aware call/coalesce/getter constructs cannot be expressed as AST
// in code_builder 4.13 (no null-aware call node, no `??` operator builder),
// so they are built as exact Code leaves here, with subexpressions rendered
// through the repo emitter, and proven byte-identical by
// test/core/ast/emission_helpers_nullaware_test.dart.

/// `if (condition) { return <returnExpression>; }` — the boundary-guard
/// shape.
Conditional guardReturn(Expression condition, Code returnExpression) =>
    Conditional(
      (b) => b.branches.add(
        Branch(
          (br) => br
            ..condition = Condition.expression(condition)
            ..body = Block.of([returnExpression]),
        ),
      ),
    );

/// `return <target>?.<method><typeArgs>(<args>);` — the null-aware call as a
/// return statement (4.13 has no null-aware call node, so this is the exact
/// alternative, proven by the equivalence test).
Code nullAwareReturn(
  Expression target,
  String method,
  List<TypeReference> typeArgs,
  List<Expression> args,
) => Code('return ${nullAwareCallSource(target, method, typeArgs, args)};');

/// The `store` getter: `return _store ?? parent?.store;` — a null-coalesce
/// over a null-aware getter (neither AST-expressible in 4.13).
Code storeGetterBody() => Code(
  'return ${_renderExpr(refer('_store'))} ?? '
  '${_renderExpr(refer('parent'))}?.store;',
);

/// `return Err<typeArgs>(failure);`
Code returnErr(List<Reference> typeArgs, Expression failure) => _return(
  refer('Err').newInstance([failure], const <String, Expression>{}, typeArgs),
);

String _typeRefSource(Reference t) {
  final sym = t.symbol ?? '';
  if (t is TypeReference && t.types.isNotEmpty) {
    return '$sym<${t.types.map(_typeRefSource).join(', ')}>';
  }
  return sym;
}

TypeReference _tRef() => TypeReference((b) => b..symbol = 'T');

String _typeArgsSource(List<TypeReference> targs) =>
    targs.isEmpty ? '' : '<${targs.map(_typeRefSource).join(', ')}>';

/// Wraps [expression] as a `return <expression>;` statement.
Code _return(Expression expression) => expression.returned.statement;

/// `return <left> ?? <right>;` — the null-coalesce fallback (4.13 has no `??`
/// operator builder; exact alternative, proven by the equivalence test).
Code nullCoalesceReturn(Expression left, Expression right) =>
    Code('return ${_renderExpr(left)} ?? ${_renderExpr(right)};');

/// `return Result<typeArgs>.ok(value);`
Code resultOk(List<Reference> typeArgs, Expression value) =>
    _return(_resultStatic('ok', typeArgs, [value]));

/// `return Result<typeArgs>.err(failure);`
Code resultErr(List<Reference> typeArgs, Expression failure) =>
    _return(_resultStatic('err', typeArgs, [failure]));
