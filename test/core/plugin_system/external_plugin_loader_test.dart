import 'dart:convert';

import 'package:test/test.dart';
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

void main() {
  group('ExternalPluginConfig', () {
    test('reads id, command and arguments from a zfa.yaml entry', () {
      final config = ExternalPluginConfig.fromJson({
        'id': 'zfa.forms',
        'command': 'zfa-forms',
        'arguments': ['--stdio'],
      });
      expect(config.id, 'zfa.forms');
      expect(config.command, 'zfa-forms');
      expect(config.arguments, ['--stdio']);
    });

    test('arguments default to empty when omitted', () {
      final config = ExternalPluginConfig.fromJson({
        'id': 'zfa.forms',
        'command': 'zfa-forms',
      });
      expect(config.arguments, isEmpty);
    });

    test('a missing id or command is a ZfaMisuseError with a fix hint', () {
      expect(
        () => ExternalPluginConfig.fromJson({'command': 'zfa-forms'}),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.toString(),
            'toString',
            contains('--> fix:'),
          ),
        ),
      );
      expect(
        () => ExternalPluginConfig.fromJson({'id': 'zfa.forms'}),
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
