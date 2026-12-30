/// The `xray_query_store` + `xray_dispatch_intent` VM bridge (ZCG-012, #63).
///
/// X-Ray answers "what is the running app actually holding?" — not what the
/// source says it should hold. The bridge carries the two questions a v8 app
/// can be asked while it runs:
///
///   * [XrayVmBridge.queryStore] — the LIVE `ZfaStore` records of one entity
///     type, filtered/ordered/sliced by the typed query the app evaluates;
///   * [XrayVmBridge.dispatchIntent] — a `@ZorphyIntent` dispatched through the
///     app's own use case, so the outcome (and any `fromWire` rejection) is the
///     app's real verdict.
///
/// Both travel as ONE JSON payload in, ONE JSON payload out (the probe contract
/// below), evaluated inside the running isolate — the seam-over-VM shape
/// `zfa skin drive` proved, and the only one that works against a
/// reflection-free runtime: there is nothing to reflect on, so the app has to
/// expose the probe itself.
///
/// ## The app-side probe contract
///
/// The app loads a library whose path ends with [kXraySeamLibrarySuffix] and
/// exposes two top-level functions, each taking ONE Dart string literal and
/// returning a JSON string:
///
/// ```dart
/// String zfaXrayQueryStoreJson(String requestJson);
/// String zfaXrayDispatchIntentJson(String requestJson);
/// ```
///
/// A store query request is the typed wire query the kernel already speaks
/// (`ZfaQuery.toWire` / `ZorphyFilter.toWire`):
///
/// ```json
/// {"store":"Product",
///  "where":[{"field":"/price","op":"lt","value":100}],
///  "orderBy":[{"field":"/price","descending":true}],
///  "limit":10,"offset":0}
/// ```
///
/// and its answer is
/// `{"store":"Product","total":12,"records":[{"key":…,"value":{…}}]}`, where
/// `total` is the match count before the `limit`/`offset` slice and each
/// record's `value` is the descriptor's own `toWire` form.
///
/// An intent dispatch request is `{"intent":"AddToCart","arguments":{…}}` and
/// its answer is either `{"intent":"AddToCart","accepted":true,"data":{…}}`,
/// `{"intent":"AddToCart","accepted":true,"pending":true}` for an asynchronous
/// use case a VM-service evaluate cannot await, or
/// `{"intent":"AddToCart","accepted":false,"rejection":"…"}` — the same
/// accepted/rejected split the runtime's intent registry exposes, where a
/// rejection is a `fromWire` verdict rather than a bridge failure.
///
/// Either answer may instead be a structured failure
/// `{"failure":{"code":…,"message":…,"fixHint":…}}` — what the emitted seam
/// renders for every escape — or the legacy `{"error":"…","fixHint":"…"}`
/// string shape, both of which the bridge renders as a [ZfaMisuseError]
/// carrying the code/message and the hint, so an agent gets the app's own
/// remediation instead of a bare stack frame.
library;

import 'dart:convert';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

import 'xray_store_query.dart';

export 'xray_store_query.dart';

part 'xray_vm_bridge.zorphy.dart';

/// The library-file suffix the running app carries its X-Ray probe under.
const String kXraySeamLibrarySuffix = 'zfa_xray.dart';

/// The store-query probe a live app exposes for [XrayVmBridge.queryStore].
const String kXrayQueryStoreProbe = 'zfaXrayQueryStoreJson';

/// The intent-dispatch probe a live app exposes for
/// [XrayVmBridge.dispatchIntent].
const String kXrayDispatchIntentProbe = 'zfaXrayDispatchIntentJson';

/// One library of the target isolate: the [id] the VM service evaluates
/// against and the [uri] a human (and [kXraySeamLibrarySuffix]) recognises.
@ZorphyValue()
class $XrayVmLibrary {
  /// A library reference of a live isolate.
  const $XrayVmLibrary({required this.id, required this.uri});

  /// The VM service object id of the library (`libraries/<n>`).
  final String id;

  /// The library's uri — `package:…` or `file:…`.
  final String uri;
}

