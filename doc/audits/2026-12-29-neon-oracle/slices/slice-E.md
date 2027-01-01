# Slice E Deep Audit — `/Users/arrrrny/Developer/zuraffa_codegen`

Audited all hand-written files under `lib/src/cli/` (21), `lib/src/commands/` (7), `lib/src/mcp/` (17), `lib/src/migration/` (1), `lib/src/ci/` (1), `lib/src/skew/` (3), and `bin/` (2), cross-referenced against `lib/src/plugins/migrate/*` and `lib/src/app/xray_*`. All findings below exclude `#2040`, `#2046`–`#2049`, `#2050`, `#2051`, `#2052`, `#2061`, `#2062`, `#2063`, `#2076`, and `#2088`.

---

## 1. Architectural Strengths & Design Weaknesses (SWOT Input)

### Strengths
- **Clean test seams & DI boundaries:** `ZfaProcessManager` (`LocalZfaProcessManager` with `Utf8Codec(allowMalformed: true)`, bounded SIGTERM→SIGKILL, bounded pipe drain via `_PipeCapture`), `CliRunContext` (`stdout`/`stderr`/`cwd` injection), `XrayVmConnection`, and `ZfaMcpServer.handle`/`handleRaw` make almost all CLI and MCP code unit-testable without real subprocesses or live VMs.
- **Unified exit-code & error-funnel architecture:** `ExitProtocol` (`0`/`1`/`2`/`3`/`4` + `--> fix:` convention) and `CliRunner`'s single error funnel with `Chain.capture` + `CausalFailureFormatter` give agents a predictable wire contract.
- **Clean MCP transport layering:** `ZfaMcpServer.handleRaw` shares one decode/dispatch path between stdio NDJSON (`serve`) and `handleHttp`, with `Utf8Decoder(allowMalformed: true)` + `LineSplitter` (conforming to MCP stdio NDJSON framing — no `Content-Length` bug) and explicit refusal of JSON-RPC batches.
- **Deterministic, zero-`StringBuffer` emission discipline** across Slice E helpers and Zorphy value models (`$SkewResult`, `$ProofHeaderSkew`, `$ShadowFinding`, `$XrayDiff`, etc.).

### Design Weaknesses
- **Four duplicated `package_config.json` + `pubspec.yaml` readers:** `ZfaPackageConfig`/`ZfaPubspec` was written to eliminate ad-hoc JSON/line scanners, yet `version_command.dart`, `self_host_command.dart`, and `migrate_command.dart` each keep their own hand-rolled copy — multiplying `%20`/Windows/YAML-comment/workspace bugs across commands.
- **Broken `-C` (`context.cwd`) propagation discipline:** `CliRunner` implements `-C <dir>` purely in-memory (`context.cwd`, never `Directory.current =`), so every command must resolve relative flags against `context.cwd` and normalize paths before passing them alongside `workingDirectory:`. Roughly half the commands (`mcp`, `plugin`, `self-host`, `migrate`, `test --matrix --run`) get one or both wrong.
- **Live X-Ray MCP bridge drifted out of sync with `XraySeamFactory`:** `zuraffa_codegen` emits the app-side probes (`lib/src/app/xray_*`) AND consumes them (`lib/src/mcp/xray_*`), yet there is no end-to-end contract test wiring the emitted probe outputs into `XrayVmBridge`/`XrayBridgeHandlers`. As a result, `xray_tree`, `{'failure': ...}` error envelopes, `'pending': true` async dispatches, and `and`/`or`/`not` store queries are broken between the two halves of the same repo.
- **Two unaligned MCP tool worlds merged into one server:** `ZfaMcpServer` mixes its own handlers (`zuraffa_catalog`, `zuraffa_make`, `xray_query_store`, `xray_dispatch_intent`, `McpDurableTools`) with `McpCapability` plugins (`ArchCapability`, `CodeCapability`, `TestCapability`, `XrayCapability`). This leaves dead duplicate X-Ray handlers in `XrayCapability`, a stub `zfa_make` competing with `zuraffa_make`, inconsistent result envelopes (`structuredContent` on durable tools only; `zfa_proof_verify` returning `ok: false` with `isError: false`), and `workingDirectory` not threaded into capabilities.
- **Two diverging v7→v8 migration systems:** `LegacyMigrationScanner` (`zfa migrate` / `zfa doctor`) and `LegacyToCurrentCodemod` (`zfa migrate v7-to-v8`) maintain separate symbol tables and AST visitors that directly contradict each other (e.g., `CancelToken -> ZfaContext` vs `CancelToken -> CancellationToken`) and cover disjoint subsets of v7 symbols.
- **Fragile regexes over YAML:** Despite `package:yaml` being a direct dependency, `isFlutterProject` (`verify_command.dart`), `_pubspecName` (`app_command.dart`), `_readVersion` (`version_command.dart`), `_resolvedZuraffaMajor` (`migrate_command.dart`), and `CiHealth` (`ci_health.dart`) still regex/line-scan YAML.

---

## 2. Verified, High-Confidence NEW Gaps

### 1. Relative/hidden/build roots cause `LegacyMigrationScanner` and `migrate v7-to-v8` to silently skip EVERY `.dart` file
- **Location:** `lib/src/migration/legacy_symbol_migration.dart:201-222` (`LegacyMigrationScanner._dartFiles`, `_isIgnored`) and `lib/src/commands/migrate_command.dart:168-188` (`_dartFilesUnder`)
- **Code:**
  ```dart
  // legacy_symbol_migration.dart:208, 215-221
  .where((path) => !_isIgnored(path))
  ...
  bool _isIgnored(String path) {
    final segments = p.split(path);
    for (var i = 0; i < segments.length - 1; i++) {
      final segment = segments[i];
      if (segment.startsWith('.') || segment == 'build') return true;
    }
    return false;
  }
  ```
  (Identical logic in `migrate_command.dart:178-184`.)
