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
///
/// Split per issue #2608: the statics of the former `EmissionPatterns` class are
/// top-level functions of this library, grouped across this root and two part
/// files so every hand-written file stays under the 500-LOC module-size ceiling
/// (the ratchet in `test/release/module_size_ceiling_test.dart`).
library;

import 'package:code_builder/code_builder.dart';

import '../builder/code_builder_factory.dart';

part 'emission_helpers_part1.dart';
part 'emission_helpers_part2.dart';

/// One `on <on> catch (<exception>, <stackTrace>) { <body> }` clause of a
/// [tryCatch] try-block.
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

/// The `remotePatches` body: pull the envelope, validate it, and fold the
/// entries into a patch map. Interpolated messages go through
/// [interpolatedStringSource] in Code leaves; the arrow `_send` callback and
/// the spread-map target are exact leaves (code_builder 4.13 has no public
/// arrow-closure Expression builder and its map helper forces const); the
/// rest is AST.
Code _syncPullBody() {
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

  final decodedDecl = declareFinal('decoded', type: refer('Object?')).statement;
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
              Block.of([errBoundaryInterp(patchCorruptMsg, 'sync.pull.patch')]),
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

/// The `Err<...>` / `Ok<...>` result constructor type for the sync JSON
/// transport, with its type arguments.
TypeReference _syncResultType(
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

TypeReference _tRefSync() => TypeReference((b) => b..symbol = 'T');

TypeReference _kRefSync() => TypeReference((b) => b..symbol = 'K');

/// The `AppFailure.boundaryViolation` value with a plain-string message and
/// the canonical empty violations/code — AST, proven by the equivalence
/// test.
Expression _syncBoundary(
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
Code _syncErrBoundaryLeaf(String msg, String code) => Code(
  'return Err<ZfaSyncPull<T, K>, AppFailure>('
  'AppFailure.boundaryViolation(message: $msg, '
  'violations: const <FieldViolation>[], code: \'$code\'));',
);

/// The whole interpolated-message `Err<...>(AppFailure.timeout(...))` return
/// as a Code leaf; the message is built by [interpolatedStringSource].
Code _syncErrTimeoutLeaf(String msg) => Code(
  'return Err<ZfaSyncPull<T, K>, AppFailure>('
  'AppFailure.timeout(message: $msg));',
);

/// `return Err<...>(<value>);` for the pull transport (AST constructor).
Code _syncPullErrFrom(TypeReference errType, Expression value) =>
    errType.call([value]).returned.statement;

// --- sync_http bodies (issue #2501, AC3): the pull/push emitters with the
// interpolated messages, rebuilt as AST. ---
Code syncRemotePatchesBody() => _syncPullBody();

// --- string-interpolation builder (code_builder 4.13 has no interpolation
// AST node; the exact, test-proven alternative) ---
/// The source of an interpolated string literal, built exactly from its
/// segments: a `String` is literal text (escaped for [quote]), an
/// [Expression] interpolates — a bare [Reference] as `$name`, any other
/// expression as `${expr}`. Proven byte-identical by
/// test/core/ast/emission_helpers_interpolation_test.dart.
String interpolatedStringSource(String quote, List<Object> segments) {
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
