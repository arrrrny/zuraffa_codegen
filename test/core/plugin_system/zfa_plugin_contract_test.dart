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

  group('GeneratedFileSpec.path validation', () {
    test('rejects an empty path', () {
      expect(
        () => generatedFileSpecFromJson({'path': '', 'contents': 'x'}),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a whitespace-only path', () {
      expect(
        () => generatedFileSpecFromJson({'path': '   ', 'contents': 'x'}),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects an absolute path', () {
      expect(
        () =>
            generatedFileSpecFromJson({'path': '/etc/passwd', 'contents': 'x'}),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects traversal with ../', () {
      expect(
        () => generatedFileSpecFromJson({
          'path': '../escape.dart',
          'contents': 'x',
        }),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a path that normalizes to "." or ".."', () {
      for (final path in ['.', '..', 'a/..', 'a/../..']) {
        expect(
          () => generatedFileSpecFromJson({'path': path, 'contents': 'x'}),
          throwsA(isA<ZfaMisuseError>()),
          reason: 'path "$path" must not escape the package root',
        );
      }
    });

    test('rejects a backslash', () {
      expect(
        () => generatedFileSpecFromJson({
          'path': '..\\escape.dart',
          'contents': 'x',
        }),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a Windows drive prefix', () {
      expect(
        () => generatedFileSpecFromJson({
          'path': 'C:/Windows/system32/x.dart',
          'contents': 'x',
        }),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('accepts a normal relative POSIX path', () {
      expect(
        generatedFileSpecFromJson({'path': 'lib/src/a/b.dart', 'contents': 'x'})
            .path,
        'lib/src/a/b.dart',
      );
    });

    test('accepts a relative path that normalizes inside the package', () {
      expect(
        generatedFileSpecFromJson({
          'path': 'lib/../lib/x.dart',
          'contents': 'x',
        }).path,
        'lib/../lib/x.dart',
      );
    });
  });

  group('ZfaPluginContract pluginId/version validation', () {
    test('rejects an empty pluginId', () {
      expect(
        () => zfaPluginContractFromJson({
          'pluginApiVersion': 1,
          'pluginId': '',
          'version': '1.0.0',
          'generatedFiles': <Object?>[],
        }),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a whitespace-only pluginId', () {
      expect(
        () => zfaPluginContractFromJson({
          'pluginApiVersion': 1,
          'pluginId': '   ',
          'version': '1.0.0',
          'generatedFiles': <Object?>[],
        }),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects an empty version', () {
      expect(
        () => zfaPluginContractFromJson({
          'pluginApiVersion': 1,
          'pluginId': 'zfa.forms',
          'version': '',
          'generatedFiles': <Object?>[],
        }),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a whitespace-only version', () {
      expect(
        () => zfaPluginContractFromJson({
          'pluginApiVersion': 1,
          'pluginId': 'zfa.forms',
          'version': '  ',
          'generatedFiles': <Object?>[],
        }),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });
}