- **Failure scenario:** `directory.listSync(recursive: true)` returns paths prefixed with `directory.path`. When `root` is `'.'` (the fallback at `migrate_command.dart:35,98`), `'./lib'`, `'../app'`, or any absolute path under a hidden/build ancestor (e.g., `/Users/dev/.worktrees/app` or `/ci/build/app`), `p.split('./lib/foo.dart')` yields `['.', 'lib', 'foo.dart']`. Because `segments[0]` is `'.'` (or `'.worktrees'` / `'build'`), `segment.startsWith('.') || segment == 'build'` is `true` for **every file**. `zfa migrate --path .`, `zfa migrate v7-to-v8 --path .`, and `zfa doctor` inside a `.worktrees/` checkout silently scan **0 files** and exit `0`.
- **Single-PR fix:** Check ignored segments strictly on `p.split(p.relative(path, from: directory.path))` in a single shared helper used by both `LegacyMigrationScanner` and `migrate_command.dart`, and add tests with `root = '.'`, `'./sub'`, and a temp dir under a `.hidden` parent.

### 2. `_LegacySymbolVisitor` misses `const`/`new`/generic `Result.success`/`Result.failure`, false-positives on arbitrary `SimpleIdentifier`s, and contradicts `LegacyToCurrentCodemod`
- **Location:** `lib/src/migration/legacy_symbol_migration.dart:63-67` (`LegacySymbolMigration.all`), `254-276` (`_LegacySymbolVisitor`) vs `lib/src/plugins/migrate/legacy_to_current_codemod.dart:11-12, 222-227, 376-384`
- **Code:**
  ```dart
  // legacy_symbol_migration.dart:63-67
  LegacySymbolMigration(
    v7: 'CancelToken',
    v8: 'ZfaContext',
    hint: 'cancellation is ZfaContext.throwIfCancelled()',
  ),
  // legacy_symbol_migration.dart:258-276
  @override
  void visitSimpleIdentifier(SimpleIdentifier node) =>
      _record(node.name, node.offset, () => super.visitSimpleIdentifier(node));
  ...
  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    if (target is SimpleIdentifier) {
      _record('${target.name}.${node.methodName.name}', node.offset, () {});
    }
    super.visitMethodInvocation(node);
  }
  ```
- **Failure scenario:**
  1. **False negatives:** `const Result.success(1)`, `new Result.failure(e)`, `Result<int, AppFailure>.success(1)`, `Result<int, AppFailure>.failure(e)`, and `Result<int, AppFailure>.success` tear-offs produce `InstanceCreationExpression`/`ConstructorName` (with analyzer 14.x folding `Result.success` into `NamedType`, as documented in `boundary_visitors.dart:281-286`) or non-`SimpleIdentifier` targets — none of which `_LegacySymbolVisitor` visits. Also omits `GetIt.I` (only checks `GetIt.instance`).
  2. **False positives:** `visitSimpleIdentifier` flags non-type references such as property names (`obj.QueryParams`), parameter/local names (`void f(int CancelToken)`), or named-argument labels.
  3. **Contradiction with `LegacyToCurrentCodemod`:** `zfa migrate` / `zfa doctor` tells users `CancelToken is removed in v8 --> use ZfaContext`, while `zfa migrate v7-to-v8` rewrites `CancelToken -> CancellationToken`. Meanwhile `LegacySymbolMigration.all` misses v7 `Provider`/`HiveCePersistenceDescriptor`/removed `package:zuraffa/*` imports that `LegacyToCurrentCodemod` checks, and `LegacyToCurrentCodemod` ignores the other 7 symbols in `LegacySymbolMigration.all`.
- **Single-PR fix:** Override `visitConstructorName` (handling both `node.name` and analyzer 14.x folded `node.type.importPrefix`) and `TypeLiteral` targets in `visitMethodInvocation`; restrict `visitSimpleIdentifier` away from declarations/property names/named-arg labels; add `GetIt.I`; reconcile `CancelToken` replacement (`CancellationToken` vs `ZfaContext`) and align the diagnostic table between `LegacySymbolMigration` and `LegacyToCurrentCodemod`.

### 3. `zfa migrate` and `zfa migrate v7-to-v8` accept positional arguments (`acceptsPositionals: true`) and silently ignore them — rewriting `cwd` on `--apply`
- **Location:** `lib/src/commands/migrate_command.dart:26, 35` (`migrateCommand`) and `84, 98` (`v7ToV8Command`)
- **Code:**
  ```dart
  // migrate_command.dart:81-98
  CliCommand v7ToV8Command() => CliCommand(
    name: 'v7-to-v8',
    usage: 'rewrite v7 zuraffa code onto v8 and report what needs a human',
    acceptsPositionals: true,
    ...
    execute: (results, context) async {
      final root = results['path'] as String? ?? context.cwd ?? '.';
  ```
- **Failure scenario:** Running `zfa migrate v7-to-v8 packages/legacy_app --apply` is accepted without usage error (`acceptsPositionals: true`), silently ignores `results.rest` (`['packages/legacy_app']`), and rewrites files in `cwd` instead of `packages/legacy_app`.
- **Single-PR fix:** Either set `acceptsPositionals: false` on both commands (rejecting unexpected positionals with exit `2`), or explicitly treat a single positional in `results.rest` as the target path (refusing `--path` + positional together and `results.rest.length > 1`).

### 4. `XrayBridgeHandlers.tree()` always fails against apps generated by `XraySeamFactory`
- **Location:** `lib/src/mcp/xray_bridge/xray_bridge_handlers.dart:43-62` (`XrayBridgeHandlers.tree`) vs `lib/src/app/xray_probe_emitter.dart:288` (`_treeProbe`)
- **Code:**
  ```dart
  // xray_probe_emitter.dart:288 (what every generated app returns)
  return <String, Object?>{'tree': tree};

  // xray_bridge_handlers.dart:44-52 (what the MCP bridge reads)
  final answer = await bridge.evaluate(kXrayTreeProbe, const {});
  final root = answer['root'];
  if (root is! Map<String, Object?>) {
    throw ZfaMisuseError(
      'the X-Ray tree answer carries no "root" object: ${_brief(answer)}',
  ```
