import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/zfa_plugin_contract.dart';

void main() {
  group('GeneratedFileSpec', () {
    test('round-trips through JSON', () {
      const spec = GeneratedFileSpec(
        path: 'lib/app.zfa.dart',
        contents: 'part of app;',
      );
      final json = spec.toPluginJson();
      expect(generatedFileSpecFromJson(json), spec);
    });
  });

  group('ZfaPluginContract', () {
    test('declares pluginApiVersion 1', () {
      expect(zfaPluginApiVersion, 1);
    });

    test('round-trips a contract through JSON', () {
      const contract = ZfaPluginContract(
        pluginId: 'zfa.forms',
        version: '1.2.0',
        generatedFiles: [
          GeneratedFileSpec(path: 'lib/forms.zfa.dart', contents: 'part of x;'),
        ],
      );
      final json = contract.toPluginJson();
      expect(json['pluginApiVersion'], 1);
      expect(zfaPluginContractFromJson(json), contract);
    });

    test('rejects an unknown pluginApiVersion with a fix hint', () {
      final json = {
        'pluginApiVersion': 99,
        'pluginId': 'zfa.forms',
        'version': '1.0.0',
        'generatedFiles': <Object?>[],
      };
      expect(
        () => zfaPluginContractFromJson(json),
        throwsA(
          isA<ZfaMisuseError>()
              .having((e) => e.toString(), 'toString', contains('--> fix:'))
              .having((e) => e.toString(), 'toString', contains('1'))
              .having((e) => e.toString(), 'toString', contains('99')),
        ),
      );
    });

    test('wraps a malformed correct-version payload in ZfaMisuseError', () {
      final missingPluginId = {
        'pluginApiVersion': 1,
        'version': '1.0.0',
        'generatedFiles': <Object?>[],
      };
      expect(
        () => zfaPluginContractFromJson(missingPluginId),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.toString(),
            'toString',
            contains('--> fix:'),
          ),
        ),
      );

      final nonMapElement = {
        'pluginApiVersion': 1,
        'pluginId': 'zfa.forms',
        'version': '1.0.0',
        'generatedFiles': <Object?>['not-a-map'],
      };
      expect(
        () => zfaPluginContractFromJson(nonMapElement),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.toString(),
            'toString',
            contains('--> fix:'),
          ),
        ),
      );
    });
  });
}
