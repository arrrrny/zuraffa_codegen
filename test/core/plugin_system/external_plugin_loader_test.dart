import 'dart:async';
import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/external_plugin_loader.dart';

/// A [PluginTransport] whose reply is fixed in advance, so a test drives the
/// loader without a process or a pipe.
class _FakeTransport implements PluginTransport {
  _FakeTransport(this._reply, {this.throws = false});

  final String _reply;
  final bool throws;
  int startCalls = 0;
  final List<String> startedCommands = [];
  final List<Object?> requests = [];

  @override
  Future<void> start(String command, List<String> arguments) async {
    startCalls++;
    startedCommands.add(command);
  }

  @override
  Future<Map<String, Object?>> request(
    String method,
    Map<String, Object?> params,
  ) async {
    requests.add(method);
    if (throws) {
      throw ZfaMisuseError(
        'plugin "$method" did not answer within 30s',
        fixHint: 'start the plugin process and check its command',
      );
    }
    return jsonDecode(_reply) as Map<String, Object?>;
  }

  @override
  Future<void> close() async {}
}

/// A well-formed pluginApiVersion 1 contract payload, as a JSON string.
String _validContractJson() => jsonEncode({
  'pluginApiVersion': 1,
  'pluginId': 'zfa.forms',
  'version': '1.2.0',
  'generatedFiles': [
    {'path': 'lib/forms.zfa.dart', 'contents': 'part of app;'},
  ],
});

