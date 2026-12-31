// Config model and loader for `zfa graphql generate --config`.
//
// A config names the SDL files (first wins on type conflicts, roots take the
// field union), the custom-scalar map, the executable documents, whether
// datasources are emitted, the output directory and optional barrel
// descriptions. Everything here resolves paths against a base directory,
// expands globs, and turns the config plus the filesystem into a merged schema
// and validated documents, or throws [GraphqlConfigException] with the file (and
// line) the CLI reports and exits 1 on.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../codegen/graphql_operation_emitter.dart';
import '../document/graphql_document.dart';
import '../mapping/type_mapper.dart';
import '../sdl/sdl_parser.dart';
import '../types/graphql_type.dart';

/// Thrown when a generate config is malformed, names a file that does not
/// exist, or a schema/document does not parse. The message carries the
/// offending file (and line) so the CLI can print it and exit 1.
class GraphqlConfigException implements Exception {
  GraphqlConfigException(this.message);

  final String message;

  @override
  String toString() => 'GraphqlConfigException: $message';
}

/// A parsed `zfa graphql generate --config` document with every path resolved
/// to an absolute file (globs expanded, results sorted) or the output directory
/// resolved against the base directory.
final class GraphqlGenerateConfig {
  const GraphqlGenerateConfig({
    required this.schemaFiles,
    required this.documentFiles,
    required this.customScalars,
    required this.emitDataSources,
    required this.out,
    this.barrelDescriptions = const {},
  });

  /// The SDL files, merged in order (the first definition wins on a conflict).
  final List<String> schemaFiles;

  /// The executable documents, each parsed on its own (its own fragment scope).
  final List<String> documentFiles;

  /// GraphQL scalar name → Dart type, mapped through the type mapper.
  final Map<String, String> customScalars;

  /// Whether each operation also gets its datasource file.
  final bool emitDataSources;

  /// The output directory the generated tree is written to (absolute).
  final String out;

  /// Optional per-barrel descriptions (`entity`, `operation`, `dataSource`);
  /// empty entries fall back to the GENERATED provenance header.
  final Map<String, String> barrelDescriptions;

