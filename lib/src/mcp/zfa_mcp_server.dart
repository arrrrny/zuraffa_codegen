/// The one MCP server: a JSON-RPC 2.0 surface over stdio (and Streamable
/// HTTP/SSE through [handleHttp]) that exposes the generator's full symbol set
/// for agent discovery (issue #60), its durable-runtime tools (#79), the live
/// X-Ray bridge (#63), and the capability groups that used to live in a second
/// server class (#46, #736). `zfa mcp` is the entrypoint.
///
/// The server speaks the Model Context Protocol over stdio: one JSON-RPC 2.0
/// message per line. It advertises a single tool, `zuraffa_catalog`, whose
/// result is the same deterministic [ZfaCatalog] JSON `zfa catalog --json`
/// prints — so an MCP client and a CLI operator see byte-identical output.
///
/// The server is a pure function of the messages it is handed ([handle]), so a
/// test drives it without a process or a pipe; [serve] is the thin stdio loop.
///
/// ## X-Ray tools (ZCG-012, #63)
///
/// A server built with an [XrayVmBridge] also advertises the two X-Ray tools,
/// which query a RUNNING app over its Dart VM service instead of the generator's
/// static symbol set:
///
///   * `xray_query_store` — the live `ZfaStore` records of one entity type;
///   * `xray_dispatch_intent` — a `@ZorphyIntent` dispatched in the app.
///
/// The bridge is optional because a generator-only server has no app to ask:
/// without one, both tools answer an `isError` result naming the missing
/// `--vm-service` rather than pretending the app is empty.
///
/// ## Durable-runtime tools (#79)
///
/// The same server also advertises the three durable-runtime tools, which wrap
/// the generator's own emitters and proof chain so an agent generates and
/// verifies without shelling out:
///
///   * `zfa_generate_usecase` — a standard `ZfaUseCase` or durable
///     `ZfaDurableUseCase` plus its `register<Task>DurableTask` helper;
///   * `zfa_generate_bootstrap` — an `AppBootstrap` wiring storage, the task
///     registry and the registered durable tasks;
///   * `zfa_proof_check` — the `zfa proof check` chain as a structured report.
///
/// Every tool answers a violation as an `isError` result carrying the findings
/// under `structuredContent`, never a thrown error, so the agent reads the
/// `--> fix:` hint instead of losing the connection.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/arch_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/code_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/test_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/xray_capability.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

/// The MCP protocol version this server speaks.
const String kZfaMcpProtocolVersion = '2024-11-05';

/// The protocol versions this server can negotiate (issue #60).
///
/// `initialize` echoes the client's requested version when it is one of these;
/// otherwise it answers with [kZfaMcpProtocolVersion], its own latest.
const Set<String> kZfaMcpSupportedProtocolVersions = {kZfaMcpProtocolVersion};

/// JSON-RPC error codes this server can return.
class _JsonRpcError {
  static const int invalidRequest = -32600;
  static const int methodNotFound = -32601;
  static const int invalidParams = -32602;
  static const int internalError = -32603;
}

/// The stdio JSON-RPC server exposing the `zuraffa_catalog`, X-Ray and
/// durable-runtime tools.
class ZfaMcpServer {
  /// A server over the default plugin [registry].
  ///
  /// [xray] is the bridge to a RUNNING app; without one the two X-Ray tools
  /// answer an `isError` result instead of advertising a capability the server
  /// cannot reach.
  ///
  /// [workingDirectory] is the directory the durable tools resolve a relative
  /// `outputPath` / `projectPath` against; it defaults to the process cwd.
  ZfaMcpServer({
    PluginRegistry? registry,
    XrayVmBridge? xray,
    Directory? workingDirectory,
    List<McpCapability>? capabilities,
  }) : _registry = registry ?? zfaDefaultRegistry(),
       _xray = xray,
       _workingDirectory = workingDirectory ?? Directory.current,
       _capabilities =
           capabilities ??
           [
             ArchCapability(registry: registry),
             CodeCapability(),
             TestCapability(),
             XrayCapability(bridge: xray),
           ] {
    for (final capability in _capabilities) {
      for (final tool in capability.tools) {
        final name = tool['name'];
        if (name is String) _byTool[name] = capability;
      }
    }
  }

  final PluginRegistry _registry;
  final XrayVmBridge? _xray;

  /// The directory a relative `outputPath` / `projectPath` resolves against.
  final Directory _workingDirectory;

  /// The cohesive tool groups merged into this one server.
  final List<McpCapability> _capabilities;
  final Map<String, McpCapability> _byTool = <String, McpCapability>{};

  /// Releases the X-Ray transport this server owns, if any. [serve] calls it
  /// when the session ends so the VM service socket does not outlive it.
  Future<void> close() async {
    await _xray?.close();
  }

