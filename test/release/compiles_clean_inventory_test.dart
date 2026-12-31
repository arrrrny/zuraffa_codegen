import 'dart:io';

import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

import '../self_host/persistence_conformance_test.dart' as conformance;
import '../support/zuraffa_core_gate.dart';

/// The compiles-clean gate is not advisory (AGENTS.md rule 15).
///
/// A per-plugin unit suite asserts what the emitter *says* — substrings, and
/// `parseString(...).errors.isEmpty`, which is syntax, never semantics. That is
/// how `RoutePlugin` shipped `ZfaRoute(path: path, name: name, middleware: ...)`
/// against a kernel decorator that took one positional argument: every
/// generated `<View>Route` in the fleet was uncompilable, and the whole suite
/// was green. The answer is a gate that emits into a real package, depends on
/// `zuraffa_core`, and runs `dart analyze` over the result.
///
/// This inventory keeps that gate honest: a gated plugin cannot lose its gate,
/// and a gate file cannot be emptied into a no-op. It requires the two
/// ingredients every gate shares — a fixture package (`pubspec.yaml`) and a
/// `dart analyze` run over it — including for an emitter that targets
/// `zuraffa_flutter` rather than the kernel.
void main() {
  group('compiles-clean gate inventory', () {
    test('every gated plugin keeps a gate that really analyzes emitted output', () {
      final gatedPlugins = _gatedPluginIds();
      expect(
        gatedPlugins.length,
        greaterThanOrEqualTo(_gateFloor),
        reason:
            'A compiles-clean gate was removed. The floor is $_gateFloor '
            '(${_gateFloorExamples.join(', ')}); add the gate for a new emitter '
            'in the same PR that adds the emitter, and only raise the floor.',
      );

      final offenders = <String>[];
      for (final plugin in gatedPlugins) {
        final gate = File(_gatePathFor(plugin));
        if (!gate.existsSync()) {
          offenders.add('$plugin -> missing ${gate.path}');
          continue;
        }
        final source = gate.readAsStringSync();
        // Issue #2199: strip comments before the analyze/pubspec check — a
        // mention that exists only in a comment must not count as the gate
        // running them. The federated workspace gate is the one legitimate
        // delegation: its plan() writes the workspace root pubspec.yaml (with
        // the `workspace:` key) wholesale, so the literal appears only in its
        // comments while the gate genuinely produces the pubspec.
        final code = stripDartComments(source);
        if (!code.contains('analyze')) {
          offenders.add(
            '$plugin -> ${gate.path} never runs dart analyze '
            'outside comments',
          );
        }
        if (!_delegatedPubspecPlugins.contains(plugin) &&
            !code.contains('pubspec')) {
          offenders.add(
            '$plugin -> ${gate.path} does not write a fixture pubspec outside '
            'comments, so the analyzed package is not the one a consumer '
            'resolves',
          );
        }
      }

      expect(offenders, isEmpty, reason: offenders.join('\n'));
    });

    test('every emitted store adapter has its conformance gate', () {
      final gated = conformance.conformanceGatedAdapters;
      expect(
        gated.length,
        greaterThanOrEqualTo(_conformanceGateFloor),
        reason:
            'A store-adapter conformance gate was removed. The floor is '
            '$_conformanceGateFloor; add the gate for a new mechanism in the '
            'same PR that adds the mechanism (issue #401).',
      );

      final coreVersion = zuraffaCoreVersion();
      expect(
        coreVersion,
        isNotNull,
        reason:
            'zuraffa_core must resolve (from package_config.json and its own '
            'pubspec.yaml) so the inventory certifies the version it ships',
      );
      final emitted = <String, String>{};
      for (final op in const PersistenceFactory().emit(
        coreVersion: coreVersion!,
      )) {
        if (!op.path.endsWith('_store_datasource.dart')) continue;
        final stem = op.path
            .split('/')
            .last
            .replaceAll('_store_datasource.dart', '');
        final match = RegExp(r'final class (\w+)<T extends')
            .firstMatch(op.content!);
        expect(
          match,
          isNotNull,
          reason: '${op.path} must declare a final adapter class',
        );
        emitted[stem] = match!.group(1)!;
      }

      expect(
        gated,
        equals(emitted),
        reason:
            'Every emitted store adapter must be listed in '
            'conformanceGatedAdapters (test/self_host/'
            'persistence_conformance_test.dart), so a new mechanism cannot '
            'ship an adapter the kernel conformance suite never runs against.',
      );
    });

    test('no gate outlives the plugin it gates', () {
      final pluginDirs = Directory('lib/src/plugins')
          .listSync()
          .whereType<Directory>()
          .map(
            (Directory dir) =>
                dir.uri.pathSegments.where((s) => s.isNotEmpty).last,
          )
          .toSet();

      final orphans = _gatedPluginIds()
          .where((String plugin) => !pluginDirs.contains(plugin))
          .map((String plugin) => '$plugin -> ${_gatePathFor(plugin)}')
          .toList(growable: false);

      expect(orphans, isEmpty, reason: orphans.join('\n'));
    });

    // Issue #2199: the plugin-id scan above only sees
    // `test/plugins/<id>/<id>_compiles_clean_test.dart`. It is blind to the
    // non-plugin / extra gates (test/app, test/core/builder/factories,
    // test/dda, test/graphql, the direct test/plugins/ecosystem file, the
    // three test/self_host gates) and to the extra gates living inside a
    // plugin directory (presentation_matrix, presentation_visual). This second
    // inventory covers exactly those, with its own floor, and the coverage
    // test below proves the two inventories together reach every gate file.
    test(
      'every non-plugin / extra compiles-clean gate has an inventory entry',
      () {
        final extras = _extrasGateFiles();
        expect(
          extras.length,
          greaterThanOrEqualTo(_extrasFloor),
          reason:
              'A non-plugin / extra compiles-clean gate was removed. The floor '
              'is $_extrasFloor; add the gate for a new emitter in the same PR '
              'that adds the emitter, and only raise the floor.',
        );
        for (final file in extras) {
          final code = stripDartComments(File(file).readAsStringSync());
          expect(
            code.contains('analyze'),
            isTrue,
            reason: '$file never runs dart analyze outside comments',
          );
          expect(
            code.contains('pubspec'),
            isTrue,
            reason:
                '$file does not write a fixture pubspec outside comments, '
                'so the analyzed package is not the one a consumer resolves',
          );
        }
      },
    );

    test('every compiles-clean gate file is covered by inventory #1 or #2', () {
      final all = _allGateFiles();
      final covered = _gatedPluginFiles().union(_extrasGateFiles());
      final missing = all.where((f) => !covered.contains(f)).toList()..sort();
      expect(
        missing,
        isEmpty,
        reason:
            'A compiles-clean gate no inventory covers — inventory #1 checks '
            'the plugin-id gates, inventory #2 the non-plugin / extra gates. '
            'Add it to the inventory that owns it (and raise that floor):\n'
            '${missing.join('\n')}',
      );
    });

    test(
      'comment stripping ignores comment-only mentions and keeps strings',
      () {
        // The comment-matching defect: a gate whose only `analyze`/`pubspec`
        // mention is a comment must not pass as if it ran them.
        final commentOnly = '''
        // this gate never runs analyze; it only mentions pubspec.yaml in a note
        void main() { /* analyze */ }
      ''';
        expect(stripDartComments(commentOnly).contains('analyze'), isFalse);
        expect(stripDartComments(commentOnly).contains('pubspec'), isFalse);

        // A real mention in code survives stripping.
        final real = '''
        // analyze is mentioned here too
        void main() { analyze_it(); write_pubspec_file(); }
      ''';
        expect(stripDartComments(real).contains('analyze'), isTrue);
        expect(stripDartComments(real).contains('pubspec'), isTrue);

        // A `//` inside a string literal is not a comment and must not truncate
        // the rest of the line (a URL in a fixture string, say).
        final withUrl =
            'const uri = "https://example.com/a?b=c"; do_analyze();';
        expect(stripDartComments(withUrl).contains('analyze'), isTrue);
        expect(stripDartComments(withUrl).contains('https://'), isTrue);
      },
    );
  });
}

