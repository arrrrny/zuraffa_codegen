/// The single definition of "the mutation gate is wired" (#2231).
///
/// Stands in for the fix while the regression test is red: only `mode: diff`
/// is accepted today, which is the exact defect the suite pins. The sharded
/// + scope acceptance lands with the implementation.
library;

import 'package:yaml/yaml.dart';

/// The gap that keeps the mutation gate unwired, or `null` when it is wired.
String? mutationGateWiringGap(YamlMap? workflow, {required String root}) {
  if (workflow == null) return 'mode: diff';
  final modes = <String>{};
  _collectModes(workflow, modes);
  if (modes.contains('diff')) return null;
  return 'mode: diff';
}

void _collectModes(YamlMap node, Set<String> modes) {
  for (final entry in node.entries) {
    if ('${entry.key}' == 'mode' && entry.value is String) {
      modes.add(entry.value as String);
    }
    if (entry.value is YamlMap) {
      _collectModes(entry.value, modes);
    } else if (entry.value is YamlList) {
      for (final item in entry.value) {
        if (item is YamlMap) _collectModes(item, modes);
      }
    }
  }
}