import 'dart:convert';
import 'dart:io';

import '../../core/errors/zfa_misuse_error.dart';
import '../schema/schema_parser.dart';
import '../sdl/sdl_printer.dart';
import '../types/graphql_type.dart';
import '../introspection/introspection_client.dart';

/// A cached schema artifact set: the introspection data, the parsed schema,
/// and the file locations they were loaded from.
class CachedSchema {
  const CachedSchema({
    required this.name,
    required this.data,
    required this.schema,
    required this.jsonFile,
    this.sdlFile,
  });

  /// Cache name (the `<name>` in `<cacheDir>/<name>/`).
  final String name;

  /// The introspection `data` object (contains `__schema`).
  final Map<String, Object?> data;

  /// The parsed schema model.
  final GraphQLSchema schema;

  /// File the JSON artifact was read from / written to.
  final File jsonFile;

  /// File the SDL artifact was read from / written to; `null` when only the
  /// JSON existed.
  final File? sdlFile;
}

/// Caches and loads GraphQL introspection schemas.
///
/// Every named schema is persisted under `<cacheDir>/<name>/` with BOTH
/// artifacts:
/// - `<name>.schema.json` — the raw introspection result envelope
/// - `<name>.schema.graphql` — the SDL rendering
/// plus flat compatibility copies `<cacheDir>/<name>.schema.json` /
/// `<cacheDir>/<name>.schema.graphql`.
///
/// Each successful pull/write rotates the previous JSON to
/// `<name>.schema.prev.json` so `zfa graphql diff <name>` can compare the
/// two most recent versions (pull → mutate → re-pull → diff).
class SchemaCache {
  SchemaCache({
    required this.cacheDir,
    this.requestTimeout = const Duration(seconds: 30),
  });

  /// Cache root, e.g. `.zfa/graphql`.
  final String cacheDir;

  /// Bound on one introspection HTTP request (headers + body) in the default
  /// transport; defaults to 30s so a wedged endpoint cannot hang a pull forever.
  final Duration requestTimeout;

  /// Monotonic counter making each temp name unique per process, so concurrent
  /// writes to the same artifact never collide on one fixed `.tmp` path.
  int _tmpSeq = 0;

  String _dirJsonFor(String name) => '$cacheDir/$name/$name.schema.json';
  String _dirSdlFor(String name) => '$cacheDir/$name/$name.schema.graphql';
  String _dirPrevJsonFor(String name) =>
      '$cacheDir/$name/$name.schema.prev.json';
  String _flatJsonFor(String name) => '$cacheDir/$name.schema.json';
  String _flatSdlFor(String name) => '$cacheDir/$name.schema.graphql';

