import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/catalog_command.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';

class _StubPlugin extends ZuraffaCodegenPlugin {
  _StubPlugin(this.id, {this.provides = const {}});
  @override
  final String id;
  @override
  String get name => id;
  @override
  final Set<Capability> provides;
}

void main() {
  group('catalog command', () {
    late StringBuffer out;
    late StringBuffer err;
    late CliRunner runner;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
      runner = CliRunner()
        ..add(
          catalogCommand(
            registry: PluginRegistry()
              ..register(
                _StubPlugin('zfa.entity', provides: const {Capability.entity}),
              ),
          ),
        );
    });

    test('--json emits the full symbol set as JSON', () async {
      final code = await runner.run(['catalog', '--json'], out: out, err: err);
      expect(code, 0);
      final decoded = jsonDecode(out.toString());
      expect(decoded, isA<Map<String, Object?>>());
      expect((decoded as Map)['plugins'], isNotEmpty);
    });

    test('without --json prints a human-readable listing', () async {
      final code = await runner.run(['catalog'], out: out, err: err);
      expect(code, 0);
      expect(out.toString(), contains('zfa.entity'));
    });
  });
}
