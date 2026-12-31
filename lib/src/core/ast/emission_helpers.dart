import 'package:code_builder/code_builder.dart';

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
      _return(refer('Err').newInstance([failure], const <String, Expression>{}, typeArgs));

  /// `return Result<typeArgs>.ok(value);`
  static Code resultOk(List<Reference> typeArgs, Expression value) =>
      _return(_resultStatic('ok', typeArgs, [value]));

  /// `return Result<typeArgs>.err(failure);`
  static Code resultErr(List<Reference> typeArgs, Expression failure) =>
      _return(_resultStatic('err', typeArgs, [failure]));

  /// `if (condition) { return <returnExpression>; }` — the boundary-guard
  /// shape.
  static Conditional guardReturn(
    Expression condition,
    Code returnExpression,
  ) =>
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
  }) =>
      Block.of([
        declareFinal(decodedVar).assign(refer('jsonDecode').call([bodyExpression])).statement,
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
              TypeReference((b) => b
                    ..symbol = 'Map'
                    ..types.addAll([refer('String'), refer('Object?')]))
                  .property('from')
                  .call([refer(decodedVar)]),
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
  }) =>
      Block.of([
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
  ) =>
      TypeReference((b) => b
            ..symbol = 'Result'
            ..types.addAll(typeArgs))
          .property(selector)
          .call(arguments);

  // --- null-aware builders (code_builder 4.13 has no `?.`/`??` nodes) ---
  // STUBS for the red commit; the green commit implements these and migrates
  // the di_bootstrap null-aware hotspots to them.
  static Code storeGetterBody() => const Code('');

  static Block registerStoreAdapterBody() => Block.of([]);

  static Block ancestorFallbackBody({
    required String variable,
    required Expression initializer,
    required TypeReference guardType,
    required String fallbackMethod,
    required List<TypeReference> fallbackTypeArgs,
    required List<Expression> fallbackArgs,
  }) => Block.of([]);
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