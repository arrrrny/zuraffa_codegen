import 'dart:io';

import 'package:test/test.dart';

/// AC2 of zuraffa#2261: no file under `lib/` may import `package:zuraffa/`.
///
/// The generator (Layer 2) resolves its input contract through
/// `zuraffa_core`'s public API only. A `package:zuraffa/...` import would
/// invert the dependency direction the epic forbids (Layer 3 depends on
/// Layer 2, never the reverse), so this guard fails the build the moment a
/// generator source reaches back into the generated package.
void main() {
  test(
    'no lib/ source imports package:zuraffa/ (forbidden dependency direction)',
    () {
      final libDir = Directory('lib');
      expect(libDir.existsSync(), isTrue, reason: 'lib/ must exist');

      final offenders = <String>[];
      final importRe = RegExp(
        r'''(?:import|export)\s+[^;]*['"]package:zuraffa/''',
      );

      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final source = entity.readAsStringSync();
        if (importRe.hasMatch(source)) {
          offenders.add(entity.path);
        }
      }

      expect(
        offenders,
        isEmpty,
        reason:
            'these lib/ files import package:zuraffa/ — the generator must '
            'depend only on zorphy + zuraffa_core + tool packages:\n'
            '${offenders.join('\n')}',
      );
    },
  );

  test(
    'guard matches export, deferred, and conditional package:zuraffa/ directives',
    () {
      final importRe = RegExp(
        r'''(?:import|export)\s+[^;]*['"]package:zuraffa/''',
      );

      const forbiddenDirectives = <String>[
        "import 'package:zuraffa/foo.dart';",
        'import "package:zuraffa/bar.dart" deferred as bar;',
        "export 'package:zuraffa/barrel.dart';",
        "export 'src/a.dart' if (dart.library.io) 'package:zuraffa/io.dart';",
        "import 'dart:io' if (condition) 'package:zuraffa/x.dart';",
      ];

      for (final directive in forbiddenDirectives) {
        expect(
          importRe.hasMatch(directive),
          isTrue,
          reason: 'guard must reject directive: $directive',
        );
      }

      const allowedDirectives = <String>[
        "import 'dart:io';",
        "import 'package:zuraffa_core/zuraffa_core.dart';",
        "import 'package:zorphy/zorphy.dart';",
        "export 'src/generated.zfa.dart';",
      ];

      for (final directive in allowedDirectives) {
        expect(
          importRe.hasMatch(directive),
          isFalse,
          reason: 'guard must allow directive: $directive',
        );
      }
    },
  );
}
