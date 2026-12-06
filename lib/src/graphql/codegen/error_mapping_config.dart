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
  factory ErrorMappingConfig.fromJson(Map<String, dynamic> json) {
    final graphql = json['graphql'];
    if (graphql != null && graphql is! Map) {
      throw const FormatException(
        'The .zfa.json "graphql" section must be a JSON object.',
      );
    }
    final errorMapping = graphql is Map
        ? Map<String, dynamic>.from(graphql)
        : <String, dynamic>{};
    final errorMappingRaw = errorMapping['errorMapping'];
    final errorMappingMap = errorMappingRaw is Map
        ? Map<String, dynamic>.from(errorMappingRaw)
        : <String, dynamic>{};

    final globalRaw = errorMappingMap['global'];
    final global = globalRaw is Map
        ? Map<String, String>.from(globalRaw)
        : <String, String>{};

    final perOp = <String, Map<String, String>>{};
    final perOpRaw = errorMappingMap['perOperation'];
    if (perOpRaw is Map) {
      for (final entry in perOpRaw.entries) {
        perOp[entry.key.toString()] = Map<String, String>.from(
          entry.value as Map,
        );
      }
    }

    return ErrorMappingConfig(
      globalMappings: global,
      perOperationMappings: perOp,
    );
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
    return refer('AppFailure', SpecUrls.zuraffaCore).property(factory).call(
      [],
      {
        'message': literalString(resolvedMessage),
        'code': literalString(errorTypeName),
      },
    );
  }
}