- **Failure scenario:** `XrayBridgeHandlers.diff()` was updated with `_unwrap()` (`xray_bridge_handlers.dart:95-118`) and `_canonical()` to unwrap `{"diff": ...}` and decode `zuraffa_ui`'s `contractId`/`nodeType` payload, but `tree()` was left on the legacy `{"root": {"id": ..., "name": ...}}` format. Calling MCP tool `xray_tree` against ANY app emitted by `XraySeamFactory` fails 100% of the time with `the X-Ray tree answer carries no "root" object: {tree: ...}` — and even after unwrapping `tree`, `zuraffa_ui` nodes keyed by `contractId`/`nodeType` (see `xray_test_fixtures.dart:15-24`) fail `xrayTreeNodeFromJson`'s `id`/`name` check.
- **Single-PR fix:** Add `_unwrapTree(answer)` (unwrapping `answer['tree']` as map or JSON string, mirroring `_unwrap()` for `diff`), support both canonical `zuraffa_ui` (`contractId`/`nodeType`/`type`) and legacy (`id`/`name`) tree nodes in `xrayTreeNodeFromJson`, and add an integration test feeding `XraySeamFactory`-shaped payloads into `XrayBridgeHandlers`.

### 5. `XrayVmBridge._decode()` ignores `{"failure": ...}` envelopes emitted by every generated X-Ray probe (and `dispatchIntent` drops `pending: true`)
- **Location:** `lib/src/mcp/xray_vm_bridge.dart:345-380` (`XrayVmBridge._decode`), `254-275` (`dispatchIntent`) vs `lib/src/app/xray_wire_helpers.dart:318` (`_failureHelper`) & `lib/src/app/xray_probe_emitter.dart:238-243`
- **Code:**
  ```dart
  // xray_wire_helpers.dart:318 (emitted by all generated probes)
  return <String, Object?>{'failure': failure.toWire()};

  // xray_vm_bridge.dart:369-379
  final error = decoded['error'];
  if (error is String) { ... }
  return decoded;
  ```
- **Failure scenario:** When a live generated app returns any structured failure (`xray.not-installed`, `xray.store.unknown`, `xray.intent.unknown`, `xray.ui.unavailable`, `xray.request.where`), `_decode()` ignores `decoded['failure']` and returns the raw map. Callers then fail with misleading schema-violation errors (`carries no "records" list`, `carries no boolean "accepted" verdict`, `carries no "root" object`) instead of surfacing the app's `AppFailure` code and message. Additionally, for async use cases `zfaXrayDispatchIntentJson` returns `{'intent': name, 'accepted': true, 'pending': true}`, but `XrayVmBridge.dispatchIntent` (`xray_vm_bridge.dart:264-274`) discards `'pending'`, making async dispatches indistinguishable from synchronous completions.
- **Single-PR fix:** Teach `XrayVmBridge._decode()` to recognize `decoded['failure'] is Map<String, Object?>` and throw `ZfaMisuseError` with the failure's `code`/`message`; add optional `bool? pending` (or `bool pending = false`) to `$XrayIntentOutcome` and propagate `answer['pending'] == true`.

### 6. `XrayStoreQuery._predicates()` unconditionally rejects composite filters (`and`, `or`, `not`) advertised in `kXrayFilterOps`
- **Location:** `lib/src/mcp/xray_store_query.dart:15-31, 98-123` (`kXrayFilterOps`, `XrayStoreQuery._predicates`) vs `lib/src/app/xray_wire_helpers.dart:41-68`
- **Code:**
  ```dart
  // xray_store_query.dart:98-111
  static List<Map<String, Object?>> _predicates(Object? raw) {
    final entries = _maps(raw, 'where');
    for (final entry in entries) {
      final field = entry['field'];
      if (field is! String || !field.startsWith('/')) {
        throw ZfaMisuseError(
          '"where" entry ${jsonEncode(entry)} needs a field JSON pointer', ...);
      }
      final op = entry['op'];
      if (op is! String || !kXrayFilterOps.contains(op)) { ... }
  ```
- **Failure scenario:** `kXrayFilterOps` explicitly allows `'and'`, `'or'`, `'not'`, and the generated probe's `_matches()` (`xray_wire_helpers.dart:41-68`) implements `{"op": "and", "filters": [...]}`, `{"op": "or", "filters": [...]}`, and `{"op": "not", "filter": {...}}` with no `'field'` key. Calling `xray_query_store` with any `and`/`or`/`not` predicate is rejected client-side with `needs a field JSON pointer` before ever reaching the app.
- **Single-PR fix:** Validate `op` first in `_predicates`: for `'and'`/`'or'`, require `'filters'` as a non-empty list and recursively validate each child predicate; for `'not'`, require `'filter'` as a map and recursively validate it; require a `'/'`-prefixed `'field'` pointer only for leaf/nested ops.

### 7. `McpOutputWriter._realPath()` resolves relative symlink targets against the unresolved parent directory
- **Location:** `lib/src/mcp/mcp_output_writer.dart:88-95` (`McpOutputWriter._realPath`)
- **Code:**
  ```dart
  final type = FileSystemEntity.typeSync(normalized, followLinks: false);
  if (type == FileSystemEntityType.link) {
    final linkTarget = Link(normalized).targetSync();
    final next = p.isAbsolute(linkTarget)
        ? linkTarget
        : p.join(p.dirname(normalized), linkTarget);
    return _realPath(next, depth: depth + 1);
  }
  ```
- **Failure scenario:** Suppose `<root>/sub` is a symlink to `/outside/deep`, and `/outside/deep/link` is a relative symlink `../secret.dart` (real target `/outside/secret.dart`). Calling `writeIfRequested({'outputPath': 'sub/link'}, code)`:
  1. `lstat` follows `sub` and reports `type == link` for `<root>/sub/link`; `readlink` returns `'../secret.dart'`.
  2. Line 93 joins against the *unresolved* parent: `p.join('<root>/sub', '../secret.dart')` = `'<root>/sub/../secret.dart'`.
  3. The recursive `_realPath` immediately runs `p.normalize`, collapsing `sub/..` lexically to `'<root>/secret.dart'`.
  4. `_confinedPath` accepts `'<root>/secret.dart'` as inside `<root>` and writes to `<root>/secret.dart` instead of refusing the escaping symlink (and for a legitimate in-tree symlink chain `alias -> a/b`, `a/b/link -> ../out.dart`, silently writes to `<root>/out.dart` instead of `<root>/a/out.dart`).
