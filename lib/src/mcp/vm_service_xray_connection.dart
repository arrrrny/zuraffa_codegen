/// The `package:vm_service` half of the X-Ray bridge (ZCG-012, #63).
///
/// [XrayVmBridge] is pure: it decides WHAT to ask the app and how to read the
/// answer. [VmServiceXrayConnection] is the transport that actually asks — it
/// connects to the Dart VM service a running app prints, picks the app isolate,
/// and evaluates one probe expression in one of its libraries.
///
/// The VM service URI arrives exactly as `flutter run` (or `dart run
/// --enable-vm-service`) prints it — `http://127.0.0.1:PORT/TOKEN=/` — and is
/// upgraded to the WebSocket URI the protocol needs.
///
/// The connection is deliberately lazy: constructing it is free, so an MCP
/// server can be started before any app is up and the first `xray_*` call is
/// the one that connects. It targets a RUNNING app; a paused-at-start test
/// runner is not its lane.
library;

import 'dart:async';

import 'package:meta/meta.dart';
import 'package:vm_service/vm_service.dart' as vm;
import 'package:vm_service/vm_service_io.dart' as vm_io;
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

/// The WebSocket URI [VmServiceXrayConnection] connects to for a printed VM
/// service [dartUri].
///
/// `http`/`https` are upgraded to `ws`/`wss` and the protocol's `/ws` path is
/// appended to the printed token path; an already-WebSocket URI passes through
/// untouched. Any other scheme is a [FormatException]: guessing a transport for
/// a `unix:` socket or an HTTP proxy would fail later and less clearly.
Uri xrayWebSocketUri(Uri dartUri) {
  if (dartUri.scheme == 'ws' || dartUri.scheme == 'wss') return dartUri;
  if (dartUri.scheme != 'http' && dartUri.scheme != 'https') {
    throw FormatException(
      'unsupported VM service URI scheme: "${dartUri.scheme}" '
      '(expected http, https, ws or wss)',
    );
  }
  final scheme = dartUri.scheme == 'https' ? 'wss' : 'ws';
  var path = dartUri.path;
  if (path.isEmpty) {
    path = '/ws';
  } else if (path.endsWith('/')) {
    path = '${path}ws';
  } else if (!path.endsWith('/ws')) {
    // A hand-supplied path ending in `ws` but not the `/ws` segment (e.g.
    // `/abcws`) is not the protocol path — append it rather than leave it.
    path = '$path/ws';
  }
  return dartUri.replace(scheme: scheme, path: path);
}

/// The libraries of [libraries] a probe may be evaluated in, as bridge
/// candidates.
///
/// A `LibraryRef` without an id cannot be evaluated against, so it is dropped
/// rather than carried as a candidate that can only fail.
List<XrayVmLibrary> xrayLibraryCandidates(List<vm.LibraryRef?> libraries) {
  final candidates = <XrayVmLibrary>[];
  for (final library in libraries) {
    final id = library?.id;
    final uri = library?.uri;
    if (id == null || uri == null) continue;
    candidates.add(XrayVmLibrary(id: id, uri: uri));
  }
  return candidates;
}

/// The String an evaluate [response] carries, or `null` when it carries none.
///
/// Only a String instance is an answer: a `null`, an int or an `ErrorRef` is
/// not, and reading one as JSON would turn a probe rejection into a parse
/// error.
String? xrayStringOf(vm.Response response) =>
    response is vm.InstanceRef && response.kind == vm.InstanceKind.kString
    ? response.valueAsString
    : null;

/// Why [response] is not a String answer, for the failure message.
String xrayEvaluateFailure(vm.Response response) => switch (response) {
  vm.ErrorRef(:final message) => 'the probe raised ${_brief(message ?? '')}',
  vm.InstanceRef(:final kind) => 'the probe returned a $kind, not a String',
  _ => 'the probe returned ${response.type}, not a String',
};

/// The VM service URI a `zfa mcp` invocation names: `--vm-service <uri>`,
/// `--vm-service=<uri>`, else `VM_SERVICE_URL` from [env].
///
/// Returns `null` when neither carries one — the server then runs without the
/// X-Ray tools' transport instead of refusing to start.
String? xrayDartUriFromArgs(
  List<String> args, {
  Map<String, String> env = const {},
}) {
  const flag = '--vm-service';
  for (var index = 0; index < args.length; index++) {
    final arg = args[index];
    if (arg == flag && index + 1 < args.length) return args[index + 1].trim();
    if (arg.startsWith('$flag=')) {
      final value = arg.substring(flag.length + 1).trim();
      if (value.isNotEmpty) return value;
    }
  }
  final fromEnv = env['VM_SERVICE_URL']?.trim();
  return fromEnv == null || fromEnv.isEmpty ? null : fromEnv;
}