  /// Handles one decoded JSON-RPC [message], returning the response object, or
  /// `null` when the message is a notification and MUST NOT be answered.
  ///
  /// A JSON-RPC notification is any request without an `id`; the spec forbids
  /// replying to it, so `notifications/initialized` and friends yield `null`
  /// rather than a bogus error. Never throws for a malformed method or tool
  /// call: those become a JSON-RPC error or an `isError` tool result. A
  /// non-object message is an invalid request.
  ///
  /// Two checks come before the dispatch (issue #161): a message whose
  /// `jsonrpc` member is not exactly `"2.0"` is `-32600 Invalid Request` — we
  /// emit the member on every reply and must not accept a peer that omits it —
  /// and a handler that throws past its own guards is answered instead of
  /// escaping [serve] and killing the connection. A `ZfaMisuseError` there is
  /// the caller's to fix, so a `tools/call` gets the `isError` tool result
  /// carrying its hint and anything else a hint-less `-32603`; any other throw
  /// is a real defect and answers `-32603 Internal Error` with the detail on
  /// stderr only. The error carries the request's `id`, so the caller is
  /// answered rather than left waiting on a request that never resolves.
  ///
  /// The X-Ray tools await a live VM, so the handler is asynchronous end to end
  /// — one shape for every tool rather than a sync path players could diverge
  /// from.
  Future<Map<String, Object?>?> handle(Map<String, Object?> message) async {
    final id = message['id'];
    // No JSON-RPC 2.0 message may omit the version, and an id-less message
    // that omits it is not a notification either (a notification is a
    // well-formed 2.0 request without an `id`), so it is still answered — with
    // a null id, the same shape a parse error takes.
    if (message['jsonrpc'] != '2.0') {
      return _error(
        id,
        _JsonRpcError.invalidRequest,
        'invalid request: jsonrpc must be "2.0"',
      );
    }
    // A notification carries no `id` and MUST NOT be answered (JSON-RPC 2.0).
    if (!message.containsKey('id')) return null;
    final method = message['method'];
    if (method is! String) {
      return _error(id, _JsonRpcError.invalidParams, 'missing method');
    }
    try {
      return await _dispatch(id, method, message);
    } on ZfaMisuseError catch (error) {
      // A misuse error is the caller's to fix, so it takes the shape every
      // other call path uses (see `_callXrayStore`/`_callXrayIntent`): a tool
      // result carrying the `--> fix:` hint, never a wire-level error that
      // drops it. It is reachable — `_callProofCheck` has no catch of its own,
      // and `vm_service_xray_connection.dart` rethrows RPC failures as a
      // `ZfaMisuseError` so they never escape as anything else.
      if (method == 'tools/call') {
        return _result(id, _toolError(error.toString()));
      }
      return _error(id, _JsonRpcError.internalError, 'internal error');
    } on Object catch (error) {
      // A throw here is a defect in a tool handler, never the client's fault:
      // answer it as an internal error and keep serving, so one bad call ends
      // one request instead of the session. The detail goes to stderr — every
      // other message this file puts on the wire is curated, and a
      // `FileSystemException` would carry an absolute host path.
      stderr.writeln('zfa_mcp: internal error on $method: $error');
      return _error(id, _JsonRpcError.internalError, 'internal error');
    }
  }

