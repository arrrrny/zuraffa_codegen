part of 'emission_helpers.dart';

class _EmissionCorePatterns {
  static Code returnErr(List<Reference> typeArgs, Expression failure) =>
      _return(
        refer('Err')
            .newInstance([failure], const <String, Expression>{}, typeArgs),
      );
  static Code resultOk(List<Reference> typeArgs, Expression value) =>
      _return(_resultStatic('ok', typeArgs, [value]));
  static Code resultErr(List<Reference> typeArgs, Expression failure) =>
      _return(_resultStatic('err', typeArgs, [failure]));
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
  static Code _return(Expression expression) => expression.returned.statement;
  static Expression _resultStatic(
    String selector,
    List<Reference> typeArgs,
    List<Expression> arguments,
  ) => TypeReference(
    (b) => b
      ..symbol = 'Result'
      ..types.addAll(typeArgs),
  ).property(selector).call(arguments);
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
  static String nullAwareCallSource(
    Expression target,
    String method,
    List<TypeReference> typeArgs,
    List<Expression> args,
  ) =>
      '${_renderExpr(target)}?.$method${_typeArgsSource(typeArgs)}'
      '(${args.map(_renderExpr).join(', ')})';
  static Code nullAwareReturn(
    Expression target,
    String method,
    List<TypeReference> typeArgs,
    List<Expression> args,
  ) => Code('return ${nullAwareCallSource(target, method, typeArgs, args)};');
  static Code nullCoalesceReturn(Expression left, Expression right) =>
      Code('return ${_renderExpr(left)} ?? ${_renderExpr(right)};');
  static Code storeGetterBody() => Code(
    'return ${_renderExpr(refer('_store'))} ?? '
    '${_renderExpr(refer('parent'))}?.store;',
  );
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
                refer('zfaCanonicalKeyText').call([
                  refer('zfaEncodePrincipalKey').call([
                    refer('_descriptor'),
                    refer('_descriptor')
                        .property('zfaPrincipalKeyOf')
                        .call([refer('written')]),
                  ]),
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

  static Code casInMemoryBody() =>
      EmissionPatterns._casBody(asPersistent: false);
  static Code casPersistentBody() =>
      EmissionPatterns._casBody(asPersistent: true);
}
