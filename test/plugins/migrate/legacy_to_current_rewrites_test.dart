// zci-manifest-check: ignore-file — migration test — names the v7 symbols it asserts/codemods
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/migrate/legacy_to_current_codemod.dart';

/// The rewrite half of the v7 -> v8 codemod
/// (`lib/src/plugins/migrate/legacy_to_current_rewrites.dart`,
/// arrrrny/zuraffa_codegen#741).
///
/// It is a `part` of the codemod library, so its behaviour is proven through
/// the one public entrypoint: each case below needs a helper the part owns
/// (the token-receiver scan, the GetIt read rewrite, or the provider node
/// migration) to produce its result.
void main() {
  const codemod = LegacyToCurrentCodemod();

  LegacyToCurrentFileResult migrate(String source, {int? major}) =>
      (major == null
              ? codemod
              : LegacyToCurrentCodemod(zuraffaMajorVersion: major))
          .migrate(path: 'lib/src/app/screen.dart', source: source);

  group('the v7 -> v8 rewrites', () {
    test('the receiver scan follows a null assertion back to its token', () {
      const source = '''
void main(CancelToken? token) {
  token!.createChild();
  token!.cancelReason;
}
''';
      final result = migrate(source);

      expect(result.output, contains('token!.newChild();'));
      expect(result.output, contains('token!.reason;'));
    });

    test('the receiver scan ignores a receiver that is not a token', () {
      const source = '''
class Node {
  Node createChild() => this;
}

void main() {
  final node = Node();
  node.createChild();
}
''';
      expect(migrate(source).output, source);
    });

    test('a GetIt read is rewritten only with a BuildContext in scope', () {
      const source = '''
import 'package:get_it/get_it.dart';

Widget build(BuildContext context) {
  return GetIt.instance.get<ClockService>();
}
''';
      final result = migrate(source);

      expect(
        result.output,
        contains('return ZfaScope.of<ClockService>(context);'),
      );
      expect(result.output, isNot(contains('GetIt.instance.get')));
    });

    test('a provider creation migrates to a scoped value', () {
      const source = '''
Widget build(ClockService clock) => Provider<ClockService>(
  value: clock,
  child: const SizedBox.shrink(),
);
''';
      final result = migrate(source);

      expect(result.output, contains('ZfaScope<ClockService>(value: clock'));
    });

    test('a provider creation whose context is used is reported', () {
      const source = '''
Widget build() => Provider<ClockService>(
  create: (context) => ClockScope.of(context),
  child: const SizedBox.shrink(),
);
''';
      final result = migrate(source);

      expect(result.output, contains('Provider<ClockService>'));
      expect(
        result.diagnostics.map((diagnostic) => diagnostic.code),
        contains('ZFA016'),
      );
    });

    test('a block-bodied create callback is reported, never spliced', () {
      const source = '''
Widget build() => Provider<ClockService>(
  create: (_) {
    return SystemClock();
  },
  child: const SizedBox.shrink(),
);
''';
      final result = migrate(source);

      expect(result.output, source);
      expect(
        result.diagnostics.map((diagnostic) => diagnostic.message),
        contains(contains('block body')),
      );
    });

    test('a multi-statement create callback is reported too', () {
      const source = '''
Widget build() => Provider<ClockService>(
  create: (_) {
    final clock = SystemClock();
    return clock;
  },
  child: const SizedBox.shrink(),
);
''';
      final result = migrate(source);

      expect(result.output, source);
      expect(
        result.diagnostics.map((diagnostic) => diagnostic.code),
        contains('ZFA016'),
      );
    });

    test('a context.select is reported as unmigrated provider API', () {
      const source = '''
import 'package:provider/provider.dart';

Widget build(BuildContext context) =>
    Text(context.select<ClockService, String>((clock) => clock.name));
''';
      final result = migrate(source);

      expect(
        result.output,
        contains("import 'package:provider/provider.dart';"),
      );
      expect(
        result.diagnostics.map((diagnostic) => diagnostic.code),
        contains('ZFA016'),
      );
    });
  });
}
