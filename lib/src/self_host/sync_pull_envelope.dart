/// The pull-envelope validation both sync transports emit, from the envelope
/// decode through the cursor/entries checks, the per-entry loop (key decode,
/// patch decode, duplicate rejection) and the result.
///
/// The preamble that obtains the payload is transport-specific (an HTTP
/// `jsonDecode` vs a GraphQL `data['syncPull']`); from the envelope onward
/// this is one shape, differing only in the payload variable, the message and
/// code prefixes and the key-decode block — the HTTP transport decodes the
/// key with `_keyFromWire` and a single null check, the GraphQL transport
/// with the optional `_decodeKey` and its two checks. Emitted output is
/// byte-identical to the two previously duplicated inline bodies.
String pullEnvelopeCode({
  required String payloadVar,
  required String messagePrefix,
  required String codePrefix,
  required String entriesErrorCode,
  required String entriesVar,
  required String keySetup,
  required String keyVar,
}) =>
    'final envelope = Map<String, Object?>.from($payloadVar);\n'
    'final next = envelope[\'cursor\'];\n'
    'if (next != null && next is! String) {\n'
    '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
    '    AppFailure.boundaryViolation(\n'
    "      message: '$messagePrefix cursor is not a string',\n"
    '      violations: const <FieldViolation>[],\n'
    "      code: '$codePrefix.cursor',\n"
    '    ),\n'
    '  );\n'
    '}\n'
    'final $entriesVar = envelope[\'entries\'];\n'
    'if ($entriesVar is! List) {\n'
    '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
    '    AppFailure.boundaryViolation(\n'
    "      message: '$messagePrefix answered a non-list entries',\n"
    '      violations: const <FieldViolation>[],\n'
    "      code: '$entriesErrorCode',\n"
    '    ),\n'
    '  );\n'
    '}\n'
    'final patches = <K, ZorphyPatch<T>>{};\n'
    'for (final element in $entriesVar) {\n'
    '  if (element is! Map) {\n'
    '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
    '      AppFailure.boundaryViolation(\n'
    "        message: '$messagePrefix entry is not a JSON object',\n"
    '        violations: const <FieldViolation>[],\n'
    "        code: '$codePrefix.entry',\n"
    '      ),\n'
    '    );\n'
    '  }\n'
    '  final entry = Map<String, Object?>.from(element);\n'
    '$keySetup'
    '  final ZorphyPatch<T> patch;\n'
    '  try {\n'
    '    patch = _decodePatch(entry[\'patch\']);\n'
    '  } on Object catch (error) {\n'
    '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
    '      AppFailure.boundaryViolation(\n'
    "        message: '$messagePrefix patch is corrupt: \$error',\n"
    '        violations: const <FieldViolation>[],\n'
    "        code: '$codePrefix.patch',\n"
    '      ),\n'
    '    );\n'
    '  }\n'
    '  if (patches.containsKey($keyVar)) {\n'
    '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
    '      AppFailure.boundaryViolation(\n'
    "        message: '$messagePrefix entry repeats a key',\n"
    '        violations: const <FieldViolation>[],\n'
    "        code: '$codePrefix.duplicate',\n"
    '      ),\n'
    '    );\n'
    '  }\n'
    '  patches[$keyVar] = patch;\n'
    '}\n'
    'return Ok<ZfaSyncPull<T, K>, AppFailure>(\n'
    '  ZfaSyncPull<T, K>(patches: patches, cursor: next as String?),\n'
    ');\n';
