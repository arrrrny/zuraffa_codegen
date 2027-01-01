import 'package:code_builder/code_builder.dart';

import '../builder/code_builder_factory.dart';

part 'emission_helpers_core.dart';
part 'emission_helpers_sync.dart';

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
      EmissionPatternsCore._return(
        refer('Err')
            .newInstance([failure], const <String, Expression>{}, typeArgs),
      );

  /// `return Result<typeArgs>.ok(value);`
  static Code resultOk(List<Reference> typeArgs, Expression value) =>
      EmissionPatternsCore._return(EmissionPatternsCore._resultStatic('ok', typeArgs, [value]));

  /// `return Result<typeArgs>.err(failure);`
  static Code resultErr(List<Reference> typeArgs, Expression failure) =>
      EmissionPatternsCore._return(EmissionPatternsCore._resultStatic('err', typeArgs, [failure]));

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
    EmissionPatternsCore._return(returnExpression),
  ]);

  /// The `store` getter: `return _store ?? parent?.store;` — a null-coalesce
  /// over a null-aware getter (neither AST-expressible in 4.13).
  static Code storeGetterBody() => Code(
    'return ${EmissionPatternsCore._renderExpr(refer('_store'))} ?? '
    '${EmissionPatternsCore._renderExpr(refer('parent'))}?.store;',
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
    EmissionPatternsCore.nullAwareReturn(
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
    final borrowCall = EmissionPatternsCore.nullAwareCallSource(
      refer('parent'),
      'storeAdapter',
      [EmissionPatternsCore._tRef()],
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
          '${failures.join('; ')}',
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
        pieces.add(EmissionPatternsCore._escapeLiteral(seg, quote));
      } else if (seg is Expression) {
        if (seg is Reference) {
          pieces.add('\$');
          pieces.add(EmissionPatternsCore._renderExpr(seg));
        } else {
          pieces.add('\${');
          pieces.add(EmissionPatternsCore._renderExpr(seg));
          pieces.add('}');
        }
      }
    }
    pieces.add(quote);
    return pieces.join();
  }

  // --- compareAndSet bodies (issue #2501, AC3): the read-check-write arms
  // with the interpolated AppFailure.storage messages, rebuilt as AST. ---
  /// The `compareAndSet` body of the in-memory adapter: one synchronous
  /// read-check-write section, and a pre-image restore that cannot race
  /// because nothing can interleave with it. The interpolated
  /// `AppFailure.storage` messages are built by [interpolatedStringSource];
  /// the rest is AST. Proven byte-identical by
  /// test/core/ast/emission_helpers_cas_test.dart.
  static Code casInMemoryBody() => EmissionPatternsCore._casBody(asPersistent: false);

  /// The `compareAndSet` body of a mechanism-backed adapter: the same section
  /// inside the per-key mutation chain, with the durable write ordered before
  /// the publish (a refused write leaves the mirror untouched, so there is no
  /// pre-image to restore). Proven byte-identical by
  /// test/core/ast/emission_helpers_cas_test.dart.
  static Code casPersistentBody() => EmissionPatternsCore._casBody(asPersistent: true);

  // --- sync_http bodies (issue #2501, AC3): the pull/push emitters with the
  // interpolated messages, rebuilt as AST. ---
  static Code syncRemotePatchesBody() => EmissionPatternsSyncCore._syncPullBody();
  static Code syncPushBody() => EmissionPatternsSyncCore._syncPushBody();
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
