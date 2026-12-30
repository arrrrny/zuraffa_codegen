/// Locks issue #2054: no hand-written emitter in `lib/` formats generated
/// output at `DartFormatter.latestLanguageVersion` (dart_style's own ceiling)
/// instead of `sdkLanguageVersion(emittedSdkConstraint)` — the language
/// version the emitted pubspec pins (`lib/src/version.dart`, issue #1353).
///
/// `lib/src/version.dart:57-64` documents the rule: the facade's format gate
/// parses at the `environment: sdk` floor, so the emitter must format at that
/// same floor. Formatting at the ceiling works only while the two agree; a
/// future language-version-dependent formatting rule would put the verify pin
/// and the gate back in disagreement.
///
/// Generated parts (`*.g.dart`, `*.zfa.dart`, `*.zorphy.dart`) are builder
/// output and exempt, exactly as they are from the boundary audit. The one
/// remaining hand-written reference on `master` is
/// `lib/src/core/builder/code_builder_factory.dart:135`, owned by its
/// companion issue — a separate fix, out of scope until that PR merges.
library;

import 'dart:io';

import 'package:test/test.dart';

/// The ceiling formatter call this guard removes.
const String _needle = 'DartFormatter.latestLanguageVersion';

/// Hand-written files that may still carry the ceiling reference: the
/// companion issue's own file, until its PR merges.
const Set<String> _exemptFiles = <String>{
  'lib/src/core/builder/code_builder_factory.dart',
};

final RegExp _generatedPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');

/// Removes `//` and `/* */` comments — doc comments included — keeping string
/// literals verbatim and every newline in place, so a mention inside a doc
/// comment does not fail the guard and reported line numbers stay original.
String _stripComments(String source) {
  final out = StringBuffer();
  final len = source.length;
  var i = 0;
  while (i < len) {
    if (source[i] == '/' && i + 1 < len && source[i + 1] == '/') {
      while (i < len && source[i] != '\n') {
        i++;
      }
      continue;
    }
    if (source[i] == '/' && i + 1 < len && source[i + 1] == '*') {
      final end = source.indexOf('*/', i + 2);
      final stop = end == -1 ? len : end + 2;
      for (var j = i; j < stop; j++) {
        out.write(source[j] == '\n' ? '\n' : ' ');
      }
      i = stop;
      continue;
    }
    final ch = source[i];
    if (ch == '"' || ch == "'") {
      final triple = i + 2 < len && source[i + 1] == ch && source[i + 2] == ch;
      final seq = triple ? ch * 3 : ch;
      final start = i;
      i += seq.length;
      while (i < len) {
        if (source[i] == '\\') {
          i += 2;
          continue;
        }
        if (source.startsWith(seq, i)) {
          i += seq.length;
          break;
        }
        i++;
      }
      out.write(source.substring(start, i));
      continue;
    }
    out.write(ch);
    i++;
  }
  return out.toString();
}

void main() {
  test(
    'no hand-written lib/ emitter formats at DartFormatter.latestLanguageVersion '
    '(issue #2054: format at sdkLanguageVersion(emittedSdkConstraint))',
    () {
      final offenders = <String>[];
      var scanned = 0;
      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        scanned++;
        final rel = entity.path;
        if (_exemptFiles.contains(rel)) continue;
        if (_generatedPart.hasMatch(rel)) continue;
        final stripped = _stripComments(entity.readAsStringSync());
        final lines = stripped.split('\n');
        for (var ln = 0; ln < lines.length; ln++) {
          if (lines[ln].contains(_needle)) {
            offenders.add('$rel:${ln + 1}');
          }
        }
      }
      // Fail closed: an emptied or missing lib/ must not read as clean.
      expect(
        scanned,
        greaterThan(50),
        reason: 'the guard scanned $scanned lib/ dart files; the scan is broken',
      );
      expect(
        offenders,
        isEmpty,
        reason: 'hand-written emitters still format at the dart_style ceiling '
            'instead of sdkLanguageVersion(emittedSdkConstraint) '
            '(lib/src/version.dart, issue #1353). Offenders:\n'
            '${offenders.join('\n')}',
      );
    },
  );
}