- **Single-PR fix:** Resolve the parent before joining relative symlink targets:
  ```dart
  final next = p.isAbsolute(linkTarget)
      ? linkTarget
      : p.join(await _realPath(p.dirname(normalized), depth: depth), linkTarget);
  ```

### 8. `zfa -C <dir> mcp` silently drops `context.cwd`, `TestCapability` ignores `workingDirectory`, and `handleHttp()` violates its empty-body contract
- **Location:** `lib/src/cli/mcp_command.dart:37-49`, `lib/src/mcp/zfa_mcp_server.dart:92-99`, `lib/src/mcp/mcp_transports.dart:67-79`
- **Code:**
  ```dart
  // mcp_command.dart:47
  await serve(input: input, output: output, xray: xray);

  // zfa_mcp_server.dart:92-99
  _workingDirectory = workingDirectory ?? Directory.current,
  _capabilities = capabilities ?? [
    ArchCapability(registry: registry),
    CodeCapability(),
    TestCapability(), // repoRoot defaults to '.', ignores _workingDirectory!
    XrayCapability(bridge: xray),
  ]

  // mcp_transports.dart:67-79
  /// Handles one Streamable-HTTP/SSE POST body, returning the JSON text to send
  /// back, or `null` for a notification (an empty body MUST NOT be answered).
  Future<String?> handleHttp(ZfaMcpServer server, String body) async {
    final response = await server.handleRaw(body);
    return response == null ? null : jsonEncode(response);
  }
  ```
- **Failure scenario:**
  1. `zfa -C /path/to/project mcp` never forwards `context.cwd` to `ZfaMcpServer(workingDirectory: ...)`; all durable tools and `McpOutputWriter` confinement run against the process cwd instead of `-C`.
  2. Even when `ZfaMcpServer(workingDirectory: dir)` is constructed directly, `TestCapability` ignores `workingDirectory` and defaults `repoRoot` to `'.'`.
  3. `handleHttp(server, '')` (or whitespace) returns a `-32700 parse error` JSON string instead of `null`, violating both its doc contract and parity with `serve()` (`mcp_transports.dart:39`).
- **Single-PR fix:** In `mcpCommand`, pass `server: ZfaMcpServer(xray: xray, workingDirectory: context.cwd == null ? null : Directory(context.cwd!))` to `serve(...)`; pass `repoRoot: _workingDirectory.path` to `TestCapability` in `ZfaMcpServer`; return `null` early in `handleHttp` when `body.trim().isEmpty`.

### 9. `McpDurableTools.proofCheck()` lets `ArgumentError` escape as `-32603 Internal Error`, and `zfa_generate_usecase` schema omits 8 supported fields
- **Location:** `lib/src/mcp/mcp_durable_tools.dart:186-201` (`McpDurableTools.proofCheck`), `lib/src/mcp/mcp_tool_descriptors.dart:141-235` vs `lib/src/mcp/mcp_spec_parsers.dart:64-127`
- **Code:**
  ```dart
  // mcp_durable_tools.dart:190-192 (no try/catch!)
  final args = McpToolArguments.mapOf(rawArguments);
  final strict = McpToolArguments.optionalBool(args, 'strict');
  ```
- **Failure scenario:** Calling `zfa_proof_check` with `{"strict": "true"}` throws `ArgumentError`, which escapes to `ZfaMcpServer.handle`'s catch-all (`zfa_mcp_server.dart:182`), logs `zfa_mcp: internal error on tools/call` to stderr, and returns wire-level JSON-RPC `-32603 Internal Error` instead of an `isError` `invalid_arguments` tool result. Meanwhile, `McpToolDescriptors.generateUseCase()` omits 8 parameters that `McpSpecParsers.useCaseSpec()` actively parses (`registryHelperName`, `decodeInitialInputExpression`, `encodeInitialInputExpression`, `decodeFinalOutputExpression`, and per-phase `decodeInputExpression`, `encodeInputExpression`, `decodeOutputExpression`, `encodeOutputExpression`), hiding durable codec customization from MCP clients.
- **Single-PR fix:** Wrap `proofCheck` argument parsing in `try { ... } on ArgumentError catch (error)` returning `McpToolResult.failure({'code': 'invalid_arguments', 'message': error.message})`; add the 8 missing string properties to `McpToolDescriptors.generateUseCase()`.

### 10. `ArchCapability`'s `zfa_make` is a non-functional stub colliding with `zuraffa_make` on the same MCP server
- **Location:** `lib/src/mcp/capabilities/arch_capability.dart:51-61, 98-115` (`ArchCapability._make`)
- **Code:**
  ```dart
  Map<String, Object?> _make(Map<String, Object?> arguments) {
    final planned = <String>[];
    final entity = arguments['entity'];
    if (entity is Map<String, Object?>) planned.add('entity');
    final service = arguments['service'];
    if (service is Map<String, Object?>) planned.add('service');
    final provider = arguments['provider'];
    if (provider is Map<String, Object?>) planned.add('provider');
    ...
    return {'capability': 'make', 'operations': planned};
  }
  ```
- **Failure scenario:** `ZfaMcpServer` advertises both `zuraffa_make` (real transactional `runMake`) and `zfa_make` ("Plan a whole v8 architecture stack (entity + service + provider) in one call and report the planned operations"). Calling `zfa_make` with `{"entity": {"garbage": 1}}` never validates fields and never calls `EntityPlugin`/`ServicePlugin`/`ProviderPlugin` — it simply echoes `{"capability": "make", "operations": ["entity"]}` with zero planned file paths. (Note: `test/mcp/capabilities/arch_capability_test.dart:55-64` currently asserts this stub return shape.)
- **Single-PR fix:** Wire `ArchCapability._make` to actually build and `plan()` `EntityPlugin`/`ServicePlugin`/`ProviderPlugin` via `CodeCapability` (like `TestCapability._proof` already does) and return real planned file paths — or deprecate/remove `zfa_make` in favor of `zuraffa_make`, updating `arch_capability_test.dart`.