/// The loopback hosts a VM service URI may name without
/// [VmServiceXrayConnection] opting in with `allowRemote` (#2063).
const _loopbackHosts = {'127.0.0.1', '::1', 'localhost'};

/// The `package:vm_service` transport behind [XrayVmBridge].
final class VmServiceXrayConnection implements XrayVmConnection {
  /// A connection to the live app whose VM service is at [dartUri].
  ///
  /// [service] seeds an already-open [vm.VmService] and is a test seam only:
  /// production always connects lazily from [dartUri].
  ///
  /// [allowRemote] must be set explicitly to reach a non-loopback VM service
  /// host; by default a URI whose host is not loopback is a
  /// [ZfaMisuseError] so the transport cannot be pointed at an arbitrary
  /// host (#2063).
  VmServiceXrayConnection({
    required String dartUri,
    this.connectTimeout = const Duration(seconds: 10),
    this.rpcTimeout = const Duration(seconds: 15),
    this.allowRemote = false,
    @visibleForTesting vm.VmService? service,
  }) : dartUri = dartUri.trim() {
    final host = Uri.parse(dartUri).host;
    if (!allowRemote && !_loopbackHosts.contains(host)) {
      throw ZfaMisuseError(
        'the VM service URI "$dartUri" is not loopback (host "$host"); '
        'only 127.0.0.1, ::1 and localhost are allowed by default',
        fixHint:
            'pass allowRemote: true only when the VM service is intentionally '
            'remote',
      );
    }
    final seeded = service;
    if (seeded != null) {
      _service = seeded;
      _watch(seeded);
    }
  }

  /// The VM service URI as the app printed it.
  final String dartUri;

  /// Whether a non-loopback VM service host is allowed (default: no, #2063).
  final bool allowRemote;

  /// How long the first RPC may take to open the connection.
  final Duration connectTimeout;

  /// How long one RPC (`getVM`, `getIsolate`, `evaluate`) may take before the
  /// VM is treated as wedged: a paused or suspended app answers nothing, and
  /// an unbounded wait would wedge the MCP server loop forever.
  final Duration rpcTimeout;

  vm.VmService? _service;
  String? _isolateId;
  List<XrayVmLibrary>? _libraries;
  vm.VmService? _inspectedFrom;
  Future<vm.VmService>? _connecting;
  bool _closed = false;

  @override
  Future<List<XrayVmLibrary>> libraries() async => (await _inspect()).libraries;

