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
    // Canonicalize the temp root: on macOS `Directory.systemTemp` may sit
    // under a symlink (e.g. `/tmp` -> `/private/tmp`), while the writer
    // answers resolved paths.
    final created = await Directory.systemTemp.createTemp('mcp-output-writer-');
    root = Directory(created.resolveSymbolicLinksSync());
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

  group('symlinked parent resolution', () {
    test('refuses a symlink under a symlinked parent that leaves the working directory', () async {
      final outside = await Directory.systemTemp.createTemp('mcp-outside-');
      addTearDown(() => outside.delete(recursive: true));
      // root/sub -> outside/deep, and root/sub/link -> ../secret.dart
      // (physically outside/deep/link, whose true target is outside/secret.dart).
      // The old code resolved the link target against the unresolved parent
      // root/sub, lexically collapsing to the inside-root root/secret.dart.
      Directory(p.join(outside.path, 'deep')).createSync();
      Link(p.join(root.path, 'sub')).createSync(p.join(outside.path, 'deep'));
      Link(p.join(root.path, 'sub', 'link')).createSync('../secret.dart');
      await expectLater(
        writer.writeIfRequested({'outputPath': 'sub/link'}, 'x'),
        throwsA(isA<ZfaMisuseError>()),
      );
      // Neither the true outside target nor the wrongly-collapsed in-tree
      // path may be written.
      expect(File(p.join(outside.path, 'secret.dart')).existsSync(), isFalse);
      expect(File(p.join(root.path, 'secret.dart')).existsSync(), isFalse);
    });

    test('resolves a chained relative symlink under a symlinked parent to its true target', () async {
      // root/a/b is the real parent of the link; root/sub -> a/b. The link
      // physically lives at root/a/b/link with target ../target.dart, so its
      // true target is root/a/target.dart. Resolving it against the
      // unresolved parent root/sub would land on root/target.dart instead.
      final a = Directory(p.join(root.path, 'a'))..createSync();
      Directory(p.join(a.path, 'b')).createSync();
      File(p.join(a.path, 'target.dart')).writeAsStringSync('correct');
      Link(p.join(root.path, 'sub')).createSync(p.join(a.path, 'b'));
      Link(p.join(root.path, 'sub', 'link')).createSync('../target.dart');
      final written = await writer.writeIfRequested({
        'outputPath': 'sub/link',
      }, 'written');
      expect(written, p.join(a.path, 'target.dart'));
      expect(File(p.join(a.path, 'target.dart')).readAsStringSync(), 'written');
      // The wrongly-collapsed in-tree path must not be written.
      expect(File(p.join(root.path, 'target.dart')).existsSync(), isFalse);
    });

    test('a single-level relative symlink still resolves unchanged (negative control)', () async {
      File(p.join(root.path, 'target.dart')).writeAsStringSync('orig');
      Link(p.join(root.path, 'link')).createSync('target.dart');
      final written = await writer.writeIfRequested({
        'outputPath': 'link',
      }, 'replaced');
      expect(written, p.join(root.path, 'target.dart'));
      expect(
        File(p.join(root.path, 'target.dart')).readAsStringSync(),
        'replaced',
      );
    });
  });

  group('resolveConfinedDirectory symlinked parents', () {
    test('refuses a symlink under a symlinked parent that leaves the base', () {
      // The mirror of the writer defect: the identical 3-line pattern at
      // line 163, reachable through the exported entry point.
      final outside = Directory.systemTemp.createTempSync('mcp-outside-');
      addTearDown(() => outside.deleteSync(recursive: true));
      Directory(p.join(outside.path, 'deep')).createSync();
      Link(p.join(root.path, 'sub')).createSync(p.join(outside.path, 'deep'));
      Link(p.join(root.path, 'sub', 'link')).createSync('../secret.dart');
      expect(
        () => resolveConfinedDirectory('sub/link', baseDir: root.path),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('resolves a chained relative symlink under a symlinked parent to its true target', () {
      final a = Directory(p.join(root.path, 'a'))..createSync();
      Directory(p.join(a.path, 'b')).createSync();
      Link(p.join(root.path, 'sub')).createSync(p.join(a.path, 'b'));
      Link(p.join(root.path, 'sub', 'link')).createSync('../target.dart');
      expect(
        resolveConfinedDirectory('sub/link', baseDir: root.path),
        p.join(a.path, 'target.dart'),
      );
    });
  });
}
