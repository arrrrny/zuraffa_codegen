// zci-manifest-check: ignore-file — migration test — names the v7 symbols it asserts/codemods
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/migrate/legacy_to_current_codemod.dart';

/// Pairing test for the single-pass rewriting visitor
/// (`legacy_to_current_codemod_runner.dart`, AGENTS.md rule 11).
void main() {
  const codemod = LegacyToCurrentCodemod();

  LegacyToCurrentFileResult migrate(String source) =>
      codemod.migrate(path: 'lib/app/download.dart', source: source);

  test('migrates provider lookups and value providers to ZfaScope', () {
    const source = '''
import 'package:provider/provider.dart';

Widget build(BuildContext context, ClockService clock) {
  final inherited = Provider.of<ClockService>(context);
  return Provider<ClockService>(
    value: clock,
    child: const SizedBox.shrink(),
  );
}
''';
    final result = migrate(source);

    expect(
      result.output,
      contains('final inherited = ZfaScope.of<ClockService>(context);'),
    );
    expect(result.output, contains('return ZfaScope<ClockService>('));
    expect(
      result.output,
      contains("import 'package:zuraffa_flutter/zuraffa_flutter.dart';"),
    );
    expect(
      result.output,
      isNot(contains("import 'package:provider/provider.dart';")),
    );
    expect(result.diagnostics, isEmpty);
  });

  test('leaves a GetIt read without a context for the ZFA016 report', () {
    const source = '''
import 'package:get_it/get_it.dart';

final clock = GetIt.instance.get<ClockService>();
''';
    final result = migrate(source);

    expect(result.output, contains('GetIt.instance.get<ClockService>()'));
    expect(result.changed, isFalse);
  });
}
