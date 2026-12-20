part of 'xray_seam_factory.dart';

extension XrayTestSuiteEmitter on XraySeamFactory {
  // ---------------------------------------------------------------------------
  // test/xray/zfa_xray_test.dart
  // ---------------------------------------------------------------------------

  String _testSuite(String appName, String coreVersion, String kernelImport) =>
      _emit(
        appName,
        coreVersion,
        Library((lib) {
          lib
            ..directives.addAll([
              Directive.import('dart:async'),
              Directive.import('dart:convert'),
              Directive.import('dart:io'),
              Directive.import('package:test/test.dart'),
              Directive.import('package:vm_service/vm_service_io.dart'),
              Directive.import(kernelImport),
              Directive.import('package:$appName/src/app/$appName.dart'),
              Directive.import('package:$appName/src/xray/zfa_xray.dart'),
              Directive.import(
                'package:$appName/src/xray/xray_test_client.dart',
              ),
            ])
            ..body.addAll([
              _fakeNavigationClass(),
              _fakeUiHookClass(),
              Method(
                (m) => m
                  ..name = 'main'
                  ..returns = refer('void')
                  ..body = Code(
                    _testSuiteBody.replaceAll(_appNamePlaceholder, appName),
                  ),
              ),
            ]);
        }),
      );

  /// Replaced with the app's package name in the emitted suite: the raw
  /// suite keeps every Dart `$` literal, so the name travels as a token.
  static const String _appNamePlaceholder = '__APP_NAME__';

