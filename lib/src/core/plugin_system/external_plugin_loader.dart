/// External-plugin discovery: the `zfa.yaml` manifest and the stdio JSON-RPC
/// contract behind it.
///
/// `package:extension_discovery` was considered and declined (issue #165): it
/// resolves Dart packages through `package_config`, but a zfa plugin is an
/// out-of-process executable that need not be a Dart package, so `zfa.yaml`
/// plus the wire-level `pluginApiVersion` handshake is the unit that fits.
library;

import 'dart:async';
import 'dart:convert';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/zfa_plugin_contract.dart';
import 'package:yaml/yaml.dart';

part 'external_plugin_loader.zorphy.dart';

/// One external plugin entry in `zfa.yaml`.
///
/// A plugin is launched as its own process ([command] + [arguments]) and speaks
/// the [ZfaPluginContract] over stdio JSON-RPC (pluginApiVersion
/// [zfaPluginApiVersion]). The host never imports the plugin's
/// code — discovery is purely the manifest plus the wire contract.
@ZorphyValue()
class $ExternalPluginConfig {
  /// A plugin with [id], launched via [command] and [arguments].
  const $ExternalPluginConfig({
    required this.id,
    required this.command,
    this.arguments = const [],
  });

  /// The plugin's stable id.
  final String id;

  /// The executable that starts the plugin process.
  final String command;

  /// Extra arguments passed to [command].
  final List<String> arguments;
}

/// Reads an [ExternalPluginConfig] from [json], refusing a missing id or
/// command.
///
/// A missing or non-string `id`/`command` throws a [ZfaMisuseError] whose
/// fix hint names the offending field, so a bad `zfa.yaml` entry is
/// actionable rather than a bare cast error.
ExternalPluginConfig externalPluginConfigFromJson(Map<String, Object?> json) {
  final id = json['id'];
  if (id is! String || id.isEmpty) {
    throw ZfaMisuseError(
      'external plugin entry has no string "id"',
      fixHint:
          'each zfa.yaml plugins entry needs a non-empty string "id" '
          '(e.g. "- id: zfa.forms")',
    );
  }
  final command = json['command'];
  if (command is! String || command.isEmpty) {
    throw ZfaMisuseError(
      'external plugin "$id" has no string "command"',
      fixHint:
          'each zfa.yaml plugins entry needs a string "command" to launch '
          'the plugin process (e.g. "command: zfa-forms")',
    );
  }
  final rawArguments = json['arguments'];
  final arguments = <String>[];
  if (rawArguments != null) {
    if (rawArguments is! List) {
      throw ZfaMisuseError(
        'external plugin "$id" has a non-list "arguments"',
        fixHint:
            '"arguments" must be a list of strings '
            '(e.g. "arguments: [--stdio]")',
      );
    }
    for (final argument in rawArguments) {
      if (argument is! String) {
        throw ZfaMisuseError(
          'external plugin "$id" has a non-string argument',
          fixHint: 'every "arguments" entry must be a string',
        );
      }
      arguments.add(argument);
    }
  }
  return ExternalPluginConfig(id: id, command: command, arguments: arguments);
}

/// Reads the `plugins:` list from a `zfa.yaml` [document].
///
/// An absent or empty `plugins` key yields an empty list — a project with no
/// external plugins is valid, not an error. A malformed entry surfaces the
/// [ZfaMisuseError] from [externalPluginConfigFromJson] so the operator sees
/// which field to fix.
List<ExternalPluginConfig> discoverExternalPlugins(String document) {
  final Object? decoded;
  try {
    decoded = loadYaml(document);
  } on YamlException catch (error) {
    throw ZfaMisuseError(
      'zfa.yaml is not valid YAML: $error',
      fixHint: 'fix the YAML syntax in zfa.yaml',
    );
  }
  if (decoded is! YamlMap) {
    throw ZfaMisuseError(
      'zfa.yaml must be a YAML mapping',
      fixHint:
          'the top level of zfa.yaml must be a mapping with a "plugins" key',
    );
  }
  final plugins = decoded['plugins'];
  if (plugins == null) return const [];
  if (plugins is! YamlList) {
    throw ZfaMisuseError(
      'zfa.yaml "plugins" must be a list',
      fixHint: '"plugins" must be a list of {id, command, arguments} entries',
    );
  }
  final result = <ExternalPluginConfig>[];
  final seenIds = <String>{};
  for (final entry in plugins) {
    if (entry is! YamlMap) {
      throw ZfaMisuseError(
        'a zfa.yaml plugins entry is not a mapping',
        fixHint: 'each plugins entry must be a mapping with "id" and "command"',
      );
    }
    final Map<String, Object?> json;
    try {
      json = jsonDecode(jsonEncode(entry)) as Map<String, Object?>;
    } on JsonUnsupportedObjectError {
      throw ZfaMisuseError(
        'a zfa.yaml plugins entry is not JSON-encodable: it carries a YAML '
        'scalar the wire cannot represent (e.g. a date, a binary, or a '
        'non-string key)',
        fixHint:
            'replace non-string scalars in the plugins entry '
            '(dates, binaries) with plain strings',
      );
    }
    final config = externalPluginConfigFromJson(json);
    if (!seenIds.add(config.id)) {
      throw ZfaMisuseError(
        'zfa.yaml declares duplicate plugin id "${config.id}"',
        fixHint:
            'each plugin needs a unique "id" '
            '(e.g. rename the duplicate entry)',
      );
    }
    result.add(config);
  }
  return result;
}