  /// Connects, picks the app isolate and returns it with its libraries and the
  /// service that owns it.
  ///
  /// The selection is returned together with its service, never left as
  /// fields a caller re-reads after an await: a disconnect can forget the
  /// connection between the selection and the read, and a re-read would then
  /// pair the old isolate id with a newly attached service.
  Future<
    ({vm.VmService service, List<XrayVmLibrary> libraries, String isolateId})
  >
  _inspect() async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final service = await _attach();
      final cachedLibraries = _libraries;
      final cachedIsolateId = _isolateId;
      if (identical(_inspectedFrom, service) &&
          cachedLibraries != null &&
          cachedIsolateId != null) {
        return (
          service: service,
          libraries: cachedLibraries,
          isolateId: cachedIsolateId,
        );
      }
      final selected = await _select(service);
      // The socket can die while the selection's RPCs are in flight. The
      // isolate id belongs to `service`, so never cache it when a reconnect
      // already replaced that service: re-resolve against what is attached.
      if (!identical(_service, service)) continue;
      _inspectedFrom = service;
      _isolateId = selected.isolateId;
      _libraries = selected.libraries;
      return (
        service: service,
        libraries: selected.libraries,
        isolateId: selected.isolateId,
      );
    }
    throw ZfaMisuseError(
      'the VM service at ${_webSocketUri()} kept disconnecting while '
      'selecting an isolate',
      fixHint:
          'the inspected app keeps restarting — check its logs, then retry',
    );
  }

  /// Resolves the app isolate and its libraries on [service].
  Future<({List<XrayVmLibrary> libraries, String isolateId})> _select(
    vm.VmService service,
  ) async {
    final vm.VM info;
    try {
      info = await service.getVM().timeout(rpcTimeout);
    } on TimeoutException {
      throw _rpcTimedOut('getVM');
    } on vm.RPCError catch (error) {
      // The app restarted/was killed mid-call — the VM answered with an
      // RPCError instead of a VM. Render it as a misuse error so it never
      // escapes as a non-ZfaMisuseError that would crash serve().
      throw ZfaMisuseError(
        'the VM at ${_webSocketUri()} refused getVM: ${_brief(error.message)}',
        fixHint:
            'the inspected app may have restarted — confirm it is still '
            'running with the VM service enabled, then retry',
      );
    } on Object catch (error) {
      // A WebSocketException/StateError (socket gone, service disposed) is
      // not an RPCError; it must be rendered too, never left to escape.
      throw ZfaMisuseError(
        'the VM at ${_webSocketUri()} dropped the connection during getVM: '
        '${_brief('$error')}',
        fixHint:
            'the inspected app may have restarted — confirm it is still '
            'running with the VM service enabled, then retry',
      );
    }
    final isolates = info.isolates ?? const <vm.IsolateRef>[];
    if (isolates.isEmpty) {
      _invalidate();
      throw ZfaMisuseError(
        'the VM at ${_webSocketUri()} reports no isolates to inspect',
        fixHint: 'start the app with the VM service enabled, then retry',
      );
    }
    ({List<XrayVmLibrary> libraries, String isolateId})? best;
    for (final ref in isolates) {
      final isolateId = ref.id;
      if (isolateId == null) continue;
      final vm.Isolate isolate;
      try {
        isolate = await service.getIsolate(isolateId).timeout(rpcTimeout);
      } on vm.RPCError {
        // Service/system isolates refuse getIsolate — not the app isolate.
        continue;
      } on TimeoutException {
        // One paused isolate must not abort scanning the remaining isolates
        // (#2063).
        continue;
      } on Object {
        // A non-RPCError (e.g. the socket died mid-loop) must neither escape
        // raw — that would crash serve() — nor abort discovery: skip this
        // isolate and keep scanning; the loop fails only when no isolate
        // yields a candidate (#2063).
        continue;
      }
      final candidates = xrayLibraryCandidates(
        isolate.libraries ?? const <vm.LibraryRef>[],
      );
      if (candidates.isEmpty) continue;
      // The first candidate is the default; a seam-carrying isolate replaces it
      // and wins immediately — the same VM always answers from the same isolate.
      final hasSeam = candidates.any(
        (library) => library.uri.endsWith(kXraySeamLibrarySuffix),
      );
      best ??= (libraries: candidates, isolateId: isolateId);
      if (hasSeam) {
        best = (libraries: candidates, isolateId: isolateId);
        break;
      }
    }
    final selected = best;
    if (selected == null) {
      _invalidate();
      throw ZfaMisuseError(
        'the VM at ${_webSocketUri()} exposes no app isolate library to '
        'inspect',
        fixHint:
            'run the debug build of the app so its package: libraries are '
            'loaded in a JIT isolate',
      );
    }
    return (libraries: selected.libraries, isolateId: selected.isolateId);
  }

  /// The bounded-RPC failure for [method]: a wedged VM is a misuse, not a hang.
  ZfaMisuseError _rpcTimedOut(String method) => ZfaMisuseError(
    'the VM at ${_webSocketUri()} did not answer $method within '
    '${rpcTimeout.inMilliseconds}ms',
    fixHint:
        'the app may be paused at a breakpoint or suspended — resume it in '
        'the debugger (or restart the debug session), then retry',
  );

  @override
  Future<String> evaluateString({
    required XrayVmLibrary library,
    required String expression,
  }) async {
    final inspected = await _inspect();
    final vm.Response response;
    try {
      response = await inspected.service
          .evaluate(inspected.isolateId, library.id, expression)
          .timeout(rpcTimeout);
    } on TimeoutException {
      throw _rpcTimedOut('evaluate');
    } on vm.RPCError catch (error) {
      throw ZfaMisuseError(
        '${library.uri} refused the X-Ray probe: '
        '${_brief(error.message)}',
        fixHint:
            'expose the probe as a top-level function in the library ending '
            '"$kXraySeamLibrarySuffix", then retry',
      );
    } on Object catch (error) {
      // A WebSocketException/StateError (the app went away mid-evaluate) is
      // not an RPCError; render it as a misuse error too so it never escapes
      // handle()/serve() as a non-ZfaMisuseError and crashes the server.
      throw ZfaMisuseError(
        '${library.uri} dropped the connection during the X-Ray probe: '
        '${_brief('$error')}',
        fixHint:
            'the inspected app may have restarted — confirm it is still '
            'running with the VM service enabled, then retry',
      );
    }
    final answer = xrayStringOf(response);
    if (answer == null) {
      throw ZfaMisuseError(
        '${library.uri} answered no X-Ray string: '
        '${xrayEvaluateFailure(response)}',
        fixHint: 'the probe must return jsonEncode of the documented object',
      );
    }
    return answer;
  }

  /// Whether a VM service connection is currently held (test-visible).
  @visibleForTesting
  bool get isAttached => _service != null;

  /// Releases the VM service connection, if one was opened.
  ///
  /// Marks the connection closed: a connect still in flight when this runs
  /// disposes the socket it eventually opens instead of leaking it
  /// (the close() vs _connect() race, #2063).
  @override
  Future<void> close() async {
    _closed = true;
    final service = _service;
    _service = null;
    _invalidate();
    try {
      await service?.dispose();
    } on Object {
      // The socket may already be gone; closing twice is not a failure.
    }
  }

  /// Forgets [service] the moment its socket is gone.
  ///
  /// A disconnected service stays usable-looking (`_service != null`) and
  /// every later RPC fails on the dead socket forever, so the state is
  /// cleared on `onDone` and the next call re-attaches from [dartUri].
  void _watch(vm.VmService service) {
    unawaited(
      service.onDone.then(
        (_) => _forget(service),
        onError: (Object _) => _forget(service),
      ),
    );
  }

  void _forget(vm.VmService service) {
    // A close() that already dropped it (or a reconnect that installed a new
    // service) must not be undone by a late onDone of the old one.
    if (!identical(_service, service)) return;
    _service = null;
    _invalidate();
  }

  /// Drops everything resolved from the service that is no longer attached:
  /// an isolate id cached from a closed session must never outlive it.
  void _invalidate() {
    _isolateId = null;
    _libraries = null;
    _inspectedFrom = null;
  }

  Future<vm.VmService> _attach() {
    final connected = _service;
    if (connected != null) return Future.value(connected);
    // Single flight: two concurrent callers that both see _service == null
    // would otherwise open two sockets, and the second assignment would orphan
    // the first (never disposed). Every caller awaits the same connect, and
    // the field is cleared on completion so a failure retries next time.
    return _connecting ??= _connect().whenComplete(() => _connecting = null);
  }

  Future<vm.VmService> _connect() async {
    final wsUri = _webSocketUri();
    try {
      final service = await vm_io
          .vmServiceConnectUri(wsUri.toString())
          .timeout(connectTimeout);
      // close() may have run while the connect was in flight: the socket is
      // already being torn down, so dispose it instead of orphaning it in
      // _service (the close() vs _connect() leak, #2063).
      if (_closed) {
        await service.dispose();
        throw ZfaMisuseError(
          'connection closed during connect',
          fixHint: 'create a new connection instead of reusing a closed one',
        );
      }
      _watch(service);
      return _service = service;
    } on ZfaMisuseError {
      rethrow;
    } on TimeoutException {
      throw ZfaMisuseError(
        'timed out after ${connectTimeout.inSeconds}s connecting to the VM '
        'service at $wsUri',
        fixHint:
            'check the URI the app printed (--vm-service) and that the VM '
            'service is still listening',
      );
    } on Object catch (error) {
      throw ZfaMisuseError(
        'cannot connect to the VM service at $wsUri: ${_brief('$error')}',
        fixHint:
            'pass the --vm-service URI the app printed, e.g. '
            '--vm-service http://127.0.0.1:8181/TOKEN=/',
      );
    }
  }

  Uri _webSocketUri() => xrayWebSocketUri(Uri.parse(dartUri));
}

/// [value] on one line, at most 200 characters.
String _brief(String value) {
  final oneLine = value.replaceAll('\n', ' ').trim();
  return oneLine.length <= 200 ? oneLine : '${oneLine.substring(0, 200)}…';
}
