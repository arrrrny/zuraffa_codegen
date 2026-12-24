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

    test('returns null only when the flutter run banner is absent', () {
      // Mutation survivor: builtin.op.eq_0 flips the match guard in
      // zfaVmServiceUriFromFlutterRunOutput at
      // lib/src/self_host/zuraffa_flutter_testing_vm.dart:433
      // (`match == null` -> `match != null`), so a real banner returns null
      // and a banner-less line dereferences a null match. The old substring
      // assertions matched both shapes. Pin the emitted return and forbid the
      // inverted form (issue #1643).
      expect(
        vm,
        contains(
          'return match == null ? null : Uri.tryParse(match.group(1)!);',
        ),
      );
      expect(
        vm,
        isNot(
          contains(
            'return match != null ? null : Uri.tryParse(match.group(1)!);',
          ),
        ),
      );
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
