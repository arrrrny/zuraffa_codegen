import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/emission_helpers.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

/// The exact current `remotePatches` / `push` bodies (the byte-identity
/// target), copied from the emitters on master.

const String _currentRemotePatchesBody =
              'final target = cursor == null\n'
              '    ? _endpoint\n'
              '    : _endpoint.replace(\n'
              '        queryParameters: <String, Object>{\n'
              '          ..._endpoint.queryParametersAll,\n'
              '          \'cursor\': <String>[cursor],\n'
              '        },\n'
              '      );\n'
              'final http.Response response;\n'
              'try {\n'
              '  response = await _send(\n'
              '    (headers) => _dispatch(\n'
              '      http.Request(\'GET\', target),\n'
              '      headers: headers,\n'
              '    ),\n'
              '  );\n'
              '} on TimeoutException {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.timeout(\n'
              '      message: \'sync pull timed out after \${_timeout.inSeconds}s\',\n'
              '    ),\n'
              '  );\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.from(error, stackTrace),\n'
              '  );\n'
              '}\n'
              'final failure = _statusFailure(response);\n'
              'if (failure != null) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(failure);\n'
              '}\n'
              'final Object? decoded;\n'
              'try {\n'
              '  decoded = jsonDecode(response.body);\n'
              '} on FormatException catch (error) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'sync pull answered invalid JSON: \$error\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.pull.body\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'if (decoded is! Map) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'sync pull answered a non-object body\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.pull.body\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final envelope = Map<String, Object?>.from(decoded);\n'
              'final next = envelope[\'cursor\'];\n'
              'if (next != null && next is! String) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'sync pull cursor is not a string\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.pull.cursor\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final elements = envelope[\'entries\'];\n'
              'if (elements is! List) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'sync pull answered a non-list entries\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.pull.body\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final patches = <K, ZorphyPatch<T>>{};\n'
              'for (final element in elements) {\n'
              '  if (element is! Map) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync pull entry is not a JSON object\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.pull.entry\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  final entry = Map<String, Object?>.from(element);\n'
              '  final key = entry[\'key\'];\n'
              '  final decodedKey = _keyFromWire(key);\n'
              '  if (decodedKey == null) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      _keyFailure(key),\n'
              '    );\n'
              '  }\n'
              '  final ZorphyPatch<T> patch;\n'
              '  try {\n'
              '    patch = _decodePatch(entry[\'patch\']);\n'
              '  } on Object catch (error) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync pull patch is corrupt: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.pull.patch\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  if (patches.containsKey(decodedKey)) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync pull entry repeats a key\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.pull.duplicate\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  patches[decodedKey] = patch;\n'
              '}\n'
              'return Ok<ZfaSyncPull<T, K>, AppFailure>(\n'
              '  ZfaSyncPull<T, K>(patches: patches, cursor: next as String?),\n'
              ');';

const String _currentPushBody =
              'final body = <Map<String, Object?>>[];\n'
              'for (final entry in patches.entries) {\n'
              '  final Object? encodedKey;\n'
              '  try {\n'
              '    encodedKey = _encodeKey(entry.key);\n'
              '  } on Object catch (error) {\n'
              '    return Err<void, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync push key could not be encoded: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.push.key\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  final Object? encodedPatch;\n'
              '  try {\n'
              '    encodedPatch = _encodePatch(entry.value);\n'
              '  } on Object catch (error) {\n'
              '    return Err<void, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync push patch could not be encoded: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.push.patch\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  body.add(<String, Object?>{\'key\': encodedKey, \'patch\': encodedPatch});\n'
              '}\n'
              'final http.Response response;\n'
              'try {\n'
              '  response = await _send(\n'
              '    (headers) => _dispatch(\n'
              '      http.Request(\'POST\', _endpoint)\n'
              '        ..headers.addAll(<String, String>{\n'
              '          \'content-type\': \'application/json\',\n'
              '          \'idempotency-key\': idempotencyKey,\n'
              '        })\n'
              '        ..body = jsonEncode(body),\n'
              '      headers: headers,\n'
              '    ),\n'
              '  );\n'
              '} on TimeoutException {\n'
              '  return Err<void, AppFailure>(\n'
              '    AppFailure.timeout(\n'
              '      message: \'sync push timed out after \${_timeout.inSeconds}s\',\n'
              '    ),\n'
              '  );\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Err<void, AppFailure>(AppFailure.from(error, stackTrace));\n'
              '}\n'
              'final failure = _statusFailure(response);\n'
              'if (failure != null) return Err<void, AppFailure>(failure);\n'
              'return const Ok<void, AppFailure>(null);';

/// Renders a body through the generator's real pipeline so the comparison is
/// byte-for-byte on the formatted result.
String _render(Code body) {
  final lib = Library(
    (b) => b.body.add(
      Method(
        (m) => m
          ..name = '_f'
          ..returns = refer('void')
          ..body = body,
      ),
    ),
  );
  return CodeBuilderFactory.emit(lib);
}

void main() {
  group('EmissionPatterns.sync*Bodies (string interpolation, #2501)', () {
    test('remotePatches body is byte-identical to the current one', () {
      expect(
        _render(EmissionPatterns.syncRemotePatchesBody()),
        _render(Code(_currentRemotePatchesBody)),
      );
    });

    test('push body is byte-identical to the current one', () {
      expect(
        _render(EmissionPatterns.syncPushBody()),
        _render(Code(_currentPushBody)),
      );
    });
  });
}
