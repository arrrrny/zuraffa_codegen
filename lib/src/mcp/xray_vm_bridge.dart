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
/// its answer is either `{"intent":"AddToCart","accepted":true,"data":{…}}` or
/// `{"intent":"AddToCart","accepted":false,"rejection":"…"}` — the same
/// accepted/rejected split the runtime's intent registry exposes, where a
/// rejection is a `fromWire` verdict rather than a bridge failure.
///
/// Either answer may instead be `{"error":"…","fixHint":"…"}`, which the bridge
/// renders as a [ZfaMisuseError] carrying that hint, so an agent gets the app's
/// own remediation instead of a bare stack frame.
library;

import 'dart:convert';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

part 'xray_vm_bridge.zorphy.dart';

/// The library-file suffix the running app carries its X-Ray probe under.
const String kXraySeamLibrarySuffix = 'zfa_xray.dart';

/// The store-query probe a live app exposes for [XrayVmBridge.queryStore].
const String kXrayQueryStoreProbe = 'zfaXrayQueryStoreJson';

/// The intent-dispatch probe a live app exposes for
/// [XrayVmBridge.dispatchIntent].
const String kXrayDispatchIntentProbe = 'zfaXrayDispatchIntentJson';

/// The predicate ops a store query may carry — exactly the ones
/// `ZorphyFilter.toWire` emits, so a typo is rejected here instead of silently
/// matching nothing in the app.
const Set<String> kXrayFilterOps = {
  'eq',
  'neq',
  'in',
  'isNull',
  'isNotNull',
  'lt',
  'lte',
  'gt',
  'gte',
  'contains',
  'startsWith',
  'and',
  'or',
  'not',
  'nested',
};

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

/// A live `ZfaStore` query, in the wire form the app evaluates.
///
/// [where] and [orderBy] hold the kernel's own predicate/ordering wire maps
/// (`{'field': '/price', 'op': 'lt', 'value': 100}` and
/// `{'field': '/price', 'descending': true}`), so the app reconstructs a typed
/// `ZfaQuery` through `fromWire` without inventing a second vocabulary.
final class XrayStoreQuery {
  /// A query over one entity type, optionally filtered, ordered and sliced.
  XrayStoreQuery({
    required this.store,
    List<Map<String, Object?>>? where,
    List<Map<String, Object?>>? orderBy,
    this.limit,
    this.offset,
  }) : where = List<Map<String, Object?>>.unmodifiable(where ?? const []),
       orderBy = List<Map<String, Object?>>.unmodifiable(orderBy ?? const []);

  /// Parses untrusted `xray_query_store` arguments into a validated query.
  ///
  /// Every rejection is a [ZfaMisuseError] naming the fix: an unknown predicate
  /// op, a field that is not a JSON pointer, a negative slice and a missing
  /// store name all fail BEFORE the app is asked, so a malformed request can
  /// never reach a live store.
  factory XrayStoreQuery.parse(Map<String, Object?> arguments) {
    final store = arguments['store'];
    if (store is! String || store.trim().isEmpty) {
      throw const ZfaMisuseError(
        '"store" must be the entity type name to query',
        fixHint: 'pass the entity type name, e.g. {"store":"Product"}',
      );
    }
    return XrayStoreQuery(
      store: store.trim(),
      where: _predicates(arguments['where']),
      orderBy: _orderings(arguments['orderBy']),
      limit: _slice(arguments['limit'], 'limit'),
      offset: _slice(arguments['offset'], 'offset'),
    );
  }

  /// The entity type name whose live records are queried.
  final String store;

  /// The predicates every returned record satisfies (logical AND).
  final List<Map<String, Object?>> where;

  /// The orderings applied in sequence.
  final List<Map<String, Object?>> orderBy;

  /// The maximum number of records the app returns, or `null` for no cap.
  final int? limit;

  /// The number of leading matches the app skips, or `null` for none.
  final int? offset;

  /// The probe request payload: only the keys this query actually sets, so a
  /// predicate-free query asks the app for the whole store.
  Map<String, Object?> toToolJson() => {
    'store': store,
    if (where.isNotEmpty) 'where': where,
    if (orderBy.isNotEmpty) 'orderBy': orderBy,
    if (limit != null) 'limit': limit,
    if (offset != null) 'offset': offset,
  };

  static List<Map<String, Object?>> _predicates(Object? raw) {
    final entries = _maps(raw, 'where');
    for (final entry in entries) {
      final field = entry['field'];
      if (field is! String || !field.startsWith('/')) {
        throw ZfaMisuseError(
          '"where" entry ${jsonEncode(entry)} needs a field JSON pointer',
          fixHint:
              'name the field as the generated descriptor points it, '
              'e.g. {"field":"/price","op":"lt","value":100}',
        );
      }
      final op = entry['op'];
      if (op is! String || !kXrayFilterOps.contains(op)) {
        throw ZfaMisuseError(
          '"where" entry ${jsonEncode(entry)} carries the unknown op "$op"',
          fixHint:
              'use the op the Zorphy filter emits: "eq" is equality, "lt" is '
              'less-than, "lte"/"gt"/"gte" complete the range, "contains"/'
              '"startsWith" are string tests, "isNull"/"isNotNull" take no '
              'value; allowed ops: ${kXrayFilterOps.join(', ')}',
        );
      }
    }
    return entries;
  }

