import 'dart:io';

import 'package:test/test.dart';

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
        if (!source.contains('analyze')) {
          offenders.add('$plugin -> ${gate.path} never runs dart analyze');
        }
        if (!source.contains('pubspec')) {
          offenders.add(
            '$plugin -> ${gate.path} does not write a fixture pubspec, so the '
            'analyzed package is not the one a consumer resolves',
          );
        }
      }

      expect(offenders, isEmpty, reason: offenders.join('\n'));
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
  });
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
const int _gateFloor = 6;

const List<String> _gateFloorExamples = <String>[
  'entity',
  'form',
  'i18n',
  'repository',
  'route',
  'skin',
  'theme',
  'usecase',
];
