import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The live backend: either VM Service URI form, main-isolate discovery,
/// `ext.zuraffa.*` calls and the `flutter run` launcher.
void main() {
  final vm = emitTesting()['lib/src/testing/zfa_vm_service_e2e_driver.dart']!;

  group('ZfaVmServiceE2eDriver', () {
    test('connects from the URI the tooling printed', () {
      expect(vm, contains('static Future<ZfaVmServiceE2eDriver> connect('));
      expect(
        vm,
        contains(
          'final webSocketUri = zfaVmServiceWebSocketUri(vmServiceUri);',
        ),
      );
      expect(vm, contains('vmServiceConnectUri(webSocketUri.toString())'));
    });

    test('calls the ext.zuraffa prefix of every extension', () {
      expect(vm, contains("'ext.zuraffa.\$extension',"));
    });

    // Issue 1445 finding 5: the RPCError retry must bind to the intended
    // isolate. Re-discovering and replaying onto whatever the inventory now
    // selects could land a mutating command on a different app instance after
    // a hot restart, with the caller never told the target changed.
    test('replays an RPCError only against the intended isolate, else reports unknown', () {
      expect(vm, contains('final discovered = await _isolate();'));
      expect(
        vm,
        contains('if (discovered != isolateId) {'),
        reason: 'a changed isolate must not be replayed onto',
      );
      expect(
        vm,
        contains('the command outcome is unknown'),
        reason: 'a changed isolate reports an unknown outcome requiring revalidation',
      );
      expect(
        vm,
        contains('must be revalidated before retrying'),
        reason: 'the caller is told to revalidate, not silently retried',
      );
      // The replay still happens, but only after the same-isolate check passes.
      expect(
        vm.indexOf('if (discovered != isolateId) {'),
        lessThan(vm.indexOf('_isolateId = null;')),
        reason: 'the replay is gated behind the same-isolate check',
      );
    });

    test('launches flutter run and owns the process', () {
      expect(vm, contains('static Future<ZfaVmServiceE2eDriver> launch('));
      expect(vm, contains("'run',"));
      expect(vm, contains("'-d',"));
      expect(vm, contains('await uri.future.timeout(timeout);'));
      expect(vm, contains('process.kill();'));
    });

    test('reports an exit before the VM service URI as a StateError', () {
      // Mutation survivor builtin.function.arg3_0 (issue #1635): the regex
      // mutant rewrote this emitted call into
      // `completeError(StateError(), 'flutter run exited…')`, moving the
      // message out of the StateError and into completeError's stackTrace
      // slot. The loose substring assertions above passed through it, so pin
      // the emitted call verbatim.
      expect(
        vm,
        contains(r'''
          uri.completeError(
            StateError(
              'flutter run exited with $code before printing the VM service URI',
            ),
          );'''),
        reason:
            'the exit-before-URI error must stay a StateError carrying the '
            'exact message, not a StateError with the message moved out',
      );
    });
  });

  group('URI normalization', () {
    test('maps http to ws and completes the path', () {
      expect(vm, contains('Uri zfaVmServiceWebSocketUri(Uri uri)'));
      expect(vm, contains("case 'http':"));
      expect(vm, contains("case 'https':"));
      expect(vm, contains("path.endsWith('/ws')"));
      expect(vm, contains(r"'${path.endsWith('/') ? path : '$path/'}ws'"));
    });

    test('parses the flutter run banner', () {
      expect(
        vm,
        contains('Uri? zfaVmServiceUriFromFlutterRunOutput(String line)'),
      );
      expect(vm, contains("r'A Dart VM Service .* is available at: (\\S+)'"));
    });
  });

  group('main isolate discovery', () {
    test('prefers main, then ext.zuraffa, then ext.flutter', () {
      expect(
        vm,
        contains(
          'String? selectMainFlutterIsolate(Iterable<ZfaVmIsolate> isolates)',
        ),
      );
      expect(vm, contains("if (isolate.name == 'main') return isolate.id;"));
      expect(vm, contains("const <String>['ext.zuraffa.', 'ext.flutter.']"));
    });

    test('skips the runtime service isolates', () {
      expect(vm, contains("'vm-service',"));
      expect(vm, contains("'kernel-worker',"));
    });
  });
}
