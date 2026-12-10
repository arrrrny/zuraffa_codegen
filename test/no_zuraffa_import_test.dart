import 'dart:io';

import 'package:test/test.dart';

import 'support/file_matchers.dart';

/// The forbidden-directive pattern the guard scans `lib/` with, and the same
/// pattern the meta-test below asserts against — one copy, so the guard cannot
/// drift from the behaviour its test pins.
///
/// Anchored to a statement boundary — the start of a line or a `;` — and
/// matched against comment-stripped source ([_stripComments]), so the literal
/// word `import` in a comment (or a `Directive.import('package:zuraffa/…')`
/// the emitter *writes*) can never supply the match, while a real directive
/// sharing a line with a preceding statement still does. `\b` rather than
/// `\s+` also catches `import'package:…'`. `[^;]*` still crosses newlines,
/// which is what lets a multi-line conditional directive keep matching — the
/// `;` that ends the preceding statement bounds it.
final _zuraffaImportRe = RegExp(
  r'''(?:^|;)[ \t]*\b(?:import|export)\b[^;]*['"]package:zuraffa/''',
  multiLine: true,
);

/// Blanks out `//` and `/* … */` comments before matching: a directive has to
/// survive as code to be flagged, so comment prose or a commented-out import
/// can never trip the guard. A directive precedes every string literal in a
/// valid Dart file, so stripping `//` textually cannot hide a real one.
String _stripComments(String source) => source
    .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
    .replaceAll(RegExp(r'//[^\n]*'), '');

/// True when [source] declares — as code, never inside a comment — an
/// `import`/`export` of `package:zuraffa/`.
bool _importsZuraffa(String source) =>
    _zuraffaImportRe.hasMatch(_stripComments(source));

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
      expect(libDir, isDirectory, reason: 'lib/ must exist');

      final offenders = <String>[];

      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final source = entity.readAsStringSync();
        if (_importsZuraffa(source)) {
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

  test('guard matches export, deferred, same-line, and conditional package:zuraffa/ directives', () {
    const forbiddenDirectives = <String>[
      "import 'package:zuraffa/foo.dart';",
      'import "package:zuraffa/bar.dart" deferred as bar;',
      "export 'package:zuraffa/barrel.dart';",
      "export 'src/a.dart' if (dart.library.io) 'package:zuraffa/io.dart';",
      "import 'dart:io' if (condition) 'package:zuraffa/x.dart';",
      // A second directive after a `;` on the same line is still a directive.
      "import 'dart:io'; import 'package:zuraffa/x.dart';",
      // No space after the keyword is valid Dart, so `\b` has to carry it.
      "import'package:zuraffa/x.dart';",
    ];

    for (final directive in forbiddenDirectives) {
      expect(
        _importsZuraffa(directive),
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
        _importsZuraffa(directive),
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
      _importsZuraffa(emittedInCommentShadow),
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
      _importsZuraffa(indentedEmission),
      isFalse,
      reason: 'guard must allow an emitted Directive.import expression',
    );

    // A block-commented directive is not code, so the guard must not see the
    // statement boundary its body line starts with.
    const blockCommentedDirective = '''
/*
import 'package:zuraffa/x.dart';
*/
''';
    expect(
      _importsZuraffa(blockCommentedDirective),
      isFalse,
      reason: 'guard must allow a directive inside a block comment',
    );

    // A `;` inside a line comment would otherwise supply the new statement
    // boundary, so comments are stripped before the pattern runs.
    const semicolonInLineComment = '''
// deprecated; import 'package:zuraffa/x.dart'; instead
''';
    expect(
      _importsZuraffa(semicolonInLineComment),
      isFalse,
      reason: 'guard must allow a directive inside a line comment',
    );

    // Anchoring must not blind the guard to a real directive that is not the
    // first line of the file.
    const realDirectiveAfterOtherCode = '''
import 'dart:io';

export 'package:zuraffa/zuraffa.dart';
''';
    expect(
      _importsZuraffa(realDirectiveAfterOtherCode),
      isTrue,
      reason:
          'guard must still reject a real package:zuraffa/ directive that '
          'is not the first line',
    );
  });
}
