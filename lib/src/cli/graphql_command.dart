// The `zfa graphql` command group. `generate` builds a typed slice from a
// config file — SDL schemas merged shop-first, the vocabulary and operation
// generator passes, and the `types/` + `operations/` trees with their barrels,
// all written with the GENERATED provenance header. Pure config-driven: no live
// introspection and no `src/` import on the consumer side.
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import '../graphql/codegen/graphql_slice_generator.dart';
import '../graphql/config/graphql_generate_config.dart';
import '../graphql/mapping/type_mapper.dart';
import 'cli_runner.dart' show CliCommand, CliRunContext;
import 'exit_protocol.dart';

const String _buildRunnerReminder =
    'regenerate the zorphy parts with: '
    'dart run build_runner build --delete-conflicting-outputs';

/// The `zfa graphql` command group with its `generate` subcommand.
CliCommand graphqlCommand() {
  return CliCommand(
    name: 'graphql',
    usage: 'graphql slice generation',
    help:
        'Generate typed GraphQL slices from config files. '
        '`generate` merges SDL schemas (first wins on type conflicts, roots '
        'union), runs the vocabulary and operation passes and writes '
        '`types/`, `operations/` and barrels. Config-driven: no live '
        'introspection and no `src/` import for the consumer.',
    execute: (results, context) async {
      context.stdout.writeln(
        'usage: zfa graphql generate --config <path> [--out <dir>]',
      );
      return ExitProtocol.success;
    },
    children: [
      CliCommand(
        name: 'generate',
        usage: 'generate a slice from a config file',
        help:
            'Reads a YAML config naming the SDL schemas, documents, custom '
            'scalars, emitDataSources and out, and writes the generated tree. '
            'Parse errors exit 1 with file:line; an unknown type exits 1 with '
            'the document path.',
        configure: (parser) {
          parser.addOption(
            'config',
            abbr: 'c',
            help: 'path to the generate config (YAML)',
          );
          parser.addOption(
            'out',
            help: 'output directory (overrides the config out)',
          );
        },
        execute: _generate,
      ),
    ],
  );
}

Future<int> _generate(ArgResults results, CliRunContext context) async {
  final configPath = results['config'] as String?;
  if (configPath == null) {
    _error(context, '`zfa graphql generate` requires --config <path>.');
    return ExitProtocol.usage;
  }
  final basePath = context.cwd ?? Directory.current.path;
  final configFile = p.isAbsolute(configPath)
      ? configPath
      : p.join(basePath, configPath);
  final String yaml;
  try {
    yaml = File(configFile).readAsStringSync();
  } on IOException {
    _error(context, 'could not read the config file: $configFile');
    return ExitProtocol.failure;
  }
  final GraphqlGenerateConfig config;
  try {
    config = GraphqlGenerateConfig.parse(yaml, basePath: basePath);
  } on GraphqlConfigException catch (error) {
    _error(context, error.message);
    return ExitProtocol.failure;
  }
  final outOption = results['out'] as String?;
  final out = _resolveOut(outOption ?? config.out, basePath);
  final typeMapper = TypeMapper(customScalars: config.customScalars);
  try {
    final schema = buildGraphqlSchema(config);
    final documents = readGraphqlDocuments(config);
    validateDocuments(schema, documents, typeMapper);
    final generator = GraphqlSliceGenerator(
      schema: schema,
      typeMapper: typeMapper,
    );
    final emitDataSources = config.emitDataSources;
    // Pass 1: the vocabulary — every schema type.
    final vocabulary = generator.generate(
      GraphqlSliceConfig(emitDataSources: emitDataSources),
    );
    // Pass 2: the operations — narrowed to what the documents reference.
    final operations = generator.generate(
      GraphqlSliceConfig(
        documents: documents.map((document) => document.document).toList(),
        emitDataSources: emitDataSources,
      ),
    );
    _writeSlice(out, config, vocabulary, operations);
    final typeCount = vocabulary
        .where((f) => f.path.startsWith('types/'))
        .length;
    final operationCount = operations
        .where((f) => f.path.startsWith('operations/'))
        .length;
    context.stdout.writeln(
      'generated $typeCount type files and $operationCount operation files '
      'into $out',
    );
    context.stdout.writeln(_buildRunnerReminder);
    return ExitProtocol.success;
  } on GraphqlConfigException catch (error) {
    _error(context, error.message);
    return ExitProtocol.failure;
  } on IOException catch (error) {
    _error(context, '$error');
    return ExitProtocol.failure;
  }
}

