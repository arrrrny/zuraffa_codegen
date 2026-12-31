import 'dart:io';

import 'package:test/test.dart';

import '../support/package_root.dart';

/// Every scheduled workflow in this repository must carry a five-field cron.
///
/// GitHub takes `minute hour day month weekday`. A sixth field is rejected, and
/// the rejection is silent in the worst way: the workflow never schedules, and
/// every push creates a run named after the workflow's file path that fails
/// without a job — which reads like an infrastructure blip rather than a typo.
/// `'13 3,15 * * * *'` shipped that way and the queue janitor stopped running
/// entirely: the one job whose purpose is to free starved slots was itself
/// starved.
void main() {
  test('every cron in .github/workflows declares five fields', () {
    final start = packageRoot();
    var directory = start;
    while (!Directory('${directory.path}/.github/workflows').existsSync()) {
      if (directory.parent.path == directory.path) {
        fail('no .github/workflows above ${start.path}');
      }
      directory = directory.parent;
    }
    final workflows = Directory('${directory.path}/.github/workflows');

    final offenders = <String>[];
    for (final entity in workflows.listSync()) {
      if (entity is! File) continue;
      if (!entity.path.endsWith('.yml') && !entity.path.endsWith('.yaml')) {
        continue;
      }
      final lines = entity.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        final match = RegExp(
          r"""^\s*-?\s*cron:\s*["']?(.*?)["']?\s*(?:#.*)?$""",
        ).firstMatch(lines[index]);
        if (match == null) continue;
        final expression = match.group(1)!.trim();
        if (expression.isEmpty) continue;
        final fields = expression.split(RegExp(r'\s+'));
        if (fields.length != 5) {
          offenders.add(
            '${entity.path}:${index + 1}  "$expression"  (${fields.length} fields)',
          );
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason: 'a cron takes five fields: minute hour day month weekday',
    );
  });
}