  static GraphqlGenerateConfig parse(
    String yamlSource, {
    required String basePath,
  }) {
    final dynamic root;
    try {
      root = loadYaml(yamlSource);
    } on YamlException catch (error) {
      throw GraphqlConfigException(
        'the config is not valid YAML: ${error.message}',
      );
    }
    if (root is! YamlMap) {
      throw GraphqlConfigException(
        'the config must be a YAML mapping at the top level',
      );
    }

    final schemaRaw = root['schema'];
    if (schemaRaw == null) {
      throw GraphqlConfigException(
        'the config is missing the required "schema" key',
      );
    }
    final schemaEntries = _stringList(schemaRaw, 'schema');
    if (schemaEntries.isEmpty) {
      throw GraphqlConfigException('"schema" must list at least one SDL path');
    }

    final outRaw = root['out'];
    if (outRaw == null) {
      throw GraphqlConfigException(
        'the config is missing the required "out" key',
      );
    }
    if (outRaw is! String) {
      throw GraphqlConfigException('"out" must be a path string');
    }

    final documentsRaw = root['documents'];
    final documentEntries = documentsRaw == null
        ? const <String>[]
        : _stringList(documentsRaw, 'documents');

    final customScalars = <String, String>{};
    final customRaw = root['customScalars'];
    if (customRaw != null) {
      if (customRaw is! YamlMap) {
        throw GraphqlConfigException(
          '"customScalars" must be a mapping of GraphQL scalar to Dart type',
        );
      }
      for (final entry in customRaw.entries) {
        final scalar = entry.key;
        final dartType = entry.value;
        if (scalar is! String || dartType is! String) {
          throw GraphqlConfigException(
            '"customScalars" values must be strings (GraphQL scalar to Dart type)',
          );
        }
        customScalars[scalar] = dartType;
      }
    }

    var emitDataSources = false;
    final emitRaw = root['emitDataSources'];
    if (emitRaw != null) {
      if (emitRaw is! bool) {
        throw GraphqlConfigException('"emitDataSources" must be a boolean');
      }
      emitDataSources = emitRaw;
    }

    final barrelDescriptions = <String, String>{};
    final descriptionsRaw = root['barrelDescriptions'];
    if (descriptionsRaw != null) {
      if (descriptionsRaw is! YamlMap) {
        throw GraphqlConfigException(
          '"barrelDescriptions" must be a mapping with entity/operation/dataSource keys',
        );
      }
      for (final entry in descriptionsRaw.entries) {
        final key = entry.key;
        final description = entry.value;
        if (key is! String || description is! String) {
          throw GraphqlConfigException(
            '"barrelDescriptions" values must be strings',
          );
        }
        if (!const {'entity', 'operation', 'dataSource'}.contains(key)) {
          throw GraphqlConfigException(
            'unknown barrelDescriptions key "$key" '
            '(expected entity, operation and/or dataSource)',
          );
        }
        barrelDescriptions[key] = description;
      }
    }

    final schemaFiles = <String>[
      for (final entry in schemaEntries) ..._expandEntry(entry, basePath),
    ];
    final documentFiles = <String>[
      for (final entry in documentEntries) ..._expandEntry(entry, basePath),
    ];
    for (final file in [...schemaFiles, ...documentFiles]) {
      if (!File(file).existsSync()) {
        throw GraphqlConfigException('the file does not exist: $file');
      }
    }

    return GraphqlGenerateConfig(
      schemaFiles: schemaFiles,
      documentFiles: documentFiles,
      customScalars: customScalars,
      emitDataSources: emitDataSources,
      out: _resolvePath(outRaw, basePath),
      barrelDescriptions: barrelDescriptions,
    );
  }

  /// One entry of `schema`/`documents`: a plain path or a glob, resolved
  /// against [basePath] and expanded (sorted) when it carries glob magic.
  static List<String> _expandEntry(String entry, String basePath) {
    final path = p.isAbsolute(entry) ? entry : p.join(basePath, entry);
    if (!RegExp(r'[*?]').hasMatch(path)) return [path];
    return _expandGlob(path);
  }

  static String _resolvePath(String path, String basePath) =>
      p.isAbsolute(path) ? path : p.join(basePath, path);

  static List<String> _stringList(dynamic value, String key) {
    final List<dynamic> entries;
    if (value is String) {
      entries = [value];
    } else if (value is List) {
      entries = value;
    } else {
      throw GraphqlConfigException('"$key" must be a list of paths');
    }
    return [
      for (final item in entries)
        if (item is String)
          item
        else if (item is Map && item['path'] is String)
          // The issue #2118 example writes entries as {path: <file>} mappings;
          // a bare string or glob is accepted too.
          item['path'] as String
        else
          throw GraphqlConfigException(
            '"$key" entries must be strings or {path: <file>} mappings',
          ),
    ];
  }

