part of 'xray_seam_factory.dart';

extension _XraySeamInstallEmitters on XraySeamFactory {
  Method _install() => Method((m) {
    m
      ..name = 'zfaXrayInstall'
      ..returns = refer('void')
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'container'
            ..named = true
            ..type = refer('ZfaContainer?'),
        ),
        Parameter(
          (p) => p
            ..name = 'store'
            ..named = true
            ..type = refer('ZfaStore?'),
        ),
        Parameter(
          (p) => p
            ..name = 'navigation'
            ..named = true
            ..required = true
            ..type = refer('ZfaNavigationPort'),
        ),
        Parameter(
          (p) => p
            ..name = 'intents'
            ..named = true
            ..type = refer('Map<String, ZfaXrayIntentBinding>')
            ..defaultTo = Code('const <String, ZfaXrayIntentBinding>{}'),
        ),
        Parameter(
          (p) => p
            ..name = 'streams'
            ..named = true
            ..type = refer('Map<String, ZfaXrayStreamBinding>')
            ..defaultTo = Code('const <String, ZfaXrayStreamBinding>{}'),
        ),
      ])
      ..docs.add(
        '/// Installs the X-Ray seam over the running app\'s composition\n'
        '/// root.\n'
        '///\n'
        '/// The [ZfaContainer] is the install site\'s source of the store\n'
        '/// (`container.requireStore()`); a harness may pass [store] instead\n'
        '/// when it has no booted bootstrap. One of the two is required.\n'
        '///\n'
        '/// The call site is the app entrypoint, where the composition is\n'
        '/// already built:\n'
        '///\n'
        '/// ```dart\n'
        '/// zfaXrayInstall(\n'
        '///   container: composition.bootstrap.container,\n'
        '///   navigation: router.navigationPort,\n'
        '///   intents: {\n'
        '///     AddToCart.name: ZfaXrayIntentBinding(\n'
        '///       decode: (wire) => AddToCart.fromWire(\n'
        '///         wire,\n'
        '///         mode: ZorphyWireMode.strict,\n'
        '///       ).getOrThrow(),\n'
        '///       dispatch: (intent) => composition.bootstrap\n'
        '///           .container\n'
        '///           .require<AddToCartUseCase>()\n'
        '///           .call(intent),\n'
        '///     ),\n'
        '///   },\n'
        '/// );\n'
        '/// ```\n'
        '///\n'
        '/// Everything happens inside an `assert`: a release build compiles\n'
        '/// the closure away, nothing registers an extension, and the whole\n'
        '/// bridge is tree-shaken.',
      )
      ..body = Code(
        'assert(() {\n'
        '  if (_state != null) return true;\n'
        '  final resolvedStore = store ??\n'
        '      container?.requireStore();\n'
        '  if (resolvedStore == null) {\n'
        '    throw const ZfaMisuseError(\n'
        "      'zfaXrayInstall needs a store or a composition container',\n"
        "      fixHint: 'Pass container: composition.bootstrap.container at '\n"
        "          'the app entrypoint, or store: in a test harness.',\n"
        '    );\n'
        '  }\n'
        '  _state = _ZfaXrayState(\n'
        '    resolvedStore,\n'
        '    navigation,\n'
        '    intents: intents,\n'
        '    streams: streams,\n'
        '  );\n'
        '  if (!_extensionsRegistered) {\n'
        '    _extensionsRegistered = true;\n'
        '    ${[for (final entry in XraySeamFactory._extensions) 'developer.registerExtension('
              "'ext.zuraffa.${entry.$1}',\n"
              '      (method, parameters) async =>\n'
              '          developer.ServiceExtensionResponse.result(\n'
              '            ${entry.$2},\n'
              '          ),\n'
              '    );'].join('\n    ')}\n'
        '  }\n'
        '  return true;\n'
        '}());',
      );
  });

  Field _extensionsRegisteredField() => Field((f) {
    f
      ..name = '_extensionsRegistered'
      ..type = refer('bool')
      ..assignment = literalFalse.code
      ..docs.add(
        '/// Whether this isolate already holds the extension handlers.\n'
        '///\n'
        '/// The VM keeps one handler per extension for the process lifetime\n'
        '/// (a second registration throws `ArgumentError`), so a reinstall\n'
        '/// after `zfaXrayUninstall` must not register again. Like `_state`\n'
        '/// it is written only inside an `assert` closure.',
      );
  });

  Method _uninstall() => Method((m) {
    m
      ..name = 'zfaXrayUninstall'
      ..returns = refer('void')
      ..docs.add(
        '/// Releases the seam: cancels every open stream and forgets the\n'
        '/// binding. Assert-gated like `zfaXrayInstall`, and idempotent.',
      )
      ..body = Code(
        'assert(() {\n'
        '  final state = _state;\n'
        '  if (state != null) {\n'
        '    for (final stream in state.openStreams.values) {\n'
        '      unawaited(stream.subscription.cancel());\n'
        '    }\n'
        '    _state = null;\n'
        '  }\n'
        '  return true;\n'
        '}());',
      );
  });

  Method _registerHook() => Method((m) {
    m
      ..name = 'zfaXrayRegisterUiHook'
      ..returns = refer('void')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'hook'
            ..type = refer('ZfaXrayUiHook'),
        ),
      )
      ..docs.add(
        '/// Attaches the `zuraffa_ui` tree/diff serializer to a mounted\n'
        '/// inspector.\n'
        '///\n'
        '/// Assert-gated exactly like the install, so a release build keeps\n'
        '/// no hook reference. `zuraffa_ui` calls it when its overlay mounts\n'
        '/// and `zfaXrayClearUiHook` when it disposes.',
      )
      ..body = Code(
        'assert(() {\n'
        '  _state?.ui = hook;\n'
        '  return true;\n'
        '}());',
      );
  });

  Method _clearHook() => Method((m) {
    m
      ..name = 'zfaXrayClearUiHook'
      ..returns = refer('void')
      ..docs.add('/// Detaches the tree/diff hook on overlay dispose.')
      ..body = Code(
        'assert(() {\n'
        '  _state?.ui = null;\n'
        '  return true;\n'
        '}());',
      );
  });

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
}
