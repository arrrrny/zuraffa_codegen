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
part 'emission_helpers_core.dart';
part 'emission_helpers_sync_push.dart';
part 'emission_helpers_sync_pull.dart';

class EmissionPatterns {
  static Code returnErr(List<Reference> typeArgs, Expression failure) =>
      _EmissionCorePatterns.returnErr(typeArgs, failure);
  static Code resultOk(List<Reference> typeArgs, Expression value) =>
      _EmissionCorePatterns.resultOk(typeArgs, value);
  static Code resultErr(List<Reference> typeArgs, Expression failure) =>
      _EmissionCorePatterns.resultErr(typeArgs, failure);
  static Conditional guardReturn(Expression condition, Code returnExpression) =>
      _EmissionCorePatterns.guardReturn(condition, returnExpression);
  static Block tryCatch({
    required Block body,
    required List<CatchSpec> catches,
  }) => _EmissionCorePatterns.tryCatch(body: body, catches: catches);
  static Block jsonEnvelope({
    required Expression bodyExpression,
    required String decodedVar,
    required Code nonObjectReturn,
    required String envelopeVar,
  }) => _EmissionCorePatterns.jsonEnvelope(
    bodyExpression: bodyExpression,
    decodedVar: decodedVar,
    nonObjectReturn: nonObjectReturn,
    envelopeVar: envelopeVar,
  );
  static Block requireService({
    required String variable,
    required Expression resolveExpression,
    required Expression throwExpression,
    required Expression returnExpression,
  }) => _EmissionCorePatterns.requireService(
    variable: variable,
    resolveExpression: resolveExpression,
    throwExpression: throwExpression,
    returnExpression: returnExpression,
  );
  static String nullAwareCallSource(
    Expression target,
    String method,
    List<TypeReference> typeArgs,
    List<Expression> args,
  ) =>
      _EmissionCorePatterns.nullAwareCallSource(target, method, typeArgs, args);
  static Code nullAwareReturn(
    Expression target,
    String method,
    List<TypeReference> typeArgs,
    List<Expression> args,
  ) => _EmissionCorePatterns.nullAwareReturn(target, method, typeArgs, args);
  static Code nullCoalesceReturn(Expression left, Expression right) =>
      _EmissionCorePatterns.nullCoalesceReturn(left, right);
  static Code storeGetterBody() => _EmissionCorePatterns.storeGetterBody();
  static Block ancestorFallbackBody({
    required String variable,
    required Expression initializer,
    required TypeReference guardType,
    required String fallbackMethod,
    required List<TypeReference> fallbackTypeArgs,
    required List<Expression> fallbackArgs,
  }) => _EmissionCorePatterns.ancestorFallbackBody(
    variable: variable,
    initializer: initializer,
    guardType: guardType,
    fallbackMethod: fallbackMethod,
    fallbackTypeArgs: fallbackTypeArgs,
    fallbackArgs: fallbackArgs,
  );
  static Block registerStoreAdapterBody() =>
      _EmissionCorePatterns.registerStoreAdapterBody();
  static Block diRegisterBody(Expression target, Expression value) =>
      _EmissionCorePatterns.diRegisterBody(target, value);
  static Block reconcilePatchBody() =>
      _EmissionCorePatterns.reconcilePatchBody();
  static Block requireStoreBody() => _EmissionCorePatterns.requireStoreBody();
  static Block disposeBody() => _EmissionCorePatterns.disposeBody();
  static String interpolatedStringSource(String quote, List<Object> segments) =>
      _EmissionCorePatterns.interpolatedStringSource(quote, segments);
  static Code casInMemoryBody() => _EmissionCorePatterns.casInMemoryBody();
  static Code casPersistentBody() => _EmissionCorePatterns.casPersistentBody();
  static Code _casBody({required bool asPersistent}) =>
      _EmissionSyncPush._casBody(asPersistent: asPersistent);
  static Code syncRemotePatchesBody() =>
      _EmissionSyncPush.syncRemotePatchesBody();
  static Code syncPushBody() => _EmissionSyncPush.syncPushBody();
  static TypeReference _syncResultType(
    String symbol,
    Reference t,
    Reference k,
    Reference appFailure,
  ) => _EmissionSyncPush._syncResultType(symbol, t, k, appFailure);
  static TypeReference _tRefSync() => _EmissionSyncPush._tRefSync();
  static TypeReference _kRefSync() => _EmissionSyncPush._kRefSync();
  static Expression _syncBoundary(
    Reference appFailure,
    Expression message,
    String code,
  ) => _EmissionSyncPush._syncBoundary(appFailure, message, code);
  static Code _syncErrBoundaryLeaf(String msg, String code) =>
      _EmissionSyncPush._syncErrBoundaryLeaf(msg, code);
  static Code _syncErrTimeoutLeaf(String msg) =>
      _EmissionSyncPush._syncErrTimeoutLeaf(msg);
  static Code _syncPullBody() => _EmissionSyncPull._syncPullBody();
  static Code _syncPushBody() => _EmissionSyncPull._syncPushBody();
}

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
