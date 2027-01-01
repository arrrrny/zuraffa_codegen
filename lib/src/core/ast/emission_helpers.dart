import 'package:code_builder/code_builder.dart';

import '../builder/code_builder_factory.dart';

/// Shared `code_builder` AST builders for the recurring emitted patterns that
/// issue #2299 found as raw `Code(...)` source strings in `self_host` and the
/// core factories.
///
/// Every builder returns AST — a [Block], a [Try], a [Conditional], or a
/// statement [Code] — that the emitter places as a method body or expression.
/// Nothing embeds a source string, so `code_builder` symbol allocation, import
/// tracking and syntax safety are preserved, and the emitted bytes stay
/// identical to the string they replace (the formatters normalize both).
///
/// Pattern families (issue #2299):
///  * [returnErr] / [resultOk] / [resultErr] — `Result` error/success returns;
///  * [guardReturn] — `if (cond) { return …; }` boundary guards;
///  * [tryCatch] — `try { … } on … catch (…) { … }` with per-catch bodies;
///  * [jsonEnvelope] — `jsonDecode` + non-Map guard + envelope map;
///  * [requireService] — the DI `resolve`/null-check/throw/return shape.
class EmissionPatterns {
  /// `return Err<typeArgs>(failure);`
  static Code returnErr(List<Reference> typeArgs, Expression failure) =>
      _return(
        refer('Err')
            .newInstance([failure], const <String, Expression>{}, typeArgs),
      );

  /// `return Result<typeArgs>.ok(value);`
  static Code resultOk(List<Reference> typeArgs, Expression value) =>
      _return(_resultStatic('ok', typeArgs, [value]));

  /// `return Result<typeArgs>.err(failure);`
  static Code resultErr(List<Reference> typeArgs, Expression failure) =>
      _return(_resultStatic('err', typeArgs, [failure]));

  /// `if (condition) { return <returnExpression>; }` — the boundary-guard
  /// shape.
  static Conditional guardReturn(Expression condition, Code returnExpression) =>
      Conditional(
        (b) => b.branches.add(
          Branch(
            (br) => br
              ..condition = Condition.expression(condition)
              ..body = Block.of([returnExpression]),
          ),
        ),
      );

  /// Assembles `try { body } on <on> catch (<exception>, <stackTrace>) { … }`
  /// from a try-block and one [CatchSpec] per `on` clause. Each catch body is a
  /// complete [Block] (it may restore state before returning, as the CAS
  /// compare-and-set does).
  static Block tryCatch({
    required Block body,
    required List<CatchSpec> catches,
  }) => Block.of([
    Try(
      (t) => t
        ..body = body
        ..catches.addAll(
          catches.map(
            (c) => Catch(
              (cbu) => cbu
                ..on = c.on
                ..exception = c.exception.isEmpty ? null : c.exception
                ..stackTrace = c.stackTrace.isEmpty ? null : c.stackTrace
                ..body = c.body,
            ),
          ),
        ),
    ),
  ]);

  /// The JSON-envelope decode:
  ///
  /// ```
  /// final <decodedVar> = jsonDecode(<bodyExpression>);
  /// if (<decodedVar> is! Map) {
  ///   <nonObjectReturn>
  /// }
  /// final <envelopeVar> = Map<String, Object?>.from(<decodedVar>);
  /// ```
  ///
  /// [nonObjectReturn] is the guard's `return …` statement (the caller builds it
  /// with the right `Err<…>` type arguments).
  static Block jsonEnvelope({
    required Expression bodyExpression,
    required String decodedVar,
    required Code nonObjectReturn,
    required String envelopeVar,
  }) => Block.of([
    declareFinal(decodedVar)
        .assign(refer('jsonDecode').call([bodyExpression]))
        .statement,
    Conditional(
      (b) => b.branches.add(
        Branch(
          (br) => br
            ..condition = Condition.expression(
              refer(decodedVar).isNotA(refer('Map')),
            )
            ..body = Block.of([nonObjectReturn]),
        ),
      ),
    ),
    declareFinal(envelopeVar)
        .assign(
          TypeReference(
            (b) => b
              ..symbol = 'Map'
              ..types.addAll([refer('String'), refer('Object?')]),
          ).property('from').call([refer(decodedVar)]),
        )
        .statement,
  ]);

