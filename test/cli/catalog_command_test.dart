import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/catalog_command.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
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
      final listing = CliRunner()
        ..add(
          catalogCommand(
            registry: PluginRegistry()
              ..register(
                _StubPlugin(
                  'zfa.entity',
                  provides: const {Capability.entity, Capability.repository},
                ),
              )
              ..register(_StubPlugin('zfa.bare')),
          ),
        );
      final code = await listing.run(['catalog'], out: out, err: err);
      expect(code, 0);
      expect(
        out.toString(),
        'zfa catalog — 2 plugin(s)\n'
        '  zfa.bare  provides: (none)\n'
        '  zfa.entity  provides: entity, repository\n',
      );
    });

    test('--help documents the machine-readable flag', () async {
      final code = await runner.run(['catalog', '--help'], out: out, err: err);
      expect(code, 0);
      expect(out.toString(), contains('machine-readable symbol set'));
    });

    test(
      '--json emits the full symbol set when an input is supplied',
      () async {
        final fullRunner = CliRunner()
          ..add(
            catalogCommand(
              registry: PluginRegistry()
                ..register(
                  _StubPlugin(
                    'zfa.entity',
                    provides: const {Capability.entity},
                  ),
                ),
              input: ZfaCatalogInput(
                entities: [
                  ZfaEntitySymbol.fromTrusted(
                    name: 'Product',
                    principalKey: 'id',
                    fields: [
                      ZfaFieldSymbol.fromTrusted(
                        name: 'id',
                        valueType: 'String',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        final code = await fullRunner.run(
          ['catalog', '--json'],
          out: out,
          err: err,
        );
        expect(code, 0);
        final decoded = jsonDecode(out.toString()) as Map<String, Object?>;
        expect(decoded['repositories'], ['ProductRepository']);
        expect((decoded['entities'] as List), isNotEmpty);
      },
    );
  });
}
