/// The live-store query vocabulary of the X-Ray VM bridge.
///
/// Split out of `xray_vm_bridge.dart` (module-size ceiling): these are the
/// wire-shaped request/answer models the probe carries, independent of the VM
/// transport that evaluates them.
library;

import 'dart:convert';

import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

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
      _validatePredicate(entry);
    }
    return entries;
  }

  /// Validates one predicate wire entry: the op first — the logical ops carry
  /// their structure instead of a field pointer — then, for a leaf, the field
  /// JSON pointer. Recursive: `and`/`or` validate every entry of their
  /// `filters` and `not` its `filter`, so a malformed nested predicate is
  /// rejected here and never reaches the app.
  static void _validatePredicate(Map<String, Object?> entry) {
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
    switch (op) {
      case 'and' || 'or':
        final filters = entry['filters'];
        if (filters is! List || filters.isEmpty) {
          throw ZfaMisuseError(
            '"where" entry ${jsonEncode(entry)} with op "$op" needs a '
            'non-empty "filters" list',
            fixHint:
                'write the group as {"op":"$op","filters":[{…},{…}]} with '
                'one predicate object per entry',
          );
        }
        for (final filter in filters) {
          if (filter is! Map<String, Object?>) {
            throw ZfaMisuseError(
              '"where" entry ${jsonEncode(entry)} with op "$op" carries a '
              '${filter.runtimeType} in "filters", not a predicate object',
              fixHint:
                  'each "filters" entry is one predicate object, e.g. '
                  '{"field":"/price","op":"lt","value":100}',
            );
          }
          _validatePredicate(filter);
        }
      case 'not':
        final filter = entry['filter'];
        if (filter is! Map<String, Object?> || filter.isEmpty) {
          throw ZfaMisuseError(
            '"where" entry ${jsonEncode(entry)} with op "not" needs a '
            'non-empty "filter" object',
            fixHint:
                'write it as {"op":"not","filter":{"field":"/x","op":"eq",'
                '"value":1}}',
          );
        }
        _validatePredicate(filter);
      default:
        final field = entry['field'];
        if (field is! String || !field.startsWith('/')) {
          throw ZfaMisuseError(
            '"where" entry ${jsonEncode(entry)} needs a field JSON pointer',
            fixHint:
                'name the field as the generated descriptor points it, '
                'e.g. {"field":"/price","op":"lt","value":100}',
          );
        }
    }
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