### 11. `zfa init <app> --with-flutter` runs `dart pub get`/`dart run build_runner` instead of `flutter`, and `init` swallows child output on failure
- **Location:** `lib/src/cli/init_command.dart:111-126` (`_run`)
- **Code:**
  ```dart
  for (final step in const <List<String>>[
    ['pub', 'get'],
    ['run', 'build_runner', 'build'],
  ]) {
    final result = await processes.run(
      resolveDartExecutable(),
      step,
      workingDirectory: appDir.path,
    );
    if (result.exitCode != 0) {
      context.stderr
        ..writeln('`dart ${step.join(' ')}` failed (exit ${result.exitCode})')
        ..writeln(
          ExitProtocol.fixLine('fix the failing step above and re-run'),
        );
      return ExitProtocol.failure;
    }
  }
  ```
- **Failure scenario:**
  1. When `--with-flutter` is set, `scaffold.dart` writes `flutter: sdk: flutter` and `flutter_test: sdk: flutter` to `pubspec.yaml`. Running `dart pub get` (instead of `flutter pub get` via `resolveFlutterExecutable()`, as `verify_command.dart:55` does) fails whenever `FLUTTER_ROOT` is not exported in the shell (`Flutter users should use flutter pub instead of dart pub`).
  2. When either `pub get` or `build_runner build` exits non-zero, `result.stdout` and `result.stderr` are discarded completely — yet the fix line tells the operator to `"fix the failing step above"`.
- **Single-PR fix:** Use `withFlutter ? resolveFlutterExecutable() : resolveDartExecutable()` (with `['pub', 'get']` and `withFlutter ? ['pub', 'run', 'build_runner', 'build'] : ['run', 'build_runner', 'build']` — or `dart` for `build_runner` once `flutter pub get` succeeds), print non-empty `result.stdout`/`result.stderr` to `context.stderr` (matching `verify_command.dart:64-69`), and use the actual tool label in the failure line.

### 12. `resolveDartExecutable()` returns `flutter_tester` under Flutter test runs, lacks Windows extensions, and `isFlutterProject()` regex mishandles valid pubspecs
- **Location:** `lib/src/cli/verify_command.dart:114-163` (`isFlutterProject`, `resolveFlutterExecutable`, `resolveDartExecutable`) + `lib/src/cli/binary_staleness.dart:33-36` (`isVmExecutableName`)
- **Code:**
  ```dart
  // binary_staleness.dart:33-36
  bool isVmExecutableName(String basename) {
    final base = basename.toLowerCase();
    return base.startsWith('dart') || base == 'flutter_tester';
  }
  // verify_command.dart:145-147
  String resolveDartExecutable() {
    final resolved = Platform.resolvedExecutable;
    if (isVmExecutableName(p.basename(resolved))) return resolved;
  ```
  ```dart
  // verify_command.dart:114-121
  bool isFlutterProject(String base) {
    final pubspec = File(p.join(base, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return false;
    return RegExp(
      r'^\s*flutter:\s*(#.*)?$[\s\S]*?^\s*sdk:\s*flutter\s*$',
      multiLine: true,
    ).hasMatch(pubspec.readAsStringSync());
  }
  ```
- **Failure scenario:**
  1. When `resolveDartExecutable()` is called inside a `flutter test` process (`flutter_tester`), `isVmExecutableName('flutter_tester')` returns `true`, so `zfa init`, `zfa verify`, and `zfa make --check` (`check_sandbox.dart:165,197`) attempt to spawn `flutter_tester pub get` / `flutter_tester analyze`.
  2. On Windows, `FLUTTER_ROOT/bin/dart` and `FLUTTER_ROOT/bin/flutter` lack `.exe`/`.bat` suffixes, so `File(candidate).existsSync()` fails.
  3. `isFlutterProject` returns `false` for `sdk: flutter # pinned` (trailing comment) and for a package declaring only `dev_dependencies: flutter_test: sdk: flutter` (causing `verify` to run `dart test`, which cannot execute `flutter_test`).
- **Single-PR fix:** Check `p.basename(resolved).toLowerCase().startsWith('dart')` (not `flutter_tester`) in `resolveDartExecutable()`; use `Platform.isWindows ? 'dart.exe' : 'dart'` and `Platform.isWindows ? 'flutter.bat' : 'flutter'`; parse `pubspec.yaml` with `loadYaml` in `isFlutterProject` checking both `dependencies` and `dev_dependencies` for any map entry with `sdk == 'flutter'`.

### 13. `proof_header_skew.dart` prescribes a nonexistent `zfa make --regenerate` command and ignores Dart pub workspace `pubspec.lock`
- **Location:** `lib/src/cli/proof_header_skew.dart:75-95` (`ProofHeaderSkewReportDiagnostic.diagnostic`), `122` (`checkProofHeaderSkew`), `180-185` (`lockedCoreVersion`)
- **Code:**
  ```dart
  // proof_header_skew.dart:83-85 & 91-92
  '--> fix: run `dart pub upgrade zuraffa_core` so pubspec.lock resolves '
      'the header kernel, then `zfa make --regenerate` (or '
      '`zfa self-host emit`) if the artifacts are stale',
  ...
  // proof_header_skew.dart:122, 180-181
  final lockedVersion = _lockedCoreVersion(File(p.join(root, 'pubspec.lock')));
  ```
- **Failure scenario:**
  1. `zfa make` has no `--regenerate` flag (`lib/src/cli/make_command.dart:64-120`); following the `--> fix:` instruction exits `2` (`Could not find an option named "--regenerate"`).
  2. In any Dart pub workspace (including workspaces emitted by `zfa plugin create`), `dart pub get` writes `pubspec.lock` at the workspace root, not in `packages/<member>/pubspec.lock`. Running `zfa verify` or `zfa app` inside a workspace member finds no lockfile (`lockedVersion == null`) and fails with exit `3` (`proof.v2 headers found but pubspec.lock has no resolved zuraffa_core version`).
