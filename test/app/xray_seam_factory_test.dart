import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The app-side X-Ray seam emitter (zuraffa_codegen#757).
///
/// The seam is runtime code emitted into a consumer app, so this suite pins
/// what it says structurally: the three paths, byte determinism, the probe and
/// extension vocabulary, the absence of the banned v7 seams, and the release
/// guard every registration must live behind.
void main() {
  const factory = XraySeamFactory();

  Map<String, String> files() => {
    for (final operation in factory.emit(
      appName: 'demo_app',
      coreVersion: '8.0.0-dev.38',
    ))
      operation.path: operation.content!,
  };

  String seam() {
    final all = files();
    final parts = all.entries
        .where(
          (entry) =>
              entry.key.startsWith('lib/src/xray/zfa_xray/') &&
              entry.key != XraySeamFactory.seamPath,
        )
        .map((entry) => entry.value)
        .join('\n');
    return '${all[XraySeamFactory.seamPath]!}\n$parts';
  }

  /// The text between the install's `assert(() {` and the `}());` closing it.
  String installAssertSpan(String source) {
    final start = source.indexOf('void zfaXrayInstall');
    expect(start, isNonNegative, reason: 'zfaXrayInstall must be emitted');
    final assertStart = source.indexOf('assert(() {', start);
    expect(assertStart, isNonNegative, reason: 'the install must be asserted');
    final end = source.indexOf('}());', assertStart);
    expect(end, isNonNegative);
    return source.substring(assertStart, end);
  }

  group('XraySeamFactory', () {
    test('emits the seam, the test client and the E2E suite in order', () {
      final paths = factory
          .emit(appName: 'demo_app', coreVersion: '8.0.0-dev.38')
          .map((operation) => operation.path)
          .toList();

      expect(paths, orderedEquals(List<String>.from(paths)..sort()));
      final expected = <String>[
        XraySeamFactory.testClientPath,
        XraySeamFactory.seamPath,
        ...XraySeamFactory.seamPartPaths,
        XraySeamFactory.testPath,
      ];
      expect(paths, orderedEquals(expected..sort()));
    });

    test('every file carries the generated header and the app identity', () {
      for (final entry in files().entries) {
        final content = entry.value;
        expect(content, startsWith('${XraySeamFactory.generatedHeader}\n'));
        expect(
          content,
          contains('// proof.v2 | package:demo_app | layer:3'),
          reason: '${entry.key} names the app it was emitted for',
        );
      }
    });

    test('emission is byte-deterministic', () {
      expect(files(), files());
    });

    test('the path constants are pinned literally, so a slash mutation cannot hide', () {
      expect(XraySeamFactory.seamPath, 'lib/src/xray/zfa_xray.dart');
      expect(XraySeamFactory.testClientPath, 'test/xray/xray_test_client.dart');
      expect(XraySeamFactory.testPath, 'test/xray/zfa_xray_test.dart');
      expect(XraySeamFactory.seamPartPaths, <String>[
        'lib/src/xray/zfa_xray/bindings.dart',
        'lib/src/xray/zfa_xray/state.dart',
        'lib/src/xray/zfa_xray/json_dispatch.dart',
        'lib/src/xray/zfa_xray/poll_open_stream.dart',
        'lib/src/xray/zfa_xray/registrar.dart',
      ]);
    });

    test(
      'the test client is emitted under test/, never in production lib/',
      () {
        final paths = files().keys.toList();
        expect(
          paths,
          contains('test/xray/xray_test_client.dart'),
          reason: 'the E2E client is emitted into the consumer\'s test/ tree',
        );
        expect(
          paths,
          isNot(contains('lib/src/xray/xray_test_client.dart')),
          reason:
              'the client must not land in the consumer\'s production lib/ '
              '(issue #2221)',
        );
      },
    );

    test('the emitted suite imports the test client by relative path', () {
      final suite = files()[XraySeamFactory.testPath]!;
      expect(
        suite,
        contains("import 'xray_test_client.dart';"),
        reason:
            'the suite and the client share test/xray/, so the import is '
            'relative, not a package: import into production src/',
      );
      expect(
        suite,
        isNot(
          contains("import 'package:demo_app/src/xray/xray_test_client.dart'"),
        ),
        reason:
            'the client is not in the consumer\'s production lib/ '
            '(issue #2221)',
      );
    });

    test('the seam exposes the four documented probes', () {
      final source = seam();
      for (final probe in const <String>[
        'zfaXrayQueryStoreJson',
        'zfaXrayDispatchIntentJson',
        'zfaXrayTreeJson',
        'zfaXrayDiffJson',
      ]) {
        expect(
          source,
          contains('String $probe(String requestJson)'),
          reason: '$probe is the probe contract the MCP bridge evaluates',
        );
      }
    });

    test('the seam registers the thirteen ext.zuraffa.* extensions', () {
      final source = seam();
      for (final name in const <String>[
        'describe',
        'query',
        'dispatch',
        'stream.open',
        'stream.poll',
        'stream.cancel',
        'navigate',
        'tree',
        'diff',
        'ui.act',
        'ui.query',
        'store.seed',
        'task.waitIdle',
      ]) {
        expect(source, contains("'ext.zuraffa.$name'"));
      }
      expect(
        'ext.zuraffa.'.allMatches(source).length,
        greaterThanOrEqualTo(13),
      );
    });

    test('every extension registration lives behind the assert guard', () {
      final span = installAssertSpan(seam());

      expect(
        'developer.registerExtension('.allMatches(span).length,
        13,
        reason: 'all thirteen registrations must be inside the assert closure',
      );
      expect(
        'developer.registerExtension('.allMatches(seam()).length,
        13,
        reason: 'no registration may exist outside the assert closure',
      );
      expect(span, contains('_extensionsRegistered = true;'));
    });

    test('the debug state is written only inside an assert closure', () {
      final source = seam();
      final spans = <String>[
        for (
          var start = source.indexOf('assert(() {');
          start >= 0;
          start = source.indexOf('assert(() {', start + 1)
        )
          source.substring(start, source.indexOf('}());', start)),
      ];
      expect(spans, isNotEmpty);
      final assignments = <String>[
        for (final match in RegExp(
          r'_state = |_extensionsRegistered = |_state\?\.ui = ',
        ).allMatches(source))
          match.group(0)!,
      ];
      expect(assignments, isNotEmpty);
      for (final match in RegExp(
        r'_state = |_extensionsRegistered = |_state\?\.ui = ',
      ).allMatches(source)) {
        final statement = source.substring(match.start, match.end);
        expect(
          spans.any((span) => span.contains(statement)),
          isTrue,
          reason: '${match.group(0)} at ${match.start} must be asserted',
        );
      }
    });

    test('the seam uses no v7 locator, router or hand-written JSON codec', () {
      final source = seam();
      expect(source, isNot(contains('get_it')));
      expect(source, isNot(contains('go_router')));
      expect(source, contains('descriptor.fieldByPath'));
      // `ZorphyEntityBase` is generic, so the emitted read names its type
      // argument: a raw type is `strict_raw_type` under the consumer lint set.
      expect(
        source,
        contains('state.store.readAll<ZorphyEntityBase<Object?>>'),
      );
      expect(source, contains('state.navigation.goNamed'));
    });

    test('the seam binds the composition container at its install site', () {
      final source = seam();
      expect(
        source,
        isNot(contains('app_composition.dart')),
        reason: 'the seam may only import what `zfa app` itself emits',
      );
      expect(source, contains('ZfaContainer? container,'));
      expect(
        source,
        contains('container?.requireStore()'),
        reason: 'the container is the install-site source of the store',
      );
      expect(source, contains('required ZfaNavigationPort navigation,'));
      expect(
        source,
        isNot(contains('required ZfaStore store,')),
        reason: 'the store is derived from the container, not required',
      );
    });

    test('the test client emits the live VM-service transport', () {
      final source = files()[XraySeamFactory.testClientPath]!;
      expect(
        source,
        contains("import 'package:vm_service/vm_service.dart';"),
        reason: 'the live transport speaks the VM service protocol',
      );
      expect(source, contains('final class XrayVmServiceTransport'));
      expect(source, contains('implements XrayProbeTransport'));
      expect(
        source,
        contains('service.callServiceExtension('),
        reason: 'the live transport drives the generated ext.zuraffa.* API',
      );
      expect(
        source,
        contains('isolateId: isolateId ?? (await service.getVM())'),
        reason: 'extension methods are isolate-scoped',
      );
      expect(
        source,
        contains('final result = response.json;'),
        reason: 'the VM inlines the handler answer as the JSON-RPC result',
      );
      expect(source, contains("'ext.zuraffa.query'"));
      expect(source, contains('static String? extensionOf(String probe)'));
    });

    test(
      'the emitted suite measures release tree-shaking on an AOT binary',
      () {
        final source = files()[XraySeamFactory.testPath]!;
        expect(source, contains("'compile',"));
        expect(source, contains("'exe',"));
        expect(
          source,
          contains('--packages='),
          reason: 'the probe compiles outside the package with its config',
        );
        expect(source, contains("carries('zfa-xray-release-probe')"));
        expect(source, contains("carries('ext.zuraffa.')"));
        expect(
          source,
          contains('release must tree-shake every extension registration'),
        );
      },
    );

    test('the UI hook is the narrow zuraffa_ui seam', () {
      final source = seam();
      expect(source, contains('abstract interface class ZfaXrayUiHook'));
      expect(source, contains('void zfaXrayRegisterUiHook('));
      expect(source, contains('void zfaXrayClearUiHook('));
    });

    test('the UI hook carries the query and act operations', () {
      final source = seam();
      expect(source, contains('Map<String, Object?> query('));
      expect(source, contains('Future<Map<String, Object?>> act('));
    });

    test('the install binds the durable task runner', () {
      final source = seam();
      expect(source, contains('ZfaTaskRunner? taskRunner,'));
      expect(source, contains('taskRunner: taskRunner,'));
    });

    test('the test client drives both transports through one interface', () {
      final source = files()[XraySeamFactory.testClientPath]!;
      expect(source, contains('abstract interface class XrayProbeTransport'));
      expect(source, contains('final class XrayInProcessTransport'));
      expect(source, contains('final class XrayProbeSet'));
      expect(source, contains('final class XrayTestClient'));
      for (final method in const <String>[
        'describe',
        'queryStore',
        'dispatchIntent',
        'tree',
        'diff',
        'navigate',
        'openStream',
        'pollStream',
        'cancelStream',
        'uiAct',
        'uiQuery',
        'seedStore',
        'waitTaskIdle',
      ]) {
        expect(source, contains('Future<Map<String, Object?>> $method('));
      }
    });

    test('the probe set names every probe and the transport takes futures', () {
      final source = files()[XraySeamFactory.testClientPath]!;
      for (final probe in const <String>[
        'describe',
        'queryStore',
        'dispatchIntent',
        'navigate',
        'openStream',
        'pollStream',
        'cancelStream',
        'tree',
        'diff',
        'uiAct',
        'uiQuery',
        'seedStore',
        'waitTaskIdle',
      ]) {
        expect(
          source,
          contains('static const String $probe = '),
          reason: '$probe is wireable by name',
        );
      }
      expect(
        source,
        contains('Map<String, FutureOr<String> Function(String requestJson)>'),
        reason: 'the async navigate probe must be wireable headless',
      );
      expect(source, contains('return function(requestJson);'));
    });

    test('the seam normalizes wire inputs and buffers async failures', () {
      final source = seam();
      expect(
        source,
        contains('path is Map<String, Object?>'),
        reason: 'jsonDecode never answers Map<String, String>',
      );
      expect(source, contains('query is Map<String, Object?>'));
      expect(source, contains("MapEntry(key, '\$value')"));
      expect(
        source,
        contains('descriptor.toWire(record)[field.name]'),
        reason: 'predicates compare in one wire vocabulary',
      );
      expect(
        source,
        contains('state.lastDispatchFailure'),
        reason: 'a fire-and-forget dispatch error is drained, not unhandled',
      );
    });

    test('an open stream owns its subscription after construction', () {
      final source = seam();
      expect(source, contains('subscription = source.listen('));
      expect(source, isNot(contains('late final _ZfaXrayStream stream;')));
    });
  });

  group('xray seam root+part split (#1869)', () {
    /// The seam root and the part files it is split into, by emission path.
    List<String> seamPaths(Map<String, String> files) =>
        files.keys
            .where(
              (path) =>
                  path == XraySeamFactory.seamPath ||
                  path.startsWith('lib/src/xray/zfa_xray/'),
            )
            .toList()
          ..sort();

    test('the seam emits a root plus part files under lib/src/xray/zfa_xray/', () {
      final paths = factory
          .emit(appName: 'demo_app', coreVersion: '8.0.0-dev.38')
          .map((operation) => operation.path)
          .toList();
      final parts = seamPaths({
        for (final operation in factory.emit(
          appName: 'demo_app',
          coreVersion: '8.0.0-dev.38',
        ))
          operation.path: operation.content!,
      }).where((path) => path != XraySeamFactory.seamPath).toList();

      expect(paths, contains(XraySeamFactory.seamPath));
      expect(
        parts,
        isNotEmpty,
        reason:
            'the seam must be emitted as a root plus part files, not one file',
      );
      for (final part in parts) {
        expect(part, startsWith('lib/src/xray/zfa_xray/'));
      }
    });

    test('every seam file is <= 600 LOC, the issue\'s hard cap', () {
      final files = <String, String>{
        for (final operation in factory.emit(
          appName: 'demo_app',
          coreVersion: '8.0.0-dev.38',
        ))
          operation.path: operation.content!,
      };
      for (final path in seamPaths(files)) {
        final lines = files[path]!.split('\n').length;
        expect(
          lines,
          lessThanOrEqualTo(600),
          reason: '$path is $lines LOC (hard limit 600)',
        );
      }
    });

    test(
      'the root carries the part directives and the parts part-of the root',
      () {
        final files = <String, String>{
          for (final operation in factory.emit(
            appName: 'demo_app',
            coreVersion: '8.0.0-dev.38',
          ))
            operation.path: operation.content!,
        };
        final root = files[XraySeamFactory.seamPath]!;
        final parts = seamPaths(files)
            .where((path) => path != XraySeamFactory.seamPath);

        expect(
          root,
          contains("part 'zfa_xray/"),
          reason: 'the root must list its parts',
        );
        for (final part in parts) {
          expect(
            files[part],
            contains("part of '../zfa_xray.dart';"),
            reason: '$part must be a part of the root',
          );
          expect(
            files[part],
            isNot(contains("import 'package:")),
            reason: '$part is a part: it must not carry imports of its own',
          );
        }
      },
    );

    test('the root+parts union keeps every public seam member', () {
      final files = <String, String>{
        for (final operation in factory.emit(
          appName: 'demo_app',
          coreVersion: '8.0.0-dev.38',
        ))
          operation.path: operation.content!,
      };
      final union = seamPaths(files).map((path) => files[path]!).join('\n');

      for (final probe in const <String>[
        'zfaXrayDescribeJson',
        'zfaXrayQueryStoreJson',
        'zfaXrayDispatchIntentJson',
        'zfaXrayOpenStreamJson',
        'zfaXrayPollStreamJson',
        'zfaXrayCancelStreamJson',
        'zfaXrayNavigateJson',
        'zfaXrayTreeJson',
        'zfaXrayDiffJson',
        'zfaXrayUiActJson',
        'zfaXrayUiQueryJson',
        'zfaXraySeedStoreJson',
        'zfaXrayWaitTaskIdleJson',
      ]) {
        expect(union, contains(probe), reason: '$probe must survive the split');
      }
      for (final member in const <String>[
        'abstract interface class ZfaXrayUiHook',
        'class ZfaXrayIntentBinding',
        'class ZfaXrayStreamBinding',
        'void zfaXrayInstall(',
        'void zfaXrayUninstall(',
        'void zfaXrayRegisterUiHook(',
        'void zfaXrayClearUiHook(',
        '_matches(',
        '_ordered(',
        '_compareRecords(',
        '_compareValues(',
      ]) {
        expect(
          union,
          contains(member),
          reason: '$member must survive the split',
        );
      }
    });
  });
}
