part of 'xray_seam_factory.dart';

extension _XraySeamProbeEmitters on XraySeamFactory {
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
        '  final wire = raw is Map<String, Object?>\n'
        '      ? raw\n'
        '      : const <String, Object?>{};\n'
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
        '        (_) {},\n'
        '        onError: (Object error, StackTrace stack) {\n'
        '          state.lastDispatchFailure = \'\$error\';\n'
        '        },\n'
        '      ),\n'
        '    );\n'
        '    return <String, Object?>{\n'
        "      'intent': name,\n"
        "      'accepted': true,\n"
        "      'pending': true,\n"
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
        '  stream.events.clear();\n'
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
      ..docs.add('/// Cancels an open stream and drops its buffered events.')
      ..body = Code(
        'return _guard(() {\n'
        '  final request = _decodeRequest(requestJson);\n'
        '  final state = _requireState();\n'
        "  final id = _stringField(request, 'streamId');\n"
        '  final stream = state.openStreams.remove(id);\n'
        '  if (stream == null) {\n'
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

  // ---------------------------------------------------------------------------
  // lib/src/xray/xray_test_client.dart
  // ---------------------------------------------------------------------------
}
