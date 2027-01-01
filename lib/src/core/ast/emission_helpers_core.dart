part of 'emission_helpers.dart';

class EmissionPatternsCore {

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
        EmissionPatterns.guardReturn(keyMoved, casErrReturn(keyMsg, 'store.cas.key')),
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
}
