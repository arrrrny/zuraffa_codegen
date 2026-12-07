import 'dart:io';

import 'package:test/test.dart';

/// The forbidden-directive pattern the guard scans `lib/` with, and the same
/// pattern the meta-test below asserts against — one copy, so the guard cannot
/// drift from the behaviour its test pins.
///
/// Anchored to statement start: a directive is the first token on its line, so
/// the literal word `import ` in a comment (or a `Directive.import('package:`
/// `zuraffa/…')` the emitter *writes*) can never supply the match. `[^;]*`
/// still crosses newlines, which is what lets a multi-line conditional
/// directive keep matching — the `;` that ends the preceding statement bounds
/// it.
final _zuraffaImportRe = RegExp(
  r'''^\s*(?:import|export)\s+[^;]*['"]package:zuraffa/''',
  multiLine: true,
);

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

      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final source = entity.readAsStringSync();
        if (_zuraffaImportRe.hasMatch(source)) {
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

  test('guard matches export, deferred, and conditional package:zuraffa/ directives', () {
    const forbiddenDirectives = <String>[
      "import 'package:zuraffa/foo.dart';",
      'import "package:zuraffa/bar.dart" deferred as bar;',
      "export 'package:zuraffa/barrel.dart';",
      "export 'src/a.dart' if (dart.library.io) 'package:zuraffa/io.dart';",
      "import 'dart:io' if (condition) 'package:zuraffa/x.dart';",
    ];

    for (final directive in forbiddenDirectives) {
      expect(
        _zuraffaImportRe.hasMatch(directive),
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
        _zuraffaImportRe.hasMatch(directive),
        isFalse,
        reason: 'guard must allow directive: $directive',
      );
    }
  });

  test('guard ignores the word "import" in a comment and an emitted Directive.import', () {
    // The reported shape (issue #198): prose naming the package, followed by
    // the emitter's own `Directive.import` for the SAME package on the next
    // line. No directive is declared here — the file only *emits* one.
    const emittedInCommentShadow = '''
      // The `ZfaTypeRegistry` import is not declared here: the emitter's
      // allocator already emits it for the parameter type below.
      b.directives.add(
        Directive.import('package:zuraffa/zuraffa.dart', as: 'zfa'),
      );
''';
    expect(
      _zuraffaImportRe.hasMatch(emittedInCommentShadow),
      isFalse,
      reason:
          'an emitted directive is not an import; a comment word is not '
          'a directive',
    );

    // The emitter's job is to write these calls — indented, never statement
    // initial.
    const indentedEmission = '''
    Directive.import('package:zuraffa/zuraffa.dart', as: 'zfa'),
''';
    expect(
      _zuraffaImportRe.hasMatch(indentedEmission),
      isFalse,
      reason: 'guard must allow an emitted Directive.import expression',
    );

    // Anchoring must not blind the guard to a real directive that is not the
    // first line of the file.
    const realDirectiveAfterOtherCode = '''
import 'dart:io';

export 'package:zuraffa/zuraffa.dart';
''';
    expect(
      _zuraffaImportRe.hasMatch(realDirectiveAfterOtherCode),
      isTrue,
      reason:
          'guard must still reject a real package:zuraffa/ directive that '
          'is not the first line',
    );
  });
}
