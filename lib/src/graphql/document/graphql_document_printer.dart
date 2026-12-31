import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'graphql_document.dart';

/// Prints a parsed operation back to a canonical GraphQL document, and
/// hashes it for Automatic Persisted Queries.
///
/// The printed text is what the emitted `GraphqlOperation.document` carries:
/// two-space indentation, one selection per line, arguments in source order,
/// and every fragment the operation references (transitively, first reference
/// first, each once) appended after it. Stable input → byte-identical output,
/// so the SHA-256 is a stable persisted-query identity.
abstract final class GraphqlDocumentPrinter {
  /// The operation plus its fragment closure.
  ///
  /// Throws [GraphqlDocumentError] naming a spread whose fragment the
  /// document never declares.
  static String print(
    GraphqlOperationNode operation,
    Map<String, GraphqlFragmentNode> fragments,
  ) {
    final lines = <String>[];
    _printOperation(lines, operation);
    final emitted = <String>{};
    _printReferencedFragments(lines, operation.selection, fragments, emitted);
    return '${lines.join('\n')}\n';
  }

  /// The lowercase hex SHA-256 of [document]'s UTF-8 bytes.
  ///
  /// This is the APQ hash the server keys a persisted query by: the same
  /// digest the runtime computes with
  /// `GraphqlPersistedQuery.sha256Hex(document)`.
  static String apqHash(String document) =>
      sha256.convert(utf8.encode(document)).toString();

  static void _printOperation(List<String> lines, GraphqlOperationNode op) {
    final variables = op.variables.isEmpty
        ? ''
        : '(${op.variables.map(_printVariable).join(', ')})';
    final directives = op.directives.isEmpty
        ? ''
        : ' ${op.directives.join(' ')}';
    lines.add('${op.kind.name} ${op.name}$variables$directives {');
    _printSelectionSet(lines, op.selection, 1);
    lines.add('}');
  }

  static String _printVariable(GraphqlVariableNode variable) {
    final defaultValue = variable.defaultValue;
    return '\$${variable.name}: ${variable.type}'
        '${defaultValue == null ? '' : ' = $defaultValue'}';
  }

  static void _printSelectionSet(
    List<String> lines,
    GraphqlSelectionSet set,
    int depth,
  ) {
    final indent = '  ' * depth;
    for (final selection in set.selections) {
      switch (selection) {
        case GraphqlFieldNode():
          final alias = selection.alias == null ? '' : '${selection.alias}: ';
          final arguments = selection.arguments.isEmpty
              ? ''
              : '(${selection.arguments.entries.map((e) => '${e.key}: ${e.value}').join(', ')})';
          final directives = selection.directives.isEmpty
              ? ''
              : ' ${selection.directives.join(' ')}';
          final nested = selection.selection;
          if (nested == null) {
            lines.add('$indent$alias${selection.name}$arguments$directives');
          } else {
            lines.add('$indent$alias${selection.name}$arguments$directives {');
            _printSelectionSet(lines, nested, depth + 1);
            lines.add('$indent}');
          }
        case GraphqlFragmentSpreadNode():
          final directives = selection.directives.isEmpty
              ? ''
              : ' ${selection.directives.join(' ')}';
          lines.add('$indent...${selection.name}$directives');
        case GraphqlInlineFragmentNode():
          final condition = selection.onType.isEmpty
              ? ''
              : ' on ${selection.onType}';
          final directives = selection.directives.isEmpty
              ? ''
              : ' ${selection.directives.join(' ')}';
          lines.add('$indent...$condition$directives {');
          _printSelectionSet(lines, selection.selection, depth + 1);
          lines.add('$indent}');
      }
    }
  }

  static void _printReferencedFragments(
    List<String> lines,
    GraphqlSelectionSet selection,
    Map<String, GraphqlFragmentNode> fragments,
    Set<String> emitted,
  ) {
    for (final name in _spreadNames(selection)) {
      if (!emitted.add(name)) continue;
      final fragment = fragments[name];
      if (fragment == null) {
        throw GraphqlDocumentError(
          "Fragment '$name' is spread but never declared.",
        );
      }
      lines.add('');
      final fragmentDirectives = fragment.directives.isEmpty
          ? ''
          : ' ${fragment.directives.join(' ')}';
      lines.add(
        'fragment ${fragment.name} on ${fragment.onType}$fragmentDirectives {',
      );
      _printSelectionSet(lines, fragment.selection, 1);
      lines.add('}');
      _printReferencedFragments(lines, fragment.selection, fragments, emitted);
    }
  }

  /// The fragment names spread in [selection], in first-reference order,
  /// including spreads inside inline fragments.
  static List<String> _spreadNames(GraphqlSelectionSet selection) {
    final names = <String>[];
    for (final node in selection.selections) {
      switch (node) {
        case GraphqlFragmentSpreadNode():
          names.add(node.name);
        case GraphqlInlineFragmentNode():
          names.addAll(_spreadNames(node.selection));
        case GraphqlFieldNode():
          final nested = node.selection;
          if (nested != null) names.addAll(_spreadNames(nested));
      }
    }
    return names;
  }
}