/// The VM surface [XrayVmBridge] needs: the target isolate's libraries and one
/// evaluate call per library.
///
/// It is an interface, not a concrete client, so the bridge's behaviour is
/// asserted on a double — a live Dart VM is never a unit-test prerequisite.
abstract interface class XrayVmConnection {
  /// The libraries of the isolate the probe should be evaluated in.
  ///
  /// An implementation returns them in a deterministic order and never throws
  /// for a library it cannot describe.
  Future<List<XrayVmLibrary>> libraries();

  /// Evaluates [expression] in [library] and returns the `String` it produced.
  ///
  /// Throws a [ZfaMisuseError] when THIS library cannot answer (the probe is
  /// not defined there), which the bridge treats as "try the next candidate".
  Future<String> evaluateString({
    required XrayVmLibrary library,
    required String expression,
  });

  /// Releases the transport behind this connection, if one was opened.
  ///
  /// Idempotent: closing a connection that is already closed is not a
  /// failure, and a connection closed here can be reopened by the next call
  /// that needs it.
  Future<void> close();
}

/// The outcome of an [XrayVmBridge.dispatchIntent].
///
/// [accepted] `false` is the app REJECTING the payload (a `fromWire` verdict,
/// carried in [rejection]) — a legitimate answer the app delivered, never a
/// bridge failure. [pending] `true` marks an asynchronous dispatch whose
/// result is not in this answer (a VM-service evaluate cannot await it).
@ZorphyValue()
class $XrayIntentOutcome {
  /// An intent dispatch answer.
  const $XrayIntentOutcome({
    required this.intent,
    required this.accepted,
    this.data,
    this.rejection,
    this.pending,
  });

  /// The intent the app dispatched.
  final String intent;

  /// Whether the app decoded and accepted the intent.
  final bool accepted;

  /// The use case's result data, when the app reported any.
  final Map<String, Object?>? data;

  /// Why the app rejected the payload, when [accepted] is `false`.
  final String? rejection;

  /// Whether the app dispatched the intent asynchronously — the use case
  /// returned a `Future`, which a VM-service evaluate cannot await, so the
  /// probe answers `pending: true` and the result is not in this answer.
  final bool? pending;
}

/// The tool JSON spelling of [XrayIntentOutcome].
extension XrayIntentOutcomeJson on XrayIntentOutcome {
  /// The tool result.
  Map<String, Object?> toToolJson() => {
    'intent': intent,
    'accepted': accepted,
    if (data != null) 'data': data,
    if (rejection != null) 'rejection': rejection,
    if (pending != null) 'pending': pending,
  };
}

/// Queries a live app's `ZfaStore` records and dispatches its intents over the
/// Dart VM service (ZCG-012, #63).
final class XrayVmBridge {
  /// A bridge over [connection], matching the probe library by
  /// [seamLibrarySuffix] (defaults to [kXraySeamLibrarySuffix]).
  XrayVmBridge({
    required this.connection,
    String seamLibrarySuffix = kXraySeamLibrarySuffix,
  }) : _seamSuffix = seamLibrarySuffix;

  final XrayVmConnection connection;
  final String _seamSuffix;

  /// Releases the VM connection this bridge asks. Call it when the server
  /// that owns the bridge shuts down, so the socket does not outlive the
  /// session.
  Future<void> close() => connection.close();

