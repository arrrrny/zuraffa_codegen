part of 'xray_seam_factory.dart';

extension XrayProbeEmitter on XraySeamFactory {
  Method _describeProbe() => Method((m) {
    m
      ..name = 'zfaXrayDescribeJson'
      ..returns = refer('String')
      ..docs.add(
        '/// What the running app exposes right now: registered store types,\n'
        '/// intent names, streams, the current route and whether a UI hook is\n'
        '/// attached.',
      )
      ..body = Code(
        'return _guard(() {\n'
        '  final state = _requireState();\n'
        '  final intentNames = state.intents.keys.toList()..sort();\n'
        '  final streamNames = state.streams.keys.toList()..sort();\n'
        '  return <String, Object?>{\n'
        "    'route': state.navigation.currentState.location,\n"
        "    'path': state.navigation.currentState.path,\n"
        "    'storeTypes': state.store.registry.typeNames,\n"
        "    'intents': intentNames,\n"
        "    'streams': streamNames,\n"
        "    'ui': state.ui != null,\n"
        "    'lastDispatchFailure': state.lastDispatchFailure,\n"
        '  };\n'
        '});',
      );
  });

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

  Method _dispatchProbe() => Method((m) {
    m
      ..name = 'zfaXrayDispatchIntentJson'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// Dispatches one `@ZorphyIntent` through the app\'s generated use\n'
        '/// case.\n'
        '///\n'
        '/// A `fromWire` rejection is the app\'s verdict\n'
        '/// (`{"accepted":false,"rejection":…}`), never a seam failure. An\n'
        '/// asynchronous use case answers `{"accepted":true,"pending":true}`\n'
        '/// because a VM-service evaluate cannot await.',
      )
      ..body = Code(
        'return _guard(() {\n'
        '  final request = _decodeRequest(requestJson);\n'
        '  final state = _requireState();\n'
        "  final name = _stringField(request, 'intent');\n"
        '  final binding = state.intents[name];\n'
        '  if (binding == null) {\n'
        '    return _failure(\n'
        '      AppFailure.notFound(\n'
        "        message: 'No intent binding is registered for \"\$name\"',\n"
        "        code: 'xray.intent.unknown',\n"
        '      ),\n'
        '    );\n'
        '  }\n'
        "  final raw = request['arguments'];\n"
        '  if (raw != null && raw is! Map<String, Object?>) {\n'
        '    return <String, Object?>{\n'
        "      'intent': name,\n"
        "      'accepted': false,\n"
        "      'rejection': 'arguments must be a JSON object',\n"
        '    };\n'
        '  }\n'
        '  final wire = raw is Map<String, Object?> ? raw : const <String, Object?>{};\n'
        '  final ZorphyIntentBase intent;\n'
        '  try {\n'
        '    intent = binding.decode(wire);\n'
        '  } on AppFailure catch (failure) {\n'
        '    return <String, Object?>{\n'
        "      'intent': name,\n"
        "      'accepted': false,\n"
        "      'rejection': failure.message,\n"
        '    };\n'
        '  } on Object catch (error) {\n'
        '    return <String, Object?>{\n'
        "      'intent': name,\n"
        "      'accepted': false,\n"
        "      'rejection': '\$error',\n"
        '    };\n'
        '  }\n'
        '  final outcome = binding.dispatch(intent);\n'
        '  if (outcome is Future<Object?>) {\n'
        '    unawaited(\n'
        '      outcome.then<void>(\n'
        '        (result) {\n'
        '          if (result is Result<Object?, AppFailure> && result.isErr) {\n'
        '            final failure = result.errorOrNull;\n'
        '            if (failure != null) {\n'
        "              state.lastDispatchFailure = '\${failure.code}: \${failure.message}';\n"
        '            }\n'
        '          }\n'
        '        },\n'
        '        onError: (Object error, StackTrace stack) {\n'
        "          state.lastDispatchFailure = '\$error';\n"
        '        },\n'
        '      ),\n'
        '    );\n'
        '    return <String, Object?>{\n'
        "      'intent': name,\n"
        "      'accepted': true,\n"
        "      'pending': true,\n"
        '    };\n'
        '  }\n'
        '  if (outcome is Result<Object?, AppFailure>) {\n'
        '    final failure = outcome.errorOrNull;\n'
        '    if (failure != null) {\n'
        '      return <String, Object?>{\n'
        "        'intent': name,\n"
        "        'accepted': false,\n"
        "        'failure': failure.toWire(),\n"
        '      };\n'
        '    }\n'
        '    final value = outcome.valueOrNull;\n'
        '    return <String, Object?>{\n'
        "      'intent': name,\n"
        "      'accepted': true,\n"
        "      'data': value,\n"
        '    };\n'
        '  }\n'
        '  return <String, Object?>{\n'
        "    'intent': name,\n"
        "    'accepted': true,\n"
        "    'data': outcome,\n"
        '  };\n'
        '});',
      );
  });

  Method _treeProbe() => Method((m) {
    m
      ..name = 'zfaXrayTreeJson'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// The rendered `UiNode` tree the attached hook reports, or a\n'
        '/// structured failure when `zuraffa_ui` is not mounted.',
      )
      ..body = Code(
        'return _guard(() {\n'
        '  final state = _requireState();\n'
        '  final hook = state.ui;\n'
        '  if (hook == null) {\n'
        '    return _failure(\n'
        '      AppFailure.notFound(\n'
        "        message: 'No zuraffa_ui tree/diff hook is attached',\n"
        "        code: 'xray.ui.unavailable',\n"
        '      ),\n'
        '    );\n'
        '  }\n'
        '  final tree = hook.treeJson();\n'
        '  state.lastTree = tree;\n'
        "  return <String, Object?>{'tree': tree};\n"
        '});',
      );
  });

  Method _diffProbe() => Method((m) {
    m
      ..name = 'zfaXrayDiffJson'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// The structural diff between the request\'s `before`/`after`\n'
        '/// trees, defaulting to the last captured tree and the current one.',
      )
      ..body = Code(
        'return _guard(() {\n'
        '  final request = _decodeRequest(requestJson);\n'
        '  final state = _requireState();\n'
        '  final hook = state.ui;\n'
        '  if (hook == null) {\n'
        '    return _failure(\n'
        '      AppFailure.notFound(\n'
        "        message: 'No zuraffa_ui tree/diff hook is attached',\n"
        "        code: 'xray.ui.unavailable',\n"
        '      ),\n'
        '    );\n'
        '  }\n'
        "  final before = request['before'];\n"
        "  final after = request['after'];\n"
        '  final beforeTree = before is Map<String, Object?>\n'
        '      ? before\n'
        '      : (state.lastTree ?? const <String, Object?>{});\n'
        '  final afterTree = after is Map<String, Object?>\n'
        '      ? after\n'
        '      : hook.treeJson();\n'
        '  return <String, Object?>{\n'
        "    'diff': hook.diffJson(beforeTree, afterTree),\n"
        '  };\n'
        '});',
      );
  });

  Method _openStreamProbe() => Method((m) {
    m
      ..name = 'zfaXrayOpenStreamJson'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add('/// Opens a named stream binding, answering its stream id.')
      ..body = Code(
        'return _guard(() {\n'
        '  final request = _decodeRequest(requestJson);\n'
        '  final state = _requireState();\n'
        "  final name = _stringField(request, 'stream');\n"
        '  final binding = state.streams[name];\n'
        '  if (binding == null) {\n'
        '    return _failure(\n'
        '      AppFailure.notFound(\n'
        "        message: 'No stream binding is registered for \"\$name\"',\n"
        "        code: 'xray.stream.unknown',\n"
        '      ),\n'
        '    );\n'
        '  }\n'
        "  final payload = request['payload'];\n"
        '  final source = binding.open(\n'
        '    payload is Map<String, Object?> ? payload : const <String, Object?>{}'
        '  );\n'
        '  final stream = _ZfaXrayStream(source);\n'
        '  final id = state.nextStreamId.toString();\n'
        '  state.nextStreamId += 1;\n'
        '  state.openStreams[id] = stream;\n'
        "  return <String, Object?>{'streamId': id, 'stream': name};\n"
        '});',
      );
  });

  Method _pollStreamProbe() => Method((m) {
    m
      ..name = 'zfaXrayPollStreamJson'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// Drains the events buffered on an open stream since the last poll.',
      )
      ..body = Code(
        'return _guard(() {\n'
        '  final request = _decodeRequest(requestJson);\n'
        '  final state = _requireState();\n'
        "  final id = _stringField(request, 'streamId');\n"
        '  final stream = state.openStreams[id];\n'
        '  if (stream == null) {\n'
        '    return _failure(\n'
        '      AppFailure.notFound(\n'
        "        message: 'No open stream carries id \"\$id\"',\n"
        "        code: 'xray.stream.unknown',\n"
        '      ),\n'
        '    );\n'
        '  }\n'
        '  final events = List<Map<String, Object?>>.of(stream.events);\n'
        '  final alreadyDrained = stream.events.isEmpty;\n'
        '  stream.events.clear();\n'
        '  if (stream.done && alreadyDrained) {\n'
        '    state.openStreams.remove(id);\n'
        '    state._markEvictedDone(id);\n'
        '  }\n'
        '  final failure = stream.failure;\n'
        '  return <String, Object?>{\n'
        "    'streamId': id,\n"
        "    'events': events,\n"
        "    'done': stream.done,\n"
        "    if (failure != null) 'failure': failure.toWire(),\n"
        '  };\n'
        '});',
      );
  });

  Method _cancelStreamProbe() => Method((m) {
    m
      ..name = 'zfaXrayCancelStreamJson'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// Cancels an open stream and drops its buffered events; an\n      /// evicted-done id is a clean no-op instead of notFound.',
      )
      ..body = Code(
        'return _guard(() {\n'
        '  final request = _decodeRequest(requestJson);\n'
        '  final state = _requireState();\n'
        "  final id = _stringField(request, 'streamId');\n"
        '  final stream = state.openStreams.remove(id);\n'
        '  if (stream == null) {\n'
        '    if (state._isEvictedDone(id)) {\n'
        "      return <String, Object?>{'streamId': id, 'cancelled': true, 'evictedDone': true};\n"
        '    }\n'
        '    return _failure(\n'
        '      AppFailure.notFound(\n'
        "        message: 'No open stream carries id \"\$id\"',\n"
        "        code: 'xray.stream.unknown',\n"
        '      ),\n'
        '    );\n'
        '  }\n'
        '  unawaited(stream.subscription.cancel());\n'
        "  return <String, Object?>{'streamId': id, 'cancelled': true};\n"
        '});',
      );
  });

  Method _navigateProbe() => Method((m) {
    m
      ..name = 'zfaXrayNavigateJson'
      ..modifier = MethodModifier.async
      ..returns = refer('Future<String>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// Navigates the app through its `ZfaNavigationPort` and answers the\n'
        '/// port\'s own typed verdict.',
      )
      ..body = Code(
        'try {\n'
        '  final request = _decodeRequest(requestJson);\n'
        '  final state = _requireState();\n'
        "  final name = _stringField(request, 'name');\n"
        "  final path = request['pathParameters'];\n"
        "  final query = request['queryParameters'];\n"
        '  final result = await state.navigation.goNamed(\n'
        '    name,\n'
        '    pathParameters: path is Map<String, Object?>\n'
        '        ? path.map<String, String>(\n'
        "            (key, value) => MapEntry(key, '\$value'),\n"
        '          )\n'
        '        : const <String, String>{},\n'
        '    queryParameters: query is Map<String, Object?>\n'
        '        ? query.map<String, String>(\n'
        "            (key, value) => MapEntry(key, '\$value'),\n"
        '          )\n'
        '        : const <String, String>{},\n'
        '    context: ZfaContext.root(),\n'
        '  );\n'
        '  return jsonEncode(\n'
        '    result.fold(\n'
        "      (_) => <String, Object?>{'ok': true},\n"
        "      (failure) => <String, Object?>{'failure': failure.toWire()},\n"
        '    ),\n'
        '  );\n'
        '} on AppFailure catch (failure) {\n'
        '  return jsonEncode(_failure(failure));\n'
        '} on FormatException catch (error) {\n'
        '  return jsonEncode(\n'
        '    _failure(\n'
        '      AppFailure.boundaryViolation(\n'
        '        message: error.message,\n'
        '        violations: const <FieldViolation>[],\n'
        "        code: 'xray.request.invalid',\n"
        '      ),\n'
        '    ),\n'
        '  );\n'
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
}
