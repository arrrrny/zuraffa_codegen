/// Shared golden-test harness for the per-plugin emit tests (#2099).
///
/// One pipeline for every plugin under `lib/src/plugins/`:
///
///     emit (the plugin's own real path — `CodeBuilderFactory.emit`,
///           `pluginFromStep` + `plan`, or a direct `emitX` call)
///       -> format at the emitted SDK floor ([DartFormatterSeam], the #2054
///          construction, NOT `DartFormatter.latestLanguageVersion`)
///       -> compare byte-for-byte against `test/plugins/golden/<plugin>/<case>/<output>.golden`
///         (or write there when `UPDATE_GOLDENS=1`)
///
/// A plan-emitting plugin hands over its `FileOperation`s; a string-emitting
/// plugin hands over one source under a fixed output name. Either way the
/// golden layout is one file per emitted output:
///
///     test/plugins/golden/<plugin>/<case>/<output>.golden
///
/// The `.golden` extension (not `.dart`) is deliberate: `test/**` is analyzed by
/// the repo gate, and emitted output names the app's own entity/route types,
/// which are unresolved identifiers inside this package — the same reason
/// `test/plugins/repository/repository_store_golden_test.dart` pins `.golden`
/// files. The bytes are the deliverable; the compiles-clean gate is what proves
/// they compile against a real consumer package.
library;

import 'dart:io';

import 'package:test/test.dart' show fail;
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/core/transaction/source_formatter.dart';

/// One emitted output: a stable golden name plus the raw emitter source.
class EmittedOutput {
  /// Golden file name for an emitted library path — the full operation path
  /// with separators flattened, so two outputs can never collide:
  /// `lib/src/a/b.dart` -> `lib_src_a_b`.
  final String name;

  /// Raw (unformatted) emitted source.
  final String content;

  /// Whether [content] is Dart and therefore goes through the formatter at the
  /// emitted SDK floor. Non-Dart outputs (a JSON screen, say) are pinned
  /// verbatim — formatting them as Dart would fail.
  final bool dart;

  const EmittedOutput(this.name, this.content, [this.dart = true]);

  /// Builds the golden name from a `FileOperation.path`, and pins the output
  /// verbatim when it is not a Dart library.
  factory EmittedOutput.fromOperation(FileOperation operation) => EmittedOutput(
    operation.path.split('/').join('_').replaceAll('.dart', ''),
    operation.content!,
    operation.path.endsWith('.dart'),
  );

  /// Builds the golden name for a plain string emission (one output, Dart).
  factory EmittedOutput.single(String source, {String name = 'library'}) =>
      EmittedOutput(name, source);
}

/// Formats emitted source at the emitted SDK floor (the #2054 construction via
/// [DartFormatterSeam]). Throws when the source cannot be parsed — an emitter
/// that emits unparseable Dart is a bug, not a golden to record.
String formatEmitted(String source) => DartFormatterSeam().formatDart(source);

/// The update switch: `UPDATE_GOLDENS=1` rewrites every golden instead of
/// comparing. The brief wires it to the exact environment name.
bool get _updateGoldens => Platform.environment['UPDATE_GOLDENS'] == '1';

/// Golden directory for one plugin/case pair.
Directory goldenDirectory(String plugin, String caseName) =>
    Directory('test/plugins/golden/$plugin/$caseName');

/// Compares [outputs] against the checked-in goldens, or writes them when
/// `UPDATE_GOLDENS=1`.
///
/// In compare mode a missing golden, a byte drift, or a golden the emitter no
/// longer produces (orphan) all fail with the exact paths — a stale golden is
/// how an emitter change ships un-reviewed.
void recordGolden({
  required String plugin,
  required String caseName,
  required List<EmittedOutput> outputs,
}) {
  final directory = goldenDirectory(plugin, caseName);
  final formatted = <String, String>{
    for (final output in outputs)
      output.name: output.dart ? formatEmitted(output.content) : output.content,
  };

  if (directory.existsSync()) {
    final orphans = directory
        .listSync()
        .whereType<File>()
        .map((File file) => file.uri.pathSegments.last)
        .where(
          (String name) =>
              !formatted.containsKey(name.replaceAll('.golden', '')),
        )
        .toList();
    if (orphans.isNotEmpty && !_updateGoldens) {
      fail(
        'a pinned golden is no longer emitted by $plugin/$caseName: '
        '${orphans.join(', ')} — delete it in the same PR (or re-pin with '
        'UPDATE_GOLDENS=1 when the removal is the change you mean)',
      );
    }
  }

  for (final entry in formatted.entries) {
    final file = File('${directory.path}/${entry.key}.golden');
    if (_updateGoldens) {
      directory.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
      continue;
    }
    if (!file.existsSync()) {
      fail(
        'no golden pinned for $plugin/$caseName/${entry.key}.golden — '
        'record it with `UPDATE_GOLDENS=1 dart test <this file>`',
      );
    }
    final expected = file.readAsStringSync();
    if (expected != entry.value) {
      fail(
        'the emission of $plugin/$caseName/${entry.key} drifted from the '
        'golden; only re-pin when the change is the one you mean '
        '(UPDATE_GOLDENS=1)',
      );
    }
  }
}

/// Convenience for a plugin that emits one string (a direct `emitX` call).
void recordGoldenSource({
  required String plugin,
  required String caseName,
  required String Function() emit,
}) => recordGolden(
  plugin: plugin,
  caseName: caseName,
  outputs: [EmittedOutput.single(emit())],
);

/// Convenience for a plugin that emits through `plugin.plan(context())` —
/// the operation list becomes one golden per emitted file.
Future<void> recordGoldenPlan({
  required String plugin,
  required String caseName,
  required Future<List<FileOperation>> Function() emit,
}) async {
  final operations = await emit();
  recordGolden(
    plugin: plugin,
    caseName: caseName,
    outputs: [
      for (final operation in operations)
        EmittedOutput.fromOperation(operation),
    ],
  );
}
