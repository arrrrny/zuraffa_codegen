import 'dart:io';

import 'package:test/test.dart';

/// Regression guard for #2662 (zuraffa_core#881/#882 re-exporting
/// zorphy_annotation's `Field` unqualified from the zuraffa_core umbrella
/// barrel in >= 8.0.0-dev.74).
///
/// When `zuraffa_core` re-exports `Field` unqualified, a self-hosting library
/// that imports `package:code_builder` unprefixed AND
/// `package:zuraffa_core/zuraffa_core.dart` gets an `ambiguous_import` on
/// every BARE `Field` reference and the package stops compiling against
/// zuraffa_core >= 8.0.0-dev.74. A library that does not reference bare
/// `Field` (zuraffa_package_emitter dual-imports but never names `Field`) is
/// unaffected.
///
/// The fix (#2662) prefixes the `zuraffa_core` import (`as core`) and
/// qualifies its symbol references, so the bare `Field` name resolves to
/// `code_builder.Field` unambiguously — no `hide Field` (which the .72 lock,
/// where the barrel hides `Field`, would flag as `undefined_hidden_name`, so
/// it is not viable here) and no `code_builder` rename (which broke generic
/// callback inference at .72). This guard fails the build the moment a
/// dual-importing library imports `zuraffa_core` UNPREFIXED and carries a
/// bare `Field` reference, so the ambiguity cannot return through a sibling
/// file or a part; a prefixed `zuraffa_core` import is safe (its names cannot
/// clash with bare `code_builder` names). Orphan static guards are an
/// existing repo pattern (see test/no_zuraffa_import_test.dart).
///
/// The compiled defect is proven at the real boundary by resolving
/// zuraffa_core to 8.0.0-dev.74+ and running `dart analyze --fatal-warnings`
/// (clean after the fix); this test pins the source invariant.

/// Blanks `//` and `/* … */` comments so prose can never supply a match.
String _stripComments(String source) => source
    .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
    .replaceAll(RegExp(r'//[^\n]*'), '');

/// Offsets of bare `Field` identifiers in [source]: whole identifiers named
/// exactly `Field` that are not qualified (`x.Field`) and not inside a comment
/// or string literal. Reading whole identifiers means `FieldModifier` and
/// `FieldViolation` are single, different identifiers and are not matched;
/// comment/string state tracking keeps prose and literals out. The scanner is
/// the real lexical rule, not a regex over raw text.
List<int> _bareFieldOffsets(String source) {
  final offsets = <int>[];
  final n = source.length;
  var i = 0;
  bool inLineComment = false, inBlockComment = false;
  String? strQuote; // null, or a quote char (or 3x for triple)
  bool strRaw = false, strTriple = false;
  int identStart = -1;

  bool isIdentChar(int idx) {
    final c = source.codeUnitAt(idx);
    return (c >= 65 && c <= 90) || // A-Z
        (c >= 97 && c <= 122) || // a-z
        (c >= 48 && c <= 57) || // 0-9
        c == 95 || c == 36; // _ $
  }

  void flush(int start, int end) {
    if (end - start == 5 && source.startsWith('Field', start)) {
      var prev = start - 1;
      while (prev >= 0) {
        final c = source.codeUnitAt(prev);
        if (c == 32 || c == 9 || c == 10 || c == 13) {
          prev--; // skip whitespace
        } else {
          break;
        }
      }
      if (prev >= 0 && source.codeUnitAt(prev) == 46) return; // qualified x.Field
      offsets.add(start);
    }
  }

  while (i < n) {
    final c = source[i];
    if (inLineComment) {
      if (c == '\n') inLineComment = false;
      i++;
      continue;
    }
    if (inBlockComment) {
      if (c == '*' && i + 1 < n && source[i + 1] == '/') {
        inBlockComment = false;
        i += 2;
        continue;
      }
      i++;
      continue;
    }
    if (strQuote != null) {
      if (strTriple) {
        if (c == strQuote[0] &&
            i + 2 < n &&
            source[i + 1] == strQuote[0] &&
            source[i + 2] == strQuote[0]) {
          i += 3;
          strQuote = null;
          continue;
        }
        if (c == '\\' && !strRaw) {
          i += 2;
          continue;
        }
        i++;
        continue;
      }
      if (c == '\\' && !strRaw) {
        i += 2;
        continue;
      }
      if (c == strQuote[0]) strQuote = null;
      i++;
      continue;
    }
    // normal state
    if (c == '/' && i + 1 < n && source[i + 1] == '/') {
      inLineComment = true;
      i += 2;
      continue;
    }
    if (c == '/' && i + 1 < n && source[i + 1] == '*') {
      inBlockComment = true;
      i += 2;
      continue;
    }
    // raw string prefix r'...' / r"..." (and r'''...""")
    if (c == 'r' && i + 1 < n && (source[i + 1] == "'" || source[i + 1] == '"')) {
      final q = source[i + 1];
      if (i + 2 < n && source[i + 2] == q) {
        strQuote = q * 3;
        strTriple = true;
        strRaw = true;
        i += 3;
        continue;
      }
      strQuote = q;
      strRaw = true;
      i += 2;
      continue;
    }
    if (c == "'" || c == '"') {
      final q = c;
      if (i + 2 < n && source[i + 1] == q && source[i + 2] == q) {
        strQuote = q * 3;
        strTriple = true;
        i += 3;
        continue;
      }
      strQuote = q;
      strTriple = false;
      i++;
      continue;
    }
    if (isIdentChar(i)) {
      if (identStart < 0) identStart = i;
      i++;
      continue;
    }
    if (identStart >= 0) {
      flush(identStart, i);
      identStart = -1;
    }
    i++;
  }
  if (identStart >= 0) flush(identStart, n);
  return offsets;
}