/// Every `*_compiles_clean_test.dart` under test/, sorted.
List<String> _allGateFiles() {
  final root = Directory('test');
  if (!root.existsSync()) return const <String>[];
  return root
      .listSync(recursive: true)
      .whereType<File>()
      .map((File f) => f.path)
      .where((p) => p.endsWith('_compiles_clean_test.dart'))
      .toList()
    ..sort();
}

/// The 29 plugin-id gates inventory #1 checks by subdir:
/// `test/plugins/<id>/<id>_compiles_clean_test.dart` for each id that has one.
Set<String> _gatedPluginFiles() => {
  for (final id in _gatedPluginIds()) _gatePathFor(id),
};

/// The gates inventory #1 does NOT check by file: every gate outside the
/// plugin-id set — the 11 non-subdir gates (test/app, the three
/// test/core/builder/factories, the two test/dda, test/graphql, the direct
/// test/plugins/ecosystem file, the three test/self_host) plus the two extra
/// gates inside the presentation_test plugin directory
/// (presentation_matrix, presentation_visual).
///
/// Issue #2199 counts 14 "non-plugin / extra" gates; the 14th is the
/// presentation_test plugin gate itself, which inventory #1 checks. These 13
/// are what #1 is blind to, and #2 owns them.
Set<String> _extrasGateFiles() {
  final pluginFiles = _gatedPluginFiles();
  return _allGateFiles().where((f) => !pluginFiles.contains(f)).toSet();
}

