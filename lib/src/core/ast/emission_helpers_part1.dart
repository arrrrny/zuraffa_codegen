part of 'emission_helpers.dart';

/// The container `dispose` body: guard the double-dispose, drain every queued
/// adapter in reverse order keeping the failures, rethrow an
/// [AppFailure.storage] when any adapter failed (they stay registered for a
/// retry), and clear the registries — with the in-flight guard reset in a
/// `finally` so an unexpected error never leaves the container disabled.
Block disposeBody() {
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

/// The guarded `requireStore` accessor body: throw before bootstrap, defer to
/// an existing store, defer to a parent scope for profile children, otherwise
/// build and cache the root store.
Block requireStoreBody() {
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

/// The `_registerStoreAdapter` body. Its second `if` tests
/// `identical(parent?.storeAdapter<T>(adapter.descriptor), adapter)` — a
/// null-aware call inside a condition, which 4.13 cannot split into an
/// Expression — so the whole method body is assembled as an exact Code leaf
/// with that call rendered through [nullAwareCallSource]; the rest is
/// literal emitted source (not null-aware). Proven byte-identical by the
/// equivalence test.
Block registerStoreAdapterBody() {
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

/// The best-effort `_reconcilePatch` body: erase the durable row, re-read the
/// mirror and re-persist it when present, swallowing any failure (the caller
/// already answers the patch failure it saw).
Block reconcilePatchBody() {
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
Block jsonEnvelope({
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
Block ancestorFallbackBody({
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
Block diRegisterBody(Expression target, Expression value) {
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
Block requireService({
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

/// Assembles `try { body } on <on> catch (<exception>, <stackTrace>) { … }`
/// from a try-block and one [CatchSpec] per `on` clause. Each catch body is a
/// complete [Block] (it may restore state before returning, as the CAS
/// compare-and-set does).
Block tryCatch({required Block body, required List<CatchSpec> catches}) =>
    Block.of([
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

/// The source of a null-aware method call: `<target>?.<method><typeArgs>(<args>)`.
String nullAwareCallSource(
  Expression target,
  String method,
  List<TypeReference> typeArgs,
  List<Expression> args,
) =>
    '${_renderExpr(target)}?.$method${_typeArgsSource(typeArgs)}'
    '(${args.map(_renderExpr).join(', ')})';

String _escapeLiteral(String s, String quote) {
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