  /// Rejects a schema name that could escape the cache directory: only a
  /// single path segment of `[A-Za-z0-9_-]` starting alphanumeric is safe.
  void _validateSchemaName(String name) {
    if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]*$').hasMatch(name)) {
      throw ZfaMisuseError(
        "Schema name '$name' is not a safe cache directory name.",
        fixHint:
            'Use one path segment of [A-Za-z0-9_-] starting with an '
            'alphanumeric character (no `/`, `..`, or leading punctuation).',
      );
    }
  }

  /// Fetches a schema via introspection and persists both artifacts.
  ///
  /// [endpoint] is required unless a [transport] is injected (tests and
  /// fixture-driven flows). Nothing is written until the fetch AND the
  /// schema parse both succeed — no partial artifacts on failure.
  Future<CachedSchema> pull(
    String name, {
    Uri? endpoint,
    Map<String, String>? headers,
    IntrospectionTransport? transport,
  }) async {
    _validateSchemaName(name);
    if (endpoint == null && transport == null) {
      throw SchemaCacheError(
        "Cannot pull schema '$name': provide --endpoint (or a transport).",
      );
    }
    final client = IntrospectionClient(
      transport:
          transport ??
          (endpoint, headers, query) => _httpTransport(
            endpoint,
            headers,
            query,
            requestTimeout: requestTimeout,
          ),
    );
    final data = await client.fetch(
      endpoint ?? Uri.parse('fixture://$name'),
      headers: headers,
    );
    return _persist(name, data);
  }

  /// Persists an already-fetched introspection result (envelope with
  /// `data.__schema`, or the bare data object) without any network access.
  Future<CachedSchema> write(String name, Map<String, Object?> json) async {
    _validateSchemaName(name);
    return _persist(name, json);
  }

  /// Reads the current cached schema for [name].
  ///
  /// Throws [SchemaCacheError] naming the expected file when the schema is
  /// not cached or the artifact is corrupt — never returns null on failure.
  Future<CachedSchema> read(String name) async {
    _validateSchemaName(name);
    final jsonFile = File(_dirJsonFor(name));
    if (!await jsonFile.exists()) {
      final flat = File(_flatJsonFor(name));
      if (await flat.exists()) return _loadFrom(flat, name);
      throw SchemaCacheError(
        "No cached schema named '$name' "
        '(expected ${jsonFile.path} or ${flat.path}). '
        'Run `zfa graphql pull` first.',
      );
    }
    return _loadFrom(jsonFile, name);
  }

  /// Reads the previous version of [name]'s schema, or `null` when only one
  /// version has ever been pulled.
  Future<CachedSchema?> readPrevious(String name) async {
    _validateSchemaName(name);
    final prevFile = File(_dirPrevJsonFor(name));
    if (!await prevFile.exists()) return null;
    return _loadFrom(prevFile, name);
  }

  /// Whether a current schema artifact exists for [name].
  Future<bool> hasSchema(String name) async {
    _validateSchemaName(name);
    if (await File(_dirJsonFor(name)).exists()) return true;
    return File(_flatJsonFor(name)).exists();
  }

  /// Lists all cached schema names (per-name dirs and flat files,
  /// de-duplicated, sorted).
  List<String> listSchemas() {
    final names = <String>{};
    final root = Directory(cacheDir);
    if (root.existsSync()) {
      for (final entity in root.listSync()) {
        final base = entity.uri.pathSegments.where((s) => s.isNotEmpty).last;
        if (entity is Directory) {
          names.add(base);
        } else if (base.endsWith('.schema.json')) {
          names.add(base.substring(0, base.length - '.schema.json'.length));
        }
      }
    }
    return names.toList()..sort();
  }

  Future<CachedSchema> _loadFrom(File file, String name) async {
    final Map<String, Object?> envelope;
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, Object?>) {
        throw FormatException('root is not a JSON object');
      }
      envelope = decoded;
    } on FormatException catch (e) {
      throw SchemaCacheError(
        'Cached schema at ${file.path} is corrupted (invalid JSON): $e',
      );
    }

    final data = _extractData(envelope);
    final schema = SchemaParser.parse(data);
    final sdlCandidate = File(
      file.path.replaceAll('.schema.json', '.schema.graphql'),
    );
    return CachedSchema(
      name: name,
      data: data,
      schema: schema,
      jsonFile: file,
      sdlFile: await sdlCandidate.exists() ? sdlCandidate : null,
    );
  }

  /// Fetch → validate → write pipeline shared by [pull] and [write].
  ///
  /// [json] may be the full response envelope (`{'data': {...}}`) or the
  /// bare data map; the artifact is always written in envelope form.
  Future<CachedSchema> _persist(String name, Map<String, Object?> json) async {
    final envelope = _normalizeEnvelope(json);
    final Map<String, Object?> data;
    final GraphQLSchema schema;
    try {
      data = _extractData(envelope);
      schema = SchemaParser.parse(data);
    } on SchemaCacheError {
      rethrow;
    } on SchemaParseError catch (e) {
      throw SchemaCacheError(
        "Pulled schema for '$name' is malformed and was NOT written: $e",
      );
    }

    // Rotate the previous version BEFORE overwriting.
    final dirJson = File(_dirJsonFor(name));
    if (await dirJson.exists()) {
      await _atomicWrite(
        File(_dirPrevJsonFor(name)),
        await dirJson.readAsString(),
      );
    }

    final sdl = SdlPrinter(schema).printSchema();
    final prettyJson = const JsonEncoder.withIndent('  ').convert(envelope);

    await _atomicWrite(dirJson, prettyJson);
    await _atomicWrite(File(_dirSdlFor(name)), sdl);
    await _atomicWrite(File(_flatJsonFor(name)), prettyJson);
    await _atomicWrite(File(_flatSdlFor(name)), sdl);

    return CachedSchema(
      name: name,
      data: data,
      schema: schema,
      jsonFile: dirJson,
      sdlFile: File(_dirSdlFor(name)),
    );
  }

  /// Normalizes a raw argument to the full envelope form `{'data': {...}}`
  /// (accepts either the envelope or the bare data map).
  Map<String, Object?> _normalizeEnvelope(Map<String, Object?> json) {
    if (json.containsKey('__schema')) return {'data': json};
    return json;
  }

  /// Accepts either `{'data': {...}}` or the bare data map; returns the
  /// data map with `__schema`.
  Map<String, Object?> _extractData(Map<String, Object?> envelope) {
    final data = envelope['data'];
    if (data is Map<String, Object?> && data.containsKey('__schema')) {
      return data;
    }
    if (envelope.containsKey('__schema')) return envelope;
    throw SchemaCacheError(
      'Introspection JSON has no data.__schema object — refusing to cache '
      'a malformed schema.',
    );
  }

  Future<void> _atomicWrite(File file, String content) async {
    await file.parent.create(recursive: true);
    final tmp = File('${file.path}.$pid.${_tmpSeq++}.tmp');
    await tmp.writeAsString(content);
    await tmp.rename(file.path);
  }

  /// The default live transport: POSTs the introspection query to [endpoint]
  /// with [headers] via `dart:io`'s [HttpClient]. Used when [pull] is given
  /// an [endpoint] but no injected [transport] (the documented production
  /// path). The client never throws on a non-2xx — it returns the status and
  /// body for [IntrospectionClient] to classify into an actionable error.
  /// [requestTimeout] bounds the header exchange and the body read separately,
  /// so a wedged endpoint fails instead of hanging.
  static Future<IntrospectionResponse> _httpTransport(
    Uri endpoint,
    Map<String, String> headers,
    String query, {
    Duration requestTimeout = const Duration(seconds: 30),
  }) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(endpoint);
      headers.forEach(request.headers.set);
      request.add(utf8.encode(jsonEncode({'query': query})));
      final response = await request.close().timeout(requestTimeout);
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(requestTimeout);
      return IntrospectionResponse(response.statusCode, body);
    } finally {
      client.close(force: true);
    }
  }
}

/// Raised when a schema cannot be cached or loaded.
class SchemaCacheError implements Exception {
  SchemaCacheError(this.message);

  /// What went wrong.
  final String message;

  @override
  String toString() => 'SchemaCacheError: $message';
}