/// Removes `//` line comments and `/* … */` block comments from [source]
/// while leaving string literals (including multiline, raw and triple-quoted
/// strings, and `$`-interpolations) intact — a `//` or `/*` inside a string
/// is not a comment. Without this, the analyze/pubspec checks below match a
/// mention that exists only in a comment and accept a gate that never runs
/// them (issue #2199).
String stripDartComments(String source) {
  final out = StringBuffer();
  var i = 0;
  final n = source.length;
  var inBlockComment = false;
  while (i < n) {
    if (inBlockComment) {
      if (source.startsWith('*/', i)) {
        inBlockComment = false;
        i += 2;
      } else {
        i++;
      }
      continue;
    }
    final c = source[i];
    final next = i + 1 < n ? source[i + 1] : '';
    if (c == '/' && next == '*') {
      inBlockComment = true;
      i += 2;
      continue;
    }
    if (c == '/' && next == '/') {
      while (i < n && source[i] != '\n') {
        i++;
      }
      continue;
    }
    if (c == '"' || c == "'") {
      final quote = c;
      final isTriple =
          i + 2 < n && source[i + 1] == quote && source[i + 2] == quote;
      final qLen = isTriple ? 3 : 1;
      out.write(source.substring(i, i + qLen));
      i += qLen;
      while (i < n) {
        if (source[i] == '\\') {
          out.write(source[i]);
          i++;
          if (i < n) {
            out.write(source[i]);
            i++;
          }
          continue;
        }
        if (isTriple) {
          if (source.startsWith(quote * 3, i)) {
            out.write(quote * 3);
            i += 3;
            break;
          }
        } else if (source[i] == quote) {
          out.write(quote);
          i++;
          break;
        }
        out.write(source[i]);
        i++;
      }
      continue;
    }
    out.write(c);
    i++;
  }
  return out.toString();
}

/// Every `test/plugins/<id>/<id>_compiles_clean_test.dart` present today.
List<String> _gatedPluginIds() {
  final root = Directory('test/plugins');
  if (!root.existsSync()) return const <String>[];
  final ids = <String>[];
  for (final dir in root.listSync().whereType<Directory>()) {
    final segments = dir.uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) continue;
    final id = segments.last;
    if (File(_gatePathFor(id)).existsSync()) ids.add(id);
  }
  ids.sort();
  return ids;
}

String _gatePathFor(String plugin) =>
    'test/plugins/$plugin/${plugin}_compiles_clean_test.dart';

/// The gates that exist today. Lowering this number is how a gate gets deleted
/// without anyone noticing; raising it is the point of the rule.
const int _gateFloor = 29;

/// The store-adapter conformance gates that exist today (issue #401):
/// `in_memory`, `sqlite` and `file_wal`. `hive` is out of scope (ZFA013).
const int _conformanceGateFloor = 3;

/// The non-plugin / extra compiles-clean gates inventory #2 owns (issue
/// #2199): the 11 gates outside the plugin-id set (test/app, the three
/// test/core/builder/factories, the two test/dda, test/graphql, the direct
/// test/plugins/ecosystem file, the three test/self_host) plus the two extra
/// gates inside the presentation_test plugin directory
/// (presentation_matrix, presentation_visual).
///
/// Issue #2199 counts 14 "non-plugin / extra" gates; the 14th is the
/// presentation_test plugin gate itself, which inventory #1 checks — the
/// coverage test proves the union of #1 and #2 reaches all 42 gate files, so
/// no gate is uninsured either way.
const int _extrasFloor = 13;

/// Gates whose fixture pubspec is emitted by an emitter plan rather than a
/// literal in the gate file — the federated workspace gate writes the whole
/// workspace plan (including the root `pubspec.yaml` with the `workspace:`
/// key) through `FederatedWorkspaceEmitter.plan()`, so the word appears only
/// in its comments. Documented so the stripped pubspec check does not
/// false-flag a gate that genuinely produces the pubspec.
const Set<String> _delegatedPubspecPlugins = <String>{'federated'};

const List<String> _gateFloorExamples = <String>[
  'entity',
  'form',
  'i18n',
  'mock',
  'repository',
  'route',
  'skin',
  'theme',
  'usecase',
];