/// True when [source] references the bare identifier `Field` anywhere.
bool _hasBareFieldReference(String source) =>
    _bareFieldOffsets(source).isNotEmpty;

class _Parsed {
  _Parsed({
    required this.path,
    required this.raw,
    required this.stripped,
    required this.isPart,
    required this.parentBase,
    required this.hasBareField,
  });
  final String path;
  final String raw;
  final String stripped;
  final bool isPart;
  final String? parentBase;
  final bool hasBareField;
}

void main() {
  test(
    'a dual-importing self-hosting library has no bare Field reference unless it hides Field (#2662)',
    () {
      final libDir = Directory('lib');
      expect(libDir.existsSync(), isTrue, reason: 'lib/ must exist');

      final files = <String>[];
      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.dart')) {
          files.add(entity.path);
        }
      }

      final parsed = <String, _Parsed>{};
      for (final path in files) {
        final source = File(path).readAsStringSync();
        final stripped = _stripComments(source);
        final isPart =
            RegExp(r'^part\s+of', multiLine: true).hasMatch(stripped);
        final parentBase = isPart
            ? RegExp(r"^part\s+of\s+'([^']+)'", multiLine: true)
                .firstMatch(stripped)
                ?.group(1)
                ?.replaceAll('.dart', '')
            : null;
        parsed[path] = _Parsed(
          path: path,
          raw: source,
          stripped: stripped,
          isPart: isPart,
          parentBase: parentBase,
          // bare-reference detection scans the RAW source (the scanner itself
          // tracks comments/strings); the naive strip above is only for import
          // lines, which a string containing `//` could otherwise corrupt.
          hasBareField: _hasBareFieldReference(source),
        );
      }

      // library path -> its part paths (parts inherit the library's imports)
      final partsOf = <String, List<String>>{};
      final libraries = <String>[];
      for (final p in parsed.values) {
        if (p.isPart) {
          final parent = files.where((f) {
            if (parsed[f]!.isPart) return false;
            final dir = f.contains('/')
                ? f.substring(0, f.lastIndexOf('/') + 1)
                : '';
            return dir == (p.path.contains('/')
                    ? p.path.substring(0, p.path.lastIndexOf('/') + 1)
                    : '') &&
                p.parentBase != null &&
                f.split('/').last.replaceAll('.dart', '') == p.parentBase;
          }).toList();
          if (parent.isNotEmpty) {
            partsOf.putIfAbsent(parent.first, () => []).add(p.path);
          }
        } else {
          libraries.add(p.path);
        }
      }

      final offenders = <String>[];
      for (final lib in libraries) {
        final info = parsed[lib]!;
        final coreMatch =
            RegExp(r"^import 'package:zuraffa_core/zuraffa_core\.dart'([^;]*);",
                multiLine: true)
                .firstMatch(info.stripped);
        if (coreMatch == null) continue;
        final coreCombiner = coreMatch.group(1) ?? '';
        final coreHidesField = RegExp(r'\bhide\b').hasMatch(coreCombiner) &&
            RegExp(r'\bField\b').hasMatch(coreCombiner);
        if (coreHidesField) continue;
        if (RegExp(r'\bas\b').hasMatch(coreCombiner)) continue; // zuraffa_core prefixed: its names cannot clash with bare code_builder
        final cbMatch = RegExp(
            r"^import 'package:code_builder/code_builder\.dart'([^;]*);",
            multiLine: true).firstMatch(info.stripped);
        if (cbMatch == null) continue;
        if (RegExp(r'\bas\b').hasMatch(cbMatch.group(1) ?? '')) continue;
        // Effective source: the library body plus every part body (raw — the
        // scanner handles comments/strings itself).
        final effectiveSources = <String>[info.raw];
        for (final part in partsOf[lib] ?? const <String>[]) {
          effectiveSources.add(parsed[part]!.raw);
        }
        final hasBareRef = effectiveSources.any(_hasBareFieldReference);
        if (hasBareRef) offenders.add(lib);
      }

      expect(
        offenders,
        isEmpty,
        reason: '\n'
            'These libraries import package:code_builder unprefixed AND '
            'package:zuraffa_core/zuraffa_core.dart without `hide Field` '
            'while referencing bare `Field` (in the library or a part). '
            'Against zuraffa_core >= 8.0.0-dev.74 (which re-exports '
            'zorphy_annotation.Field unqualified — issue #881/#882) every such '
            'reference is an ambiguous_import and the package stops compiling. '
            'Fix: prefix the zuraffa_core import (as core) and qualify its '
            'symbol references, leaving code_builder bare so bare Field is '
            'code_builder.Field. Hiding Field on the zuraffa_core import is '
            'rejected (fails the .72 lock with undefined_hidden_name), and a '
            'code_builder rename (cb.Field) is rejected (breaks callback '
            'inference at .72). Offenders:\n'
            '${offenders.map((p) => '  - $p').join('\n')}',
      );
    },
  );
}