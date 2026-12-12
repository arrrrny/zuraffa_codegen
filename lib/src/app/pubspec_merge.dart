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

/// The sections whose entries the composition owns.
const _mergedSections = {'dependencies', 'dev_dependencies'};

/// A top-level mapping key at column 0.
final _topLevelKey = RegExp(r'^([A-Za-z0-9_-]+):(.*)$');

/// A mapping entry inside a top-level section (two-space indent).
final _sectionEntry = RegExp(r'^  ([A-Za-z0-9_-]+):');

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
  final lines = existing.split('\n');
  if (lines.isNotEmpty && lines.last.isEmpty) lines.removeLast();

  final nameIndex = lines.indexWhere(
    (line) => _topLevelKey.firstMatch(line)?.group(1) == 'name',
  );
  if (composedName != null) {
    if (nameIndex >= 0) {
      lines[nameIndex] = 'name: $composedName';
    } else {
      lines.insert(0, 'name: $composedName');
    }
  }

  final existingSections = _sections(lines);
  // Bottom-up so an insertion never invalidates an index still to be used.
  final ordered = existingSections.values.toList()
    ..sort((a, b) => b.header.compareTo(a.header));
  for (final section in ordered) {
    final additions = [
      for (final entry
          in composedSections[section.key]?.entries.entries ??
              const <MapEntry<String, String>>[])
        if (!section.entries.containsKey(entry.key)) entry.value,
    ];
    if (additions.isEmpty) continue;
    final header = lines[section.header];
    final rest = header.substring(header.indexOf(':') + 1).trim();
    final inline = rest.startsWith('#') ? '' : rest;
    if (inline == '{}') {
      lines[section.header] = '${section.key}:';
    } else if (inline.isNotEmpty) {
      throw FormatException(
        'cannot merge into the inline "${section.key}: $inline" section',
      );
    }
    var at = section.end;
    while (at > section.header + 1 && lines[at - 1].trim().isEmpty) {
      at--;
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
    final match = _topLevelKey.firstMatch(line);
    if (match?.group(1) != key) continue;
    final value = match!.group(2)!.trim();
    return value.isEmpty ? null : value;
  }
  return null;
}

/// The merged sections present in [lines], keyed by section name.
Map<String, _Section> _sections(List<String> lines) {
  final sections = <String, _Section>{};
  _Section? open;
  for (var i = 0; i < lines.length; i++) {
    final key = _topLevelKey.firstMatch(lines[i])?.group(1);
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
      if (entry != null) open.entries[entry.group(1)!] = lines[i];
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

class _Section {
  _Section({required this.key, required this.header, required this.end});

  final String key;
  final int header;
  int end;
  final Map<String, String> entries = {};
}