  static const String _testSuiteBody = r'''
  group('zfa_xray', () {
    tearDown(zfaXrayUninstall);

    void installSeam({
      ZfaNavigationPort? navigation,
      Map<String, ZfaXrayIntentBinding> intents =
          const <String, ZfaXrayIntentBinding>{},
      Map<String, ZfaXrayStreamBinding> streams =
          const <String, ZfaXrayStreamBinding>{},
    }) {
      zfaXrayInstall(
        store: ZfaStore(registry: ZfaTypeRegistry()),
        navigation: navigation ?? _FakeNavigation(),
        intents: intents,
        streams: streams,
      );
    }

    test('an install without a store or a container is refused', () {
      expect(
        () => zfaXrayInstall(navigation: _FakeNavigation()),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('a booted composition container is the install store', () async {
      final booted = await boot(
        persistence: const ZfaPersistenceDescriptor.inMemory(),
      );
      final failure = booted.errorOrNull;
      expect(failure, isNull, reason: '$failure');
      final app = booted.valueOrNull!;
      addTearDown(app.dispose);
      expect(
        () => zfaXrayInstall(
          container: app.container,
          navigation: _FakeNavigation(),
        ),
        throwsA(isA<ZfaMisuseError>()),
        reason: 'an unpopulated registry is the kernel\'s own refusal',
      );
      zfaXrayInstall(
        container: app.container,
        store: ZfaStore(registry: ZfaTypeRegistry()),
        navigation: _FakeNavigation(),
      );
      expect(jsonDecode(zfaXrayDescribeJson()), containsPair('route', '/'));
    });

    test('every probe is a top-level String function', () {
      expect(zfaXrayQueryStoreJson, isA<String Function(String)>());
      expect(zfaXrayDispatchIntentJson, isA<String Function(String)>());
      expect(zfaXrayTreeJson, isA<String Function(String)>());
      expect(zfaXrayDiffJson, isA<String Function(String)>());
    });

    test('an uninstalled seam answers structured failures, never throws', () {
      for (final answer in <String>[
        zfaXrayQueryStoreJson('{"store":"Product"}'),
        zfaXrayDispatchIntentJson('{"intent":"AddToCart"}'),
        zfaXrayTreeJson('{}'),
        zfaXrayDiffJson('{}'),
      ]) {
        final decoded = jsonDecode(answer) as Map<String, Object?>;
        final failure = decoded['failure'] as Map<String, Object?>;
        expect(failure['code'], 'xray.not-installed');
      }
    });

    test('a malformed request is a boundary failure', () {
      final decoded =
          jsonDecode(zfaXrayQueryStoreJson('not json')) as Map<String, Object?>;
      final failure = decoded['failure'] as Map<String, Object?>;
      expect(failure['code'], 'xray.request.invalid');
    });

    test('describe reports the bound app surface', () async {
      installSeam();
      final decoded =
          jsonDecode(zfaXrayDescribeJson()) as Map<String, Object?>;
      expect(decoded['route'], '/');
      expect(decoded['storeTypes'], isEmpty);
      expect(decoded['ui'], isFalse);
    });

    test('an unknown store is a structured not-found', () async {
      installSeam();
      final decoded =
          jsonDecode(zfaXrayQueryStoreJson('{"store":"Product"}'))
              as Map<String, Object?>;
      final failure = decoded['failure'] as Map<String, Object?>;
      expect(failure['code'], 'xray.store.unknown');
    });

    test('an unknown intent is a structured not-found', () async {
      installSeam();
      final decoded =
          jsonDecode(zfaXrayDispatchIntentJson('{"intent":"AddToCart"}'))
              as Map<String, Object?>;
      final failure = decoded['failure'] as Map<String, Object?>;
      expect(failure['code'], 'xray.intent.unknown');
    });

    test('a fromWire rejection is the app verdict, not a seam failure', () async {
      installSeam(
        intents: <String, ZfaXrayIntentBinding>{
          'AddToCart': ZfaXrayIntentBinding(
            decode: (wire) => throw AppFailure.boundaryViolation(
              message: 'quantity must be positive',
              violations: const <FieldViolation>[],
              code: 'intent.bad-quantity',
            ),
            dispatch: (intent) => null,
          ),
        },
      );
      final decoded =
          jsonDecode(zfaXrayDispatchIntentJson('{"intent":"AddToCart"}'))
              as Map<String, Object?>;
      expect(decoded['accepted'], isFalse);
      expect(decoded['rejection'], 'quantity must be positive');
    });

    test('tree and diff answer the attached UiNode hook', () async {
      installSeam();
      final tree = jsonDecode(zfaXrayTreeJson('{}')) as Map<String, Object?>;
      expect(
        (tree['failure'] as Map<String, Object?>)['code'],
        'xray.ui.unavailable',
      );
      zfaXrayRegisterUiHook(_FakeUiHook());
      final bound = jsonDecode(zfaXrayTreeJson('{}')) as Map<String, Object?>;
      expect(
        (bound['tree'] as Map<String, Object?>)['root'],
        isA<Map<String, Object?>>(),
      );
      final diff = jsonDecode(zfaXrayDiffJson('{}')) as Map<String, Object?>;
      expect(diff['diff'], isA<Map<String, Object?>>());
    });

    test('stream open and cancel round-trip', () async {
      installSeam(
        streams: <String, ZfaXrayStreamBinding>{
          'ticks': ZfaXrayStreamBinding(
            open: (payload) => Stream<Map<String, Object?>>.fromIterable(
              <Map<String, Object?>>[
                <String, Object?>{'n': 1},
                <String, Object?>{'n': 2},
              ],
            ),
          ),
        },
      );
      final opened =
          jsonDecode(zfaXrayOpenStreamJson('{"stream":"ticks"}'))
              as Map<String, Object?>;
      final id = opened['streamId'] as String;
      await Future<void>.delayed(Duration.zero);
      final polled =
          jsonDecode(zfaXrayPollStreamJson('{"streamId":"$id"}'))
              as Map<String, Object?>;
      expect(polled['events'], hasLength(2));
      final cancelled =
          jsonDecode(zfaXrayCancelStreamJson('{"streamId":"$id"}'))
              as Map<String, Object?>;
      expect(cancelled['cancelled'], isTrue);
    });

    test('navigate answers the port verdict and moves the route', () async {
      final navigation = _FakeNavigation();
      installSeam(navigation: navigation);
      final answer = await zfaXrayNavigateJson('{"name":"Item"}');
      expect(jsonDecode(answer), <String, Object?>{'ok': true});
      expect(navigation.currentState.path, 'Item');
    });

    test('XrayTestClient drives the same probes headless', () async {
      installSeam();
      final client = XrayTestClient(
        XrayInProcessTransport(<String, FutureOr<String> Function(String)>{
          XrayProbeSet.describe: (request) => zfaXrayDescribeJson(),
          XrayProbeSet.queryStore: zfaXrayQueryStoreJson,
          XrayProbeSet.dispatchIntent: zfaXrayDispatchIntentJson,
          XrayProbeSet.navigate: zfaXrayNavigateJson,
          XrayProbeSet.openStream: zfaXrayOpenStreamJson,
          XrayProbeSet.pollStream: zfaXrayPollStreamJson,
          XrayProbeSet.cancelStream: zfaXrayCancelStreamJson,
          XrayProbeSet.tree: zfaXrayTreeJson,
          XrayProbeSet.diff: zfaXrayDiffJson,
        }),
      );
      expect(await client.describe(), isNotEmpty);
      await expectLater(
        client.queryStore(store: 'Product'),
        throwsA(isA<AppFailure>()),
      );
      await expectLater(client.tree(), throwsA(isA<AppFailure>()));
    });

    test('the live VM-service transport drives the same probes', () async {
      final uri = Platform.environment['ZFA_XRAY_VM_SERVICE_URI'];
      if (uri == null || uri.isEmpty) {
        markTestSkipped(
          'set ZFA_XRAY_VM_SERVICE_URI to the ws:// URI of a running app',
        );
        return;
      }
      final service = await vmServiceConnectUri(uri);
      addTearDown(service.dispose);
      final client = XrayTestClient(XrayVmServiceTransport(service));
      expect(await client.describe(), isNotEmpty);
    });

    test('a release AOT binary tree-shakes the extension bridge', () async {
      final executable = Platform.resolvedExecutable;
      if (!executable.split(Platform.pathSeparator).last.startsWith('dart')) {
        markTestSkipped('the AOT compile probe needs the Dart VM executable, '
            'not $executable');
        return;
      }
      final directory = Directory.systemTemp.createTempSync(
        'zfa_xray_release_',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final entrypoint = File('${directory.path}/release_probe.dart')
        ..writeAsStringSync(
          "import 'package:__APP_NAME__/src/xray/zfa_xray.dart';\n"
          '\n'
          'void main() {\n'
          "  print('zfa-xray-release-probe');\n"
          '  zfaXrayInstall(\n'
          "    container: throw StateError('release probe'),\n"
          "    navigation: throw StateError('release probe'),\n"
          '  );\n'
          '}\n',
        );
      final binary = '${directory.path}/release_probe';
      final compiled = await Process.run(
        Platform.resolvedExecutable,
        <String>[
          'compile',
          'exe',
          '--packages=${Directory.current.path}/.dart_tool/package_config.json',
          '--output=$binary',
          entrypoint.path,
        ],
      );
      expect(
        compiled.exitCode,
        0,
        reason: '${compiled.stdout}\n${compiled.stderr}',
      );
      final bytes = File(binary).readAsBytesSync();
      bool carries(String needle) {
        final pattern = utf8.encode(needle);
        for (var start = 0; start + pattern.length <= bytes.length; start++) {
          var matches = true;
          for (var index = 0; index < pattern.length; index++) {
            if (bytes[start + index] != pattern[index]) {
              matches = false;
              break;
            }
          }
          if (matches) return true;
        }
        return false;
      }

      expect(
        carries('zfa-xray-release-probe'),
        isTrue,
        reason: 'the scan reads a string the release binary retains',
      );
      expect(
        carries('ext.zuraffa.'),
        isFalse,
        reason: 'release must tree-shake every extension registration',
      );
    });
  });
''';
}