void main() {
  group('ExternalPluginConfig', () {
    test('reads id, command and arguments from a zfa.yaml entry', () {
      final config = externalPluginConfigFromJson({
        'id': 'zfa.forms',
        'command': 'zfa-forms',
        'arguments': ['--stdio'],
      });
      expect(config.id, 'zfa.forms');
      expect(config.command, 'zfa-forms');
      expect(config.arguments, ['--stdio']);
    });

    test('arguments default to empty when omitted', () {
      final config = externalPluginConfigFromJson({
        'id': 'zfa.forms',
        'command': 'zfa-forms',
      });
      expect(config.arguments, isEmpty);
    });

    test('a missing id or command is a ZfaMisuseError with a fix hint', () {
      expect(
        () => externalPluginConfigFromJson({'command': 'zfa-forms'}),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.toString(),
            'toString',
            contains('--> fix:'),
          ),
        ),
      );
      expect(
        () => externalPluginConfigFromJson({'id': 'zfa.forms'}),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });

  group('discoverExternalPlugins', () {
    test('reads the plugins list from a zfa.yaml document', () {
      final yaml = '''
plugins:
  - id: zfa.forms
    command: zfa-forms
    arguments: [--stdio]
  - id: zfa.audit
    command: zfa-audit
''';
      final plugins = discoverExternalPlugins(yaml);
      expect(plugins.map((p) => p.id), ['zfa.forms', 'zfa.audit']);
      expect(plugins.first.arguments, ['--stdio']);
      expect(plugins.last.arguments, isEmpty);
    });

    test('an absent plugins key yields an empty list', () {
      expect(discoverExternalPlugins('name: my-app\n'), isEmpty);
    });

    test('a malformed entry surfaces a ZfaMisuseError', () {
      expect(
        () => discoverExternalPlugins('plugins:\n  - command: zfa-forms\n'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });

  group('loadExternalPlugin', () {
    final contractJson = jsonEncode({
      'pluginApiVersion': 1,
      'pluginId': 'zfa.forms',
      'version': '1.2.0',
      'generatedFiles': [
        {'path': 'lib/forms.zfa.dart', 'contents': 'part of app;'},
      ],
    });

    test('spawns the plugin and returns its ZfaPluginContract', () async {
      final transport = _FakeTransport(contractJson);
      final contract = await loadExternalPlugin(
        ExternalPluginConfig(
          id: 'zfa.forms',
          command: 'zfa-forms',
          arguments: ['--stdio'],
        ),
        transport: transport,
      );

      expect(transport.startCalls, 1);
      expect(transport.startedCommands.single, 'zfa-forms');
      expect(contract.pluginId, 'zfa.forms');
      expect(contract.version, '1.2.0');
      expect(contract.generatedFiles.single.path, 'lib/forms.zfa.dart');
    });

    test('a non-zero pluginApiVersion is refused with a fix hint', () async {
      final transport = _FakeTransport(
        jsonEncode({
          'pluginApiVersion': 99,
          'pluginId': 'zfa.forms',
          'version': '1.0.0',
          'generatedFiles': <Object?>[],
        }),
      );
      await expectLater(
        loadExternalPlugin(
          ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
          transport: transport,
        ),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.toString(),
            'toString',
            contains('--> fix:'),
          ),
        ),
      );
    });

    test('the loader always closes the transport', () async {
      final transport = _FakeTransport(contractJson);
      var closed = false;
      final tracking = _TrackingTransport(
        transport,
        onclose: () => closed = true,
      );
      await loadExternalPlugin(
        ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
        transport: tracking,
      );
      expect(closed, isTrue);
    });

    test(
      'a request failure propagates and still closes the transport',
      () async {
        final transport = _FakeTransport(contractJson, throws: true);
        var closed = false;
        final tracking = _TrackingTransport(
          transport,
          onclose: () => closed = true,
        );
        await expectLater(
          loadExternalPlugin(
            ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
            transport: tracking,
          ),
          throwsA(isA<ZfaMisuseError>()),
        );
        expect(closed, isTrue);
      },
    );
  });

  group('discoverExternalPlugins hardening', () {
    test('rejects duplicate plugin ids with ZfaMisuseError', () {
      expect(
        () => discoverExternalPlugins('''
plugins:
  - id: zfa.forms
    command: zfa-forms
  - id: zfa.forms
    command: zfa-forms-2
'''),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a non-JSON YAML scalar with ZfaMisuseError '
        '(not a raw JsonUnsupportedObjectError)', () {
      expect(
        () => discoverExternalPlugins('''
plugins:
  - id: zfa.forms
    command: zfa-forms
    ? [a, b]
    : c
'''),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });

  group('_StdioPluginTransport JSON-RPC validation', () {
    test('accepts a well-formed 2.0 reply echoing the request id', () async {
      final manager = _FakeProcessManager();
      addTearDown(manager.dispose);
      manager.onWrite = (request) async {
        final decoded = jsonDecode(request) as Map<String, Object?>;
        manager.stdoutLine(
          jsonEncode(<String, Object?>{
            'jsonrpc': '2.0',
            'id': decoded['id'],
            'result': jsonDecode(_validContractJson()),
          }),
        );
      };
      final contract = await loadExternalPlugin(
        ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
        processManager: manager,
      );
      expect(contract.pluginId, 'zfa.forms');
    });

    test('rejects a reply whose jsonrpc is not 2.0', () async {
      final manager = _FakeProcessManager();
      addTearDown(manager.dispose);
      manager.onWrite = (request) async {
        manager.stdoutLine(
          jsonEncode(<String, Object?>{
            'jsonrpc': '1.0',
            'id': 1,
            'result': jsonDecode(_validContractJson()),
          }),
        );
      };
      await expectLater(
        loadExternalPlugin(
          ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
          processManager: manager,
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a reply that is missing jsonrpc', () async {
      final manager = _FakeProcessManager();
      addTearDown(manager.dispose);
      manager.onWrite = (request) async {
        manager.stdoutLine(
          jsonEncode(<String, Object?>{
            'id': 1,
            'result': jsonDecode(_validContractJson()),
          }),
        );
      };
      await expectLater(
        loadExternalPlugin(
          ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
          processManager: manager,
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a reply whose id does not match the request', () async {
      final manager = _FakeProcessManager();
      addTearDown(manager.dispose);
      manager.onWrite = (request) async {
        manager.stdoutLine(
          jsonEncode(<String, Object?>{
            'jsonrpc': '2.0',
            'id': 999, // the transport sends id 1 on its first request
            'result': jsonDecode(_validContractJson()),
          }),
        );
      };
      await expectLater(
        loadExternalPlugin(
          ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
          processManager: manager,
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects premature stdout EOF without the 30s wait', () async {
      final manager = _FakeProcessManager();
      addTearDown(manager.dispose);
      manager.onWrite = (request) async {
        manager.closeStdout(); // EOF with no reply and no exit
      };
      final stopwatch = Stopwatch()..start();
      await expectLater(
        loadExternalPlugin(
          ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
          processManager: manager,
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 10)));
    });

    test('delivers a reply that lands after the process exited', () async {
      final manager = _FakeProcessManager();
      addTearDown(manager.dispose);
      manager.onWrite = (request) async {
        manager.completeExit(0); // the process exits first...
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final decoded = jsonDecode(request) as Map<String, Object?>;
        manager.stdoutLine(
          jsonEncode(<String, Object?>{
            'jsonrpc': '2.0',
            'id': decoded['id'],
            'result': jsonDecode(_validContractJson()),
          }),
        ); // ...its buffered reply lands after
      };
      final contract = await loadExternalPlugin(
        ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
        processManager: manager,
      );
      expect(contract.pluginId, 'zfa.forms');
    });

    test('rejects an oversized stdout line instead of buffering it', () async {
      final manager = _FakeProcessManager();
      final oversized = 'x' * (5 * 1024 * 1024);
      manager.onWrite = (request) async {
        manager.stdoutLine(oversized);
      };
      await expectLater(
        loadExternalPlugin(
          ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
          processManager: manager,
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('close() bounds a child that ignores SIGTERM', () async {
      final manager = _FakeProcessManager(ignoreSigterm: true);
      addTearDown(manager.dispose);
      manager.onWrite = (request) async {
        final decoded = jsonDecode(request) as Map<String, Object?>;
        manager.stdoutLine(
          jsonEncode(<String, Object?>{
            'jsonrpc': '2.0',
            'id': decoded['id'],
            'result': jsonDecode(_validContractJson()),
          }),
        );
      };
      final stopwatch = Stopwatch()..start();
      final contract = await loadExternalPlugin(
        ExternalPluginConfig(id: 'zfa.forms', command: 'zfa-forms'),
        processManager: manager,
      );
      expect(contract.pluginId, 'zfa.forms');
      expect(manager.killCalls, isNotEmpty);
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 20)));
    });
  });
}

/// A [PluginTransport] that records close through a callback.
class _TrackingTransport implements PluginTransport {
  _TrackingTransport(this._inner, {required this.onclose});

  final PluginTransport _inner;
  final void Function() onclose;

  @override
  Future<void> start(String command, List<String> arguments) =>
      _inner.start(command, arguments);

  @override
  Future<Map<String, Object?>> request(
    String method,
    Map<String, Object?> params,
  ) => _inner.request(method, params);

  @override
  Future<void> close() async {
    onclose();
    await _inner.close();
  }
}

/// A [ZfaProcessManager] whose child is scripted line by line, so the stdio
/// transport can be driven without a real process. The child's exit code is
/// set by the test (or never, to simulate a child that ignores SIGTERM).
class _FakeProcessManager implements ZfaProcessManager {
  _FakeProcessManager({this.ignoreSigterm = false});

  final List<String> writtenLines = <String>[];
  final List<int> killCalls = <int>[];
  final StreamController<List<int>> _stdout =
      StreamController<List<int>>.broadcast();
  final StreamController<List<int>> _stderr =
      StreamController<List<int>>.broadcast();
  final Completer<int> _exit = Completer<int>();

  /// When true, [kill] does not settle the child: it ignores SIGTERM.
  final bool ignoreSigterm;

  /// Drives the child's reply to one written request.
  Future<void> Function(String request)? onWrite;

  void stdoutLine(String line) => _stdout.add(utf8.encode('$line\n'));

  void closeStdout() => _stdout.close();

  void completeExit(int code) {
    if (!_exit.isCompleted) _exit.complete(code);
  }

  Future<void> dispose() async {
    await _stdout.close();
    await _stderr.close();
  }

  @override
  Future<ZfaProcess> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  }) async {
    return ZfaProcess(
      pid: 4242,
      stdout: _stdout.stream,
      stderr: _stderr.stream,
      exitCode: _exit.future,
      writeLine: (line) async {
        writtenLines.add(line);
        final handler = onWrite;
        if (handler != null) await handler(line);
      },
      closeStdin: () async {},
      kill: () {
        killCalls.add(1);
        if (!ignoreSigterm && !_exit.isCompleted) _exit.complete(-15);
      },
    );
  }

  @override
  Future<ZfaProcessResult> run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
    Duration? timeout,
  }) => throw UnimplementedError();

  @override
  ZfaProcessResult runSync(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  }) => throw UnimplementedError();

  @override
  bool canRun(String executable) => false;
}