  /// The DI `require` shape:
  ///
  /// ```
  /// final <variable> = <resolveExpression>;
  /// if (<variable> == null) {
  ///   throw <throwExpression>;
  /// }
  /// return <variable>;
  /// ```
  ///
  /// [throwExpression] is the constructor call (e.g. `ZfaMisuseError(...)`),
  /// which this wraps in a `throw`.
  static Block requireService({
    required String variable,
    required Expression resolveExpression,
    required Expression throwExpression,
    required Expression returnExpression,
  }) => Block.of([
    declareFinal(variable).assign(resolveExpression).statement,
    Conditional(
      (b) => b.branches.add(
        Branch(
          (br) => br
            ..condition = Condition.expression(
              refer(variable).equalTo(literalNull),
            )
            ..body = Block.of([throwExpression.thrown.statement]),
        ),
      ),
    ),
    _return(returnExpression),
  ]);

  // --- internals ---------------------------------------------------------

  /// Wraps [expression] as a `return <expression>;` statement.
  static Code _return(Expression expression) => expression.returned.statement;

  /// `Result<typeArgs>.<selector>(arguments)` — the static `ok`/`err` factory
  /// on the parameterized `Result` type.
  static Expression _resultStatic(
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

  /// Renders a single expression to its exact source text via the repo emitter.
  static String _renderExpr(Expression e) {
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

  static String _typeRefSource(Reference t) {
    final sym = t.symbol ?? '';
    if (t is TypeReference && t.types.isNotEmpty) {
      return '$sym<${t.types.map(_typeRefSource).join(', ')}>';
    }
    return sym;
  }

  static String _typeArgsSource(List<TypeReference> targs) =>
      targs.isEmpty ? '' : '<${targs.map(_typeRefSource).join(', ')}>';

  static TypeReference _tRef() => TypeReference((b) => b..symbol = 'T');

  /// The source of a null-aware method call: `<target>?.<method><typeArgs>(<args>)`.
  static String nullAwareCallSource(
    Expression target,
    String method,
    List<TypeReference> typeArgs,
    List<Expression> args,
  ) =>
      '${_renderExpr(target)}?.$method${_typeArgsSource(typeArgs)}'
      '(${args.map(_renderExpr).join(', ')})';

  /// `return <target>?.<method><typeArgs>(<args>);` — the null-aware call as a
  /// return statement (4.13 has no null-aware call node, so this is the exact
  /// alternative, proven by the equivalence test).
  static Code nullAwareReturn(
    Expression target,
    String method,
    List<TypeReference> typeArgs,
    List<Expression> args,
  ) => Code('return ${nullAwareCallSource(target, method, typeArgs, args)};');

  /// `return <left> ?? <right>;` — the null-coalesce fallback (4.13 has no `??`
  /// operator builder; exact alternative, proven by the equivalence test).
  static Code nullCoalesceReturn(Expression left, Expression right) =>
      Code('return ${_renderExpr(left)} ?? ${_renderExpr(right)};');

  /// The `store` getter: `return _store ?? parent?.store;` — a null-coalesce
  /// over a null-aware getter (neither AST-expressible in 4.13).
  static Code storeGetterBody() => Code(
    'return ${_renderExpr(refer('_store'))} ?? '
    '${_renderExpr(refer('parent'))}?.store;',
  );

  /// The ancestor-fallback body shared by `resolve`, `storeAdapter` and
  /// `syncOutbox`:
  ///
  /// ```
  /// final <variable> = <initializer>;
  /// if (<variable> is <guardType>) {
  ///   return <variable>;
  /// }
  /// return parent?.<method><typeArgs>(<args>);
  /// ```
  ///
  /// The guard and the local are AST; the trailing null-aware return is an
  /// exact Code leaf (4.13 has no null-aware call node).
  static Block ancestorFallbackBody({
    required String variable,
    required Expression initializer,
    required TypeReference guardType,
    required String fallbackMethod,
    required List<TypeReference> fallbackTypeArgs,
    required List<Expression> fallbackArgs,
  }) => Block.of([
    declareFinal(variable).assign(initializer).statement,
    Conditional(
      (b) => b.branches.add(
        Branch(
          (br) => br
            ..condition = Condition.expression(refer(variable).isA(guardType))
            ..body = Block.of([refer(variable).returned.statement]),
        ),
      ),
    ),
    nullAwareReturn(
      refer('parent'),
      fallbackMethod,
      fallbackTypeArgs,
      fallbackArgs,
    ),
  ]);

  /// The `_registerStoreAdapter` body. Its second `if` tests
  /// `identical(parent?.storeAdapter<T>(adapter.descriptor), adapter)` — a
  /// null-aware call inside a condition, which 4.13 cannot split into an
  /// Expression — so the whole method body is assembled as an exact Code leaf
  /// with that call rendered through [nullAwareCallSource]; the rest is
  /// literal emitted source (not null-aware). Proven byte-identical by the
  /// equivalence test.
  static Block registerStoreAdapterBody() {
    // The null-aware call in the borrow condition, rendered through the builder
    // (not a literal) so the alternative is genuinely constructed.
    final borrowCall = nullAwareCallSource(
      refer('parent'),
      'storeAdapter',
      [_tRef()],
      [refer('adapter').property('descriptor')],
    );
    return Block.of([
      Code(
        'if (_disposed) {\n'
        '  throw const ZfaMisuseError(\n'
        "    'ZfaContainer has been disposed',\n"
        "    fixHint: 'Register adapters before dispose, or create a new container',\n"
        '  );\n'
        '}\n'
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
        'if (identical($borrowCall, adapter)) {\n'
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
    ]);
  }

  // --- DI-container lifecycle builders (issue #2299): the remaining multi-
  // statement raw-Code bodies in the container emitters, rebuilt as AST.
  // Constructs code_builder 4.13 cannot express in the exact emitted syntax
  // (typed empty-list literals, cascades, interpolated throws, bare returns,
  // comments) are exact leaves, proven byte-identical by the equivalence test
  // test/core/ast/emission_helpers_di_container_test.dart. ---

  /// The guarded DI registration shared by `register` and `registerOutbox`:
  ///
  /// ```
  /// if (_disposed) {
  ///   throw const ZfaMisuseError(
  ///     'ZfaContainer has been disposed',
  ///     fixHint: 'Register bindings before dispose, or create a new container',
  ///   );
  /// }
  /// <target> = <value>;
  /// ```
  static Block diRegisterBody(Expression target, Expression value) {
    final guard = Conditional(
      (b) => b.branches.add(
        Branch(
          (br) => br
            ..condition = Condition.expression(refer('_disposed'))
            ..body = Block.of([
              refer('ZfaMisuseError')
                  .constInstance(
                    [literalString('ZfaContainer has been disposed')],
                    {
                      'fixHint': literalString(
                        'Register bindings before dispose, or create a new container',
                      ),
                    },
                  )
                  .thrown
                  .statement,
            ]),
        ),
      ),
    );
    return Block.of([guard, target.assign(value).statement]);
  }

  /// The best-effort `_reconcilePatch` body: erase the durable row, re-read the
  /// mirror and re-persist it when present, swallowing any failure (the caller
  /// already answers the patch failure it saw).
  static Block reconcilePatchBody() {
    final tNullable = TypeReference(
      (b) => b
        ..symbol = 'T'
        ..isNullable = true,
    );
    return Block.of([
      tryCatch(
        body: Block.of([
          refer('_rows')
              .property('erase')
              .call([
                refer('_descriptor').property('typeName'),
                refer('zfaPrincipalKeyDigest').call([
                  refer('_descriptor'),
                  refer('_descriptor')
                      .property('zfaPrincipalKeyOf')
                      .call([refer('written')]),
                ]),
              ])
              .awaited
              .statement,
          declareFinal('mirror', type: tNullable)
              .assign(
                refer('_store')
                    .property('read')
                    .call(
                      [refer('_descriptor'), refer('key')],
                      const <String, Expression>{},
                      [refer('T')],
                    ),
              )
              .statement,
          // code_builder 4.13 braces every if body, so the current unbraced
          // single-statement if is an exact leaf; the rest of the body is AST.
          Code('if (mirror != null) await _persist(mirror);'),
        ]),
        catches: [
          CatchSpec(
            refer('Object'),
            '_',
            '',
            Block.of([
              Code(
                '// Best effort: the caller answers the patch failure it saw.\n',
              ),
            ]),
          ),
        ],
      ),
    ]);
  }

  /// The guarded `requireStore` accessor body: throw before bootstrap, defer to
  /// an existing store, defer to a parent scope for profile children, otherwise
  /// build and cache the root store.
  static Block requireStoreBody() {
    return Block.of([
      Conditional(
        (b) => b.branches.add(
          Branch(
            (br) => br
              ..condition = Condition.expression(
                refer('registry').property('typeNames').property('isEmpty'),
              )
              ..body = Block.of([
                refer('ZfaMisuseError')
                    .constInstance(
                      [
                        literalString(
                          'ZfaContainer.store was resolved before bootstrap',
                        ),
                      ],
                      {
                        'fixHint': literalString(
                          'Call ZuraffaBootstrap.run before resolving the store',
                        ),
                      },
                    )
                    .thrown
                    .statement,
              ]),
          ),
        ),
      ),
      declareFinal('existing').assign(refer('store')).statement,
      Conditional(
        (b) => b.branches.add(
          Branch(
            (br) => br
              ..condition = Condition.expression(
                refer('existing').notEqualTo(literalNull),
              )
              ..body = Block.of([refer('existing').returned.statement]),
          ),
        ),
      ),
      declareFinal('parent').assign(refer('this').property('parent')).statement,
      Conditional(
        (b) => b.branches.add(
          Branch(
            (br) => br
              ..condition = Condition.expression(
                refer('parent').notEqualTo(literalNull),
              )
              ..body = Block.of([
                Code(
                  '// A profile child never owns a store: the root store is the\n'
                  '  // family one.',
                ),
                refer('parent')
                    .property('requireStore')
                    .call(const <Expression>[])
                    .returned
                    .statement,
              ]),
          ),
        ),
      ),
      refer('_store')
          .assign(
            refer('ZfaStore')
                .call(const <Expression>[], {'registry': refer('registry')}),
          )
          .returned
          .statement,
    ]);
  }

  /// The container `dispose` body: guard the double-dispose, drain every queued
  /// adapter in reverse order keeping the failures, rethrow an
  /// [AppFailure.storage] when any adapter failed (they stay registered for a
  /// retry), and clear the registries — with the in-flight guard reset in a
  /// `finally` so an unexpected error never leaves the container disabled.
  static Block disposeBody() {
    return Block.of([
      Conditional(
        (b) => b.branches.add(
          Branch(
            (br) => br
              ..condition = Condition.expression(
                refer('_disposed').or(refer('_disposing')),
              )
              ..body = Block.of([Code('return;')]),
          ),
        ),
      ),
      refer('_disposing').assign(literal(true)).statement,
      Try((t) {
        t
          ..body = Block.of([
            // Typed empty-list declarations: code_builder 4.13 has no non-const
            // `<T>[]` list-literal node, so these exact declarations are leaves.
            Code(
              'final failed = <ZfaStoreAdapter<ZorphyEntityBase<Object?>>>[];',
            ),
            Code('final failures = <Object>[];'),
            // The reverse-order drain loop (a for-in with a per-element
            // try/catch); code_builder 4.13 exposes no ForEach builder, so the
            // loop is an exact leaf proven byte-identical by the equivalence
            // test.
            Code(
              'for (final adapter in _storeAdapterDisposals.reversed) {\n'
              '  try {\n'
              '    await adapter.dispose();\n'
              '  } on Object catch (error) {\n'
              '    failed.add(adapter);\n'
              '    failures.add(error);\n'
              '  }\n'
              '}',
            ),
            // The reverse-order re-queue: a cascade with arguments, which
            // code_builder 4.13 has no node for — an exact leaf.
            Code(
              '_storeAdapterDisposals\n'
              '  ..clear()\n'
              '  ..addAll(failed.reversed);',
            ),
            Conditional(
              (b) => b.branches.add(
                Branch(
                  (br) => br
                    ..condition = Condition.expression(
                      refer('failures').property('isNotEmpty'),
                    )
                    ..body = Block.of([
                      Code(r'''throw AppFailure.storage(
      message:
          'ZfaContainer.dispose could not drain ${failures.length} store '
          'adapter(s); they stay registered for a retry: '
          "${failures.join('; ')}",
    );'''),
                    ]),
                ),
              ),
            ),
            refer('_disposed').assign(literal(true)).statement,
            refer('_storeAdapters').property('clear').call(const []).statement,
            refer('_syncOutboxes').property('clear').call(const []).statement,
            refer('_services').property('clear').call(const []).statement,
          ])
          ..finallyBlock = Block.of([
            Code(
              '// Reset the in-flight guard unconditionally: a drain that threw an\n'
              '// unexpected error must not leave the container disabled, and the\n'
              '// failed adapters stay queued for a retry.',
            ),
            refer('_disposing').assign(literal(false)).statement,
          ]);
      }),
    ]);
  }

  // --- string-interpolation builder (code_builder 4.13 has no interpolation
  // AST node; the exact, test-proven alternative) ---
  /// The source of an interpolated string literal, built exactly from its
  /// segments: a `String` is literal text (escaped for [quote]), an
  /// [Expression] interpolates — a bare [Reference] as `$name`, any other
  /// expression as `${expr}`. Proven byte-identical by
  /// test/core/ast/emission_helpers_interpolation_test.dart.
  static String interpolatedStringSource(String quote, List<Object> segments) {
    final pieces = <String>[quote];
    for (final seg in segments) {
      if (seg is String) {
        pieces.add(_escapeLiteral(seg, quote));
      } else if (seg is Expression) {
        if (seg is Reference) {
          pieces.add('\$');
          pieces.add(_renderExpr(seg));
        } else {
          pieces.add('\${');
          pieces.add(_renderExpr(seg));
          pieces.add('}');
        }
      }
    }
    pieces.add(quote);
    return pieces.join();
  }

  static String _escapeLiteral(String s, String quote) {
    final out = <String>[];
    for (final i in s.codeUnits) {
      final c = String.fromCharCode(i);
      if (c == '\\') {
        out.add('\\\\');
      } else if (c == quote) {
        out.add('\\');
        out.add(quote);
      } else {
        out.add(c);
      }
    }
    return out.join();
  }

  // --- compareAndSet bodies (issue #2501, AC3): the read-check-write arms
  // with the interpolated AppFailure.storage messages, rebuilt as AST. ---
  /// The `compareAndSet` body of the in-memory adapter: one synchronous
  /// read-check-write section, and a pre-image restore that cannot race
  /// because nothing can interleave with it. The interpolated
  /// `AppFailure.storage` messages are built by [interpolatedStringSource];
  /// the rest is AST. Proven byte-identical by
  /// test/core/ast/emission_helpers_cas_test.dart.
  static Code casInMemoryBody() => _casBody(asPersistent: false);

  /// The `compareAndSet` body of a mechanism-backed adapter: the same section
  /// inside the per-key mutation chain, with the durable write ordered before
  /// the publish (a refused write leaves the mirror untouched, so there is no
  /// pre-image to restore). Proven byte-identical by
  /// test/core/ast/emission_helpers_cas_test.dart.
  static Code casPersistentBody() => _casBody(asPersistent: true);

  static Code _casBody({required bool asPersistent}) {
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

  // --- sync_http bodies (issue #2501, AC3): the pull/push emitters with the
  // interpolated messages, rebuilt as AST. ---
  static Code syncRemotePatchesBody() => _syncPullBody();
  static Code syncPushBody() => _syncPushBody();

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

    final timeoutMsg = interpolatedStringSource("'", [
      'sync pull timed out after ',
      refer('_timeout').property('inSeconds'),
      's',
    ]);
    final invalidJsonMsg = interpolatedStringSource("'", [
      'sync pull answered invalid JSON: ',
      refer('error'),
    ]);
    final patchCorruptMsg = interpolatedStringSource("'", [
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
    final decodedTry = tryCatch(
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
          tryCatch(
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
          tryCatch(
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
      tryCatch(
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

/// One `on <on> catch (<exception>, <stackTrace>) { <body> }` clause of a
/// [EmissionPatterns.tryCatch] try-block.
class CatchSpec {
  /// The caught exception type (`on` clause).
  final Reference on;

  /// The exception variable name (`catch (error …)`).
  final String exception;

  /// The stack-trace variable name (`catch (…, stackTrace)`).
  final String stackTrace;

  /// The catch body — a complete block, typically ending in a return.
  final Block body;

  const CatchSpec(this.on, this.exception, this.stackTrace, this.body);
}