/// The wire boundary to one plugin process.
///
/// [start] launches the process; [request] sends one JSON-RPC 2.0 request and
/// returns its `result`; [close] tears the process down. The loader depends on
/// this interface rather than `dart:io` directly, so a test drives it without
/// spawning a real process.
abstract class PluginTransport {
  /// Launches [command] with [arguments].
  Future<void> start(String command, List<String> arguments);

  /// Sends a JSON-RPC 2.0 [method] with [params] and returns its `result`.
  Future<Map<String, Object?>> request(
    String method,
    Map<String, Object?> params,
  );

  /// Releases the process and its streams.
  Future<void> close();
}

/// The stdio JSON-RPC method a plugin answers with its contract.
const String kZfaPluginContractMethod = 'zfa/pluginContract';

/// Discovers [config]'s plugin, launches it, and returns its contract.
///
/// The loader starts the transport, issues one [kZfaPluginContractMethod]
/// request, decodes the reply through [zfaPluginContractFromJson] (which
/// refuses an unknown `pluginApiVersion` with a fix hint), and always closes
/// the transport — even when the contract is rejected.
Future<ZfaPluginContract> loadExternalPlugin(
  ExternalPluginConfig config, {
  PluginTransport? transport,
  ZfaProcessManager? processManager,
}) async {
  final channel =
      transport ??
      _StdioPluginTransport(processManager ?? kLocalZfaProcessManager);
  try {
    await channel.start(config.command, config.arguments);
    final reply = await channel.request(kZfaPluginContractMethod, const {});
    return zfaPluginContractFromJson(reply);
  } finally {
    await channel.close();
  }
}

/// A [PluginTransport] that speaks JSON-RPC 2.0 over a child process's stdio.
class _StdioPluginTransport implements PluginTransport {
  _StdioPluginTransport(this._processManager);

  final ZfaProcessManager _processManager;
  ZfaProcess? _process;
  Stream<String>? _lines;

  /// A bounded tail of the plugin's stderr, kept for diagnostics.
  ///
  /// Draining stderr is not optional: a plugin that writes more than the OS
  /// pipe buffer (~64KB) before answering would otherwise block on that write
  /// and never emit its reply. The tail is capped so a chatty plugin cannot
  /// grow it without bound.
  final List<String> _stderrLines = [];
  static const int _maxStderrLines = 20;

  /// The id of the next JSON-RPC request; the plugin echoes it in its reply,
  /// pairing replies to requests.
  int _nextId = 1;

  /// The largest stdout line accepted before it is refused as malformed.
  ///
  /// The cap counts UTF-16 characters of the fully buffered line: the line
  /// splitter materializes the whole line before this check runs, so the bound
  /// applies after buffering and limits what is parsed, not peak memory.
  static const int _maxStdoutLineCharacters = 4 * 1024 * 1024;

  /// How long a reply still in the pipe waits after the process exit before
  /// the exit counts as a premature answer, so a reply flushed just before
  /// exit is not lost to an exit-vs-stdout race.
  static const Duration _replyFlushGrace = Duration(milliseconds: 50);