  static List<String> _expandGlob(String pattern) {
    final firstGlob = RegExp(r'[*?]').firstMatch(pattern)!;
    var base = pattern.substring(0, firstGlob.start);
    if (base.endsWith(p.separator)) {
      base = base.substring(0, base.length - p.separator.length);
    }
    if (base.isEmpty) base = Directory.current.path;
    final baseDir = Directory(base);
    if (!baseDir.existsSync()) return const <String>[];
    var rest = pattern.substring(base.length);
    if (rest.startsWith(p.separator)) rest = rest.substring(1);
    final regex = _globToRegExp(rest);
    final found = <String>[];
    void walk(Directory directory) {
      for (final entity in directory.listSync()) {
        if (entity is File) {
          final relative = p
              .relative(entity.path, from: base)
              .replaceAll(r'\', '/');
          if (regex.hasMatch(relative)) found.add(entity.path);
        } else if (entity is Directory) {
          walk(entity);
        }
      }
    }

    walk(baseDir);
    return found..sort();
  }

  /// Glob → anchored regex: `**/` is an optional directory prefix, `**` any
  /// run, `*` one path segment, `?` one character, everything else literal.
  static RegExp _globToRegExp(String glob) {
    final buffer = StringBuffer('^');
    var index = 0;
    while (index < glob.length) {
      if (glob.startsWith('**/', index)) {
        buffer.write('(?:.*/)?');
        index += 3;
      } else if (glob.startsWith('**', index)) {
        buffer.write('.*');
        index += 2;
      } else {
        final char = glob[index];
        switch (char) {
          case '*':
            buffer.write('[^/]*');
            index++;
          case '?':
            buffer.write('[^/]');
            index++;
          case '/':
            buffer.write('/');
            index++;
          default:
            buffer.write(RegExp.escape(char));
            index++;
        }
      }
    }
    buffer.write(r'$');
    return RegExp(buffer.toString());
  }
}

/// One parsed document with the file it came from, so errors name the file.
final class SourcedGraphqlDocument {
  const SourcedGraphqlDocument(this.path, this.document);

  final String path;

