import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/external_plugin_loader.dart';

/// End-to-end acceptance for issue #61: a sample external plugin, launched as
/// its own process over stdio JSON-RPC, contributes a [GeneratedFileSpec]
/// through the real [_StdioPluginTransport] — no fake, no in-process call.
void main() {
  test(
    'a sample external plugin loads and contributes a GeneratedFileSpec',
    () async {
      final pluginPath = File('test/fixtures/sample_external_plugin.dart')
          .absolute
          .path;
      final config = ExternalPluginConfig(
        id: 'zfa.sample',
        command: Platform.resolvedExecutable,
        arguments: [pluginPath],
      );

      final contract = await loadExternalPlugin(config);

      expect(contract.pluginId, 'zfa.sample');
      expect(contract.version, '0.1.0');
      expect(contract.generatedFiles, hasLength(1));
      final file = contract.generatedFiles.single;
      expect(file.path, 'lib/sample.zfa.dart');
      expect(file.contents, 'part of sample;');
    },
  );

  test('discoverExternalPlugins reads the sample plugin from a zfa.yaml', () {
    final yaml = '''
plugins:
  - id: zfa.sample
    command: dart
    arguments: [test/fixtures/sample_external_plugin.dart]
''';
    final plugins = discoverExternalPlugins(yaml);
    expect(plugins, hasLength(1));
    expect(plugins.single.id, 'zfa.sample');
    expect(plugins.single.command, 'dart');
  });
}