  @override
  Future<void> start(String command, List<String> arguments) async {
    final process = await _processManager.start(command, arguments);
    _process = process;
    // Subscribe before any request is written: a one-shot `.first` read can
    // miss a line the plugin emits and flushes the moment it sees the request.
    _lines = process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .asBroadcastStream();
    // Always drain stderr — an unread pipe deadlocks a chatty plugin — and keep
    // the last few lines so a crash can be reported with its real cause.
    process.stderr
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          _stderrLines.add(line);
          if (_stderrLines.length > _maxStderrLines) {
            _stderrLines.removeAt(0);
          }
        }, onError: (_) {});
  }

  String get _stderrTail => _stderrLines.join('\n');

  @override
  Future<Map<String, Object?>> request(
    String method,
    Map<String, Object?> params,
  ) async {
    final process = _process;
    final lines = _lines;
    if (process == null || lines == null) {
      throw ZfaMisuseError(
        'plugin transport used before start',
        fixHint: 'call start() before request()',
      );
    }
    final request = jsonEncode({
      'jsonrpc': '2.0',
      'id': _nextId,
      'method': method,
      'params': params,
    });
    final requestId = _nextId;
    _nextId++;

    // Subscribe before writing so the reply line cannot be missed, and hold the
    // subscription so it can be cancelled when this request settles — a
    // `.first` on a broadcast stream leaves the subscription pending on timeout.
    final done = Completer<String>();
    final subscription = lines.listen(
      (line) {
        if (done.isCompleted) return;
        if (line.length > _maxStdoutLineCharacters) {
          done.completeError(
            ZfaMisuseError(
              'plugin "$method" reply line is ${line.length} characters, '
              'over the $_maxStdoutLineCharacters-character cap',
              fixHint:
                  'keep the plugin\'s JSON-RPC replies under '
                  '$_maxStdoutLineCharacters characters per line',
            ),
          );
          return;
        }
        done.complete(line);
      },
      onDone: () {
        if (!done.isCompleted) {
          done.completeError(
            ZfaMisuseError(
              'plugin "$method" closed stdout without answering',
              fixHint:
                  'check the plugin command and its stderr; a healthy plugin '
                  'answers $method with a pluginApiVersion '
                  '$zfaPluginApiVersion contract before exiting',
            ),
          );
        }
      },
      onError: (Object error, StackTrace stack) {
        if (!done.isCompleted) done.completeError(error, stack);
      },
    );
    // A plugin that crashed or exited never answers; surface that as the real
    // cause instead of a generic 30s timeout. When the exit races a buffered
    // reply, the flush grace below lets the reply win.
    final exitFuture = process.exitCode.then((code) async {
      if (done.isCompleted) return;
      // The process may have exited before its last stdout line was delivered
      // by the pipe; give that line a short grace instead of failing early.
      await Future<void>.delayed(_replyFlushGrace);
      if (done.isCompleted) return;
      final tail = _stderrTail;
      done.completeError(
        ZfaMisuseError(
          'plugin "$method" exited with code $code before answering'
          '${tail.isEmpty ? '' : ' (stderr: $tail)'}',
          fixHint:
              'run the plugin command by hand to see why it exited; a healthy '
              'plugin answers $method with a '
              'pluginApiVersion $zfaPluginApiVersion contract',
        ),
      );
    });
    final timer = Timer(const Duration(seconds: 30), () {
      if (!done.isCompleted) {
        done.completeError(
          TimeoutException('plugin "$method" did not answer within 30s'),
        );
      }
    });

    try {
      await process.writeLine(request);
      final line = await done.future;
      final decoded = jsonDecode(line);
      if (decoded is! Map<String, Object?>) {
        throw ZfaMisuseError(
          'plugin "$method" reply is not a JSON object',
          fixHint: 'a plugin must answer with one JSON-RPC 2.0 response object',
        );
      }
      if (decoded['jsonrpc'] != '2.0') {
        throw ZfaMisuseError(
          'plugin "$method" reply has jsonrpc '
          '"${decoded['jsonrpc']}", not "2.0"',
          fixHint:
              'a plugin must speak JSON-RPC 2.0 '
              '("jsonrpc": "2.0") in every reply',
        );
      }
      if (decoded['id'] != requestId) {
        throw ZfaMisuseError(
          'plugin "$method" reply has id ${decoded['id']}, '
          'but the request carried id $requestId',
          fixHint:
              'a plugin must echo the request id in its reply; '
              'a mismatched id means two replies crossed',
        );
      }
      final error = decoded['error'];
      if (error != null) {
        throw ZfaMisuseError(
          'plugin "$method" returned an error: $error',
          fixHint:
              'fix the plugin so it answers $method with a contract result',
        );
      }
      final result = decoded['result'];
      if (result is! Map<String, Object?>) {
        throw ZfaMisuseError(
          'plugin "$method" result is not an object',
          fixHint:
              'the plugin result must be a pluginApiVersion '
              '$zfaPluginApiVersion contract object',
        );
      }
      return result;
    } finally {
      timer.cancel();
      await subscription.cancel();
      // `exitFuture` never throws (it guards on `done.isCompleted`), so it is
      // safe to leave it to settle on its own after the process closes.
      unawaited(exitFuture);
    }
  }

  @override
  Future<void> close() async {
    final process = _process;
    if (process == null) return;
    _process = null;
    // The process may already be gone; the outcome of closing its stdin is
    // deliberately dropped, and the bounded exit wait below is the teardown.
    process.closeStdin().ignore();
    // Bounded wait: a plugin that ignores stdin EOF must not hang the finally.
    await process.exitCode.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        process.kill();
        // Second bounded wait: a child that traps SIGTERM must not keep
        // close() pending forever; give up after a short grace rather than
        // waiting on an exit that never arrives. (The ZfaProcess seam only
        // carries a signal-free kill, so SIGKILL itself is unreachable here;
        // the bound is what guarantees close() terminates.)
        return process.exitCode.timeout(
          const Duration(seconds: 2),
          onTimeout: () => -1,
        );
      },
    );
  }
}
