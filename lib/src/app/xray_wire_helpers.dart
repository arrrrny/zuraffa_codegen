// zci-manifest-check: ignore-file — emitter helper — carries the proof.v2 header template it emits
part of 'xray_seam_factory.dart';

extension XrayWireHelpers on XraySeamFactory {
  Method _matchesHelper() => Method((m) {
    m
      ..name = '_matches'
      ..returns = refer('bool')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'descriptor'
            ..type = refer('ZorphyEntityDescriptor<ZorphyEntityBase<Object?>>'),
        ),
        Parameter(
          (p) => p
            ..name = 'record'
            ..type = refer('ZorphyEntityBase<Object?>'),
        ),
        Parameter(
          (p) => p
            ..name = 'predicate'
            ..type = refer('Map<String, Object?>'),
        ),
      ])
      ..docs.add(
        '/// Whether [record] satisfies one wire predicate.\n'
        '///\n'
        '/// Both sides of a predicate speak the wire vocabulary: the expected\n'
        '/// value is the raw JSON the request carried, so the actual value is\n'
        '/// read from the record\'s `toWire` map by [Field.name] (an ISO-8601\n'
        '/// string orders and compares like any other string) rather than from\n'
        '/// the runtime [Field.getValue], which answers DateTime, enum and\n'
        '/// entity instances the wire never matches. An unknown pointer or\n'
        '/// op is a loud boundary failure, never a predicate matching nothing.',
      )
      ..body = Code(
        "final op = predicate['op'];\n"
        "if (op == 'and' || op == 'or') {\n"
        "  final filters = predicate['filters'];\n"
        '  if (filters is! List) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: '\"\$op\" needs a \"filters\" list',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.request.where',\n"
        '    );\n'
        '  }\n'
        '  final matches = <bool>[];\n'
        '  for (final filter in filters) {\n'
        '    if (filter is! Map<String, Object?>) {\n'
        '      throw AppFailure.boundaryViolation(\n'
        "        message: '\$op filters must contain only predicate objects',\n"
        '        violations: const <FieldViolation>[],\n'
        "        code: 'xray.request.where',\n"
        '      );\n'
        '    }\n'
        '    matches.add(_matches(descriptor, record, filter));\n'
        '  }\n'
        "  return op == 'and'\n"
        '      ? matches.every((match) => match)\n'
        '      : matches.any((match) => match);\n'
        '}\n'
        "if (op == 'not') {\n"
        "  final filter = predicate['filter'];\n"
        '  if (filter is! Map<String, Object?>) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: '\"not\" needs a \"filter\" object',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.request.where',\n"
        '    );\n'
        '  }\n'
        '  return !_matches(descriptor, record, filter);\n'
        '}\n'
        "final pointer = predicate['field'];\n"
        'if (pointer is! String) {\n'
        '  throw AppFailure.boundaryViolation(\n'
        "    message: 'A predicate needs a field JSON pointer',\n"
        '    violations: const <FieldViolation>[],\n'
        "    code: 'xray.request.where',\n"
        '  );\n'
        '}\n'
        'final field = descriptor.fieldByPath(pointer);\n'
        'if (field == null) {\n'
        '  throw AppFailure.boundaryViolation(\n'
        "    message: 'Unknown field pointer \"\$pointer\"',\n"
        '    violations: const <FieldViolation>[],\n'
        "    code: 'xray.request.where',\n"
        '  );\n'
        '}\n'
        'final actual = descriptor.toWire(record)[field.name];\n'
        "final expected = predicate['value'];\n"
        'return switch (op) {\n'
        "  'eq' => actual == expected,\n"
        "  'neq' => actual != expected,\n"
        "  'in' => expected is List && expected.contains(actual),\n"
        "  'isNull' => actual == null,\n"
        "  'isNotNull' => actual != null,\n"
        "  'lt' => _ordered(actual, expected, (order) => order < 0),\n"
        "  'lte' => _ordered(actual, expected, (order) => order <= 0),\n"
        "  'gt' => _ordered(actual, expected, (order) => order > 0),\n"
        "  'gte' => _ordered(actual, expected, (order) => order >= 0),\n"
        "  'contains' =>\n"
        '      actual is String && expected is String && actual.contains(expected),\n'
        "  'startsWith' =>\n"
        '      actual is String && expected is String && actual.startsWith(expected),\n'
        '  _ => throw AppFailure.boundaryViolation(\n'
        "    message: 'Unsupported predicate op \"\$op\"',\n"
        '    violations: const <FieldViolation>[],\n'
        "    code: 'xray.request.where',\n"
        '  ),\n'
        '};',
      );
  });

  Method _compareRecordsHelper() => Method((m) {
    m
      ..name = '_compareRecords'
      ..returns = refer('int')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'descriptor'
            ..type = refer('ZorphyEntityDescriptor<ZorphyEntityBase<Object?>>'),
        ),
        Parameter(
          (p) => p
            ..name = 'a'
            ..type = refer('ZorphyEntityBase<Object?>'),
        ),
        Parameter(
          (p) => p
            ..name = 'b'
            ..type = refer('ZorphyEntityBase<Object?>'),
        ),
        Parameter(
          (p) => p
            ..name = 'sorts'
            ..type = refer('List<Map<String, Object?>>'),
        ),
      ])
      ..docs.add('/// Orders two records by every wire sort in sequence.')
      ..body = Code(
        'for (final sort in sorts) {\n'
        "  final pointer = sort['field'];\n"
        '  if (pointer is! String) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: 'Every orderBy entry needs a string \"field\" pointer',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.request.orderBy',\n"
        '    );\n'
        '  }\n'
        '  final field = descriptor.fieldByPath(pointer);\n'
        '  if (field == null) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: 'Unknown orderBy field pointer \"\$pointer\"',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.request.orderBy',\n"
        '    );\n'
        '  }\n'
        '  final order = _compareValues(\n'
        '    descriptor.toWire(a)[field.name],\n'
        '    descriptor.toWire(b)[field.name],\n'
        '  );\n'
        '  if (order == null) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: 'Cannot order by \"\$pointer\": the wire values are not comparable',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.request.orderBy',\n"
        '    );\n'
        '  }\n'
        '  if (order != 0) {\n'
        "    return sort['descending'] == true ? -order : order;\n"
        '  }\n'
        '}\n'
        'return 0;',
      );
  });

  Method _compareValuesHelper() => Method((m) {
    m
      ..name = '_compareValues'
      ..returns = refer('int?')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'a'
            ..type = refer('Object?'),
        ),
        Parameter(
          (p) => p
            ..name = 'b'
            ..type = refer('Object?'),
        ),
      ])
      ..docs.add(
        '/// A total-ish order over two wire values, or `null` when they are\n'
        '/// not comparable. Numbers, strings and dates compare natively; two\n'
        '/// same-typed comparables fall back to their own `compareTo`.',
      )
      ..body = Code(
        'if (identical(a, b)) return 0;\n'
        'if (a == null) return b == null ? 0 : -1;\n'
        'if (b == null) return 1;\n'
        'if (a is num && b is num) return a.compareTo(b);\n'
        'if (a is String && b is String) return a.compareTo(b);\n'
        'if (a is DateTime && b is DateTime) return a.compareTo(b);\n'
        'if (a is Comparable<Object> && b.runtimeType == a.runtimeType) {\n'
        '  try {\n'
        '    return a.compareTo(b);\n'
        '  } on Object {\n'
        '    return null;\n'
        '  }\n'
        '}\n'
        'return null;',
      );
  });

  Method _orderedHelper() => Method((m) {
    m
      ..name = '_ordered'
      ..returns = refer('bool')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'actual'
            ..type = refer('Object?'),
        ),
        Parameter(
          (p) => p
            ..name = 'expected'
            ..type = refer('Object?'),
        ),
        Parameter(
          (p) => p
            ..name = 'accept'
            ..type = refer('bool Function(int order)'),
        ),
      ])
      ..docs.add('/// Whether the two values compare and [accept] their order.')
      ..body = Code(
        'final order = _compareValues(actual, expected);\n'
        'return order != null && accept(order);',
      );
  });

  Method _requireState() => Method((m) {
    m
      ..name = '_requireState'
      ..returns = refer('_ZfaXrayState')
      ..docs.add(
        '/// The installed state, or the structured failure saying why.',
      )
      ..body = Code(
        'final state = _state;\n'
        'if (state == null) {\n'
        '  throw AppFailure.policyDenied(\n'
        "    message: 'The X-Ray seam is not installed in this app',\n"
        "    code: 'xray.not-installed',\n"
        '  );\n'
        '}\n'
        'return state;',
      );
  });

  Method _decodeRequest() => Method((m) {
    m
      ..name = '_decodeRequest'
      ..returns = refer('Map<String, Object?>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// The request object, with a loud rejection for anything else.',
      )
      ..body = Code(
        'final Object? decoded;\n'
        'try {\n'
        '  decoded = jsonDecode(requestJson);\n'
        '} on FormatException catch (error) {\n'
        '  throw AppFailure.boundaryViolation(\n'
        "    message: 'The X-Ray request is not JSON: \${error.message}',\n"
        '    violations: const <FieldViolation>[],\n'
        "    code: 'xray.request.invalid',\n"
        '  );\n'
        '}\n'
        'if (decoded is! Map<String, Object?>) {\n'
        '  throw AppFailure.boundaryViolation(\n'
        "    message: 'The X-Ray request must be a JSON object',\n"
        '    violations: const <FieldViolation>[],\n'
        "    code: 'xray.request.invalid',\n"
        '  );\n'
        '}\n'
        'return decoded;',
      );
  });

  Method _stringField() => Method((m) {
    m
      ..name = '_stringField'
      ..returns = refer('String')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'request'
            ..type = refer('Map<String, Object?>'),
        ),
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('String'),
        ),
      ])
      ..docs.add('/// The non-empty string [key] of [request].')
      ..body = Code(
        'final value = request[key];\n'
        'if (value is! String || value.trim().isEmpty) {\n'
        '  throw AppFailure.boundaryViolation(\n'
        "    message: 'The X-Ray request needs a string \"\$key\"',\n"
        '    violations: const <FieldViolation>[],\n'
        "    code: 'xray.request.field',\n"
        '  );\n'
        '}\n'
        'return value.trim();',
      );
  });

  Method _failureHelper() => Method((m) {
    m
      ..name = '_failure'
      ..returns = refer('Map<String, Object?>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'failure'
            ..type = refer('AppFailure'),
        ),
      )
      ..docs.add('/// The structured payload every failure answers with.')
      ..body = Code("return <String, Object?>{'failure': failure.toWire()};");
  });

  Method _guardHelper() => Method((m) {
    m
      ..name = '_guard'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'body'
            ..type = refer('Map<String, Object?> Function()'),
        ),
      )
      ..docs.add(
        '/// Runs [body] and answers JSON: its object, or the structured\n'
        '/// failure it raised. Every escape is rendered here, so a probe never\n'
        '/// throws across the VM-service boundary.',
      )
      ..body = Code(
        'try {\n'
        '  return jsonEncode(body());\n'
        '} on AppFailure catch (failure) {\n'
        '  return jsonEncode(_failure(failure));\n'
        '} on Object catch (error) {\n'
        '  return jsonEncode(\n'
        '    _failure(\n'
        '      AppFailure.unexpected(\n'
        "        message: '\$error',\n"
        "        code: 'xray.internal',\n"
        '      ),\n'
        '    ),\n'
        '  );\n'
        '}',
      );
  });

  Method _guardAsyncHelper() => Method((m) {
    m
      ..name = '_guardAsync'
      ..modifier = MethodModifier.async
      ..returns = refer('Future<String>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'body'
            ..type = refer('Future<Map<String, Object?>> Function()'),
        ),
      )
      ..docs.add(
        '/// Runs an asynchronous [body] and answers JSON: its object, or the\n'
        '/// structured failure it raised. The awaited sibling of `_guard`, for\n'
        '/// a probe that must await the app (a UI action, a task drain).',
      )
      ..body = Code(
        'try {\n'
        '  return jsonEncode(await body());\n'
        '} on AppFailure catch (failure) {\n'
        '  return jsonEncode(_failure(failure));\n'
        '} on Object catch (error) {\n'
        '  return jsonEncode(\n'
        '    _failure(\n'
        '      AppFailure.unexpected(\n'
        "        message: '\$error',\n"
        "        code: 'xray.internal',\n"
        '      ),\n'
        '    ),\n'
        '  );\n'
        '}',
      );
  });

  String _header(String appName, String coreVersion) =>
      '${XraySeamFactory.generatedHeader}\n'
      '// proof.v2 | package:$appName | layer:3 | '
      'source:zuraffa_core@$coreVersion';

  String _emit(String appName, String coreVersion, Library spec) =>
      '${_header(appName, coreVersion)}\n\n'
      '${CodeBuilderFactory.emit(spec)}';
}

/// The expression answering [probe]'s registered extension.
String _answer(_Probe probe) {
  final request = probe.request ? "parameters['request'] ?? '{}'" : '';
  final awaited = probe.awaited ? 'await ' : '';
  return '$awaited${probe.function}($request)';
}
