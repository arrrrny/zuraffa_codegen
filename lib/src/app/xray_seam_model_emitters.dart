part of 'xray_seam_factory.dart';

extension _XraySeamModelEmitters on XraySeamFactory {
  String _header(String appName, String coreVersion) =>
      '${XraySeamFactory.generatedHeader}\n'
      '// proof.v2 | package:$appName | layer:3 | '
      'source:zuraffa_core@$coreVersion';

  String _emit(String appName, String coreVersion, Library spec) =>
      '${_header(appName, coreVersion)}\n\n'
      '${CodeBuilderFactory.emit(spec)}';

  // ---------------------------------------------------------------------------
  // lib/src/xray/zfa_xray.dart
  // ---------------------------------------------------------------------------

  String _seam(String appName, String coreVersion) => _emit(
    appName,
    coreVersion,
    Library((lib) {
      lib
        ..directives.addAll([
          Directive.import('dart:async'),
          Directive.import('dart:convert'),
          Directive.import('dart:developer', as: 'developer'),
          Directive.import('package:zuraffa/zuraffa.dart'),
        ])
        ..body.addAll([
          _uiHookClass(),
          _intentBindingClass(),
          _streamBindingClass(),
          _prefixConstant(),
          _streamStateClass(),
          _stateClass(),
          _stateField(),
          _extensionsRegisteredField(),
          _install(),
          _uninstall(),
          _registerHook(),
          _clearHook(),
          _describeProbe(),
          _queryProbe(),
          _matchesHelper(),
          _orderedHelper(),
          _compareRecordsHelper(),
          _compareValuesHelper(),
          _dispatchProbe(),
          _treeProbe(),
          _diffProbe(),
          _openStreamProbe(),
          _pollStreamProbe(),
          _cancelStreamProbe(),
          _navigateProbe(),
          _requireState(),
          _decodeRequest(),
          _stringField(),
          _failureHelper(),
          _guardHelper(),
        ]);
    }),
  );

