part of 'xray_seam_factory.dart';

extension XrayUiProbeEmitter on XraySeamFactory {
  Method _uiActProbe() => Method((m) {
    m
      ..name = 'zfaXrayUiActJson'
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
        '/// Forwards one UI action to the attached `zuraffa_ui` hook, which\n'
        '/// owns the widget interaction.\n'
        '///\n'
        '/// The request is `{"action":…,"target":<contractId>,…}` with\n'
        '/// `action` one of `tap`, `longPress`, `enterText`, `toggle`,\n'
        '/// `select`, `slide`, `scrollIntoView`, `waitFor` or `waitIdle`; every\n'
        '/// other key is the action\'s own payload and travels unchanged. The\n'
        '/// answer is\n'
        '/// the hook\'s own outcome under `result`.',
      )
      ..body = Code(
        'return _guardAsync(() async {\n'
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
        "  final action = _stringField(request, 'action');\n"
        '  const actions = <String>{\n'
        "    'tap', 'longPress', 'enterText', 'toggle',\n"
        "    'select', 'slide', 'scrollIntoView', 'waitFor', 'waitIdle',\n"
        '  };\n'
        '  if (!actions.contains(action)) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: 'Unsupported UI action \"\$action\"',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.ui.action',\n"
        '    );\n'
        '  }\n'
        "  final target = action == 'waitIdle'\n"
        '      ? null\n'
        "      : _stringField(request, 'target');\n"
        '  return <String, Object?>{\n'
        "    'action': action,\n"
        "    if (target != null) 'target': target,\n"
        "    'result': await hook.act(request),\n"
        '  };\n'
        '});',
      );
  });

  Method _uiQueryProbe() => Method((m) {
    m
      ..name = 'zfaXrayUiQueryJson'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// Reads live resolved UI state from the attached `zuraffa_ui`\n'
        '/// hook: text, value, bounds and hit-testability for a `contractId`\n'
        '/// or a predicate.\n'
        '///\n'
        '/// The request is `{"contractId":…}`, `{"predicate":{…}}`, or both;\n'
        '/// the answer is the hook\'s own resolution under `result`.',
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
        "  final contractId = request['contractId'];\n"
        "  final predicate = request['predicate'];\n"
        '  final hasContractId =\n'
        '      contractId is String && contractId.trim().isNotEmpty;\n'
        '  final hasPredicate = predicate is Map<String, Object?>;\n'
        '  if (!hasContractId && !hasPredicate) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: 'The UI query needs a \"contractId\" or a \"predicate\"',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.ui.query',\n"
        '    );\n'
        '  }\n'
        "  return <String, Object?>{'result': hook.query(request)};\n"
        '});',
      );
  });

  Method _seedStoreProbe() => Method((m) {
    m
      ..name = 'zfaXraySeedStoreJson'
      ..returns = refer('String')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'requestJson'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// Upserts deterministic E2E fixtures into the live store by entity\n'
        '/// type name.\n'
        '///\n'
        '/// The request is `{"store":"Product","records":[{…}]}`: every record\n'
        '/// is decoded through the registered descriptor\'s strict `fromWire`,\n'
        '/// so a fixture is the same wire the app persists, never a\n'
        '/// hand-assembled instance. The answer is\n'
        '/// `{"store":…,"seeded":<count>}`.',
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
        "  final records = request['records'];\n"
        '  if (records is! List) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: 'The seed request needs a \"records\" list',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.store.seed',\n"
        '    );\n'
        '  }\n'
        '  var seeded = 0;\n'
        '  for (final entry in records) {\n'
        '    if (entry is! Map<String, Object?>) {\n'
        '      throw AppFailure.boundaryViolation(\n'
        "        message: 'Seed record \$seeded is not a wire object',\n"
        '        violations: const <FieldViolation>[],\n'
        "        code: 'xray.store.seed',\n"
        '      );\n'
        '    }\n'
        '    final ZorphyEntityBase<Object?> entity;\n'
        '    try {\n'
        '      entity = descriptor\n'
        '          .fromWire(entry, mode: ZorphyWireMode.strict)\n'
        '          .getOrThrow();\n'
        '    } on Object catch (error) {\n'
        '      throw AppFailure.boundaryViolation(\n'
        "        message: 'Seed record \$seeded for \"\$storeName\" is not '\n"
        "            'valid wire: \$error',\n"
        '        violations: const <FieldViolation>[],\n'
        "        code: 'xray.store.seed',\n"
        '      );\n'
        '    }\n'
        '    state.store.upsert(descriptor, entity);\n'
        '    seeded += 1;\n'
        '  }\n'
        "  return <String, Object?>{'store': storeName, 'seeded': seeded};\n"
        '});',
      );
  });

  Method _waitTaskIdleProbe() => Method((m) {
    m
      ..name = 'zfaXrayWaitTaskIdleJson'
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
        '/// Awaits durable task quiescence: no incomplete `ZfaTaskRunner`\n'
        '/// record remains, optionally filtered to one task name.\n'
        '///\n'
        '/// The request is `{"taskName":…,"timeoutMs":…}` (default 30000ms).\n'
        '/// Draining answers `{"idle":true,…}`; the timeout is a structured\n'
        '/// `xray.task.timeout` failure, so an E2E test waits on the durable\n'
        '/// queue instead of `Future.delayed`.',
      )
      ..body = Code(
        'return _guardAsync(() async {\n'
        '  final request = _decodeRequest(requestJson);\n'
        '  final state = _requireState();\n'
        '  final runner = state.taskRunner;\n'
        '  if (runner == null) {\n'
        '    throw AppFailure.notFound(\n'
        "      message: 'No ZfaTaskRunner is bound to this X-Ray seam',\n"
        "      code: 'xray.task.unavailable',\n"
        '    );\n'
        '  }\n'
        "  final rawName = request['taskName'];\n"
        '  if (rawName != null &&\n'
        '      (rawName is! String || rawName.trim().isEmpty)) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: 'The \"taskName\" filter must be a non-empty string',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.request.field',\n"
        '    );\n'
        '  }\n'
        "  final rawTimeout = request['timeoutMs'];\n"
        '  if (rawTimeout != null && (rawTimeout is! int || rawTimeout < 0)) {\n'
        '    throw AppFailure.boundaryViolation(\n'
        "      message: 'The \"timeoutMs\" must be a non-negative integer',\n"
        '      violations: const <FieldViolation>[],\n'
        "      code: 'xray.request.field',\n"
        '    );\n'
        '  }\n'
        '  final taskName = rawName is String ? rawName.trim() : null;\n'
        '  final timeoutMs = rawTimeout is int ? rawTimeout : 30000;\n'
        '  final watch = Stopwatch()..start();\n'
        '  while (true) {\n'
        '    final pending = await runner.storage.listIncompleteTasks();\n'
        '    final waiting = taskName == null\n'
        '        ? pending\n'
        '        : pending\n'
        '            .where((record) => record.taskName == taskName)\n'
        '            .toList();\n'
        '    if (waiting.isEmpty) {\n'
        '      return <String, Object?>{\n'
        "        'idle': true,\n"
        "        'taskName': taskName,\n"
        "        'elapsedMs': watch.elapsedMilliseconds,\n"
        '      };\n'
        '    }\n'
        '    if (watch.elapsedMilliseconds >= timeoutMs) {\n'
        '      throw AppFailure.timeout(\n'
        "        message: '\${waiting.length} durable task(s) are still '\n"
        "            'incomplete after \${timeoutMs}ms',\n"
        "        code: 'xray.task.timeout',\n"
        '      );\n'
        '    }\n'
        '    await Future<void>.delayed(const Duration(milliseconds: 25));\n'
        '  }\n'
        '});',
      );
  });
}