- **Single-PR fix:** Replace `zfa make --regenerate` with a real command (`zfa make --force --from chain.yaml` / `zfa app --force` / `zfa self-host emit`) and update `proof_header_skew_test.dart` + `verify_command_test.dart`; walk parent directories for `pubspec.lock` when `<root>/pubspec.yaml` declares `resolution: workspace` (stopping at the enclosing workspace root).

### 14. `zfa app --migrate` mutates `.zfa.json` before conflict/validation checks, prints `composing` before conflict refusal, and `_pubspecName` breaks on quoted/commented pubspecs
- **Location:** `lib/src/cli/app_command.dart:134-143`, `204-248`, `292-300`
- **Code:**
  ```dart
  // app_command.dart:134-142 (writes .zfa.json BEFORE planning/conflict checks!)
  document = ZfaJsonMigration(
    name: projectName,
    packageMode: packageMode,
  ).migrate(document);
  if (!dryRun) {
    manifestFile.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(document),
    );
  }
  ...
  // app_command.dart:204-248 (prints "composing" / JSON BEFORE checking existing && !force)
  if (json) { context.stdout.writeln(jsonEncode(...)); }
  else { context.stdout.writeln('composing ...'); }
  if (dryRun) return ExitProtocol.success;
  ...
  if (existing.isNotEmpty && !force) { ... return ExitProtocol.conflict; }
  ```
- **Failure scenario:**
  1. Running `zfa app --migrate` (without `--force`) on a v7 project requires `pubspec.yaml` to exist (line 121), so `operations` always collides with `pubspec.yaml` at line 239 and exits `4` — *after* line 139 already overwrote `.zfa.json` on disk (and even if `AppManifest.parse` or `mergeAppPubspec` subsequently fails, violating the comment on line 250 about leaving the tree untouched).
  2. On any conflict exit (`4`), stdout has already emitted `composing <name>:` or `{"dryRun":false,...}` as if composition succeeded.
  3. `_pubspecName` (`app_command.dart:295-299`) uses `RegExp(r'^name:\s*([A-Za-z0-9_]+)\s*$', multiLine: true)`, returning `null` for valid YAML `name: "my_app"` or `name: my_app # comment`.
- **Single-PR fix:** Defer writing the migrated `.zfa.json` and emitting non-dry-run stdout until after conflict checks and `mergeAppPubspec` succeed (folding `.zfa.json` into the atomic `writes` list); parse `pubspec.yaml` with `loadYaml` in `_pubspecName`.

### 15. `zfa doctor --strict` (and `zfa audit --strict`) never forwards `strict` to `ProofChainRunner` and silently drops `proof.warnings` (`ZFA009`)
- **Location:** `lib/src/commands/doctor_command.dart:71-72` (`runDoctorChecks`, shared by `audit_command.dart:40`)
- **Code:**
  ```dart
  final proof = ProofChainRunner(root: base).run();
  context.stdout.writeln(proof.report);

  final skew = SkewContract(root: base, strict: strict).run();
  ```
- **Failure scenario:** Unlike `#2051` (which is `proof_command.dart`), `doctor_command.dart` passes `strict` to `SkewContract`, `PathShadow`, migration findings, and CI health, **but omits `strict: strict` on `ProofChainRunner(root: base)`**. Worse, `ProofChainRunner.run()` omits `warnings` from `proof.report` (`proof_chain_runner.dart:194-199`), and `doctor_command.dart` never prints `proof.warnings`. A project with a `ZFA009` non-deterministic durable task identity prints `proof: OK` and exits `0` under both `zfa doctor --strict` and `zfa audit --strict`.
- **Single-PR fix:** Change line 71 to `ProofChainRunner(root: base, strict: strict).run()` and print each warning in `proof.warnings` (`context.stderr.writeln('proof: warning: ${w.reportLine}')`) when non-empty.

### 16. `ZfaExecutable._compileCached` double-prefixes relative `candidate`/`tmpDir` under `workingDirectory`, breaks Windows `.exe` detection, and leaks pipe futures on timeout
- **Location:** `lib/src/cli/zfa_executable.dart:220-339` (`ZfaExecutable._compileCached`)
- **Code:**
  ```dart
  // zfa_executable.dart:235, 264-292, 328
  final exePath = p.join(slotDir.path, 'bin', artifactStem);
  ...
  final argv = ['dart', 'build', 'cli', '--target', candidate, '--output', tmpDir.path];
  child = await processManager.start(
    argv.first, argv.skip(1).toList(), workingDirectory: sourceRoot,
  );
  final stdoutText = child.stdout.transform(utf8.decoder).join();
  final stderrText = child.stderr.transform(utf8.decoder).join();
  final exitCode = await child.exitCode.timeout(budget);
  ...
  final builtExe = File(p.join(builtDir.path, 'bin', artifactStem));
  ```
- **Failure scenario:**
  1. Calling `ZfaExecutable.ensureCompiled('packages/codegen/bin/zfa.dart')` (any relative path not rooted at `.`) derives `sourceRoot = 'packages/codegen'` and relative `tmpDir.path = 'packages/codegen/.dart_tool/...'`, then spawns `dart build cli --target packages/codegen/bin/zfa.dart --output packages/codegen/.dart_tool/...` with `workingDirectory: 'packages/codegen'`, which double-prefixes both paths to `packages/codegen/packages/codegen/...` and fails.
  2. On Windows, `dart build cli` emits `bundle/bin/<stem>.exe`, so `builtExe.existsSync()` (line 329) always fails.
  3. On `TimeoutException`, `stdoutText`/`stderrText` use strict `utf8.decoder` and are never awaited/cancelled (risking unhandled zone errors), and `timedOut.kill()` sends only SIGTERM without SIGKILL escalation — even though `ZfaProcessManager.run(..., timeout: budget)` already implements SIGTERM→SIGKILL, `allowMalformed: true`, and `_PipeCapture.cancel()`.