  /// Handles one raw JSON line, decoding it first.
  ///
  /// A line that is not valid JSON gets a parse error with a null id; a line
  /// that is valid JSON but not an object gets `-32600 Invalid Request`, and a
  /// top-level array is refused with the batch-specific `-32600`. This is the
  /// one entry point both transports share ([serve] and [handleHttp]), so
  /// stdio and HTTP cannot drift on malformed input.
  Future<Map<String, Object?>?> handleRaw(String line) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(line);
    } on FormatException catch (error) {
      return _error(null, -32700, 'parse error: $error');
    }
    if (decoded is List) {
      // A top-level array is a JSON-RPC 2.0 batch. This server speaks
      // 2024-11-05, where batching is still legal, and refuses it anyway:
      // MCP removed batching in 2025-06-18 (spec changelog, "Remove support
      // for JSON-RPC batching", PR #416) and no client this server serves
      // sends one. Answering -32600 keeps the decision stated instead of
      // half-implementing a feature the protocol dropped — do not "fix" this
      // into a batch executor.
      return _error(
        null,
        _JsonRpcError.invalidRequest,
        'invalid request: this server does not accept a JSON-RPC batch '
        '(a top-level array) — MCP removed batch support in its '
        '2025-06-18 revision',
      );
    }
    if (decoded is! Map<String, Object?>) {
      return _error(
        null,
        _JsonRpcError.invalidRequest,
        'invalid request: expected a JSON object',
      );
    }
    return handle(decoded);
  }

  /// Every tool this server advertises: its own durable/catalog/X-Ray set
  /// first, then each capability's tools that it does not already own (the
  /// X-Ray store/intent pair exists in both, and the server's own handler is
  /// the one that answers it).
  List<Map<String, Object?>> _allTools() {
    final own = <Map<String, Object?>>[
      _catalogToolDescriptor(),
      _makeToolDescriptor(),
      _xrayStoreToolDescriptor(),
      _xrayIntentToolDescriptor(),
      _generateUseCaseToolDescriptor(),
      _generateBootstrapToolDescriptor(),
      _proofCheckToolDescriptor(),
    ];
    final names = <Object?>{for (final tool in own) tool['name']};
    return [
      ...own,
      for (final capability in _capabilities)
        for (final tool in capability.tools)
          if (!names.contains(tool['name'])) tool,
    ];
  }

  /// Routes one validated request to its handler.
  Future<Map<String, Object?>> _dispatch(
    Object? id,
    String method,
    Map<String, Object?> message,
  ) async {
    switch (method) {
      case 'initialize':
        return _result(id, _initializeResult(message['params']));
      case 'tools/list':
        return _result(id, {'tools': _allTools()});
      case 'tools/call':
        return _callTool(id, message['params']);
      default:
        return _error(
          id,
          _JsonRpcError.methodNotFound,
          'unknown method $method',
        );
    }
  }

  /// Builds the `initialize` result, negotiating the protocol version.
  ///
  /// Echoes the client's requested `protocolVersion` when the server supports
  /// it; otherwise answers with the server's own latest
  /// ([kZfaMcpProtocolVersion]) so version negotiation actually happens.
  Map<String, Object?> _initializeResult(Object? rawParams) {
    final params = rawParams is Map<String, Object?> ? rawParams : null;
    final requested = params?['protocolVersion'];
    final version =
        requested is String &&
            kZfaMcpSupportedProtocolVersions.contains(requested)
        ? requested
        : kZfaMcpProtocolVersion;
    return {
      'protocolVersion': version,
      'capabilities': {'tools': <String, Object?>{}},
      'serverInfo': {'name': 'zuraffa_catalog', 'version': '1'},
    };
  }

  Future<Map<String, Object?>> _callTool(Object? id, Object? rawParams) async {
    final params = rawParams is Map<String, Object?> ? rawParams : null;
    final name = params?['name'];
    switch (name) {
      case 'zuraffa_catalog':
        return _callCatalog(id, params?['arguments']);
      case 'zuraffa_make':
        return _callMake(id, params?['arguments']);
      case 'xray_query_store':
        return _callXrayStore(id, params?['arguments']);
      case 'xray_dispatch_intent':
        return _callXrayIntent(id, params?['arguments']);
      case 'zfa_generate_usecase':
        return _callGenerateUseCase(id, params?['arguments']);
      case 'zfa_generate_bootstrap':
        return _callGenerateBootstrap(id, params?['arguments']);
      case 'zfa_proof_check':
        return _callProofCheck(id, params?['arguments']);
      default:
        final capability = name is String ? _byTool[name] : null;
        if (capability == null) {
          return _result(id, _toolError('unknown tool "$name"'));
        }
        return _callCapability(
          id,
          capability,
          name as String,
          params?['arguments'],
        );
    }
  }

  /// Answers one tool owned by a merged capability, with the same
  /// error-to-`isError` rendering the server gives its own handlers.
  Future<Map<String, Object?>> _callCapability(
    Object? id,
    McpCapability capability,
    String name,
    Object? rawArguments,
  ) async {
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    Object? payload;
    var isError = false;
    try {
      payload = await capability.call(name, arguments);
      if (payload is Map<String, Object?> && payload['isError'] == true) {
        isError = true;
      }
    } on ZfaMisuseError catch (error) {
      payload = {'error': error.toString()};
      isError = true;
    } on ArgumentError catch (error) {
      payload = {'error': error.message};
      isError = true;
    } on FormatException catch (error) {
      payload = {'error': 'invalid arguments: ${error.message}'};
      isError = true;
    }
    return _result(id, {
      'content': [
        {'type': 'text', 'text': jsonEncode(payload)},
      ],
      'isError': isError,
    });
  }

  Map<String, Object?> _callCatalog(Object? id, Object? rawArguments) {
    final ZfaCatalogInput input;
    try {
      input = _parseInput(rawArguments);
    } on Object catch (error) {
      return _result(id, _toolError('invalid arguments: $error'));
    }
    final catalog = ZfaCatalog.fromSymbols(registry: _registry, input: input);
    return _result(id, _toolJson(catalog.toJsonString()));
  }

  /// Answers `zuraffa_make`: the same atomic, chainable make the CLI runs.
  ///
  /// The tool is a thin adapter over [runMake] — one `MakeRunner` seam behind
  /// `bin/zfa`, this MCP tool and the `build.yaml` builder. `steps` is the
  /// chain; `root` is the project the make runs against (default `.`).
  Future<Map<String, Object?>> _callMake(
    Object? id,
    Object? rawArguments,
  ) async {
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    final MakeOutcome outcome;
    try {
      final steps = <MakeStep>[
        for (final raw in _listOf(arguments['steps'])) _stepFrom(_mapOf(raw)),
      ];
      final root = arguments['root'];
      outcome = await runMake(
        steps: steps,
        root: root is String && root.isNotEmpty ? root : '.',
        withDeps: arguments['withDeps'] != false,
        check: arguments['check'] == true,
        dryRun: arguments['dryRun'] == true,
      );
    } on Object catch (error) {
      return _result(id, _toolError('invalid arguments: $error'));
    }
    return _result(
      id,
      _toolJson(makeOutcomeJson(outcome, check: arguments['check'] == true)),
    );
  }

  MakeStep _stepFrom(Map<String, Object?> raw) {
    final plugin = raw['plugin'];
    if (plugin is! String || plugin.isEmpty) {
      throw ArgumentError('a make step needs a "plugin" id');
    }
    final target = raw['target'];
    final spec = raw['spec'];
    return MakeStep(
      plugin: plugin,
      target: target is String && target.isNotEmpty ? target : null,
      spec: spec is Map<String, Object?>
          ? {
              for (final entry in spec.entries)
                entry.key.toString(): entry.value,
            }
          : const {},
    );
  }

  /// Answers `xray_query_store`: the live records the app's store returns.
  Future<Map<String, Object?>> _callXrayStore(
    Object? id,
    Object? rawArguments,
  ) async {
    final bridge = _xray;
    if (bridge == null) {
      return _result(id, _xrayUnavailable('xray_query_store'));
    }
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    try {
      final result = await bridge.queryStore(XrayStoreQuery.parse(arguments));
      return _result(id, _toolJson(jsonEncode(result.toJson())));
    } on ZfaMisuseError catch (error) {
      return _result(id, _toolError(error.toString()));
    }
  }

  /// Answers `xray_dispatch_intent`: the app's own verdict on one intent.
  Future<Map<String, Object?>> _callXrayIntent(
    Object? id,
    Object? rawArguments,
  ) async {
    final bridge = _xray;
    if (bridge == null) {
      return _result(id, _xrayUnavailable('xray_dispatch_intent'));
    }
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    final intent = arguments['intent'];
    if (intent is! String) {
      return _result(id, _toolError('"intent" must be an intent name'));
    }
    final payload = arguments['arguments'];
    try {
      final outcome = await bridge.dispatchIntent(
        intent: intent,
        arguments: payload is Map<String, Object?>
            ? payload
            : const <String, Object?>{},
      );
      return _result(id, _toolJson(jsonEncode(outcome.toToolJson())));
    } on ZfaMisuseError catch (error) {
      return _result(id, _toolError(error.toString()));
    }
  }

  /// Answers `zfa_generate_usecase`: the source a [UseCaseEmissionSpec] emits.
  ///
  /// A durable spec with a non-deterministic identity is refused with the
  /// emitter's `ZFA009` finding; a structurally unusable spec is an
  /// `invalid_usecase_spec`, and a missing required argument an
  /// `invalid_arguments`.
  Future<Map<String, Object?>> _callGenerateUseCase(
    Object? id,
    Object? rawArguments,
  ) async {
    final args = _mapOf(rawArguments);
    try {
      final spec = _parseUseCaseSpec(args);
      final code = UseCaseAstEmitter().emit(spec);
      final written = await _writeIfRequested(args, code);
      return _result(
        id,
        _toolStructured(<String, Object?>{
          'className': spec.resolvedClassName,
          'isDurable': spec.isDurable,
          if (spec.isDurable) ...<String, Object?>{
            'taskName': spec.resolvedTaskName,
            'taskVersion': spec.taskVersion,
            'registryHelperName': spec.resolvedRegistryHelperName,
          },
          'writtenPath': ?written,
          'code': code,
        }),
      );
    } on UseCaseEmissionException catch (error) {
      return _result(
        id,
        _toolFailure(<String, Object?>{
          'code': error.code,
          'message': error.message,
          'fixHint': error.fixHint,
          'diagnostics': <Object?>[
            for (final diagnostic in error.diagnostics) diagnostic.toJson(),
          ],
        }),
      );
    } on ArgumentError catch (error) {
      final missingRequired = const <String>{
        'name',
        'inputType',
        'outputType',
      }.where((key) => _isMissing(args[key]));
      return _result(
        id,
        _toolFailure(<String, Object?>{
          'code': missingRequired.isEmpty
              ? 'invalid_usecase_spec'
              : 'invalid_arguments',
          'message': error.message,
          'fixHint':
              '--> fix: pass a PascalCase name, an inputType and an '
              'outputType; dependencies name interfaces, never `*Impl`.',
        }),
      );
    }
  }

  /// Answers `zfa_generate_bootstrap`: the `AppBootstrap` a [BootstrapSpec]
  /// emits, optionally with its storage backend's source prepended.
  Future<Map<String, Object?>> _callGenerateBootstrap(
    Object? id,
    Object? rawArguments,
  ) async {
    final args = _mapOf(rawArguments);
    try {
      final className = args['className'] == null
          ? 'AppBootstrap'
          : _requiredString(args, 'className');
      final backendName = args['backend'] == null
          ? 'sqlite'
          : _requiredString(args, 'backend');
      final backend = switch (backendName) {
        'sqlite' => BootstrapStorageBackend.sqlite,
        'jsonl' => BootstrapStorageBackend.jsonl,
        'in_memory' || 'inMemory' => BootstrapStorageBackend.inMemory,
        _ => throw FormatException(
          'unsupported backend "$backendName"',
          backendName,
        ),
      };
      final spec = BootstrapSpec(
        className: className,
        backend: backend,
        embedStorage: _optionalBool(args, 'embedStorage'),
        imports: _stringList(args, 'imports'),
        tasks: <BootstrapTaskRegistrationSpec>[
          for (final entry in _listOf(args['tasks']))
            BootstrapTaskRegistrationSpec(
              taskName: _requiredString(_mapOf(entry), 'taskName'),
              // A task named `OrderCheckout` registers `OrderCheckoutUseCase`
              // unless the caller names another durable use case type.
              useCaseType:
                  _optionalString(_mapOf(entry), 'useCaseType') ??
                  '${_requiredString(_mapOf(entry), 'taskName')}UseCase',
              registerFunction: _optionalString(
                _mapOf(entry),
                'registerFunction',
              ),
              parameterName: _optionalString(_mapOf(entry), 'parameterName'),
            ),
        ],
      );
      final code = const BootstrapAstEmitter().emit(spec);
      final written = await _writeIfRequested(args, code);
      return _result(
        id,
        _toolStructured(<String, Object?>{
          'className': className,
          'backend': backendName,
          'storageClassName': spec.resolvedStorageClassName,
          'embedStorage': spec.embedStorage,
          'registeredTasks': <Object?>[
            for (final task in spec.tasks) task.taskName,
          ],
          'writtenPath': ?written,
          'code': code,
        }),
      );
    } on FormatException catch (error) {
      return _result(
        id,
        _toolFailure(<String, Object?>{
          'code': 'invalid_arguments',
          'message': error.message,
        }),
      );
    } on ArgumentError catch (error) {
      return _result(
        id,
        _toolFailure(<String, Object?>{
          'code': 'invalid_bootstrap_spec',
          'message': error.message,
        }),
      );
    }
  }

  /// Answers `zfa_proof_check`: the `zfa proof check` chain as a report.
  ///
  /// A failing project answers `isError` with the same wire `--json` prints,
  /// so an agent reads each finding and its `--> fix:` hint in place.
  Future<Map<String, Object?>> _callProofCheck(
    Object? id,
    Object? rawArguments,
  ) async {
    final args = _mapOf(rawArguments);
    final strict = _optionalBool(args, 'strict');
    final Object? rawProject = args['projectPath'] ?? args['project'];
    if (rawProject != null && rawProject is! String) {
      return _result(
        id,
        _toolFailure(<String, Object?>{
          'code': 'invalid_arguments',
          'message': '"projectPath" must be a string',
        }),
      );
    }
    final projectInput = rawProject as String? ?? _workingDirectory.path;
    final projectRoot = p.normalize(
      p.absolute(_workingDirectory.path, projectInput),
    );
    if (!await Directory(projectRoot).exists()) {
      return _result(
        id,
        _toolFailure(<String, Object?>{
          'code': 'project_not_found',
          'message': 'no directory at "$projectRoot"',
          'fixHint':
              '--> fix: pass an existing Dart/Flutter project root in '
              '`projectPath`.',
        }),
      );
    }
    final report = await ProofChainRunner(
      root: projectRoot,
      strict: strict,
    ).runReport(projectRoot: projectRoot, strict: strict);
    final wire = report.toJson();
    if (!report.passed) {
      final lines = <String>[
        for (final diagnostic in report.diagnostics) diagnostic.reportLine,
      ];
      return _result(
        id,
        _toolFailure(
          wire,
          text:
              'FAIL (${report.diagnostics.length} finding(s)):\n'
              '${lines.join('\n')}',
        ),
      );
    }
    return _result(id, _toolStructured(wire));
  }

  /// Builds the [UseCaseEmissionSpec] a `zfa_generate_usecase` call describes.
  ///
  /// A missing or mistyped required argument raises an [ArgumentError], which
  /// the caller maps to `invalid_arguments`; an `*Impl` dependency or a
  /// non-PascalCase name raises one too, mapped to `invalid_usecase_spec`.
  UseCaseEmissionSpec _parseUseCaseSpec(Map<String, Object?> args) {
    final name = _requiredString(args, 'name');
    final inputType = _requiredString(args, 'inputType');
    final outputType = _requiredString(args, 'outputType');
    final isDurable = _optionalBool(args, 'isDurable');
    final rawTaskVersion = args['taskVersion'];
    if (rawTaskVersion != null && rawTaskVersion is! int) {
      throw ArgumentError.value(
        rawTaskVersion,
        'taskVersion',
        '"taskVersion" must be an integer',
      );
    }
    final rawPhases = args['phases'];
    if (rawPhases != null && rawPhases is! List) {
      throw ArgumentError.value(
        rawPhases,
        'phases',
        '"phases" must be an array of phase objects',
      );
    }
    final rawDependencies = args['dependencies'];
    if (rawDependencies != null && rawDependencies is! List) {
      throw ArgumentError.value(
        rawDependencies,
        'dependencies',
        '"dependencies" must be an array of dependency objects',
      );
    }
    final dependencies = <UseCaseDependencySpec>[
      for (final entry in _listOf(rawDependencies))
        UseCaseDependencySpec(
          type: _requiredString(_mapOf(entry), 'type'),
          name: _requiredString(_mapOf(entry), 'name'),
        ),
    ];
    final phases = <DurablePhaseSpec>[
      for (final entry in _listOf(rawPhases))
        DurablePhaseSpec(
          name: _requiredString(_mapOf(entry), 'name'),
          inputType: _requiredString(_mapOf(entry), 'inputType'),
          outputType: _requiredString(_mapOf(entry), 'outputType'),
          executeExpression: _requiredString(
            _mapOf(entry),
            'executeExpression',
          ),
          decodeInputExpression: _optionalString(
            _mapOf(entry),
            'decodeInputExpression',
          ),
          encodeInputExpression: _optionalString(
            _mapOf(entry),
            'encodeInputExpression',
          ),
          decodeOutputExpression: _optionalString(
            _mapOf(entry),
            'decodeOutputExpression',
          ),
          encodeOutputExpression: _optionalString(
            _mapOf(entry),
            'encodeOutputExpression',
          ),
        ),
    ];
    return UseCaseEmissionSpec(
      name: name,
      inputType: inputType,
      outputType: outputType,
      isDurable: isDurable,
      taskVersion: rawTaskVersion as int? ?? 1,
      imports: _stringList(args, 'imports'),
      dependencies: dependencies,
      executeExpression: _optionalString(args, 'executeExpression'),
      identityFields: _stringList(args, 'identityFields'),
      identityExpression: _optionalString(args, 'identityExpression'),
      phases: phases,
      registryHelperName: _optionalString(args, 'registryHelperName'),
      decodeInitialInputExpression: _optionalString(
        args,
        'decodeInitialInputExpression',
      ),
      encodeInitialInputExpression: _optionalString(
        args,
        'encodeInitialInputExpression',
      ),
      decodeFinalOutputExpression: _optionalString(
        args,
        'decodeFinalOutputExpression',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Durable tools: argument helpers and result envelopes
  // ---------------------------------------------------------------------------

  /// A successful tool result whose `structuredContent` is [structured].
  static Map<String, Object?> _toolStructured(
    Map<String, Object?> structured,
  ) => {
    'content': [
      {'type': 'text', 'text': jsonEncode(structured)},
    ],
    'structuredContent': structured,
    'isError': false,
  };

  /// A failing tool result: the same envelope with `isError` and the findings
  /// under `structuredContent`, so an agent reads them without parsing prose.
  static Map<String, Object?> _toolFailure(
    Map<String, Object?> structured, {
    String? text,
  }) => {
    'content': [
      {'type': 'text', 'text': text ?? jsonEncode(structured)},
    ],
    'structuredContent': structured,
    'isError': true,
  };

  /// Whether [value] is absent, `null` or blank.
  static bool _isMissing(Object? value) =>
      value == null || (value is String && value.trim().isEmpty);

  static String _requiredString(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw ArgumentError.value(
        value,
        key,
        '"$key" must be a non-empty string',
      );
    }
    return value;
  }

  static String? _optionalString(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is! String) {
      throw ArgumentError.value(value, key, '"$key" must be a string');
    }
    return value;
  }

  static bool _optionalBool(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return false;
    if (value is! bool) {
      throw ArgumentError.value(value, key, '"$key" must be a boolean');
    }
    return value;
  }

  static List<String> _stringList(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return const <String>[];
    if (value is! List) {
      throw ArgumentError.value(
        value,
        key,
        '"$key" must be an array of strings',
      );
    }
    return <String>[
      for (final entry in value)
        if (entry is! String)
          throw ArgumentError.value(
            entry,
            key,
            '"$key" must contain only strings',
          )
        else
          entry,
    ];
  }

  /// Writes [content] to the caller's `outputPath`, resolved against the
  /// working directory, and answers the absolute path — or `null` when no
  /// `outputPath` was requested.
  ///
  /// The resolved path is confined to [_workingDirectory]: a path that leaves
  /// it, lexically (`../`) or through a symlink, is refused with a
  /// [ZfaMisuseError] before anything is created or written.
  Future<String?> _writeIfRequested(
    Map<String, Object?> args,
    String content,
  ) async {
    final rawOutputPath = args['outputPath'];
    if (rawOutputPath == null) return null;
    if (rawOutputPath is! String || rawOutputPath.trim().isEmpty) {
      throw ArgumentError.value(
        rawOutputPath,
        'outputPath',
        '"outputPath" must be a non-empty string',
      );
    }
    var target = File(await _confinedPath(rawOutputPath));
    await target.parent.create(recursive: true);
    // The check above resolved the path, but create()/writeAsString() traverse
    // it again: a symlink swapped into a parent between the check and the
    // write would redirect the write outside the working directory. Re-check
    // right before writing to narrow that window; the residual race (the final
    // open is not fd-relative) is accepted for a local developer tool.
    target = File(await _confinedPath(rawOutputPath));
    await target.writeAsString(content, flush: true);
    return target.path;
  }

  /// [rawOutputPath] resolved against [_workingDirectory] and proven inside
  /// it after every symlink is resolved.
  Future<String> _confinedPath(String rawOutputPath) async {
    final workingDirectory = await _realPath(_workingDirectory.path);
    final resolved = await _realPath(
      p.normalize(p.absolute(_workingDirectory.path, rawOutputPath)),
    );
    if (!p.isWithin(workingDirectory, resolved)) {
      throw ZfaMisuseError(
        'refusing to write "$rawOutputPath": it resolves to "$resolved", '
        'outside the working directory "$workingDirectory"',
        fixHint:
            'pass an outputPath inside the working directory, e.g. '
            '"lib/domain/usecases/order_checkout_usecase.g.dart"',
      );
    }
    return resolved;
  }

  /// The canonical absolute path of [path]: every symlink in the existing
  /// prefix is resolved and a not-yet-existing suffix is kept as named, so a
  /// path that does not exist yet is still checked against where it WOULD go.
  static Future<String> _realPath(String path, {int depth = 0}) async {
    final normalized = p.normalize(p.absolute(path));
    if (depth > 40) {
      // Failing open here would hand _confinedPath an unresolved path it
      // cannot trust: refuse instead.
      throw ZfaMisuseError(
        'refusing to resolve "$path": more than 40 chained symlinks',
        fixHint: 'pass an outputPath inside the working directory',
      );
    }
    final type = FileSystemEntity.typeSync(normalized, followLinks: false);
    if (type == FileSystemEntityType.link) {
      final linkTarget = Link(normalized).targetSync();
      final next = p.isAbsolute(linkTarget)
          ? linkTarget
          : p.join(p.dirname(normalized), linkTarget);
      return _realPath(next, depth: depth + 1);
    }
    if (type == FileSystemEntityType.notFound) {
      final parent = p.dirname(normalized);
      if (parent == normalized) return normalized;
      return p.join(
        await _realPath(parent, depth: depth),
        p.basename(normalized),
      );
    }
    try {
      return await File(normalized).resolveSymbolicLinks();
    } on FileSystemException catch (error) {
      // Same fail-closed rule: an unresolved path is not a safe answer.
      throw ZfaMisuseError(
        'cannot resolve "$normalized": ${error.message}',
        fixHint: 'pass an outputPath inside the working directory',
      );
    }
  }

  Map<String, Object?> _generateUseCaseToolDescriptor() => {
    'name': 'zfa_generate_usecase',
    'description':
        'Emit a standard ZfaUseCase or a durable ZfaDurableUseCase plus its '
        'register<Task>DurableTask helper, as formatted Dart source. A durable '
        'identity that would not replay deterministically is refused with the '
        'ZFA009 finding and its --> fix: hint instead of being written.',
    'inputSchema': {
      'type': 'object',
      'required': ['name', 'inputType', 'outputType'],
      'properties': {
        'name': {
          'type': 'string',
          'description':
              'The use case base name in PascalCase, e.g. "OrderCheckout"; '
              '`UseCase` is appended when absent.',
        },
        'inputType': {
          'type': 'string',
          'description': 'The input model type, e.g. "OrderCheckoutInput".',
        },
        'outputType': {
          'type': 'string',
          'description': 'The output model type, e.g. "OrderReceipt".',
        },
        'isDurable': {
          'type': 'boolean',
          'description':
              'Emit a checkpointed ZfaDurableUseCase instead of a plain '
              'ZfaUseCase (default: false).',
        },
        'taskVersion': {
          'type': 'integer',
          'description': 'The durable task version, >= 1 (default: 1).',
        },
        'imports': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Extra library URIs the emitted file imports.',
        },
        'dependencies': {
          'type': 'array',
          'description':
              'Constructor-injected interfaces, each {"type": "...", "name": '
              '"..."}; the type must not end in `Impl`.',
          'items': {
            'type': 'object',
            'properties': {
              'type': {'type': 'string'},
              'name': {'type': 'string'},
            },
            'required': ['type', 'name'],
          },
        },
        'executeExpression': {
          'type': 'string',
          'description':
              'A standard use case\'s execute body, e.g. '
              '"orderRepository.findById(input.orderId, context)".',
        },
        'identityFields': {
          'type': 'array',
          'items': {'type': 'string'},
          'description':
              'Intent property names folded into a durable task\'s '
              'extractIdentity, e.g. ["tenantId", "orderId"].',
        },
        'identityExpression': {
          'type': 'string',
          'description':
              'A hand-written extractIdentity over `input`, overriding '
              'identityFields; must be deterministic across replays.',
        },
        'phases': {
          'type': 'array',
          'description': 'The checkpointed phases of a durable use case.',
          'items': {
            'type': 'object',
            'required': [
              'name',
              'inputType',
              'outputType',
              'executeExpression',
            ],
            'properties': {
              'name': {'type': 'string'},
              'inputType': {'type': 'string'},
              'outputType': {'type': 'string'},
              'executeExpression': {
                'type': 'string',
                'description':
                    'The phase execute body over (phaseInput, runtime), or a '
                    'full closure.',
              },
            },
          },
        },
        'outputPath': {
          'type': 'string',
          'description':
              'Write the source here (resolved against the server\'s working '
              'directory) and report the absolute path as writtenPath.',
        },
      },
    },
  };

  Map<String, Object?> _generateBootstrapToolDescriptor() => {
    'name': 'zfa_generate_bootstrap',
    'description':
        'Emit an AppBootstrap composition root that opens one durable storage '
        'backend, registers the given durable tasks and exposes the '
        'ZfaTaskRunner plus resumeAll() for crash recovery.',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'className': {
          'type': 'string',
          'description':
              'The emitted class name (default: "AppBootstrap"); must not end '
              'in `Impl`.',
        },
        'backend': {
          'type': 'string',
          'enum': ['sqlite', 'jsonl', 'in_memory'],
          'description': 'The storage backend to open (default: "sqlite").',
        },
        'tasks': {
          'type': 'array',
          'description': 'The durable tasks to register.',
          'items': {
            'type': 'object',
            'required': ['taskName'],
            'properties': {
              'taskName': {
                'type': 'string',
                'description': 'The task name the registry hydrates by.',
              },
              'useCaseType': {
                'type': 'string',
                'description':
                    'The durable use case type (default: "<taskName>UseCase").',
              },
              'registerFunction': {
                'type': 'string',
                'description':
                    'Overrides the register<Task>DurableTask helper name.',
              },
              'parameterName': {
                'type': 'string',
                'description': 'Overrides the open() parameter name.',
              },
            },
          },
        },
        'embedStorage': {
          'type': 'boolean',
          'description':
              'Prepend the backend\'s own storage class source so the file is '
              'self-contained (default: false).',
        },
        'imports': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Extra library URIs, e.g. the durable use case files.',
        },
        'outputPath': {
          'type': 'string',
          'description':
              'Write the source here and report the absolute path as '
              'writtenPath.',
        },
      },
    },
  };

  Map<String, Object?> _proofCheckToolDescriptor() => {
    'name': 'zfa_proof_check',
    'description':
        'Run the zfa proof check chain over a project — boundary audit '
        '(including the ZFA009 durable identity rule), receipt drift, missing '
        'receipts and version skew — and answer the structured ProofReport. '
        'A failing project is an isError result carrying every diagnostic and '
        'its --> fix: hint.',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'projectPath': {
          'type': 'string',
          'description':
              'The Dart/Flutter project root to check; relative paths resolve '
              'against the server\'s working directory (default: that '
              'directory).',
        },
        'strict': {
          'type': 'boolean',
          'description':
              'Grade ZFA009 as a hard violation instead of a warning '
              '(default: false).',
        },
      },
    },
  };

  /// Parses the `arguments` object into a [ZfaCatalogInput].
  ZfaCatalogInput _parseInput(Object? rawArguments) {
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const {};
    final rawInput = arguments['input'];
    final input = rawInput is Map<String, Object?> ? rawInput : const {};

    final entities = <ZfaEntitySymbol>[
      for (final entry in _listOf(input['entities']))
        ZfaEntitySymbol.fromTrusted(
          name: _string(_mapOf(entry), 'name'),
          principalKey: _string(_mapOf(entry), 'principalKey'),
          fields: [
            for (final field in _listOf(_mapOf(entry)['fields']))
              ZfaFieldSymbol.fromTrusted(
                name: _string(_mapOf(field), 'name'),
                valueType: _string(_mapOf(field), 'valueType'),
              ),
          ],
        ),
    ];

    final services = <ZfaServiceSymbol>[
      for (final entry in _listOf(input['services']))
        ZfaServiceSymbol.fromTrusted(
          capability: _string(_mapOf(entry), 'capability'),
        ),
    ];

    final providers = <ZfaProviderSymbol>[
      for (final entry in _listOf(input['providers']))
        ZfaProviderSymbol.fromTrusted(
          driver: _string(_mapOf(entry), 'driver'),
          capability: _string(_mapOf(entry), 'capability'),
        ),
    ];

    final routes = <ZfaRouteSymbol>[
      for (final entry in _listOf(input['routes']))
        ZfaRouteSymbol.fromTrusted(
          className: _string(_mapOf(entry), 'className'),
          path: _string(_mapOf(entry), 'path'),
        ),
    ];

    return ZfaCatalogInput(
      entities: entities,
      services: services,
      providers: providers,
      routes: routes,
    );
  }

  static List<Object?> _listOf(Object? value) =>
      value is List ? value.cast<Object?>() : const [];

  static Map<String, Object?> _mapOf(Object? value) =>
      value is Map<String, Object?> ? value : const {};

  static String _string(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw ArgumentError('"$key" must be a string');
    }
    return value;
  }

  Map<String, Object?> _catalogToolDescriptor() => {
    'name': 'zuraffa_catalog',
    'description':
        'List every symbol the generator can emit (entities, fields, '
        'repositories, datasources, services, providers, routes, '
        'contractIds) as one deterministic JSON payload.',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'input': {
          'type': 'object',
          'description':
              'The resolved symbol inputs; omit for an empty catalog.',
          'properties': {
            'entities': {'type': 'array'},
            'services': {'type': 'array'},
            'providers': {'type': 'array'},
            'routes': {'type': 'array'},
          },
        },
      },
    },
  };

  Map<String, Object?> _makeToolDescriptor() => {
    'name': 'zuraffa_make',
    'description':
        'Run one atomic, chainable make: plan every step, order by capability, '
        'and commit the whole chain in a single transaction. The same seam '
        '`zfa make` and the build.yaml builder drive. Set "check" to verify '
        'in an ephemeral sandbox without writing, or "dryRun" to plan only.',
    'inputSchema': {
      'type': 'object',
      'required': ['steps'],
      'properties': {
        'steps': {
          'type': 'array',
          'description': 'The chain: each entry is {"plugin","target","spec"}.',
          'items': {
            'type': 'object',
            'properties': {
              'plugin': {'type': 'string'},
              'target': {'type': 'string'},
              'spec': {'type': 'object'},
            },
          },
        },
        'root': {
          'type': 'string',
          'description': 'The project root the make runs against.',
        },
        'check': {'type': 'boolean'},
        'dryRun': {'type': 'boolean'},
        'withDeps': {'type': 'boolean'},
      },
    },
  };

  Map<String, Object?> _xrayStoreToolDescriptor() => {
    'name': 'xray_query_store',
    'description':
        'Query the LIVE ZfaStore records of one entity type in a running app '
        'over its Dart VM service — filtered, ordered and sliced by the typed '
        'query the app evaluates.',
    'inputSchema': {
      'type': 'object',
      'required': ['store'],
      'properties': {
        'store': {
          'type': 'string',
          'description': 'The entity type name to query, e.g. "Product".',
        },
        'where': {
          'type': 'array',
          'description':
              'Predicates every record must satisfy (logical AND), as the '
              'kernel emits them: {"field":"/price","op":"lt","value":100}.',
          'items': {'type': 'object'},
        },
        'orderBy': {
          'type': 'array',
          'description':
              'Orderings applied in sequence: '
              '{"field":"/price","descending":true}.',
          'items': {'type': 'object'},
        },
        'limit': {
          'type': 'integer',
          'description': 'The maximum number of records returned.',
        },
        'offset': {
          'type': 'integer',
          'description': 'The number of leading matches skipped.',
        },
      },
    },
  };

  Map<String, Object?> _xrayIntentToolDescriptor() => {
    'name': 'xray_dispatch_intent',
    'description':
        'Dispatch a @ZorphyIntent in a running app over its Dart VM service '
        'and report the app\'s own verdict — accepted, with the use case\'s '
        'data, or rejected with the fromWire reason.',
    'inputSchema': {
      'type': 'object',
      'required': ['intent'],
      'properties': {
        'intent': {
          'type': 'string',
          'description':
              'The intent class name the app registers, e.g. '
              '"AddToCart".',
        },
        'arguments': {
          'type': 'object',
          'description':
              'The intent payload, decoded by the intent\'s own fromWire on '
              'the app side.',
        },
      },
    },
  };

  /// A tool result carrying [text] as its one content block.
  static Map<String, Object?> _toolJson(String text) => {
    'content': [
      {'type': 'text', 'text': text},
    ],
    'isError': false,
  };

  /// The tool error for an X-Ray call on a server with no VM bridge.
  static Map<String, Object?> _xrayUnavailable(String tool) => _toolError(
    '$tool needs a running app and this server has no Dart VM service '
    'bridge — start the server with --vm-service <the URI the app printed> '
    '(or set VM_SERVICE_URL).',
  );

  static Map<String, Object?> _result(Object? id, Object? result) => {
    'jsonrpc': '2.0',
    'id': id,
    'result': result,
  };

  static Map<String, Object?> _error(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };

  /// One tool failure, in the same machine-readable shape every merged
  /// capability answers: the message JSON-encoded under `error`.
  static Map<String, Object?> _toolError(String message) => {
    'content': [
      {
        'type': 'text',
        'text': jsonEncode({'error': message, 'isError': true}),
      },
    ],
    'isError': true,
  };
}

