part of 'xray_seam_factory.dart';

extension _XraySeamQueryEmitters on XraySeamFactory {
  Method _queryProbe() => Method((m) {
    m
      ..name = 'zfaXrayQueryStoreJson'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// The LIVE store records a typed wire query selects.\n'
        '///\n'
        '/// The request is the kernel\'s own wire vocabulary\n'
        '/// (`{"store":"Product","where":[{"field":"/price","op":"lt",'
        '"value":100}],"orderBy":[{"field":"/price","descending":true}],'
        '"limit":10,"offset":0}`); the answer is\n'
        '/// `{"store":…,"total":…,"records":[{"key":…,"value":{…}}]}`, each\n'
        '/// record value being the descriptor\'s `toWire`.',
      )
      ..body = Code(
        'return _guard(() {\n'
        '  final request = _decodeRequest(requestJson);\n'
        '  final state = _requireState();\n'
        "  final storeName = _stringField(request, 'store');\n"
        '  final descriptor = state.store.registry.find(storeName);\n'
        '  if (descriptor == null) {\n'
        '    return _failure(\n'
        '      AppFailure.notFound(\n'
        "        message: 'No entity descriptor is registered for \"\$storeName\"',\n"
        "        code: 'xray.store.unknown',\n"
        '      ),\n'
        '    );\n'
        '  }\n'
        '  final predicates = <Map<String, Object?>>[];\n'
        "  final where = request['where'];\n"
        '  if (where != null) {\n'
        '    if (where is! List) {\n'
        '      return _failure(\n'
        '        AppFailure.boundaryViolation(\n'
        "          message: '\"where\" must be a list of predicate wires',\n"
        '          violations: const <FieldViolation>[],\n'
        "          code: 'xray.request.where',\n"
        '        ),\n'
        '      );\n'
        '    }\n'
        '    for (final entry in where) {\n'
        '      if (entry is! Map<String, Object?>) {\n'
        '        return _failure(\n'
        '          AppFailure.boundaryViolation(\n'
        "            message: 'every \"where\" entry must be a predicate object',\n"
        '            violations: const <FieldViolation>[],\n'
        "            code: 'xray.request.where',\n"
        '          ),\n'
        '        );\n'
        '      }\n'
        '      predicates.add(entry);\n'
        '    }\n'
        '  }\n'
        '  final sorts = <Map<String, Object?>>[];\n'
        "  final orderBy = request['orderBy'];\n"
        '  if (orderBy != null) {\n'
        '    if (orderBy is! List) {\n'
        '      return _failure(\n'
        '        AppFailure.boundaryViolation(\n'
        "          message: '\"orderBy\" must be a list of sort objects',\n"
        '          violations: const <FieldViolation>[],\n'
        "          code: 'xray.request.orderBy',\n"
        '        ),\n'
        '      );\n'
        '    }\n'
        '    for (final entry in orderBy) {\n'
        '      if (entry is! Map<String, Object?>) {\n'
        '        return _failure(\n'
        '          AppFailure.boundaryViolation(\n'
        "            message: 'every \"orderBy\" entry must be a sort object',\n"
        '            violations: const <FieldViolation>[],\n'
        "            code: 'xray.request.orderBy',\n"
        '          ),\n'
        '        );\n'
        '      }\n'
        '      sorts.add(entry);\n'
        '    }\n'
        '  }\n'
        '  var records = List<ZorphyEntityBase<Object?>>.of(\n'
        '    state.store.readAll<ZorphyEntityBase<Object?>>(descriptor),\n'
        '  );\n'
        '  if (predicates.isNotEmpty) {\n'
        '    records = records\n'
        '        .where(\n'
        '          (record) => predicates.every(\n'
        '            (predicate) => _matches(descriptor, record, predicate),\n'
        '          ),\n'
        '        )\n'
        '        .toList();\n'
        '  }\n'
        '  if (sorts.isNotEmpty) {\n'
        '    records.sort(\n'
        '      (a, b) => _compareRecords(descriptor, a, b, sorts),\n'
        '    );\n'
        '  }\n'
        "  final offset = request['offset'];\n"
        "  final limit = request['limit'];\n"
        '  final start = offset is int && offset > 0 ? offset : 0;\n'
        '  final end = limit is int && limit >= 0\n'
        '      ? (start + limit > records.length ? records.length : start + limit)\n'
        '      : records.length;\n'
        '  final window = start >= records.length\n'
        '      ? const <ZorphyEntityBase<Object?>>[]\n'
        '      : records.sublist(start, end);\n'
        '  return <String, Object?>{\n'
        "    'store': storeName,\n"
        "    'total': records.length,\n"
        "    'records': <Map<String, Object?>>[\n"
        '      for (final record in window)\n'
        '        <String, Object?>{\n'
        "          'key': descriptor.zfaPrincipalKeyOf(record),\n"
        "          'value': descriptor.toWire(record),\n"
        '        },\n'
        '    ],\n'
        '  };\n'
        '});',
      );
  });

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
        '  final matches = filters\n'
        '      .whereType<Map<String, Object?>>()\n'
        '      .map((filter) => _matches(descriptor, record, filter));\n'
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
        '  if (pointer is! String) continue;\n'
        '  final field = descriptor.fieldByPath(pointer);\n'
        '  if (field == null) continue;\n'
        '  final order = _compareValues(\n'
        '    field.getValue?.call(a),\n'
        '    field.getValue?.call(b),\n'
        '  ) ?? 0;\n'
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
}