  final GraphqlDocument document;
}

/// Merges the config's SDL files: the first definition wins on a type conflict
/// and the root types union their fields, exactly as vendure's
/// `_mergedSchema` does (shop-first `putIfAbsent`, root field union).
GraphQLSchema buildGraphqlSchema(GraphqlGenerateConfig config) {
  final types = <String, GraphQLType>{};
  GraphQLObjectType? queryRoot;
  GraphQLObjectType? mutationRoot;
  GraphQLObjectType? subscriptionRoot;
  var queryTypeName = '';
  var mutationTypeName = '';
  var subscriptionTypeName = '';
  for (final file in config.schemaFiles) {
    final schema = _parseSchemaFile(file);
    for (final entry in schema.types.entries) {
      types.putIfAbsent(entry.key, () => entry.value);
    }
    final query = schema.getQueryType();
    if (query != null) {
      queryTypeName = queryTypeName.isEmpty ? query.name : queryTypeName;
      queryRoot = queryRoot == null ? query : _mergeRoot(queryRoot, query);
    }
    final mutation = schema.getMutationType();
    if (mutation != null) {
      mutationTypeName = mutationTypeName.isEmpty
          ? mutation.name
          : mutationTypeName;
      mutationRoot = mutationRoot == null
          ? mutation
          : _mergeRoot(mutationRoot, mutation);
    }
    final subscription = schema.getSubscriptionType();
    if (subscription != null) {
      subscriptionTypeName = subscriptionTypeName.isEmpty
          ? subscription.name
          : subscriptionTypeName;
      subscriptionRoot = subscriptionRoot == null
          ? subscription
          : _mergeRoot(subscriptionRoot, subscription);
    }
  }
  if (queryRoot != null) types[queryRoot.name] = queryRoot;
  if (mutationRoot != null) types[mutationRoot.name] = mutationRoot;
  if (subscriptionRoot != null) types[subscriptionRoot.name] = subscriptionRoot;
  return GraphQLSchema(
    types: types,
    queryTypeName: queryTypeName.isEmpty ? null : queryTypeName,
    mutationTypeName: mutationTypeName.isEmpty ? null : mutationTypeName,
    subscriptionTypeName: subscriptionTypeName.isEmpty
        ? null
        : subscriptionTypeName,
  );
}

/// [base]'s fields followed by every field [added] declares that [base] lacks.
GraphQLObjectType? _mergeRoot(
  GraphQLObjectType? base,
  GraphQLObjectType? added,
) {
  if (base == null) return added;
  if (added == null) return base;
  final declared = {for (final field in base.fields) field.name};
  return GraphQLObjectType(
    name: base.name,
    interfaces: base.interfaces,
    fields: [
      ...base.fields,
      for (final field in added.fields)
        if (!declared.contains(field.name)) field,
    ],
  );
}

GraphQLSchema _parseSchemaFile(String file) {
  try {
    return SdlParser.parse(File(file).readAsStringSync());
  } on SchemaParseError catch (error) {
    throw GraphqlConfigException(_withLocation(file, error.message));
  }
}

/// Parses every document file on its own (each keeps its own fragment scope),
/// naming the file in a parse error.
List<SourcedGraphqlDocument> readGraphqlDocuments(
  GraphqlGenerateConfig config,
) {
  return [
    for (final file in config.documentFiles)
      SourcedGraphqlDocument(file, _parseDocumentFile(file)),
  ];
}

GraphqlDocument _parseDocumentFile(String file) {
  try {
    return GraphqlDocumentParser.parse(File(file).readAsStringSync());
  } on GraphqlDocumentError catch (error) {
    throw GraphqlConfigException(_withLocation(file, error.message));
  }
}

/// Rejects a document whose operation typed closure names a type or field the
/// merged schema does not declare — the generator cannot build a typed
/// descriptor otherwise — naming the document file so the CLI exits 1 with the
/// path. Inline fragments inside the embedded document string are not part of
/// the typed closure (the vendure tool embeds them as-is), so they are not
/// rejected here; the closure is what the generator compiles against.
void validateDocuments(
  GraphQLSchema schema,
  List<SourcedGraphqlDocument> documents,
  TypeMapper typeMapper,
) {
  final emitter = GraphqlOperationEmitter(
    schema: schema,
    typeMapper: typeMapper,
  );
  for (final sourced in documents) {
    for (final operation in sourced.document.operations) {
      final Set<String> referenced;
      try {
        referenced = emitter.referencedTypes(
          operation,
          fragments: sourced.document.fragments,
        );
      } on Object catch (error) {
        throw GraphqlConfigException(
          '${sourced.path}: '
          '${error is GraphqlConfigException ? error.message : error}',
        );
      }
      for (final name in referenced) {
        if (schema.getType(name) == null) {
          throw GraphqlConfigException(
            'unknown type "$name" in ${sourced.path}',
          );
        }
      }
      // referencedTypes does not surface a named fragment's type condition;
      // check the referenced ones so a fragment spread on an undefined type is
      // rejected. Inline fragment conditions are left to the embedded document
      // string (the vendure tool tolerates them; they are not in the closure).
      for (final fragmentType in _referencedFragmentOnTypes(
        operation,
        sourced.document.fragments,
      )) {
        if (schema.getType(fragmentType) == null) {
          throw GraphqlConfigException(
            'unknown type "$fragmentType" in ${sourced.path}',
          );
        }
      }
    }
  }
}

/// The type conditions of the named fragments reachable from [operation] via
/// fragment spreads (not inline fragments, not unreferenced fragments).
Set<String> _referencedFragmentOnTypes(
  GraphqlOperationNode operation,
  Map<String, GraphqlFragmentNode> fragments,
) {
  final types = <String>{};
  void walk(GraphqlSelectionSet set) {
    for (final node in set.selections) {
      switch (node) {
        case GraphqlFragmentSpreadNode(:final name):
          final fragment = fragments[name];
          if (fragment != null) types.add(fragment.onType);
        case GraphqlInlineFragmentNode(:final selection):
          walk(selection);
        case GraphqlFieldNode(:final selection):
          if (selection != null) walk(selection);
      }
    }
  }

  walk(operation.selection);
  return types;
}

/// Formats `<file>:<line>: <message>` from a parser message that carries a
/// trailing `(line N)`; a message without one keeps the plain `<file>: …` form.
String _withLocation(String file, String message) {
  final match = RegExp(r'\(line (\d+)\)').firstMatch(message);
  if (match == null) return '$file: $message';
  final cleaned = message
      .replaceFirst(RegExp(r'\s*\(\s*line \d+\s*\)'), '')
      .trim();
  return '$file:${match.group(1)}: $cleaned';
}
