part of 'xray_seam_factory.dart';

extension XrayProbeEmitterExtra on XraySeamFactory {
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