String _resolveOut(String out, String basePath) =>
    p.isAbsolute(out) ? out : p.join(basePath, out);

void _error(CliRunContext context, String message) {
  context.stderr.writeln(message);
  context.stderr.writeln(
    ExitProtocol.fixLine('see `zfa graphql generate --help`'),
  );
}

/// Writes the generated trees and barrels, mirroring `tool/generate_shop_api.dart`:
/// the vocabulary pass fills `types/`, the operations pass fills `operations/`,
/// and the barrels export the operations barrel first, then the types (and a
/// datasources barrel when datasources are emitted).
void _writeSlice(
  String outDir,
  GraphqlGenerateConfig config,
  List<GraphqlGeneratedFile> vocabulary,
  List<GraphqlGeneratedFile> operations,
) {
  final operationsDir = p.join(outDir, 'operations');
  final datasourcesDir = p.join(outDir, 'datasources');
  _cleanDartTree(p.join(outDir, 'types'));
  _cleanDartTree(operationsDir);
  _cleanDartTree(datasourcesDir);
  // Pass 1 owns types/ (and datasources/ when enabled), pass 2 owns operations/.
  // Both are written at their full paths under outDir, matching
  // tool/generate_shop_api.dart's layout (types/, operations/, datasources/).
  _writeFiles(outDir, vocabulary);
  _writeFiles(
    outDir,
    operations.where((f) => f.path.startsWith('operations/')),
  );
  final datasourceFiles = vocabulary
      .where((f) => f.path.startsWith('datasources/'))
      .toList();

  final descriptions = config.barrelDescriptions;
  final entityDescription =
      descriptions['entity'] ?? _defaultDescription('entity');
  final operationDescription =
      descriptions['operation'] ?? _defaultDescription('operation');
  final dataSourceDescription =
      descriptions['dataSource'] ?? _defaultDescription('dataSource');

  final rootExports = <String>[];
  final hasOperations = operations.any((f) => f.path.startsWith('operations/'));
  if (hasOperations) rootExports.add("export 'operations/exports.dart';");
  if (datasourceFiles.isNotEmpty) {
    rootExports.add("export 'datasources/exports.dart';");
  }
  for (final path in _sortedExports(vocabulary, 'types/')) {
    rootExports.add("export 'types/$path';");
  }
  _writeBarrel(p.join(outDir, 'exports.dart'), entityDescription, rootExports);
  if (hasOperations) {
    _writeBarrel(p.join(operationsDir, 'exports.dart'), operationDescription, [
      for (final path in _sortedExports(operations, 'operations/'))
        "export '$path';",
    ]);
  }
  if (datasourceFiles.isNotEmpty) {
    _writeBarrel(
      p.join(datasourcesDir, 'exports.dart'),
      dataSourceDescription,
      [
        for (final path in _sortedExports(vocabulary, 'datasources/'))
          "export '$path';",
      ],
    );
  }
}

String _defaultDescription(String kind) =>
    'GENERATED BY zfa graphql generate — DO NOT EDIT ($kind barrel)';

/// The `.dart` paths under [prefix] in the file list, sorted — the export list
/// of a barrel, exactly as the vendure tool writes it.
List<String> _sortedExports(List<GraphqlGeneratedFile> files, String prefix) =>
    files
        .where((file) => file.path.startsWith(prefix))
        .map((file) => file.path.substring(prefix.length))
        .where((path) => path.endsWith('.dart'))
        .toList()
      ..sort();

void _writeBarrel(String path, String description, List<String> exports) {
  final buffer = StringBuffer();
  for (final line in description.split('\n')) {
    buffer.writeln('/// $line');
  }
  buffer.writeln('library;');
  buffer.writeln(); // blank line after the library directive, as the tool writes it
  for (final export in exports) {
    buffer.writeln(export);
  }
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(buffer.toString());
}

void _writeFiles(String directory, Iterable<GraphqlGeneratedFile> files) {
  for (final file in files) {
    final target = File(p.join(directory, file.path));
    target.parent.createSync(recursive: true);
    target.writeAsStringSync(file.content);
  }
}

/// Removes generated Dart files under [directory] (recursively) so a re-run
/// does not leave stale output; non-Dart files are left alone.
void _cleanDartTree(String directory) {
  if (!Directory(directory).existsSync()) return;
  for (final entity in Directory(directory).listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) entity.deleteSync();
  }
}