  static List<Map<String, Object?>> _orderings(Object? raw) {
    final entries = _maps(raw, 'orderBy');
    for (final entry in entries) {
      final field = entry['field'];
      if (field is! String || !field.startsWith('/')) {
        throw ZfaMisuseError(
          '"orderBy" entry ${jsonEncode(entry)} needs a field JSON pointer',
          fixHint:
              'name the field as the generated descriptor points it, '
              'e.g. {"field":"/price","descending":true}',
        );
      }
      final descending = entry['descending'];
      if (descending != null && descending is! bool) {
        throw ZfaMisuseError(
          '"orderBy" entry ${jsonEncode(entry)} carries a non-boolean '
          '"descending"',
          fixHint:
              'pass true for a descending ordering, false (or omit) for '
              'ascending',
        );
      }
    }
    return entries;
  }

  static List<Map<String, Object?>> _maps(Object? raw, String key) {
    if (raw == null) return const [];
    if (raw is! List) {
      throw ZfaMisuseError(
        '"$key" must be a list of predicate objects',
        fixHint:
            'pass a list, e.g. "$key":[{"field":"/price","op":"lt",'
            '"value":100}]',
      );
    }
    final maps = <Map<String, Object?>>[];
    for (final entry in raw) {
      if (entry is! Map<String, Object?>) {
        throw ZfaMisuseError(
          '"$key" entries must be objects, got ${entry.runtimeType}',
          fixHint:
              'each entry names a field pointer and an op, e.g. '
              '{"field":"/price","op":"lt","value":100}',
        );
      }
      maps.add(entry);
    }
    return maps;
  }

  static int? _slice(Object? raw, String key) {
    if (raw == null) return null;
    if (raw is! int || raw < 0) {
      throw ZfaMisuseError(
        '"$key" must be a non-negative integer, got ${jsonEncode(raw)}',
        fixHint: 'pass a whole number of records, e.g. "$key": 10',
      );
    }
    return raw;
  }
}

/// One live record a store query returned: the principal [key] as the store
/// keeps it and the entity's wire [value].
final class XrayStoreRecord {
  /// A record of a live store bucket.
  const XrayStoreRecord({required this.key, required this.value});

  /// The principal key of the stored document, JSON-safe.
  final Object? key;

  /// The stored entity in its descriptor's `toWire` form.
  final Map<String, Object?> value;

  /// The record as the tool result carries it.
  Map<String, Object?> toJson() => {'key': key, 'value': value};
}

/// The outcome of an [XrayVmBridge.queryStore]: the live records plus the
/// match [total] the app counted before slicing.
final class XrayStoreQueryResult {
  /// A store query answer.
  const XrayStoreQueryResult({
    required this.store,
    required this.total,
    required this.records,
  });

  /// The entity type name the app answered for.
  final String store;

  /// The match count before the `limit`/`offset` slice.
  final int total;

  /// The records in the app's own order.
  final List<XrayStoreRecord> records;

  /// The tool result: `count` is what this answer carries, `total` what the
  /// store matched.
  Map<String, Object?> toJson() => {
    'store': store,
    'total': total,
    'count': records.length,
    'records': [for (final record in records) record.toJson()],
  };
}

/// The outcome of an [XrayVmBridge.dispatchIntent].
///
/// [accepted] `false` is the app REJECTING the payload (a `fromWire` verdict,
/// carried in [rejection]) — a legitimate answer the app delivered, never a
/// bridge failure.
@ZorphyValue()
class $XrayIntentOutcome {
  /// An intent dispatch answer.
  const $XrayIntentOutcome({
    required this.intent,
    required this.accepted,
    this.data,
    this.rejection,
  });

  /// The intent the app dispatched.
  final String intent;

  /// Whether the app decoded and accepted the intent.
  final bool accepted;

  /// The use case's result data, when the app reported any.
  final Map<String, Object?>? data;

  /// Why the app rejected the payload, when [accepted] is `false`.
  final String? rejection;
}

/// The tool JSON spelling of [XrayIntentOutcome].
extension XrayIntentOutcomeJson on XrayIntentOutcome {
  /// The tool result.
  Map<String, Object?> toToolJson() => {
    'intent': intent,
    'accepted': accepted,
    if (data != null) 'data': data,
    if (rejection != null) 'rejection': rejection,
  };
}

/// Queries a live app's `ZfaStore` records and dispatches its intents over the
/// Dart VM service (ZCG-012, #63).
final class XrayVmBridge {
  /// A bridge over [connection], matching the probe library by
  /// [seamLibrarySuffix] (override it only for a hand-hosted seam).
  XrayVmBridge({
    required XrayVmConnection connection,
    String seamLibrarySuffix = kXraySeamLibrarySuffix,
  }) : _connection = connection,
       _seamLibrarySuffix = seamLibrarySuffix;

  final XrayVmConnection _connection;
  final String _seamLibrarySuffix;

  /// Releases the VM connection this bridge asks. Call it when the server
  /// that owns the bridge shuts down, so the socket does not outlive the
  /// session.
  Future<void> close() => _connection.close();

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
    final answered = answer['intent'];
    return XrayIntentOutcome(
      intent: answered is String ? answered : name,
      accepted: accepted,
      data: data is Map<String, Object?> ? data : null,
      rejection: rejection is String ? rejection : null,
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
        answer = await _connection.evaluateString(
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
          '"$_seamLibrarySuffix" and run the app in a debug/JIT VM that '
          'serves the VM service protocol',
    );
  }

  /// The probe libraries of the target isolate, seam-first and uri-sorted.
  Future<List<XrayVmLibrary>> _seamLibraries() async {
    final all = await _connection.libraries();
    final seam =
        all
            .where((library) => library.uri.endsWith(_seamLibrarySuffix))
            .toList()
          ..sort((a, b) => a.uri.compareTo(b.uri));
    if (seam.isEmpty) {
      throw ZfaMisuseError(
        'the running app carries no X-Ray probe library (a library ending '
        '"$_seamLibrarySuffix") among ${all.length} loaded libraries',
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
