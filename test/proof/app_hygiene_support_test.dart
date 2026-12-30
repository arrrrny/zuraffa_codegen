import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/app_hygiene_auditor.dart';

void main() {
  group('AppHygieneSupport', () {
    late Directory app;

    setUp(() {
      app = Directory.systemTemp.createTempSync('zfa_app_hygiene_support_');
    });

    tearDown(() {
      if (app.existsSync()) app.deleteSync(recursive: true);
    });

    test('an allowlist entry with reason, issue and expiry exempts a path', () {
      const datasource = 'lib/src/data/datasources/order_data_source.dart';
      void write(String path, String source) {
        File(p.join(app.path, path))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(source);
      }

      write(datasource, '''
import 'package:zik_zak/domain/repositories/order_repository.dart';

class OrderDataSource implements OrderRepository {
  const OrderDataSource();
}
''');
      write(
        AppHygieneAuditor.allowlistPath,
        jsonEncode(<String, Object?>{
          'entries': <String, Object?>{
            datasource: <String, Object?>{
              'reason': 'v7 datasource still shipping in the 8.0 migration',
              'issue': 'arrrrny/zuraffa_codegen#230',
              'expires': '2026-06-30',
            },
          },
        }),
      );

      expect(AppHygieneAuditor(root: app.path).audit(), isEmpty);
    });

    test(
      'an allowlist entry keyed with backslashes still exempts a POSIX path',
      () {
        const datasource = 'lib/src/data/datasources/order_data_source.dart';
        void write(String path, String source) {
          File(p.join(app.path, path))
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(source);
        }

        write(datasource, '''
import 'package:zik_zak/domain/repositories/order_repository.dart';

class OrderDataSource implements OrderRepository {
  const OrderDataSource();
}
''');
        // The allowlist key is stored with Windows separators; the lookup path
        // the auditor builds is POSIX. Both must fold to the same key
        // (zuraffa_codegen#2293).
        write(
          AppHygieneAuditor.allowlistPath,
          jsonEncode(<String, Object?>{
            'entries': <String, Object?>{
              r'lib\src\data\datasources\order_data_source.dart':
                  <String, Object?>{
                    'reason':
                        'v7 datasource still shipping in the 8.0 migration',
                    'issue': 'arrrrny/zuraffa_codegen#230',
                    'expires': '2026-06-30',
                  },
            },
          }),
        );

        expect(AppHygieneAuditor(root: app.path).audit(), isEmpty);
      },
    );
  });
}
