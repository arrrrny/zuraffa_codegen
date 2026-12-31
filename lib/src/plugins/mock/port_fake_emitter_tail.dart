part of 'port_fake_emitter.dart';

/// The scripted-method tail of [FakePortEmitter] (`_scriptedMethod` and
/// the abort guard it builds), split out so the module stays under the
/// 500-line ceiling. The reference/render/type helpers and `fakeLibrary`
/// stay in the parent.
extension FakePortEmitterScriptedMethods on FakePortEmitter {
  Method _scriptedMethod(
    PortMemberSpec member,
    Reference returnType,
    Reference result,
    String scriptField,
    String logReceiver,
  ) {
    final resultSource = _render(result);
    final arguments =
        '<String, Object?>{'
        '${member.parameters.map((parameter) => "'${parameter.name}': "
            "${parameter.name}").join(', ')}}';
    PortParameterSpec? context;
    var contextNullable = false;
    for (final parameter in member.parameters) {
      if (parameter.type == null) continue;
      // Only a top-level ZfaContext is the abort context; a List<ZfaContext> or
      // a void Function(ZfaContext) parameter is not.
      if (!_isZfaContextType(parameter.type!)) continue;
      context = parameter;
      final reference = _reference(parameter.type!);
      contextNullable =
          reference is TypeReference && (reference.isNullable ?? false);
      break;
    }

    // Disambiguate the emitted locals when a port parameter reuses those names
    // (issue #2151): a parameter named `abort`/`step` would otherwise collide
    // with the guard/replay local declared in the same scope.
    final methodParamNames = {for (final p in member.parameters) p.name};
    final localAbort = methodParamNames.contains('abort') ? '_abort' : 'abort';
    final localStep = methodParamNames.contains('step') ? '_step' : 'step';

    final record =
        '$logReceiver.add(\n'
        '  MockCall(\n'
        "    port: '${port.name}',\n"
        "    operation: '${member.name}',\n"
        '    arguments: $arguments,\n'
        '  ),\n'
        ');';

    final replay =
        '''final $localStep = $scriptField.next();
return switch ($localStep) {
  MockReturn<$resultSource>(:final value) => value,
  MockThrow<$resultSource>(:final failure) => $resultSource.err(failure),
};''';

    // Async/stream methods replay through the async driver; sync methods through
    // the synchronous driver so the scenario policy still applies (#2151).
    final nominal =
        '''_driver.run<$resultSource>(
  port: '${port.name}',
  nominal: () async {
    $replay
  },
  onFailure: (failure) => $resultSource.err(failure),
  onEmpty: () => $resultSource.err(
    AppFailure.notFound(
      message: 'scenario empty for ${port.name}.${member.name}',
      code: 'port.empty',
    ),
  ),
)''';

    final nominalSync =
        '''_driver.runSync<$resultSource>(
  port: '${port.name}',
  nominal: () {
    $replay
  },
  onFailure: (failure) => $resultSource.err(failure),
  onEmpty: () => $resultSource.err(
    AppFailure.notFound(
      message: 'scenario empty for ${port.name}.${member.name}',
      code: 'port.empty',
    ),
  ),
)''';

    return _method(member, returnType, (m) {
      if (_isFuture(returnType)) {
        m.modifier = MethodModifier.async;
        m.body = Code(
          '${_abortGuard(context, contextNullable, localAbort, 'return $resultSource.err($localAbort);')}'
          '$record\n'
          'return $nominal;',
        );
      } else if (_isStream(returnType)) {
        m.modifier = MethodModifier.asyncStar;
        m.body = Code(
          '${_abortGuard(context, contextNullable, localAbort, 'yield $resultSource.err($localAbort);\nreturn;')}'
          '$record\n'
          'yield await $nominal;',
        );
      } else {
        m.body = Code(
          '${_abortGuard(context, contextNullable, localAbort, 'return $resultSource.err($localAbort);')}'
          '$record\n'
          'return $nominalSync;',
        );
      }
    });
  }

  String _abortGuard(
    PortParameterSpec? context,
    bool nullable,
    String localName,
    String onAbort,
  ) {
    if (context == null) return '';
    final accessor = nullable
        ? '${context.name}?.abortFailure'
        : '${context.name}.abortFailure';
    return 'final $localName = $accessor;\n'
        'if ($localName != null) {\n'
        '  $onAbort\n'
        '}\n';
  }
}
