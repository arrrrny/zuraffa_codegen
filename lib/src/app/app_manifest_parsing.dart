part of 'app_manifest.dart';

AppTaskSpec _task(Object? raw, String source, int index) {
  final task = _object(raw, source, 'app.tasks[$index]');
  String required(String field) {
    final value = task[field];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException(
        '$source: "app.tasks[$index].$field" must be a non-empty string',
      );
    }
    return value.trim();
  }

  final constructorArgs = <String, String>{};
  final rawArgs = task['constructorArgs'];
  if (rawArgs != null) {
    if (rawArgs is! Map) {
      throw FormatException(
        '$source: "app.tasks[$index].constructorArgs" must be an object',
      );
    }
    for (final entry in rawArgs.entries) {
      final key = '${entry.key}';
      if (!_isDartIdentifier(key)) {
        throw FormatException(
          '$source: "app.tasks[$index].constructorArgs" keys must be '
          'non-empty Dart identifiers, got "$key"',
        );
      }
      final value = entry.value;
      if (value is! String) {
        throw FormatException(
          '$source: "app.tasks[$index].constructorArgs.$key" '
          'must be a Dart expression string',
        );
      }
      if (value.trim().isEmpty) {
        throw FormatException(
          '$source: "app.tasks[$index].constructorArgs.$key" '
          'must be a non-empty Dart expression',
        );
      }
      constructorArgs[key] = value;
    }
  }

  final fieldName = task['fieldName'];
  if (fieldName != null) {
    if (fieldName is! String) {
      throw FormatException(
        '$source: "app.tasks[$index].fieldName" must be a string',
      );
    }
    if (!_isDartIdentifier(fieldName)) {
      throw FormatException(
        '$source: "app.tasks[$index].fieldName" must be a non-empty Dart '
        'identifier, got "$fieldName"',
      );
    }
  }

  return AppTaskSpec(
    name: required('name'),
    useCase: required('useCase'),
    importUri: required('importUri'),
    fieldName: fieldName as String?,
    constructorArgs: constructorArgs,
  );
}

AppReactionSpec _reaction(Object? raw, String source, int index) {
  final reaction = _object(raw, source, 'app.reactions[$index]');
  String required(String field, String where) {
    final value = reaction[field];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('$source: "$where" must be a non-empty string');
    }
    return value.trim();
  }

  final run = _object(reaction['run'], source, 'app.reactions[$index].run');
  final runId = run['id'];
  if (runId is! String || runId.trim().isEmpty) {
    throw FormatException(
      '$source: "app.reactions[$index].run.id" must be a non-empty string',
    );
  }
  final intent = run['intent'];
  if (intent is! String || intent.trim().isEmpty) {
    throw FormatException(
      '$source: "app.reactions[$index].run.intent" must be a non-empty '
      'string',
    );
  }

  final arguments = <String, String>{};
  final rawArguments = run['arguments'];
  if (rawArguments != null) {
    if (rawArguments is! Map) {
      throw FormatException(
        '$source: "app.reactions[$index].run.arguments" must be an object',
      );
    }
    for (final entry in rawArguments.entries) {
      final key = '${entry.key}';
      if (!_isDartIdentifier(key)) {
        throw FormatException(
          '$source: "app.reactions[$index].run.arguments" keys must be '
          'non-empty Dart identifiers, got "$key"',
        );
      }
      final value = entry.value;
      if (value is! String) {
        throw FormatException(
          '$source: "app.reactions[$index].run.arguments.$key" '
          'must be a Dart expression string',
        );
      }
      if (value.trim().isEmpty) {
        throw FormatException(
          '$source: "app.reactions[$index].run.arguments.$key" '
          'must be a non-empty Dart expression',
        );
      }
      arguments[key] = value;
    }
  }

  final on = required('on', 'app.reactions[$index].on');
  final output = reaction['output'];
  if (output != null && (output is! String || output.trim().isEmpty)) {
    throw FormatException(
      '$source: "app.reactions[$index].output" must be a non-empty string',
    );
  }

  final maxDepth = reaction['maxDepth'];
  if (maxDepth != null && (maxDepth is! int || maxDepth < 1)) {
    throw FormatException(
      '$source: "app.reactions[$index].maxDepth" must be a positive integer',
    );
  }

  return AppReactionSpec(
    on: on,
    output: output is String ? output.trim() : on,
    reactionId: runId.trim(),
    intent: intent.trim(),
    importUri: required('importUri', 'app.reactions[$index].importUri'),
    arguments: arguments,
    maxDepth: maxDepth as int?,
    retryKey: _stringList(
      reaction['retryKey'],
      source,
      'app.reactions[$index].retryKey',
    ),
  );
}

/// Whether [value] is a valid Dart identifier (letters, digits, `_`, `$`).
bool _isDartIdentifier(String value) =>
    RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$').hasMatch(value);

Map<Object?, Object?> _object(Object? value, String source, String where) {
  if (value is Map) return value;
  throw FormatException(
    '$source: $where must be a JSON object, got ${value.runtimeType}',
  );
}

List<String> _stringList(Object? value, String source, String where) {
  if (value == null) return const <String>[];
  if (value is! List) {
    throw FormatException('$source: "$where" must be a list of strings');
  }
  final result = <String>[];
  for (var index = 0; index < value.length; index++) {
    final item = value[index];
    if (item is! String || item.trim().isEmpty) {
      throw FormatException(
        '$source: "$where[$index]" must be a non-empty string',
      );
    }
    result.add(item.trim());
  }
  return result;
}

String _enumValue(
  Object? value,
  String source,
  String where,
  Set<String> allowed, {
  required String fallback,
}) {
  if (value == null) return fallback;
  if (value is! String || !allowed.contains(value)) {
    throw FormatException(
      '$source: "$where" must be one of ${allowed.join('|')}, got $value',
    );
  }
  return value;
}
