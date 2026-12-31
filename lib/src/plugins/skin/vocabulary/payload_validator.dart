/// The payload validator for the skin vocabulary (ZCG-010 / issue #44).
///
/// A [UiPayload] binds a contract node to data and visibility. The validator
/// checks three things against the [UiNodeRegistry]:
///
///  * the `contractId` names a known contract;
///  * every binding URI has a known scheme (`store:`, `ui:`, `domain:`)
///    and a non-empty path;
///  * a `visibleWhen` expression is well-formed (balanced parentheses).
///
/// It is pure Dart — no Flutter, no `nocterm` — so a skin's payload can be
/// audited at generation time without a widget tree.
library;

import 'ui_node_registry.dart';

/// One node payload: the contract it binds plus its data/visibility sources.
class UiPayload {
  /// Creates a payload for [contractId] with optional [binding]/[visibleWhen].
  const UiPayload({required this.contractId, this.binding, this.visibleWhen});

  /// The contract element id this payload targets.
  final String contractId;

  /// The binding URI, e.g. `'store:user.name'`.
  final String? binding;

  /// The visibility expression, e.g. `'user.isLoggedIn'`.
  final String? visibleWhen;
}

/// The outcome of validating one [UiPayload].
class ValidationOutcome {
  /// Creates an outcome from [errors]; [valid] is true when [errors] is empty.
  const ValidationOutcome(this.errors);

  /// The accumulated error messages; empty means [valid].
  final List<String> errors;

  /// Whether the payload passed every check.
  bool get valid => errors.isEmpty;
}

/// Validates [UiPayload]s against a [UiNodeRegistry].
class UiPayloadValidator {
  /// Creates a validator over [registry].
  const UiPayloadValidator({required this.registry});

  /// The vocabulary authority the validator checks against.
  final UiNodeRegistry registry;

  /// The binding schemes a payload may use.
  static const Set<String> knownSchemes = {'store', 'ui', 'domain'};

  /// Validates [payload], returning every violation found.
  ValidationOutcome validate(UiPayload payload) {
    final errors = <String>[];

    if (!registry.knows(payload.contractId)) {
      errors.add('unknown contractId: ${payload.contractId}');
    }

    final binding = payload.binding;
    if (binding != null && binding.isNotEmpty) {
      final colon = binding.indexOf(':');
      if (colon <= 0) {
        errors.add('malformed binding URI (missing scheme): $binding');
      } else {
        final scheme = binding.substring(0, colon);
        final path = binding.substring(colon + 1).trim();
        if (!knownSchemes.contains(scheme)) {
          errors.add('unknown binding scheme: $scheme');
        } else if (path.isEmpty) {
          errors.add('empty binding path: $binding');
        }
      }
    }

    final visibleWhen = payload.visibleWhen;
    if (visibleWhen != null && !_balanced(visibleWhen)) {
      errors.add('malformed visibleWhen: $visibleWhen');
    }

    return ValidationOutcome(errors);
  }

  static bool _balanced(String expression) {
    var depth = 0;
    for (final char in expression.split('')) {
      if (char == '(') {
        depth++;
      } else if (char == ')') {
        depth--;
        if (depth < 0) return false;
      }
    }
    return depth == 0;
  }
}
