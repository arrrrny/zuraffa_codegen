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
      final importRe = RegExp(r"""import\s+['"]package:zuraffa/""");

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
}
