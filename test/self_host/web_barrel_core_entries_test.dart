import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/barrel_factory.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';
import 'package:zuraffa_codegen/src/self_host/link_factory.dart';

/// Web-barrel core-entry regression (issue #2763 / :43).
///
/// The facade web barrel must not contain `dart:ffi`. The kernel umbrella
/// (`package:zuraffa_core/zuraffa_core.dart`) re-exports `zuraffa_bootstrap`,
/// which is native (`dart:io` + `package:sqlite3`), so any facade module that
/// imports the umbrella leaks FFI into a dart2js build even without a direct
/// native import. Web-safe facade modules must therefore consume the kernel
/// through `runtime.dart` / `durable.dart` instead. These tests pin the
/// `dev.72` emission (the facade line) so the umbrella never comes back for a
/// web-safe module, and pin the fail-closed barrel net that excludes any
/// module still importing the umbrella. Pre-`dev.68` core (no `durable.dart`)
/// and the `dev.73+` link move keep the umbrella for the modules that genuinely
/// need it, which `barrel_factory` then excludes from the web barrel.
void main() {
  const v72 = '8.0.0-dev.72';

  Map<String, String> emitCapability() => {
        for (final o in const CapabilityFactory().emit(coreVersion: v72))
          if (o.content != null) o.path: o.content!,
      };

  Map<String, String> emitLinks() => {
        for (final o in const LinkFactory().emit(coreVersion: v72))
          if (o.content != null) o.path: o.content!,
      };

  test('capability: web-safe providers at dev.72 use runtime/durable, not the umbrella', () {
    final byPath = emitCapability();
    final clock =
        byPath['lib/src/data/providers/clock_scheduler_provider.dart']!;
    expect(clock, contains('package:zuraffa_core/runtime.dart'));
    expect(clock, isNot(contains('package:zuraffa_core/zuraffa_core.dart')));

    final fileKv =
        byPath['lib/src/data/providers/file_key_value_store_provider.dart']!;
    expect(fileKv, contains('package:zuraffa_core/runtime.dart'));
    expect(fileKv, isNot(contains('package:zuraffa_core/zuraffa_core.dart')));
    expect(fileKv, isNot(contains('package:zuraffa_core/durable.dart')));

    // The native per-process idempotency owner keeps the umbrella; it is
    // excluded from the web barrel by barrel_factory (it imports dart:io).
    final owner =
        byPath['lib/src/data/providers/process_idempotency_owner_provider.dart']!;
    expect(owner, contains('package:zuraffa_core/zuraffa_core.dart'));
  });

  test('links: dev.72 adapters consume runtime; isolate/socket keep native imports', () {
    final byPath = emitLinks();
    final inProc = byPath['lib/src/link/in_process_zfa_link.dart']!;
    expect(inProc, contains('package:zuraffa_core/runtime.dart'));
    expect(inProc, isNot(contains('package:zuraffa_core/zuraffa_core.dart')));
    expect(inProc, isNot(contains('dart:io')));

    final socket = byPath['lib/src/link/socket_zfa_link.dart']!;
    expect(socket, contains('dart:io'), reason: 'socket link is native');
    expect(socket, isNot(contains('package:zuraffa_core/zuraffa_core.dart')));

    final isolate = byPath['lib/src/link/isolate_zfa_link.dart']!;
    expect(isolate, contains('dart:isolate'), reason: 'isolate link is native');
    expect(isolate, isNot(contains('package:zuraffa_core/zuraffa_core.dart')));
  });

  test('barrel net: a module importing the core umbrella is excluded from the web barrel', () {
    // The fail-closed guarantee behind :43: even if a module still imports
    // the umbrella (which re-exports the native zuraffa_bootstrap), it must
    // not reach the web barrel.
    final web = const BarrelFactory().emitWebBarrel(
      coreVersion: v72,
      emittedFiles: {
        'lib/src/data/providers/clock_scheduler_provider.dart':
            "import 'package:zuraffa_core/runtime.dart';\n"
            'class ClockSchedulerProvider {}\n',
        'lib/src/persistence/in_memory_store_datasource.dart':
            "import 'package:zuraffa_core/zuraffa_core.dart';\n"
            'class InMemoryStoreDataSource {}\n',
      },
    );
    final webUri = web.firstWhere((o) => o.path.endsWith('zuraffa_web.dart'));
    // The web-safe provider is in; the umbrella-importing module is out.
    expect(webUri.content, contains('clock_scheduler_provider'));
    expect(webUri.content, isNot(contains('in_memory_store_datasource')));
  });
}