  /// The LIVE `ZfaStore` records [query] selects.
  ///
  /// Throws a [ZfaMisuseError] when the app carries no probe library, when no
  /// candidate library can answer, and when an answer is not the documented
  /// JSON object — never a silently-empty result.
  Future<XrayStoreQueryResult> queryStore(XrayStoreQuery query) async {
    final answer = await _ask(kXrayQueryStoreProbe, query.toToolJson());
    final records = answer['records'];
    if (records is! List) {
      throw ZfaMisuseError(
        'the X-Ray store answer carries no "records" list: '
        '${_brief(jsonEncode(answer))}',
        fixHint:
            'answer the probe with {"store":…,"total":…,"records":[{"key":…,'
            '"value":{…}}]}',
      );
    }
    final decoded = <XrayStoreRecord>[];
    for (final entry in records) {
      if (entry is! Map) {
        throw ZfaMisuseError(
          'the X-Ray store answer carries a ${entry.runtimeType} record, '
          'not an object',
          fixHint:
              'encode each record as {"key":…,"value":{…}} — the app\'s '
              'descriptor toWire form',
        );
      }
      final value = entry['value'];
      if (value != null && value is! Map<String, Object?>) {
        throw ZfaMisuseError(
          'the X-Ray store answer carries a ${value.runtimeType} record '
          'value, not an object',
          fixHint:
              'encode each record value as the descriptor toWire object, '
              'e.g. {"key":…,"value":{…}}',
        );
      }
      decoded.add(
        XrayStoreRecord(
          key: entry['key'],
          value: value is Map<String, Object?> ? value : const {},
        ),
      );
    }
    final store = answer['store'];
    final total = answer['total'];
    return XrayStoreQueryResult(
      store: store is String ? store : query.store,
      total: total is int ? total : decoded.length,
      records: decoded,
    );
  }

  /// Dispatches [intent] with [arguments] in the live app.
  ///
  /// The app decodes the arguments through the intent's `fromWire` and runs the
  /// matching use case, so a malformed payload comes back as an
  /// [XrayIntentOutcome] with `accepted == false` — the app's verdict — while a
  /// VM/probe failure is a [ZfaMisuseError].
  Future<XrayIntentOutcome> dispatchIntent({
    required String intent,
    Map<String, Object?> arguments = const {},
  }) async {
    final name = intent.trim();
    if (name.isEmpty) {
      throw const ZfaMisuseError(
        'an intent dispatch needs the intent name',
        fixHint:
            'pass the @ZorphyIntent class name the app registers, e.g. '
            '"AddToCart"; its fromWire decoder validates the arguments',
      );
    }
    final answer = await _ask(kXrayDispatchIntentProbe, {
      'intent': name,
      'arguments': arguments,
    });
    final accepted = answer['accepted'];
    if (accepted is! bool) {
      throw ZfaMisuseError(
        'the X-Ray intent answer carries no boolean "accepted" verdict: '
        '${_brief(jsonEncode(answer))}',
        fixHint:
            'answer the probe with {"intent":…,"accepted":true,"data":{…}} or '
            '{"intent":…,"accepted":false,"rejection":"…"}',
      );
    }
    final data = answer['data'];
    final rejection = answer['rejection'];
    final pending = answer['pending'];
    final answered = answer['intent'];
    return XrayIntentOutcome(
      intent: answered is String ? answered : name,
      accepted: accepted,
      data: data is Map<String, Object?> ? data : null,
      rejection: rejection is String ? rejection : null,
      pending: pending is bool ? pending : null,
    );
  }

  /// The library-file suffix the running app carries its X-Ray probe under.
  static const String seamLibrarySuffix = kXraySeamLibrarySuffix;

  /// Evaluates [probe] with [payload] in the live app and returns the decoded
  /// JSON object it answered.
  ///
  /// This is the generic seam the tree/diff handlers build on: a probe beyond
  /// the fixed store/intent pair (e.g. the widget-tree probe) travels the same
  /// one-JSON-in/one-JSON-out contract, so a malformed answer is a
  /// [ZfaMisuseError] here rather than a crash in a handler.
  Future<Map<String, Object?>> evaluate(
    String probe,
    Map<String, Object?> payload,
  ) => _ask(probe, payload);