  Class _uiHookClass() => Class((c) {
    c
      ..name = 'ZfaXrayUiHook'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.add(
        '/// The narrow tree/diff seam `zuraffa_ui` attaches to when it mounts\n'
        '/// (arrrrny/zuraffa_ui#181).\n'
        '///\n'
        '/// The seam stays UI-kit agnostic: a pure-Dart app registers nothing\n'
        '/// and the `tree`/`diff` probes answer a structured `AppFailure`\n'
        '/// instead of pretending the app renders no nodes.',
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'treeJson'
            ..returns = refer('Map<String, Object?>')
            ..docs.add(
              '/// The rendered `UiNode` tree, keyed by `contractId`.',
            ),
        ),
        Method(
          (m) => m
            ..name = 'diffJson'
            ..returns = refer('Map<String, Object?>')
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'before'
                  ..type = refer('Map<String, Object?>'),
              ),
              Parameter(
                (p) => p
                  ..name = 'after'
                  ..type = refer('Map<String, Object?>'),
              ),
            ])
            ..docs.add(
              '/// The structural diff between two captured trees, keyed by\n'
              '/// `contractId`.',
            ),
        ),
      ]);
  });

  Class _intentBindingClass() => Class((c) {
    c
      ..name = 'ZfaXrayIntentBinding'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// One `@ZorphyIntent` the seam can decode and dispatch.\n'
        '///\n'
        '/// `decode` is the intent\'s generated `fromWire` with\n'
        '/// `ZorphyWireMode.strict`; the seam never hand-writes a JSON\n'
        '/// decoder. `dispatch` runs the intent through the app\'s own\n'
        '/// generated use case, so the answer is the app\'s verdict.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'decode'
            ..modifier = FieldModifier.final$
            ..type = refer(
              'ZorphyIntentBase Function(Map<String, Object?> wire)',
            ),
        ),
        Field(
          (f) => f
            ..name = 'dispatch'
            ..modifier = FieldModifier.final$
            ..type = refer('Object? Function(ZorphyIntentBase intent)'),
        ),
      ])
      ..constructors.add(
        Constructor((ctor) {
          ctor
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'decode'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'dispatch'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]);
        }),
      );
  });

  Class _streamBindingClass() => Class((c) {
    c
      ..name = 'ZfaXrayStreamBinding'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// One named event stream the `ext.zuraffa.stream.*` extensions can\n'
        '/// open, poll and cancel.',
      )
      ..fields.add(
        Field(
          (f) => f
            ..name = 'open'
            ..modifier = FieldModifier.final$
            ..type = refer(
              'Stream<Map<String, Object?>> Function(Map<String, Object?> payload)',
            ),
        ),
      )
      ..constructors.add(
        Constructor((ctor) {
          ctor
            ..constant = true
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'open'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            );
        }),
      );
  });

  Field _prefixConstant() => Field((f) {
    f
      ..modifier = FieldModifier.constant
      ..name = 'kZfaXrayExtensionPrefix'
      ..type = refer('String')
      ..assignment = literalString('ext.zuraffa.').code
      ..docs.add(
        '/// The method-name prefix every registered extension carries.',
      );
  });

  Class _streamStateClass() => Class((c) {
    c
      ..name = '_ZfaXrayStream'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// One open stream: its subscription and the events buffered since\n'
        '/// the last poll.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'subscription'
            ..late = true
            ..modifier = FieldModifier.final$
            ..type = refer('StreamSubscription<Map<String, Object?>>'),
        ),
        Field(
          (f) => f
            ..name = 'events'
            ..modifier = FieldModifier.final$
            ..type = refer('List<Map<String, Object?>>')
            ..assignment = Code('<Map<String, Object?>>[]'),
        ),
        Field(
          (f) => f
            ..name = 'failure'
            ..type = refer('AppFailure?'),
        ),
        Field(
          (f) => f
            ..name = 'done'
            ..type = refer('bool')
            ..assignment = literalFalse.code,
        ),
      ])
      ..constructors.add(
        Constructor((ctor) {
          ctor
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'source'
                  ..type = refer('Stream<Map<String, Object?>>'),
              ),
            )
            ..body = Code(
              'subscription = source.listen(\n'
              '  events.add,\n'
              '  onError: (Object error) {\n'
              '    failure = error is AppFailure\n'
              '        ? error\n'
              '        : AppFailure.unexpected(\n'
              "            message: '\$error',\n"
              "            code: 'xray.stream.error',\n"
              '          );\n'
              '  },\n'
              '  onDone: () => done = true,\n'
              ');',
            );
        }),
      );
  });

  Class _stateClass() => Class((c) {
    c
      ..name = '_ZfaXrayState'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// Everything one installed seam holds, all of it debug-only.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'store'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaStore'),
        ),
        Field(
          (f) => f
            ..name = 'navigation'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaNavigationPort'),
        ),
        Field(
          (f) => f
            ..name = 'intents'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, ZfaXrayIntentBinding>'),
        ),
        Field(
          (f) => f
            ..name = 'streams'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, ZfaXrayStreamBinding>'),
        ),
        Field(
          (f) => f
            ..name = 'openStreams'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, _ZfaXrayStream>')
            ..assignment = Code('<String, _ZfaXrayStream>{}'),
        ),
        Field(
          (f) => f
            ..name = 'ui'
            ..type = refer('ZfaXrayUiHook?'),
        ),
        Field(
          (f) => f
            ..name = 'lastTree'
            ..type = refer('Map<String, Object?>?'),
        ),
        Field(
          (f) => f
            ..name = 'lastDispatchFailure'
            ..type = refer('String?')
            ..docs.add(
              '/// The last asynchronous intent failure a fire-and-forget\n'
              '/// dispatch reported, surfaced by the describe probe.',
            ),
        ),
        Field(
          (f) => f
            ..name = 'nextStreamId'
            ..type = refer('int')
            ..assignment = literalNum(1).code,
        ),
      ])
      ..constructors.add(
        Constructor((ctor) {
          ctor
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'store'
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'navigation'
                  ..toThis = true,
              ),
            ])
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'intents'
                  ..named = true
                  ..defaultTo = Code('const <String, ZfaXrayIntentBinding>{}')
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'streams'
                  ..named = true
                  ..defaultTo = Code('const <String, ZfaXrayStreamBinding>{}')
                  ..toThis = true,
              ),
            ]);
        }),
      );
  });

  Field _stateField() => Field((f) {
    f
      ..name = '_state'
      ..type = refer('_ZfaXrayState?')
      ..docs.add(
        '/// The debug-only seam state.\n'
        '///\n'
        '/// It is assigned exclusively from `zfaXrayInstall`\'s `assert`\n'
        '/// closure, so a release build carries neither the state nor the\n'
        '/// extensions that read it (`ZFA020` enforces the shape).',
      );
  });
}
