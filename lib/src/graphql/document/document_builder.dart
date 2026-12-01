/// Builds GraphQL query/mutation/subscription documents and fragments from
/// operation metadata.
///
/// ```dart
/// const builder = DocumentBuilder();
/// final doc = builder.buildQuery(
///   operationName: 'GetProduct',
///   fieldName: 'product',
///   fields: ['id', 'name'],
///   args: {'id': 'String!'},
/// );
/// ```
class DocumentBuilder {
  const DocumentBuilder();

  /// Builds a query document string.
  String buildQuery({
    required String operationName,
    required String fieldName,
    required List<String> fields,
    Map<String, String>? args,
    List<String>? fragments,
  }) {
    final hasArgs = args != null && args.isNotEmpty;
    final lines = <String>[
      'query $operationName${hasArgs ? _buildArgs(args) : ''} {',
      '  $fieldName${hasArgs ? _buildArgValues(args) : ''} {',
      ...fields.map((field) => '    $field'),
      '  }',
      '}',
      ...?fragments,
    ];
    return '${lines.join('\n')}\n';
  }

  /// Builds a mutation document string.
  String buildMutation({
    required String operationName,
    required String fieldName,
    required List<String> fields,
    required Map<String, String> inputVars,
  }) {
    final hasVars = inputVars.isNotEmpty;
    final lines = <String>[
      'mutation $operationName${hasVars ? _buildVars(inputVars) : ''} {',
      '  $fieldName${hasVars ? _buildVarUses(inputVars) : ''} {',
      ...fields.map((field) => '    $field'),
      '  }',
      '}',
    ];
    return '${lines.join('\n')}\n';
  }

  /// Builds a subscription document string.
  String buildSubscription({
    required String operationName,
    required String fieldName,
    required List<String> fields,
    Map<String, String>? args,
  }) {
    final hasArgs = args != null && args.isNotEmpty;
    final lines = <String>[
      'subscription $operationName${hasArgs ? _buildArgs(args) : ''} {',
      '  $fieldName${hasArgs ? _buildArgValues(args) : ''} {',
      ...fields.map((field) => '    $field'),
      '  }',
      '}',
    ];
    return '${lines.join('\n')}\n';
  }

  /// Builds a fragment definition.
  String buildFragment({
    required String name,
    required String onType,
    required List<String> fields,
  }) {
    final lines = <String>[
      'fragment $name on $onType {',
      ...fields.map((field) => '  $field'),
      '}',
    ];
    return '${lines.join('\n')}\n';
  }

  static String _buildArgs(Map<String, String> args) =>
      '(${args.entries.map((e) => '\$${e.key}: ${e.value}').join(', ')})';

  static String _buildArgValues(Map<String, String> args) =>
      '(${args.keys.map((k) => '$k: \$$k').join(', ')})';

  static String _buildVars(Map<String, String> inputVars) =>
      '(${inputVars.entries.map((e) => '\$${e.key}: ${e.value}').join(', ')})';

  static String _buildVarUses(Map<String, String> inputVars) =>
      '(${inputVars.keys.map((k) => '$k: \$$k').join(', ')})';
}