- **Single-PR fix:** Canonicalize `candidate` and `sourceRoot` with `p.normalize(p.absolute(...))` at the entry of `_compileCached`; append `Platform.isWindows ? '.exe' : ''` to `artifactName`; replace the manual `start`+timeout block with `processManager.run(resolveDartExecutable(), argv.skip(1).toList(), workingDirectory: sourceRoot, timeout: budget)` (or attach `.catchError((_) => '')` and cancel subscriptions if `start` must stay for test fakes).

### 17. `zfa -C <relative-dir> test --matrix --run` double-prefixes the test path passed to `flutter test` and emits a cwd-relative `goldenDirectory`
- **Location:** `lib/src/commands/test_command.dart:99-128` (`testCommand`)
- **Code:**
  ```dart
  final base = context.cwd ?? '.';
  final output = _outputPath(results, test);
  final resolvedOutput = p.isAbsolute(output) ? output : p.join(base, output);
  ...
  goldenDirectory: results['goldens'] == true
      ? '${p.dirname(resolvedOutput)}/goldens'
      : null,
  ...
  run = processes.runSync('flutter', <String>[
    'test',
    resolvedOutput,
  ], workingDirectory: base);
  ```
- **Failure scenario:** Running `zfa -C apps/demo test --matrix --screen ... --registry ... --registry-class ... --run` sets `base = 'apps/demo'` and `resolvedOutput = 'apps/demo/test/foo_matrix_test.dart'`, writes the file to `apps/demo/test/foo_matrix_test.dart`, and then spawns `flutter test apps/demo/test/foo_matrix_test.dart` with `workingDirectory: 'apps/demo'`, causing Flutter to look for `apps/demo/apps/demo/test/foo_matrix_test.dart` (file not found). With `--goldens`, `goldenDirectory` is likewise written as `'apps/demo/test/goldens'` instead of `'test/goldens'` or an absolute path.
- **Single-PR fix:** Normalize `final base = p.normalize(p.absolute(context.cwd ?? '.'));` (so `resolvedOutput` is absolute, or pass `p.relative(resolvedOutput, from: base)` to `flutter test` and `goldenDirectory`).

### 18. Relative path options in `plugin`, `self-host`, and `migrate` ignore global `-C <dir>`, and `plugin create` does not validate `--name`
- **Location:** `lib/src/cli/plugin_command.dart:64-79, 102-106, 147-150`, `lib/src/commands/self_host_command.dart:141-163`, `lib/src/commands/migrate_command.dart:35, 98`
- **Code:**
  ```dart
  // plugin_command.dart:64-79
  final name = results['name'] as String?;
  if (name == null || name.trim().isEmpty) {
    throw CliUsageException('plugin create needs --name <plugin>');
  }
  ...
  final output = (results['output'] as String?) ?? root ?? context.cwd ?? Directory.current.path;

  // self_host_command.dart:159-163
  final zuraffaDir = results['zuraffa'] as String? ?? p.join(context.cwd ?? '.', 'zuraffa');
  ```
- **Failure scenario:** Because `CliRunner` never chdirs for `-C <dir>`, `zfa -C /tmp/work plugin create --name share --output sub`, `zfa -C /tmp/work self-host emit --zuraffa z`, and `zfa -C /tmp/work migrate --path lib` all resolve the relative option against `Directory.current` instead of `/tmp/work`. Additionally, `plugin create --name "123-bad"` or `--name "../../escape"` passes validation and emits invalid Dart class/package names or path-traversal directories (`packages/../../escape`).
- **Single-PR fix:** Introduce a shared helper `resolvePath(String? explicit, String base)` (`explicit == null ? base : (p.isAbsolute(explicit) ? explicit : p.join(base, explicit))`) across `plugin_command`, `self_host_command`, and `migrate_command`; validate `plugin create --name` with `isValidAppName` (from `scaffold.dart`, or a shared `isValidPackageName`).

### 19. `SkewContract._resolvePackages()` parses every transitive dependency's `pubspec.yaml`, `SkewContract.run()` drops `unavailable` findings when `skewed` is non-empty, and 4 duplicated `package_config`/`pubspec` readers share `%20`/Windows/YAML bugs
- **Location:** `lib/src/skew/skew_contract.dart:196-201, 252-263`, `lib/src/skew/package_config_reader.dart:104-113`, `lib/src/cli/version_command.dart:75-128`, `lib/src/commands/self_host_command.dart:358-398`, `lib/src/commands/migrate_command.dart:195-218`
- **Code:**
  ```dart
  // skew_contract.dart:257-262
  final resolved = <String, Version>{};
  for (final entry in config.packages) {
    final version = ZfaPubspec.load(entry.root).version;
    if (version != null) resolved[entry.name] = version;
  }
  // package_config_reader.dart:104-113
  if (rootUri.startsWith(filePrefix)) {
    final decoded = Uri.decodeComponent(rootUri.substring(filePrefix.length));
    final path = Uri.file(decoded).toFilePath();
    return p.normalize(p.isAbsolute(path) ? path : p.join(configDir, path));
  }
  return p.normalize(
    p.isAbsolute(rootUri) ? rootUri : p.join(configDir, rootUri),
  );
  ```
- **Failure scenario:**
  1. `SkewContract._resolvePackages()` reads and YAML/semver-parses `pubspec.yaml` for **every** package in `package_config.json` (100–300+ transitive deps) instead of only the 5 `SkewLayer` packages. Any unrelated transitive dep with an invalid/non-semver version or malformed YAML throws `FormatException`/`YamlException` and crashes `zfa doctor`, `zfa audit`, and `zfa proof skew` with exit `1`.
  2. When a tree has both a skewed layer and an unavailable required layer, `SkewContract.run()` (`skew_contract.dart:196-201`) returns only `skewed`, dropping `unavailable` from the report.
  3. `_resolveRootUri` (copy-pasted in `package_config_reader.dart`, `version_command.dart`, `self_host_command.dart`) never percent-decodes relative `rootUri`s (`../my%20pkg` fails despite the doc on `package_config_reader.dart:100`) and breaks on Windows `file:///C:/...` (`substring('file://'.length)` yields `'/C:/...'`, which `Uri.file('/C:/...', windows: true).toFilePath()` turns into `'\C:\...'`).
  4. `version_command.dart:_readVersion` keeps inline comments (`version: 8.0.0 # dev` → `'8.0.0 # dev'`) and misses `version : 8.0.0`; `migrate_command.dart:_resolvedZuraffaMajor` returns `null` for quoted `version: "7.6.1"`.