  /// Evaluates [probe] with [payload] in the first seam library that answers.
  ///
  /// Every candidate is tried in uri order so the same VM always picks the same
  /// library; a candidate that refuses is collected and the aggregate failure
  /// names all of them.
  Future<Map<String, Object?>> _ask(
    String probe,
    Map<String, Object?> payload,
  ) async {
    final libraries = await _seamLibraries();
    final expression = '$probe(${_dartStringLiteral(jsonEncode(payload))})';
    final refusals = <String>[];
    for (final library in libraries) {
      final String answer;
      try {
        answer = await connection.evaluateString(
          library: library,
          expression: expression,
        );
      } on ZfaMisuseError catch (error) {
        refusals.add('${library.uri}: ${error.message}');
        continue;
      }
      return _decode(probe, library, answer);
    }
    throw ZfaMisuseError(
      'no X-Ray seam library could answer $probe: ${refusals.join('; ')}',
      fixHint:
          'expose $probe as a top-level function in the library ending '
          '"$_seamSuffix" and run the app in a debug/JIT VM that '
          'serves the VM service protocol',
    );
  }

  /// The probe libraries of the target isolate, seam-first and uri-sorted.
  Future<List<XrayVmLibrary>> _seamLibraries() async {
    final all = await connection.libraries();
    final seam =
        all.where((library) => library.uri.endsWith(_seamSuffix)).toList()
          ..sort((a, b) => a.uri.compareTo(b.uri));
    if (seam.isEmpty) {
      throw ZfaMisuseError(
        'the running app carries no X-Ray probe library (a library ending '
        '"$_seamSuffix") among ${all.length} loaded libraries',
        fixHint:
            'run the app with the v8 X-Ray probe enabled — the generated '
            'zfa_xray library exposing $kXrayQueryStoreProbe and '
            '$kXrayDispatchIntentProbe over the app ZfaStore and its intents',
      );
    }
    return seam;
  }

  /// Decodes one probe answer, rendering an app-side error payload as the
  /// misuse error it is.
  Map<String, Object?> _decode(
    String probe,
    XrayVmLibrary library,
    String answer,
  ) {
    final Object? decoded;
    try {
      decoded = jsonDecode(answer);
    } on FormatException catch (error) {
      throw ZfaMisuseError(
        '$probe in ${library.uri} answered something that is not JSON: '
        '${_brief(answer)} (${error.message})',
        fixHint: 'answer the probe with jsonEncode of the documented object',
      );
    }
    if (decoded is! Map<String, Object?>) {
      throw ZfaMisuseError(
        '$probe in ${library.uri} must answer a JSON object, got '
        '${_brief(answer)}',
        fixHint:
            'answer the probe with a JSON object — {"records":[…]} for a store '
            'query, {"accepted":…} for an intent dispatch',
      );
    }
    // The emitted seam answers every escape as {"failure": <toWire>} with a
    // code and a message; the legacy "error" string shape is still tolerated.
    final failure = decoded['failure'];
    if (failure is Map<String, Object?>) {
      final message = failure['message'];
      final code = failure['code'];
      final hint = failure['fixHint'];
      throw ZfaMisuseError(
        '$probe in ${library.uri} refused: '
        '${message is String && message.isNotEmpty ? message : jsonEncode(failure)}'
        '${code is String && code.isNotEmpty ? ' [$code]' : ''}',
        fixHint: hint is String && hint.isNotEmpty
            ? hint
            : 'fix the app-side probe failure the message names, then retry',
      );
    }
    final error = decoded['error'];
    if (error is String) {
      final hint = decoded['fixHint'];
      throw ZfaMisuseError(
        '$probe in ${library.uri} refused: $error',
        fixHint: hint is String && hint.isNotEmpty
            ? hint
            : 'fix the app-side probe failure the message names, then retry',
      );
    }
    return decoded;
  }
}

/// Quotes [value] as ONE single-quoted Dart string literal, so a store name or
/// an intent argument can never escape the expression the VM evaluates.
String _dartStringLiteral(String value) {
  final escaped = value
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$')
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r');
  return "'$escaped'";
}

/// [value] on one line, at most 200 characters — an answer that must not flood
/// a tool result with a whole store.
String _brief(String value) {
  final oneLine = value.replaceAll('\n', ' ').trim();
  return oneLine.length <= 200 ? oneLine : '${oneLine.substring(0, 200)}…';
}
