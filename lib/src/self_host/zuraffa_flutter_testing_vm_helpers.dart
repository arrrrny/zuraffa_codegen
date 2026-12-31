part of 'zuraffa_flutter_testing.dart';

/// The VM-service WebSocket/URI normalization and main-isolate selection
/// builders (issue #1865), split out of [ZuraffaFlutterTestingVm] so every
/// hand-written module stays under the 500-line ceiling (module-size gate).
extension ZuraffaFlutterTestingVmHelpers on ZuraffaFlutterTestingEmitter {
  Method _webSocketUriFunction() => _method(
    'zfaVmServiceWebSocketUri',
    returns: 'Uri',
    required: [_positional('uri', 'Uri')],
    docs: [
      '/// The WebSocket endpoint of [uri], accepting either VM service form.',
      '///',
      '/// `http(s)` maps to `ws(s)` and the path is completed to `<auth>/ws`;',
      '/// a URI that already ends in `/ws` is kept as is.',
    ],
    body: r'''
  final String scheme;
  switch (uri.scheme) {
    case 'ws':
      scheme = 'ws';
    case 'wss':
      scheme = 'wss';
    case 'http':
      scheme = 'ws';
    case 'https':
      scheme = 'wss';
    default:
      throw ArgumentError.value(
        uri,
        'vmServiceUri',
        'must be an http(s) or ws(s) VM Service URI',
      );
  }
  final path = uri.path;
  final normalized = path.endsWith('/ws')
      ? path
      : '${path.endsWith('/') ? path : '$path/'}ws';
  return uri.replace(scheme: scheme, path: normalized);''',
  );

  Method _flutterRunUriFunction() => _method(
    'zfaVmServiceUriFromFlutterRunOutput',
    returns: 'Uri?',
    required: [_positional('line', 'String')],
    docs: [
      '/// The VM service URI in one `flutter run` output line, or `null`.',
    ],
    body: r'''
  final match = RegExp(
    r'A Dart VM Service .* is available at: (\S+)',
  ).firstMatch(line);
  return match == null ? null : Uri.tryParse(match.group(1)!);''',
  );

  Method _selectIsolateFunction() => _method(
    'selectMainFlutterIsolate',
    returns: 'String?',
    required: [_positional('isolates', 'Iterable<ZfaVmIsolate>')],
    docs: [
      '/// The main Flutter isolate of [isolates], or `null` when there is none.',
      '///',
      '/// The order is the app\'s own declarations first, the runtime\'s last:',
      '/// one registering `ext.zuraffa.*`, then a `main`-named isolate, then',
      '/// one registering `ext.flutter.*`, then the first isolate that is not',
      '/// a known service isolate. Deterministic: the input order decides ties.',
    ],
    body: r'''
  final list = isolates.toList(growable: false);
  if (list.isEmpty) return null;
  for (final isolate in list) {
    if (isolate.extensionRPCs.any((name) => name.startsWith('ext.zuraffa.'))) {
      return isolate.id;
    }
  }
  for (final isolate in list) {
    if (isolate.name == 'main') return isolate.id;
  }
  for (final isolate in list) {
    if (isolate.extensionRPCs.any((name) => name.startsWith('ext.flutter.'))) {
      return isolate.id;
    }
  }
  const serviceNames = <String>{
    'vm-service',
    'kernel-worker',
    'dartdev',
    'dds',
  };
  for (final isolate in list) {
    if (!serviceNames.contains(isolate.name)) return isolate.id;
  }
  return null;''',
  );
}
