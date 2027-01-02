/// The #2761 split regression: the durable smoke-test template constants live
/// in their own part file of the emitter library, and both that part and the
/// emitter root stay under the 500-line module-size ceiling.
///
/// PR #2751 (bd0637e7) grew `zuraffa_package_smoke_emitter.dart` past the
/// ceiling; this pins the decomposition the issue asks for — the three
/// constants (`_kDurableTests`, `_kKillResumeAssertionModern`,
/// `_kKillResumeAssertionLegacy`) declared once, in the split part, with the
/// root stripped of the declarations and both files under 500 lines.
library;

import 'dart:io';

import 'package:test/test.dart';

/// The emitter library, the root part, and the split part, by repo-relative
/// path (the mirrored path of `lib/src/self_host/zuraffa_package_smoke_templates.dart`).
const String _libraryPath = 'lib/src/self_host/zuraffa_package_emitter.dart';
const String _rootPartPath =
    'lib/src/self_host/zuraffa_package_smoke_emitter.dart';
const String _templatesPartPath =
    'lib/src/self_host/zuraffa_package_smoke_templates.dart';

/// The constants the split moves out of the root into the split part.
const List<String> _movedConstants = <String>[
  '_kDurableTests',
  '_kKillResumeAssertionModern',
  '_kKillResumeAssertionLegacy',
];

/// The ceiling gate's own line count (`wc -l` plus one for a final unterminated
/// line), so this pin cannot disagree with `test/release/module_size_ceiling_test.dart`.
int _lineCount(String source) {
  if (source.isEmpty) return 0;
  final newlines = '\n'.allMatches(source).length;
  return source.endsWith('\n') ? newlines : newlines + 1;
}

void main() {
  group('#2761 durable smoke template split', () {
    test('the emitter library wires the split part', () {
      final library = File(_libraryPath);
      expect(library.existsSync(), isTrue, reason: '$_libraryPath is missing');
      expect(
        library.readAsStringSync(),
        contains("part 'zuraffa_package_smoke_templates.dart';"),
        reason: 'the library must declare the split part',
      );
    });

    test('the split part exists, belongs to the library, and declares the moved constants', () {
      final part = File(_templatesPartPath);
      expect(
        part.existsSync(),
        isTrue,
        reason: '$_templatesPartPath is missing — the split did not land',
      );
      final source = part.readAsStringSync();
      expect(
        source,
        contains("part of 'zuraffa_package_emitter.dart';"),
        reason: '$_templatesPartPath must be a part of the emitter library',
      );
      for (final constant in _movedConstants) {
        expect(
          source,
          contains('const String $constant '),
          reason: '$_templatesPartPath must declare $constant',
        );
      }
    });

    test('the constants are no longer declared in the emitter root', () {
      final root = File(_rootPartPath);
      expect(root.existsSync(), isTrue, reason: '$_rootPartPath is missing');
      final source = root.readAsStringSync();
      for (final constant in _movedConstants) {
        expect(
          source,
          isNot(contains('const String $constant ')),
          reason: '$_rootPartPath must not declare $constant — it moved to '
              'the split part (the root still references it from _smokeTest)',
        );
      }
    });

    test('both the split part and the emitter root stay under the 500-line ceiling', () {
      for (final path in <String>[_templatesPartPath, _rootPartPath]) {
        final lines = _lineCount(File(path).readAsStringSync());
        expect(
          lines,
          lessThanOrEqualTo(500),
          reason: '$path is $lines lines, over the 500-line module-size ceiling',
        );
      }
    });
  });
}
