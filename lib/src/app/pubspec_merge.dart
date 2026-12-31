/// Merges the application pubspec `zfa app` composes into an existing file.
///
/// The composition owns the dependency set its generated code imports, not
/// the whole manifest: a Flutter app's `flutter` SDK entry, its widget
/// libraries and its `flutter:` section must survive a composition, and a
/// constraint the operator already pinned must never be replaced by the
/// composition's looser one. The merge therefore edits only what the
/// composition needs:
///
///  * `name` becomes the composed app name, because the generated imports
///    resolve `package:<name>/…`;
///  * a missing `dependencies` / `dev_dependencies` entry is appended to its
///    section, while an existing entry is left byte-for-byte alone;
///  * every other line (comments, `environment`, `flutter:`, overrides) is
///    preserved as written.
library;

import 'package:yaml/yaml.dart';

/// The sections whose entries the composition owns.
const _mergedSections = {'dependencies', 'dev_dependencies'};

/// The package names [existing] declares under production `dependencies:`.
///
/// `zfa app` reads this before composing: a consumer that already declares
/// `zuraffa_flutter` gets no appended `zuraffa` dependency, because the
/// aggregate package is banned from production dependencies. The kernel
/// emitters import `zuraffa` regardless of this answer (zuraffa_codegen#1341);
/// this set only decides which dependency line the composition owns. In that
/// configuration the aggregate resolves through the facade's re-export, which
/// is the transitive contract `test/app/app_compiles_clean_test.dart` pins.
///
/// Only production dependencies count. A `zuraffa_flutter` entry under
/// `dev_dependencies` (widget tests, migration leftovers) exports nothing to
/// the generated `lib/` code, so treating it as declared would drop the
/// composed `zuraffa:` line for an app that has no production facade. An
/// unparsable document declares nothing here; the merge below reports the real
/// document error.
Set<String> declaredDependencies(String existing) {
  final Object? document;
  try {
    document = loadYaml(existing);
  } on YamlException {
    return const <String>{};
  }
  if (document is! YamlMap) return const <String>{};
  final entries = document['dependencies'];
  if (entries is! YamlMap) return const <String>{};
  return entries.keys.map((key) => '$key').toSet();
}

/// A top-level mapping key at column 0 — optionally double- or
/// single-quoted, with optional spaces before the colon (`dependencies:`,
/// `dependencies :`, `"dependencies":`, `'dependencies':`).
final _topLevelKey = RegExp(
  r'''^(?:"([^"]*)"|'([^']*)'|([A-Za-z0-9_-]+))[ \t]*:(.*)$''',
);

/// The unquoted [key] and the raw [rest] after the colon of the top-level key
/// on [line], or null when [line] is not a top-level key.
({String key, String rest})? _topLevelEntry(String line) {
  final match = _topLevelKey.firstMatch(line);
  if (match == null) return null;
  return (
    key: match.group(1) ?? match.group(2) ?? match.group(3)!,
    rest: match.group(4)!,
  );
}

/// A mapping entry inside a top-level section: whatever indent the section
/// uses, an optionally quoted key, then a colon.
final _sectionEntry = RegExp(
  r'''^(\s+)(?:"([^"]+)"|'([^']+)'|([A-Za-z0-9_-]+)):''',
);

/// Returns [existing] with the composed application pubspec merged in.
///
/// Throws a [FormatException] when a merged section is an inline mapping this
/// merge cannot edit safely (`dependencies: {http: ^1.5.0}`): appending block
/// entries under it would corrupt the document.
String mergeAppPubspec({required String existing, required String composed}) {
  if (existing.trim().isEmpty) return _withTrailingNewline(composed);

  final composedLines = composed.split('\n');
  final composedName = _scalar(composedLines, 'name');
  final composedSections = _sections(composedLines);
  // A CRLF manifest keeps a `\r` on every line, which hides its top-level keys
  // from the anchored patterns below: normalize before splitting.
  final lines = existing.replaceAll('\r\n', '\n').split('\n');
  if (lines.isNotEmpty && lines.last.isEmpty) lines.removeLast();

  final nameIndex = lines.indexWhere(
    (line) => _topLevelEntry(line)?.key == 'name',
  );
  if (composedName != null) {
    if (nameIndex >= 0) {
      // The operator's trailing comment is not the composition's to drop.
      final comment = _trailingComment(lines[nameIndex]);
      lines[nameIndex] = 'name: $composedName$comment';
    } else {
      // After any leading `---` document marker, so the new `name:` does not
      // land before it (#2175).
      var at = 0;
      while (at < lines.length && lines[at].trim() == '---') {
        at++;
      }
      lines.insert(at, 'name: $composedName');
    }
  }

  final existingSections = _sections(lines);
  // Bottom-up so an insertion never invalidates an index still to be used.
  final ordered = existingSections.values.toList()
    ..sort((a, b) => b.header.compareTo(a.header));
  for (final section in ordered) {
    final indent = section.indent ?? 2;
    final additions = [
      for (final entry
          in composedSections[section.key]?.entries.entries ??
              const <MapEntry<String, String>>[])
        if (!section.entries.containsKey(entry.key))
          _reindent(entry.value, indent),
    ];
    if (additions.isEmpty) continue;
    final header = lines[section.header];
    final inline = _inlineValue(header.substring(header.indexOf(':') + 1));
    if (inline == '' || inline == '{}' || inline == 'null' || inline == '~') {
      // An empty section — block, `{}`, `null` or `~`, with or without a
      // trailing comment — becomes a block the entries can be appended to.
      lines[section.header] = '${section.key}:';
    } else {
      throw FormatException(
        'cannot merge into the inline "${section.key}: $inline" section',
      );
    }
    var at = section.end;
    final hasNextSection = section.end < lines.length;
    while (at > section.header + 1) {
      final previous = lines[at - 1];
      if (previous.trim().isEmpty) {
        at--;
      } else if (hasNextSection && previous.startsWith('#')) {
        // A column-0 comment leading the next section stays with that
        // section: the new entry lands above it, never below it (#2175).
        at--;
      } else {
        break;
      }
    }
    lines.insertAll(at, additions);
  }
  for (final key in _mergedSections) {
    if (existingSections.containsKey(key)) continue;
    final composedSection = composedSections[key];
    if (composedSection == null) continue;
    if (lines.isNotEmpty && lines.last.trim().isNotEmpty) lines.add('');
    lines.add('$key:');
    lines.addAll(composedSection.entries.values);
  }
  return '${lines.join('\n')}\n';
}

