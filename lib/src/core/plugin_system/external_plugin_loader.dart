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

import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/zfa_plugin_contract.dart';
import 'package:yaml/yaml.dart';

/// One external plugin entry in `zfa.yaml`.
///
/// A plugin is launched as its own process ([command] + [arguments]) and speaks
/// the [ZfaPluginContract] over stdio JSON-RPC (pluginApiVersion
/// [ZfaPluginContract.pluginApiVersion]). The host never imports the plugin's
/// code — discovery is purely the manifest plus the wire contract.
class ExternalPluginConfig {
  /// A plugin with [id], launched via [command] and [arguments].
  const ExternalPluginConfig({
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

  /// Reads a config from [json], refusing a missing id or command.
  ///
  /// A missing or non-string `id`/`command` throws a [ZfaMisuseError] whose
  /// fix hint names the offending field, so a bad `zfa.yaml` entry is
  /// actionable rather than a bare cast error.
  factory ExternalPluginConfig.fromJson(Map<String, Object?> json) {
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

  @override
  bool operator ==(Object other) =>
      other is ExternalPluginConfig &&
      other.id == id &&
      other.command == command &&
      _listEquals(other.arguments, arguments);

  @override
  int get hashCode => Object.hash(id, command, Object.hashAll(arguments));

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Reads the `plugins:` list from a `zfa.yaml` [document].
///
/// An absent or empty `plugins` key yields an empty list — a project with no
/// external plugins is valid, not an error. A malformed entry surfaces the
/// [ZfaMisuseError] from [ExternalPluginConfig.fromJson] so the operator sees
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
  for (final entry in plugins) {
    if (entry is! YamlMap) {
      throw ZfaMisuseError(
        'a zfa.yaml plugins entry is not a mapping',
        fixHint: 'each plugins entry must be a mapping with "id" and "command"',
      );
    }
    result.add(
      ExternalPluginConfig.fromJson(
        jsonDecode(jsonEncode(entry)) as Map<String, Object?>,
      ),
    );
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
/// request, decodes the reply through [ZfaPluginContract.fromJson] (which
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
    return ZfaPluginContract.fromJson(reply);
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
      'id': 1,
      'method': method,
      'params': params,
    });

    // Subscribe before writing so the reply line cannot be missed, and hold the
    // subscription so it can be cancelled when this request settles — a
    // `.first` on a broadcast stream leaves the subscription pending on timeout.
    final done = Completer<String>();
    final subscription = lines.listen(
      (line) {
        if (!done.isCompleted) done.complete(line);
      },
      onError: (Object error, StackTrace stack) {
        if (!done.isCompleted) done.completeError(error, stack);
      },
    );
    // A plugin that crashed or exited non-zero never answers; surface that as
    // the real cause instead of a generic 30s timeout.
    final exitFuture = process.exitCode.then((code) {
      if (!done.isCompleted) {
        final tail = _stderrTail;
        done.completeError(
          ZfaMisuseError(
            'plugin "$method" exited with code $code before answering'
            '${tail.isEmpty ? '' : ' (stderr: $tail)'}',
            fixHint:
                'run the plugin command by hand to see why it exited; a healthy '
                'plugin answers $method with a '
                'pluginApiVersion ${ZfaPluginContract.pluginApiVersion} contract',
          ),
        );
      }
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
              '${ZfaPluginContract.pluginApiVersion} contract object',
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
    try {
      await process.closeStdin();
    } catch (_) {
      // The process may already be gone; nothing to close.
    }
    // Bounded wait: a plugin that ignores stdin EOF must not hang the finally.
    try {
      await process.exitCode.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          process.kill();
          return process.exitCode;
        },
      );
    } catch (_) {
      // Best-effort teardown; never let close() throw.
    }
  }
}