- **Single-PR fix:** Filter `_resolvePackages()` to `{for (final l in SkewLayer.values) l.package}`; include `unavailable` items in the refusal report when `skewed.isNotEmpty`; fix `ZfaPackageConfig._resolveRootUri` using `Uri.directory(configDir).resolve(rootUri).toFilePath()` (handling `file://` percent-encoding and Windows drives); replace the hand-rolled readers in `version_command.dart`, `self_host_command.dart`, and `migrate_command.dart` with `ZfaPackageConfig.load` + `ZfaPubspec.load`.

### 20. `make_command` crashes with `RangeError` on option tokens after `--`, and `CliCommand.run` mis-slices argv when a parent option value matches the subcommand name
- **Location:** `lib/src/cli/make_command.dart:148-186` (`_run`) and `lib/src/cli/zfa_command.dart:147-151` (`CliCommand.run`)
- **Code:**
  ```dart
  // make_command.dart:151-166
  case '--then':
    i++;
    steps.add(_stepFrom(argv[i]));
  ...
  case '--spec':
    i++;
    _bindSpec(steps, argv[i], base);

  // zfa_command.dart:147-150
  return nested.run([
    ..._inheritedTokens(results, parser, nested),
    ...args.sublist(args.indexOf(results.rest.first) + 1),
  ], context);
  ```
- **Failure scenario:**
  1. `ArgParser` accepts POSIX `--`, leaving `--` and everything after it in `results.arguments`. Running `zfa make entity:Product -- --spec` (or `-- --then`, `-- --from`, `-- --persistence`) hits `i++; argv[i]` past the end of `argv`, crashing with an uncaught `RangeError` (exit `1` + stack trace instead of `CliUsageException` exit `2`).
  2. Calling `selfHostCommand().run(['--zuraffa', 'verify', 'verify', '--strict'], ctx)` or `proofCommand().run(['--app', 'check', 'check'], ctx)` computes `args.indexOf('verify')` = `1` (matching the `--zuraffa` option *value* instead of the subcommand at index `2`), forwarding `['verify', '--strict']` to `verify` and failing with `unexpected argument "verify"`.
- **Single-PR fix:** In `make_command.dart`, stop treating tokens as flags after `'--'` (treat remaining tokens as positional steps) and guard `i + 1 < argv.length` with `CliUsageException`; in `zfa_command.dart`, locate the subcommand index by walking `args` skipping option values (or via `results.rest.skip(1)` when no child-only flags follow, or parsing with a subcommand-aware `ArgParser.addCommand`).

### 21. `CiHealth` regex/substring checks misgrade quoted `uses:` SHAs, commented callers, and quoted/spaced `mode: diff`
- **Location:** `lib/src/commands/ci_health.dart:118-155` (`CiHealth.findings`) and `220-234` (`CiHealth._auditWorkflow`)
- **Code:**
  ```dart
  // ci_health.dart:118-119, 151
  const ciCaller = 'arrrrny/zuraffa_ci/.github/workflows/';
  if (!workflows.values.any((text) => text.contains(ciCaller))) { ... }
  ...
  } else if (!mutationCallers.any((text) => text.contains('mode: diff'))) { ... }

  // ci_health.dart:220-226
  for (final match in RegExp(r'^\s*-?\s*uses:\s*(\S+)', multiLine: true).allMatches(text)) {
    final action = match.group(1)!;
    if (action.startsWith('./') || action.startsWith('docker://')) continue;
    if (!RegExp(r'@[0-9a-f]{40}$').hasMatch(action)) { ... }
  ```
- **Failure scenario:**
  1. Valid YAML `uses: "actions/checkout@<40-hex>"` or `uses: 'arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml@<40-hex>'` leaves the trailing quote in `action`, so `@[0-9a-f]{40}$` falsely reports it as unpinned.
  2. Valid YAML `mode: 'diff'`, `mode: "diff"`, or `mode:  diff` fails `text.contains('mode: diff')` and falsely reports `does not run the gate in diff mode`.
  3. Commented-out workflow lines (`# uses: arrrrny/zuraffa_ci/.github/workflows/...`) falsely satisfy `text.contains(ciCaller)` / `text.contains(mutationCaller)` / `text.contains('mode: diff')`.
- **Single-PR fix:** Parse each workflow file with `loadYaml` (already imported in `ci_health.dart`!) and inspect `jobs.<id>.uses`, `jobs.<id>.with.mode`, `jobs.<id>.steps[].uses`, and top-level/job `permissions` structurally instead of raw `contains`/regex matching.

### 22. `ci_scaffold.dart` `hooks/pre_push.sh` forwards Git's `<remote-name> <remote-url>` arguments straight to `scripts/local_ci.sh`
- **Location:** `lib/src/ci/ci_scaffold.dart:196, 207-208, 253` (`_localCiScript`, `_installHooksScript`, `_prePushHook`)
- **Code:**
  ```bash
  # ci_scaffold.dart:253 (_prePushHook, copied to .git/hooks/pre-push by install_hooks.sh:208)
  exec sh scripts/local_ci.sh "$@"

  # ci_scaffold.dart:196 (_localCiScript)
  exec dart run zuraffa_ci:local_ci "$@"
  ```
- **Failure scenario:** Git invokes `.git/hooks/pre-push` with two positional arguments: `$1` = remote name (e.g. `origin`) and `$2` = remote URL (e.g. `git@github.com:org/repo.git`). Forwarding `"$@"` passes Git's remote name and URL as CLI arguments into `dart run zuraffa_ci:local_ci origin git@github.com:...`, which are never valid `local_ci` options.
- **Single-PR fix:** Change line 253 of `ci_scaffold.dart` from `exec sh scripts/local_ci.sh "$@"` to `exec sh scripts/local_ci.sh` (drop `"$@"` in the `pre-push` hook while keeping `"$@"` in `scripts/local_ci.sh` for manual CLI flags).

