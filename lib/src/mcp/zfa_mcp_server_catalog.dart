part of 'zfa_mcp_server.dart';

extension _ZfaMcpServerCatalog on ZfaMcpServer {
  Map<String, Object?> _callCatalog(Object? id, Object? rawArguments) {
    final ZfaCatalogInput input;
    try {
      input = McpSpecParsers.catalogInput(rawArguments);
    } on Object catch (error) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.error('invalid arguments: $error'),
      );
    }
    final catalog = ZfaCatalog.fromSymbols(registry: _registry, input: input);
    return JsonRpcEnvelope.result(
      id,
      McpToolResult.json(catalog.toJsonString()),
    );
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
        for (final raw in McpToolArguments.listOf(arguments['steps']))
          McpSpecParsers.makeStep(McpToolArguments.mapOf(raw)),
      ];
      final root = arguments['root'];
      final rawRoot = root is String && root.isNotEmpty ? root : '.';
      // Confine the make root to the server's working directory: a `root`
      // that escapes it is refused instead of running the chain outside it.
      final confinedRoot = resolveConfinedDirectory(
        rawRoot,
        baseDir: _workingDirectory.path,
      );
      outcome = await runMake(
        steps: steps,
        root: confinedRoot,
        withDeps: arguments['withDeps'] != false,
        check: arguments['check'] == true,
        dryRun: arguments['dryRun'] == true,
      );
    } on ZfaMisuseError catch (error) {
      return JsonRpcEnvelope.result(id, McpToolResult.error(error.toString()));
    } on Object catch (error) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.error('invalid arguments: $error'),
      );
    }
    // A make that exits non-zero is an error result, but the JSON payload is
    // kept so the agent still reads the steps/findings and the --> fix: hint.
    final payload = makeOutcomeJson(outcome, check: arguments['check'] == true);
    return JsonRpcEnvelope.result(id, {
      'content': [
        {'type': 'text', 'text': payload},
      ],
      'isError': outcome.exitCode != 0,
    });
  }

  /// Answers `xray_query_store`: the live records the app's store returns.
  Future<Map<String, Object?>> _callXrayStore(
    Object? id,
    Object? rawArguments,
  ) async {
    final bridge = _xray;
    if (bridge == null) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.xrayUnavailable('xray_query_store'),
      );
    }
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    try {
      final result = await bridge.queryStore(XrayStoreQuery.parse(arguments));
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.json(jsonEncode(result.toJson())),
      );
    } on ZfaMisuseError catch (error) {
      return JsonRpcEnvelope.result(id, McpToolResult.error(error.toString()));
    }
  }

  /// Answers `xray_dispatch_intent`: the app's own verdict on one intent.
  Future<Map<String, Object?>> _callXrayIntent(
    Object? id,
    Object? rawArguments,
  ) async {
    final bridge = _xray;
    if (bridge == null) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.xrayUnavailable('xray_dispatch_intent'),
      );
    }
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    final intent = arguments['intent'];
    if (intent is! String) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.error('"intent" must be an intent name'),
      );
    }
    final payload = arguments['arguments'];
    try {
      final outcome = await bridge.dispatchIntent(
        intent: intent,
        arguments: payload is Map<String, Object?>
            ? payload
            : const <String, Object?>{},
      );
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.json(jsonEncode(outcome.toToolJson())),
      );
    } on ZfaMisuseError catch (error) {
      return JsonRpcEnvelope.result(id, McpToolResult.error(error.toString()));
    }
  }
}
