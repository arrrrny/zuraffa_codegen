import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/graphql_command.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';

import '../support/file_matchers.dart';

/// A staleness probe that never warns (mirrors the other CLI tests).
class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}

BinaryStaleness quietStaleness() => _QuietStaleness();

Directory _temp() =>
    Directory.systemTemp.createTempSync('zfa_graphql_cli_test_');

String _fixture(String relative) =>
    '${Directory.current.path}/test/graphql/cli/fixtures/minimal/$relative';

void _writeConfig(Directory temp, String name, String yaml) =>
    File('${temp.path}/$name').writeAsStringSync(yaml);

void _write(Directory temp, String relative, String content) {
  final file = File('${temp.path}/$relative');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

void main() {
  late Directory temp;
  late StringBuffer out;
  late StringBuffer err;
  late CliRunner runner;

  setUp(() {
    temp = _temp();
    out = StringBuffer();
    err = StringBuffer();
    runner = CliRunner(staleness: quietStaleness())..add(graphqlCommand());
  });

  tearDown(() => temp.deleteSync(recursive: true));

  Future<int> generate(
    String yaml, {
    List<String> extraArgs = const [],
    String configName = 'config.yaml',
  }) async {
    _writeConfig(temp, configName, yaml);
    out.clear();
    err.clear();
    return runner.run(
      [
        'graphql',
        'generate',
        '--config',
        '${temp.path}/$configName',
        ...extraArgs,
      ],
      out: out,
      err: err,
    );
  }

  test('generates types, operations and barrels and prints the build_runner '
      'reminder', () async {
    final code = await generate('''
schema: ${_fixture('schema.graphql')}
documents:
  - ${_fixture('documents')}/*.graphql
out: ${temp.path}/generated
''');
    expect(code, ExitProtocol.success);
    expect(File('${temp.path}/generated/exports.dart'), isFile);
    expect(File('${temp.path}/generated/operations/exports.dart'), isFile);
    expect(File('${temp.path}/generated/types/product.dart'), isFile);
    expect(
      File('${temp.path}/generated/operations/product_operation.dart'),
      isFile,
    );
    expect(out.toString(), contains('build_runner'));
  });

  test('applies the custom scalar mapping (Money -> double)', () async {
    final code = await generate('''
schema: ${_fixture('schema.graphql')}
documents:
  - ${_fixture('documents')}/*.graphql
customScalars:
  Money: double
out: ${temp.path}/generated
''');
    expect(code, ExitProtocol.success);
    final product = File('${temp.path}/generated/types/product.dart')
        .readAsStringSync();
    expect(product, contains('double'));
    expect(product, isNot(contains('ZfaMoney')));
  });

  test('exits 1 with file:line on an SDL parse error', () async {
    final code = await generate('''
schema: ${_fixture('bad-syntax/schema.graphql')}
out: ${temp.path}/generated
''');
    expect(code, ExitProtocol.failure);
    expect(err.toString(), contains('bad-syntax/schema.graphql'));
    expect(err.toString(), contains(RegExp(r':\d+:')));
  });

  test('exits 1 with the document path on an unknown type', () async {
    final code = await generate('''
schema: ${_fixture('schema.graphql')}
documents: ${_fixture('bad-document/document.graphql')}
out: ${temp.path}/generated
''');
    expect(code, ExitProtocol.failure);
    expect(err.toString(), contains('bad-document/document.graphql'));
  });

  test('--out overrides the config out', () async {
    final code = await generate(
      '''
schema: ${_fixture('schema.graphql')}
documents:
  - ${_fixture('documents')}/*.graphql
out: ${temp.path}/from-config
''',
      extraArgs: ['--out', '${temp.path}/from-cli'],
    );
    expect(code, ExitProtocol.success);
    expect(File('${temp.path}/from-cli/exports.dart'), isFile);
    expect(File('${temp.path}/from-config/exports.dart'), isNot(isFile));
  });

  test('resolves relative paths against -C', () async {
    _write(temp, 'schema.graphql', _fixtureContent('schema.graphql'));
    _write(
      temp,
      'documents/hello.graphql',
      _fixtureContent('documents/hello.graphql'),
    );
    _write(
      temp,
      'documents/product.graphql',
      _fixtureContent('documents/product.graphql'),
    );
    _writeConfig(temp, 'config.yaml', '''
schema: schema.graphql
documents:
  - documents/*.graphql
out: generated
''');
    out.clear();
    err.clear();
    final code = await runner.run(
      ['graphql', 'generate', '--config', 'config.yaml', '-C', temp.path],
      out: out,
      err: err,
    );
    expect(code, ExitProtocol.success);
    expect(File('${temp.path}/generated/exports.dart'), isFile);
  });
}

String _fixtureContent(String relative) => File(
  '${Directory.current.path}/test/graphql/cli/fixtures/minimal/$relative',
).readAsStringSync();
