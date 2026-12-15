/// Pairs with `lib/src/mcp/mcp_output_writer.dart`.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_output_writer.dart';

void main() {
  late Directory root;
  late McpOutputWriter writer;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('mcp-output-writer-');
    writer = McpOutputWriter(root);
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  group('McpOutputWriter', () {
    test('no outputPath writes nothing and answers null', () async {
      expect(await writer.writeIfRequested(const {}, 'code'), isNull);
      expect(root.listSync(), isEmpty);
    });

    test(
      'writes a nested relative path and answers its absolute path',
      () async {
        final written = await writer.writeIfRequested({
          'outputPath': 'lib/domain/order_checkout.g.dart',
        }, 'final class OrderCheckout {}');
        expect(written, isNotNull);
        // The writer answers a resolved path, so compare against a resolved
        // root: on macOS the temp directory sits under `/var`, a symlink to
        // `/private/var`, and the unresolved spelling is not a prefix of it.
        expect(
          p.isWithin(Directory(root.path).resolveSymbolicLinksSync(), written!),
          isTrue,
        );
        expect(
          File(written).readAsStringSync(),
          'final class OrderCheckout {}',
        );
      },
    );

    test(
      'refuses a relative path that escapes the working directory',
      () async {
        await expectLater(
          writer.writeIfRequested({'outputPath': '../outside.g.dart'}, 'x'),
          throwsA(
            isA<ZfaMisuseError>().having(
              (error) => error.message,
              'message',
              contains('outside the working directory'),
            ),
          ),
        );
        expect(
          File(p.join(root.parent.path, 'outside.g.dart')).existsSync(),
          isFalse,
        );
      },
    );

    test('refuses an absolute path outside the working directory', () async {
      await expectLater(
        writer.writeIfRequested({
          'outputPath': p.join(root.parent.path, 'outside.g.dart'),
        }, 'x'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('refuses a path that escapes through a symlink', () async {
      final outside = await Directory.systemTemp.createTemp('mcp-outside-');
      addTearDown(() => outside.delete(recursive: true));
      Link(p.join(root.path, 'link')).createSync(outside.path);
      await expectLater(
        writer.writeIfRequested({'outputPath': 'link/escaped.g.dart'}, 'x'),
        throwsA(isA<ZfaMisuseError>()),
      );
      expect(
        File(p.join(outside.path, 'escaped.g.dart')).existsSync(),
        isFalse,
      );
    });

    test('a blank outputPath is an argument error', () async {
      await expectLater(
        writer.writeIfRequested({'outputPath': '  '}, 'x'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
