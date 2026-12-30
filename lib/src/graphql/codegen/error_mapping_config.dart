import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/spec_library.dart';

/// Configuration for mapping GraphQL union error variants to the kernel's
/// `AppFailure` taxonomy.
///
/// ```json
/// // .zfa.json
/// {
///   "graphql": {
///     "errorMapping": {
///       "global": {
///         "InsufficientStockError": "business",
///         "NoActiveOrderError": "session",
///         "*Error": "unknown"
///       },
///       "perOperation": {
///         "addItemToOrder": {
///           "NegativeQuantityError": "validation"
///         }
///       }
///     }
///   }
/// }
/// ```
///
/// A variant is treated as an error unless its category is `success`.
/// Unmapped variants whose name ends in `Error` fall back to the wildcard
/// `*Error` category (or `unknown`); every other unmapped variant is a
/// success variant.
class ErrorMappingConfig {
  ErrorMappingConfig({
    this.globalMappings = const {},
    this.perOperationMappings = const {},
  });

  /// Global error code → AppFailure category mapping. Keys are GraphQL type
  /// names (e.g. `InsufficientStockError`); values are failure categories:
  /// `success`, `business`, `session`, `validation`, `network`, `unknown`.
  final Map<String, String> globalMappings;

  /// Per-operation override mappings. The outer key is the GraphQL field
  /// name (e.g. `addItemToOrder`).
  final Map<String, Map<String, String>> perOperationMappings;

  /// Parses `.zfa.json` (any JSON with a `graphql.errorMapping` section).
  ///
  /// Throws [FormatException] on a malformed section — a non-object
  /// `graphql`/`errorMapping` node, a per-operation entry that is not an
  /// object, or a category that is not a string — instead of a raw
  /// [TypeError], so a bad config names the offending path.
  factory ErrorMappingConfig.fromZfaConfig(Map<String, Object?> json) {
    final graphql = json['graphql'];
    if (graphql != null && graphql is! Map) {
      throw const FormatException(
        'The .zfa.json "graphql" section must be a JSON object.',
      );
    }
    final errorMapping = graphql is Map
        ? Map<String, Object?>.from(graphql)
        : <String, Object?>{};
    final errorMappingRaw = errorMapping['errorMapping'];
    if (errorMappingRaw != null && errorMappingRaw is! Map) {
      throw const FormatException(
        'graphql.errorMapping must be a JSON object.',
      );
    }
    final errorMappingMap = errorMappingRaw is Map
        ? Map<String, Object?>.from(errorMappingRaw)
        : <String, Object?>{};

    final globalRaw = errorMappingMap['global'];
    final global = globalRaw is Map
        ? _stringMap(globalRaw, 'graphql.errorMapping.global')
        : <String, String>{};

    final perOp = <String, Map<String, String>>{};
    final perOpRaw = errorMappingMap['perOperation'];
    if (perOpRaw is Map) {
      for (final entry in perOpRaw.entries) {
        final raw = entry.value;
        if (raw is! Map) {
          throw FormatException(
            'graphql.errorMapping.perOperation["${entry.key}"] must be a '
            'JSON object mapping error type names to categories.',
          );
        }
        perOp[entry.key.toString()] = _stringMap(
          raw,
          'graphql.errorMapping.perOperation["${entry.key}"]',
        );
      }
    }

    return ErrorMappingConfig(
      globalMappings: global,
      perOperationMappings: perOp,
    );
  }

  /// Reads [raw] as a GraphQL-name → category map, throwing [FormatException]
  /// naming [path] when a value is not a string category, instead of a raw
  /// [TypeError] from an unchecked cast.
  static Map<String, String> _stringMap(
    Map<Object?, Object?> raw,
    String path,
  ) {
    final result = <String, String>{};
    for (final entry in raw.entries) {
      final value = entry.value;
      if (value is! String) {
        throw FormatException(
          '$path["${entry.key}"] must be a string category, got: $value.',
        );
      }
      result[entry.key.toString()] = value;
    }
    return result;
  }

  /// The failure category for [errorTypeName] in [operationName].
  ///
  /// Resolution order: the per-operation override, the global mapping, the
  /// wildcard `*Error` pattern (only for `Error`-suffixed names), then
  /// `unknown` for error-suffixed names and `success` otherwise.
  String getCategory(String errorTypeName, {String? operationName}) {
    if (operationName != null) {
      final opMap = perOperationMappings[operationName];
      if (opMap != null) {
        final category = opMap[errorTypeName];
        if (category != null) return category;
      }
    }

    final globalCategory = globalMappings[errorTypeName];
    if (globalCategory != null) return globalCategory;

    if (errorTypeName.endsWith('Error')) {
      return globalMappings['*Error'] ?? 'unknown';
    }

    return 'success';
  }

  /// Whether [typeName] maps as an error (any category other than
  /// `success`).
  bool isError(String typeName, {String? operationName}) =>
      getCategory(typeName, operationName: operationName) != 'success';

  /// Builds the `AppFailure` construction expression for [errorTypeName].
  ///
  /// Categories: `business`/`validation` → `AppFailure.boundaryViolation`,
  /// `session` → `AppFailure.policyDenied`, `network` → `AppFailure.network`,
  /// everything else → `AppFailure.unexpected`. The GraphQL error type name
  /// is preserved as the failure's `code` so callers can distinguish
  /// `InsufficientStockError` from `NegativeQuantityError`. The expression is
  /// emitted with `code_builder` — never a hand-built string.
  Expression toFailureCode(
    String errorTypeName, {
    String? message,
    String? operationName,
  }) {
    final category = getCategory(errorTypeName, operationName: operationName);
    final resolvedMessage = message ?? errorTypeName;
    final factory = switch (category) {
      'business' || 'validation' => 'boundaryViolation',
      'session' => 'policyDenied',
      'network' => 'network',
      _ => 'unexpected',
    };
    final args = <String, Expression>{
      'message': literalString(resolvedMessage),
      'code': literalString(errorTypeName),
      // `boundaryViolation` requires the violations list (zuraffa_core
      // 8.0.0-dev.72); omitting it made the emitted call uncompilable. The
      // other categories have no such parameter, so it is passed only here.
      if (factory == 'boundaryViolation')
        'violations': literalConstList(
          [],
          refer('FieldViolation', SpecUrls.zuraffaCore),
        ),
    };
    return refer(
      'AppFailure',
      SpecUrls.zuraffaCore,
    ).property(factory).call([], args);
  }
}