/// The scalar value of the top-level [key] in [lines], when it has one.
String? _scalar(List<String> lines, String key) {
  for (final line in lines) {
    final entry = _topLevelEntry(line);
    if (entry?.key != key) continue;
    final value = entry!.rest.trim();
    return value.isEmpty ? null : value;
  }
  return null;
}

/// The merged sections present in [lines], keyed by section name.
Map<String, _Section> _sections(List<String> lines) {
  final sections = <String, _Section>{};
  _Section? open;
  for (var i = 0; i < lines.length; i++) {
    final key = _topLevelEntry(lines[i])?.key;
    if (key != null) {
      if (open != null) {
        open.end = i;
        sections[open.key] = open;
      }
      open = _mergedSections.contains(key)
          ? _Section(key: key, header: i, end: lines.length)
          : null;
    } else if (open != null) {
      final entry = _sectionEntry.firstMatch(lines[i]);
      if (entry == null) continue;
      // The section's own indent is the first entry's; a deeper line is a
      // nested value of that entry, not a sibling entry.
      final indent = entry.group(1)!.length;
      open.indent ??= indent;
      if (indent != open.indent) continue;
      // An entry owns its whole block: the header line plus every following
      // line indented deeper than it (`sdk:`, `path:`, `git:`, `hosted:` …).
      // Keeping only the header dropped those children, so a composed
      // multi-line entry merged as a bare key with a null value.
      final block = <String>[lines[i]];
      for (var j = i + 1; j < lines.length; j++) {
        if (lines[j].trim().isEmpty) {
          block.add(lines[j]);
          continue;
        }
        if (_indentOf(lines[j]) <= indent) break;
        block.add(lines[j]);
      }
      // Blank lines separate entries; they are not part of the block.
      while (block.length > 1 && block.last.trim().isEmpty) {
        block.removeLast();
      }
      open.entries[_entryKey(entry)] = block.join('\n');
    }
  }
  if (open != null) {
    open.end = lines.length;
    sections[open.key] = open;
  }
  return sections;
}

String _withTrailingNewline(String text) =>
    text.endsWith('\n') ? text : '$text\n';

/// The key of a [_sectionEntry] match, unquoted.
String _entryKey(RegExpMatch match) =>
    match.group(2) ?? match.group(3) ?? match.group(4)!;

/// The composed [entry] block, re-indented from its own block indent to the
/// [indent] the existing section uses.
///
/// Every line shifts by the same delta, so a nested child keeps its depth
/// relative to the header it belongs to.
String _reindent(String entry, int indent) {
  final lines = entry.split('\n');
  final base = _indentOf(lines.first);
  final shifted = <String>[];
  for (final line in lines) {
    if (line.trim().isEmpty) {
      shifted.add('');
      continue;
    }
    final relative = _indentOf(line) - base;
    shifted.add(
      '${' ' * (indent + (relative > 0 ? relative : 0))}${line.trimLeft()}',
    );
  }
  return shifted.join('\n');
}

/// The leading spaces of [line].
int _indentOf(String line) => line.length - line.trimLeft().length;

/// The trailing comment of [line] (` # keep me`), or the empty string.
///
/// A `#` only starts a comment outside a quoted scalar, so a `name: "a # b"`
/// value keeps its `#`.
String _trailingComment(String line) {
  var quote = '';
  for (var i = 0; i < line.length; i++) {
    final char = line[i];
    if (quote.isNotEmpty) {
      if (char == quote) quote = '';
    } else if (char == '"' || char == "'") {
      quote = char;
    } else if (char == '#' && i > 0 && line[i - 1].trim().isEmpty) {
      return line.substring(i - 1);
    }
  }
  return '';
}

/// The inline value of a section header's remainder [rest] (everything after
/// the colon), with any trailing `# comment` stripped outside quotes. Empty
/// when the header is comment-only, so `dependencies: # none` and
/// `dependencies: {} # none` both read as an empty section (#2175).
String _inlineValue(String rest) {
  final trimmed = rest.trimLeft();
  if (trimmed.startsWith('#')) return '';
  final comment = _trailingComment(trimmed);
  final value = comment.isEmpty
      ? trimmed
      : trimmed.substring(0, trimmed.length - comment.length);
  return value.trim();
}

class _Section {
  _Section({required this.key, required this.header, required this.end});

  final String key;
  final int header;
  int end;
  int? indent;
  final Map<String, String> entries = {};
}
