// zci-manifest-check: ignore-file — migration test — names the v7 symbols it asserts/codemods
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/migrate/legacy_to_current_codemod.dart';

/// `LegacyToCurrentCodemod` mechanically migrates v7 `zuraffa` code onto v8 and
/// reports what no mechanical rewrite can express (arrrrny/zuraffa_codegen#741).
void main() {
  const codemod = LegacyToCurrentCodemod();

  LegacyToCurrentFileResult migrate(
    String source, {
    int? zuraffaMajorVersion,
    String path = 'lib/app/download.dart',
  }) {
    final engine = zuraffaMajorVersion == null
        ? codemod
        : LegacyToCurrentCodemod(zuraffaMajorVersion: zuraffaMajorVersion);
    return engine.migrate(path: path, source: source);
  }

  List<String> codes(LegacyToCurrentFileResult result) => [
    for (final diagnostic in result.diagnostics) diagnostic.code,
  ];

  group('LegacyToCurrentCodemod', () {
    test('a clean v8 file is returned byte-for-byte unchanged', () {
      const source = '''
import 'package:zuraffa/zuraffa.dart';

final class Counter {
  int value = 0;
}
''';
      final result = migrate(source);

      expect(result.output, source);
      expect(result.changed, isFalse);
      expect(result.edits, isEmpty);
      expect(result.diagnostics, isEmpty);
    });

    test('rewrites CancelToken type, constructor and members', () {
      const source = '''
class Downloader {
  CancelToken? token;

  void start() {
    token = CancelToken();
    final child = token!.createChild();
    final reason = token!.cancelReason;
    child.cancel();
    print(reason);
  }
}
''';
      final result = migrate(source);

      expect(result.output, contains('CancellationToken? token;'));
      expect(result.output, contains('token = CancellationToken();'));
      expect(result.output, contains('token!.newChild()'));
      expect(result.output, contains('token!.reason'));
      expect(result.output, isNot(contains('CancelToken')));
      expect(result.output, isNot(contains('createChild')));
      expect(result.output, isNot(contains('cancelReason')));
      expect(result.diagnostics, isEmpty);
    });

    test('leaves an unrelated createChild() receiver untouched', () {
      const source = '''
class Node {
  Node createChild() => this;
}

void main() {
  final node = Node();
  node.createChild();
}
''';
      final result = migrate(source);

      expect(result.output, source);
      expect(result.diagnostics, isEmpty);
    });

    test('collapses removed v7 zuraffa sub-library imports', () {
      const source = '''
import 'package:zuraffa/agent.dart';
import 'package:zuraffa/mock.dart';
import 'package:zuraffa/zap.dart';
''';
      final result = migrate(source);

      expect(result.output, contains("import 'package:zuraffa/zuraffa.dart';"));
      expect(
        result.output,
        contains("import 'package:zuraffa/zuraffa_testing.dart';"),
      );
      expect(result.output, isNot(contains('agent.dart')));
      expect(result.output, isNot(contains('mock.dart')));
      expect(result.output, isNot(contains('zap.dart')));
      expect(result.diagnostics, isEmpty);
    });

    test('migrates provider lookups and value providers to ZfaScope', () {
      const source = '''
import 'package:provider/provider.dart';

Widget build(BuildContext context, ClockService clock) {
  final watched = context.watch<ClockService>();
  final read = context.read<ClockService>();
  final inherited = Provider.of<ClockService>(context);
  final quiet = Provider.of<ClockService>(context, listen: false);
  return Provider<ClockService>(
    value: clock,
    child: const SizedBox.shrink(),
  );
}
''';
      final result = migrate(source);

      expect(
        result.output,
        contains('final watched = ZfaScope.of<ClockService>(context);'),
      );
      expect(
        result.output,
        contains(
          'final read = '
          'context.getInheritedWidgetOfExactType<ZfaScope<ClockService>>()!'
          '.value;',
        ),
      );
      expect(
        result.output,
        contains('final inherited = ZfaScope.of<ClockService>(context);'),
      );
      expect(
        result.output,
        contains(
          'final quiet = '
          'context.getInheritedWidgetOfExactType<ZfaScope<ClockService>>()!'
          '.value;',
        ),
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

    test('migrates an unused-context create callback to a value', () {
      const source = '''
import 'package:provider/provider.dart';

Widget build() => Provider<ClockService>(
  create: (_) => SystemClock(),
  child: const SizedBox.shrink(),
);
''';
      final result = migrate(source);

      expect(
        result.output,
        contains(
          'ZfaScope<ClockService>(value: SystemClock(), '
          'child: const SizedBox.shrink())',
        ),
      );
    });

    test('an untracked provider API keeps the provider import', () {
      const source = '''
import 'package:provider/provider.dart';

Widget build(Widget child) =>
    MultiProvider(providers: const <SingleChildWidget>[], child: child);
''';
      final result = migrate(source);

      expect(
        result.output,
        contains("import 'package:provider/provider.dart';"),
      );
      expect(codes(result), contains('ZFA016'));
      expect(
        result.diagnostics.map((diagnostic) => diagnostic.message).join('\n'),
        contains('MultiProvider'),
      );
    });

    test('a nested span resolves to the outer edit, not the inner one', () {
      const source = '''
import 'package:provider/provider.dart';

Widget build(Widget child) =>
    Provider<CancelToken>(value: CancelToken(), child: child);
''';
      final result = migrate(source);

      expect(result.output, contains('ZfaScope<CancelToken>'));
      expect(result.output, isNot(contains('Provider<')));
    });

    test('flags a create callback that uses its BuildContext', () {
      const source = '''
import 'package:provider/provider.dart';

Widget build() => Provider<ClockService>(
  create: (context) => ClockScope.of(context),
  child: const SizedBox.shrink(),
);
''';
      final result = migrate(source);

      expect(result.output, contains('Provider<ClockService>'));
      expect(codes(result), contains('ZFA016'));
    });

    test('flags remaining provider reactivity with the exact ZFA016 hint', () {
      const source = '''
import 'package:provider/provider.dart';

class Counter extends ChangeNotifier {
  int value = 0;
}
''';
      final result = migrate(source);

      expect(result.output, source);
      expect(codes(result), contains('ZFA016'));
      expect(
        result.diagnostics.first.reportLine,
        contains(
          '--> fix: resolve through ZfaContainer; reactive state is '
          'ZfaSignal / AsyncSlice',
        ),
      );
    });

    test('flags get_it registrations without inventing a container API', () {
      const source = '''
import 'package:get_it/get_it.dart';

void main() {
  GetIt.instance.registerSingleton<ClockService>(SystemClock());
}
''';
      final result = migrate(source);

      expect(result.output, source);
      expect(codes(result), contains('ZFA016'));
      expect(
        result.diagnostics.map((diagnostic) => diagnostic.message).join('\n'),
        contains('GetIt'),
      );
    });

    test(
      'migrates a GetIt read to ZfaScope when a BuildContext is in scope',
      () {
        const source = '''
import 'package:get_it/get_it.dart';

Widget build(BuildContext context) {
  final clock = GetIt.instance.get<ClockService>();
  return clock;
}
''';
        final result = migrate(source);

        expect(
          result.output,
          contains('final clock = ZfaScope.of<ClockService>(context);'),
        );
        expect(
          result.output,
          isNot(contains("import 'package:get_it/get_it.dart';")),
        );
        expect(
          result.output,
          contains("import 'package:zuraffa_flutter/zuraffa_flutter.dart';"),
        );
        expect(result.diagnostics, isEmpty);
      },
    );

    test('leaves a GetIt read without a context for the ZFA016 report', () {
      const source = '''
import 'package:get_it/get_it.dart';

void main() {
  final clock = GetIt.instance.get<ClockService>();
}
''';
      final result = migrate(source);

      expect(result.output, source);
      expect(codes(result), contains('ZFA016'));
    });

    test('flags Hive persistence descriptors as ZFA013', () {
      const source = '''
final descriptor = ZfaPersistenceDescriptor.hiveCe(directory: 'db');
HiveCePersistenceDescriptor? legacy;
''';
      final result = migrate(source);

      expect(result.output, source);
      expect(codes(result), ['ZFA013', 'ZFA013']);
      expect(result.diagnostics.first.reportLine, contains('ZFA013'));
    });

    test('flags linkTo and CancelToken.timeout as ZFA017', () {
      const source = '''
void main(CancelToken parent, CancelToken other) {
  parent.linkTo(other);
  CancelToken.timeout(const Duration(seconds: 1));
}
''';
      final result = migrate(source);

      expect(codes(result).where((code) => code == 'ZFA017'), hasLength(2));
    });

    test('flags every zuraffa import when zuraffa resolves from 7.x', () {
      const source = '''
import 'package:zuraffa/zuraffa.dart';

void main() {}
''';
      final result = migrate(source, zuraffaMajorVersion: 7);

      expect(codes(result), contains('ZFA017'));
    });

    test('does not flag zuraffa imports on the v8 line', () {
      const source = '''
import 'package:zuraffa/zuraffa.dart';

void main() {}
''';
      final result = migrate(source, zuraffaMajorVersion: 8);

      expect(result.diagnostics, isEmpty);
    });

    test('reports a parse error as ZFA000 and rewrites nothing', () {
      const source = 'void main( {';
      final result = migrate(source);

      expect(result.output, source);
      expect(codes(result), contains('ZFA000'));
    });

    test('is deterministic and idempotent', () {
      const source = '''
import 'package:zuraffa/agent.dart';

void main(CancelToken token) {
  token.createChild();
}
''';
      final first = migrate(source);
      final second = migrate(first.output);

      expect(migrate(source).output, first.output);
      expect(second.output, first.output);
      expect(second.edits.where((edit) => edit.replacement != ''), isEmpty);
    });

    test('reports one line per applied edit with its line number', () {
      const source = '''
void main(CancelToken token) {
  token.cancel();
}
''';
      final result = migrate(source);

      expect(
        result.reportLines,
        contains(contains('lib/app/download.dart:1:')),
      );
    });

    test('a Windows presentation path is not flagged outside presentation/ (#2067)', () {
      const source = '''
class Counter extends ChangeNotifier {
  int value = 0;
}
''';
      final result = migrate(
        source,
        path: r'lib\features\presentation\widget.dart',
      );

      expect(result.output, source);
      expect(result.diagnostics, isEmpty);
      expect(codes(result), isNot(contains('ZFA016')));
    });

    test('an aliased package:provider import is flagged instead of silently deleted (#2067)', () {
      const source = '''
import 'package:provider/provider.dart' as p;

Widget build() => p.ProviderScope(child: const SizedBox.shrink());
''';
      final result = migrate(source);

      expect(
        result.output,
        contains("import 'package:provider/provider.dart' as p;"),
      );
      expect(codes(result), contains('ZFA016'));
    });

    test('an aliased Provider.of lookup keeps its aliased import and is flagged (#2067)', () {
      const source = '''
import 'package:provider/provider.dart' as p;

Widget build(BuildContext context) => p.Provider.of<ClockService>(context);
''';
      final result = migrate(source);

      expect(
        result.output,
        contains("import 'package:provider/provider.dart' as p;"),
      );
      expect(codes(result), contains('ZFA016'));
    });

    test('a library-scope name equal to the alias prefix keeps the aliased import and flags it (fail-closed)', () {
      const source = '''
import 'package:provider/provider.dart' as p;

class p {}

Widget build() => p.ProviderScope(child: const SizedBox.shrink());
''';
      final result = migrate(source);

      expect(
        result.output,
        contains("import 'package:provider/provider.dart' as p;"),
      );
      expect(codes(result), contains('ZFA016'));
      expect(
        result.diagnostics.map((diagnostic) => diagnostic.message).join('\n'),
        contains('ProviderScope'),
      );
    });

    test('a local shadowing the alias prefix does not false-positive ZFA016 (#2067 review)', () {
      const source = '''
import 'package:provider/provider.dart' as p;

class Client {
  String fetch() => 'x';
}

String run() {
  final p = Client();
  return p.fetch();
}
''';
      final result = migrate(source);

      expect(codes(result), isNot(contains('ZFA016')));
      expect(
        result.output,
        isNot(contains("import 'package:provider/provider.dart' as p;")),
      );
    });

    test('a parameter shadowing the alias prefix does not false-positive ZFA016 (#2067 review)', () {
      const source = '''
import 'package:provider/provider.dart' as p;

class Client {
  String fetch() => 'x';
}

String run(Client p) => p.fetch();
''';
      final result = migrate(source);

      expect(codes(result), isNot(contains('ZFA016')));
      expect(
        result.output,
        isNot(contains("import 'package:provider/provider.dart' as p;")),
      );
    });

    test('a real prefixed use outside a shadowed function is still flagged and retained (#2067 review)', () {
      const source = '''
import 'package:provider/provider.dart' as p;

class Client {
  String fetch() => 'x';
}

String run() {
  final p = Client();
  return p.fetch();
}

Widget build() => p.ProviderScope(child: const SizedBox.shrink());
''';
      final result = migrate(source);

      expect(
        result.output,
        contains("import 'package:provider/provider.dart' as p;"),
      );
      expect(codes(result), contains('ZFA016'));
      expect(
        result.diagnostics.map((diagnostic) => diagnostic.message).join('\n'),
        contains('ProviderScope'),
      );
    });

    group('issue 2163 regressions', () {
      test('inserts the flutter import on its own line after the last import (#2163)', () {
        const source = '''
import 'package:a/a.dart';
import 'package:b/b.dart';

Widget build(BuildContext context) => Provider.of<ClockService>(context);
''';
        final result = migrate(source);

        expect(
          result.output,
          contains(
            "import 'package:b/b.dart';\n"
            "import 'package:zuraffa_flutter/zuraffa_flutter.dart';",
          ),
        );
        expect(
          result.output,
          isNot(contains("b.dart';import 'package:zuraffa_flutter")),
        );
        expect(result.output, contains('ZfaScope.of<ClockService>(context)'));
      });

      test('inserts the flutter import after the library directive when there are no imports (#2163)', () {
        const source = '''
library app;

Widget build(BuildContext context) => Provider.of<ClockService>(context);
''';
        final result = migrate(source);

        expect(
          result.output,
          contains(
            'library app;\n'
            "import 'package:zuraffa_flutter/zuraffa_flutter.dart';",
          ),
        );
        expect(
          result.output,
          isNot(
            contains(
              "import 'package:zuraffa_flutter/zuraffa_flutter.dart';\nlibrary app;",
            ),
          ),
        );
        expect(result.output, contains('ZfaScope.of<ClockService>(context)'));
      });

      test('diagnoses a const hiveCe constructor as ZFA013 (#2163)', () {
        const source = '''
final d = const ZfaPersistenceDescriptor.hiveCe(directory: 'db');
''';
        final result = migrate(source);

        expect(result.output, source);
        expect(codes(result), contains('ZFA013'));
      });

      test(
        'a const hiveCe inside a const list is still diagnosed once (#2163)',
        () {
          const source = '''
const xs = [ZfaPersistenceDescriptor.hiveCe(directory: 'db')];
''';
          final result = migrate(source);

          expect(result.output, source);
          expect(codes(result), ['ZFA013']);
        },
      );

      test(
        'a const CancelToken constructor emits no duplicate edit (#2163)',
        () {
          const source = '''
import 'package:zuraffa/zuraffa.dart';
void main() {
  final x = const CancelToken();
  print(x);
}
''';
          final result = migrate(source);

          expect(result.output, contains('const CancellationToken()'));
          expect(result.output, isNot(contains('CancelToken')));
          _expectNoDuplicateSpans(result);
        },
      );

      test('a non-const CancelToken constructor still rewrites without a duplicate (#2163)', () {
        const source = '''
import 'package:zuraffa/zuraffa.dart';
void main() {
  final token = CancelToken();
  print(token);
}
''';
        final result = migrate(source);

        expect(result.output, contains('CancellationToken()'));
        expect(result.output, isNot(contains('CancelToken')));
        _expectNoDuplicateSpans(result);
      });

      test('a bare CancelToken type annotation still rewrites (#2163)', () {
        const source = '''
import 'package:zuraffa/zuraffa.dart';
CancelToken? x;
''';
        final result = migrate(source);

        expect(result.output, contains('CancellationToken? x;'));
        expect(result.output, isNot(contains('CancelToken')));
      });
    });
  });
}

/// Fails when two edits share the same source span — the duplicate-edit
/// defect (issue 2163).
void _expectNoDuplicateSpans(LegacyToCurrentFileResult result) {
  final spans = <String>{};
  for (final edit in result.edits) {
    final key = '${edit.offset}:${edit.length}';
    expect(spans.add(key), isTrue, reason: 'duplicate edit on span $key');
  }
}
