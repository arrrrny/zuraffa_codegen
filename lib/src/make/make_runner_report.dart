part of 'make_runner.dart';

List<String> _checkLines(
  CheckOutcome outcome, {
  required List<MakeStep> ordered,
  required List<FileOperation> operations,
}) => [
  'make --check: ${ordered.map((s) => s.label).join(' → ')}',
  '  ${operations.length} file(s) staged in a sandbox',
  if (outcome.sandboxPath != null) '  sandbox kept at ${outcome.sandboxPath}',
  outcome.ok ? 'check: OK' : 'check: FAILED',
  ...outcome.report.split('\n'),
];

List<String> _planLines(
  List<MakeStep> ordered,
  List<FileOperation> operations, {
  required bool dryRun,
}) {
  final lines = <String>[
    'make${dryRun ? ' --dry-run' : ''}: '
        '${ordered.map((s) => s.label).join(' → ')}',
  ];
  for (final operation in operations) {
    lines.add('  ${dryRun ? 'would write' : 'wrote'} ${operation.path}');
  }
  lines.add('${operations.length} file(s) ${dryRun ? 'planned' : 'written'}');
  return lines;
}
