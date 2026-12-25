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

    test('declares call extension as a required positional parameter', () {
      // Mutation survivor: builtin.list.clear_0 on the `required:` list of
      // the `call` method at
      // lib/src/self_host/zuraffa_flutter_testing_vm.dart:310. Emptying the
      // list drops the `extension` positional parameter the body reads, yet
      // the body-only assertion above still passes. Pin the emitted
      // signature itself so the change cannot pass silently.
      expect(
        vm,
        contains('''
  @override
  Future<Map<String, Object?>> call(
    String extension, [
    Map<String, Object?> request = const <String, Object?>{},
  ]) async {'''),
      );
    });

    // A mutation survivor (issue #1637): the mutant `builtin.list.clear_0`
    // emptied the `call` method's optional parameter list and the suite still
    // passed — nothing asserted the request map the driver forwards to the
    // extension. Pin the optional signature so the mutant dies.
    test('call takes the optional request map with its empty default', () {
      expect(
        vm,
        contains(
          'Future<Map<String, Object?>> call(\n'
          '    String extension, [\n'
          '    Map<String, Object?> request = const <String, Object?>{},\n'
          '  ]) async {',
        ),
        reason: 'the call signature must accept the optional request map',
      );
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

    test(
      'caches the main isolate and refuses a VM with no Flutter isolate',
      () {
        // Mutation survivor: builtin.op.eq_0 flipped the null guard at
        // lib/src/self_host/zuraffa_flutter_testing_vm.dart:346
        // (`if (selected == null)` -> `if (selected != null)`), which throws
        // ZfaE2eUnavailable on every discovered isolate and caches a null
        // `_isolateId`. No assertion reached that guard, so pin the emitted
        // block and forbid the flipped form (issue #1639).
        expect(
          vm,
          contains(r'''
    final cached = _isolateId;
    if (cached != null) return cached;
    final isolates = await _client.isolates();
    final selected = selectMainFlutterIsolate(isolates);
    if (selected == null) {
      throw ZfaE2eUnavailable(
        'discoverMainFlutterIsolate',
        'the VM reports no Flutter isolate ($isolates): start the app in '
            'debug mode so its main isolate registers ext.zuraffa.* or '
            'ext.flutter.*',
      );
    }
    return _isolateId = selected;'''),
        );
        expect(vm, isNot(contains('if (selected != null) {')));
      },
    );

    // A mutation survivor (issue #1641): the mutant `builtin.arith.mul_0`
    // rewrote `ext.flutter.*` to `ext.flutter./` in the emitted no-isolate
    // diagnostic and the suite still passed — nothing asserted what the
    // thrown message tells the operator to register. Pin the prefix it names.
    test('the no-isolate diagnostic names the ext.flutter prefix', () {
      expect(vm, contains('the VM reports no Flutter isolate'));
      expect(
        vm,
        contains(
          "'debug mode so its main isolate registers ext.zuraffa.* or '",
        ),
        reason: 'the diagnostic names the ext.zuraffa prefix to register',
      );
      expect(
        vm,
        contains("'ext.flutter.*',"),
        reason: 'the diagnostic names the ext.flutter prefix to register',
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

    test('carries the flutter run banner docs', () {
      // The doc line is emitted verbatim on the helper. Emptying the `docs:`
      // list leaves the signature and regex body assertions above intact, so
      // pin the docs themselves to kill that mutant (builtin.list.clear_0 on
      // the `docs:` list of `_flutterRunUriFunction`, issue #1642).
      expect(
        vm,
        contains(
          '/// The VM service URI in one `flutter run` output line, or `null`.',
        ),
      );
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

    test('names the ext.zuraffa and ext.flutter extensions when none is found', () {
      expect(
        vm,
        contains(
          "'the VM reports no Flutter isolate (\$isolates): start the app in '",
        ),
      );
      expect(
        vm,
        contains(
          "'debug mode so its main isolate registers ext.zuraffa.* or '",
        ),
      );
      expect(vm, contains("'ext.flutter.*',"));
    });

    test('selects an isolate that registers a matching extension prefix', () {
      // Mutation survivor: builtin.if_0 at
      // lib/src/self_host/zuraffa_flutter_testing_vm.dart:442 (now 456).
      // Negating the prefix guard selects the first isolate that does NOT
      // register the prefix, and the old substring assertions still matched
      // the negated form. Pin the exact guard and forbid its negation so the
      // flip cannot survive (issue #1644).
      expect(
        vm,
        contains(
          'if (isolate.extensionRPCs.any((name) => name.startsWith(prefix))) {',
        ),
      );
      expect(
        vm,
        isNot(
          contains(
            'if (!(isolate.extensionRPCs.any((name) => name.startsWith(prefix)))) {',
          ),
        ),
      );
    });
  });
}
