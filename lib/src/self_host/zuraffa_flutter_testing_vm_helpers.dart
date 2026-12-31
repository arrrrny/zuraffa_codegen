part of 'zuraffa_flutter_testing.dart';

/// Tail of ZuraffaFlutterTestingVm moved here as whole private methods by the
/// #2558 module-size decomposition.
extension _ZuraffaFlutterTestingVmParts on ZuraffaFlutterTestingEmitter {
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