/// The stdio loop: read one JSON-RPC message per line, write one response.
///
/// A blank line is skipped. Decoding and dispatch are [ZfaMcpServer.handleRaw]'s
/// job, so stdio answers exactly what the HTTP transport answers: a parse error,
/// `-32600` for a non-object or a JSON-RPC batch, and no reply to a
/// notification (a request with no `id`). A server that throws past its own
/// dispatch answers `-32603 Internal Error` with a null id while the loop keeps
/// serving. [input] is a raw byte stream (`Stdin`); it is decoded as UTF-8 and
/// split on newlines before parsing. [xray] is the bridge the X-Ray tools answer
/// through, and is ignored when an explicit [server] is handed in.
Future<void> serve({
  Stream<List<int>>? input,
  IOSink? output,
  ZfaMcpServer? server,
  XrayVmBridge? xray,
}) async {
  final stdinStream = input ?? stdin;
  final sink = output ?? stdout;
  final theServer = server ?? ZfaMcpServer(xray: xray);
  final lines = stdinStream
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  try {
    await for (final line in lines) {
      final text = line.trimRight();
      if (text.isEmpty) continue;
      final Map<String, Object?>? response;
      try {
        response = await theServer.handleRaw(text);
      } on Object catch (error) {
        // Defense in depth: [ZfaMcpServer.handle] already turns a throwing
        // handler into -32603, but a server that throws past its own dispatch
        // must still not take the loop down with it. No id is attributable
        // here, so the answer carries a null one and the next line is served.
        sink.writeln(
          jsonEncode(
            _nullIdError(_JsonRpcError.internalError, 'internal error: $error'),
          ),
        );
        continue;
      }
      if (response == null) continue; // a notification is never answered
      sink.writeln(jsonEncode(response));
    }
  } finally {
    await theServer.close();
  }
}

/// Handles one Streamable-HTTP/SSE POST body, returning the JSON text to send
/// back, or `null` for a notification (an empty body MUST NOT be answered).
///
/// This is the HTTP/SSE transport's per-request handler: it carries the same
/// decode/dispatch/encode path as [serve], so the two transports answer the
/// same request with byte-identical JSON. A real server reads the request
/// body, calls this, and writes the returned text as `application/json` (or,
/// for a streaming client, one `text/event-stream` `data:` frame per
/// response).
Future<String?> handleHttp(ZfaMcpServer server, String body) async {
  final response = await server.handleRaw(body);
  return response == null ? null : jsonEncode(response);
}

/// A JSON-RPC error envelope carrying a null id — the shape every failure
/// detected before a request is attributable takes (parse error, invalid
/// request, an internal error outside dispatch).
Map<String, Object?> _nullIdError(int code, String message) => {
  'jsonrpc': '2.0',
  'id': null,
  'error': {'code': code, 'message': message},
};
