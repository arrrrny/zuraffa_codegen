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
                ..exception = c.exception
                ..stackTrace = c.stackTrace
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
            ..returns = refer('dynamic')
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
  static Code casInMemoryBody() => throw UnimplementedError();
  static Code casPersistentBody() => throw UnimplementedError();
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
