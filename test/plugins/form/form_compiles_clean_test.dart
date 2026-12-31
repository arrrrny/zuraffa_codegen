import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/form_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/form/form_plugin.dart';

import '../../support/emitted_facade_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the form emitter (AGENTS.md rule 4 / issue #64).
///
/// The per-plugin suite asserts substrings and `parseString(...).errors.isEmpty`
/// — syntax, never semantics — so an emitted slice that references an undeclared
/// member or mistypes a signal would still pass green. This gate writes the
/// emitted `zfa_form_slice.dart` into a real package and runs `dart analyze`
/// over it.
///
/// The slice is generic over the entity and references only `zuraffa` symbols
/// (`ZfaSignal`, `FieldViolation`, `ZorphyLens`), so the fixture supplies a
/// minimal entity stub — the one symbol the generator expects the host app to
/// provide. It analyzes against the facade this generator emits (issue #272),
/// not a published `zuraffa`: the symbols are in the kernel, but a facade that
/// stops re-exporting one is exactly the regression this gate must catch.
void main() {
  test('form slice emits compilable Dart', () {
    final app = _buildFormApp();
    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted output does not compile:\n${analyze.stdout}',
    );
  });

  test('form slice behaves per #2161: dispose signals, settling debounce, clear resolved errors', () {
    final app = _buildFormApp();
    // The driver is a runtime reproduction of the three #2161 defects: it
    // exits non-zero (with the failing check named) when the EMITTED slice
    // still leaks signals, hangs a throwing validator, applies a stale
    // result, or fails to clear a resolved field error.
    Directory('${app.path}/bin').createSync();
    File('${app.path}/bin/driver.dart').writeAsStringSync(_driverSource);

    final run = Process.runSync(Platform.resolvedExecutable, [
      'run',
      'bin/driver.dart',
    ], workingDirectory: app.path);
    expect(
      run.exitCode,
      0,
      reason:
          'emitted slice misbehaves per #2161:\n${run.stdout}\n${run.stderr}',
    );
    expect(run.stdout, contains('all checks passed'));
  });
}

/// Builds the throwaway consumer package: the emitted facade, the emitted
/// `ProductFormSlice` plus the entity stub, and resolves dependencies. The
/// driver (when present) is added by the caller.
Directory _buildFormApp() {
  final coreRoot = zuraffaCorePackageRoot();
  // The gate must hold the line in CI, never silently skip (a hosted
  // dependency layout differs from the monorepo git checkout). A missing
  // kernel root is a hard failure, not a skip.
  expect(
    coreRoot,
    isNotNull,
    reason:
        'zuraffa_core package root not resolvable from package_config.json '
        '— the compiles-clean gate needs the resolved kernel dependency',
  );

  final temp = Directory.systemTemp.createTempSync('zcg_form_compiles_');
  addTearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  final emitted = emitFacade(workspace: temp, coreRoot: coreRoot!);
  // The consumer is its own package, a SIBLING of the facade: analyzing the
  // shared parent would also analyze the facade's own tests.
  final app = Directory('${temp.path}/app')..createSync();
  final lib = Directory('${app.path}/lib')..createSync(recursive: true);
  File('${app.path}/pubspec.yaml').writeAsStringSync(
    facadeConsumerPubspec(
      name: 'zcg_form_compiles',
      emitted: emitted,
      coreRoot: coreRoot,
    ),
  );

  final plugin = FormPlugin(spec: const FormSpec(entity: 'Product'));
  File('${lib.path}/zfa_form_slice.dart')
      .writeAsStringSync(
        plugin.emitFormSlice(coreVersion: zuraffaCoreVersion()) + _entityStub,
      );

  final pubCache = Platform.environment['PUB_CACHE'];
  final get = Process.runSync(
    Platform.resolvedExecutable,
    ['pub', 'get'],
    workingDirectory: app.path,
    environment: {
      if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
    },
  );
  expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
  return app;
}

/// The concrete entity the emitted generic slice is parameterized over. The
/// generator never emits it, so the analyze fixture supplies the shape.
const _entityStub = r'''
class Product {
  const Product();
}
''';

/// A runtime reproduction of the three #2161 defects against the EMITTED slice.
///
/// Each check names the defect it proves. Exit 1 with a `FAIL` line when the
/// emitted code still misbehaves; exit 0 only when every check passes, including
/// the negative controls (unchanged happy paths).
const _driverSource = r'''
import 'dart:async';
import 'dart:io';

import 'package:zuraffa/zuraffa.dart';

import '../lib/zfa_form_slice.dart';

int _failures = 0;

void check(String name, bool ok, [String? detail]) {
  if (ok) {
    print('PASS $name');
  } else {
    _failures++;
    print('FAIL $name${detail != null ? ': $detail' : ''}');
  }
}

Future<void> main() async {
  // The EMITTED (unfixed) code lets a throwing validator's exception escape
  // the timer callback as an unhandled async error. Run the checks in a zone
  // with an onError so that escaping error is RECORDED as a failure but does
  // not kill the driver before the stale-race check runs.
  await runZoned(_runChecks, onError: (Object e, StackTrace s) {
    print('UNHANDLED escaping validator error (bug 2a): $e');
    _failures++;
  });
  if (_failures > 0) {
    print('$_failures check(s) FAILED');
    exit(1);
  }
  print('all checks passed');
}

Future<void> _runChecks() async {
  final lens = ZorphyLens<Product, String>(
    path: '/name',
    get: (root) => '',
    set: (root, value) => root,
  );

  // 1. NEGATIVE CONTROL — applyViolations still sets the violation text.
  final s1 = ProductFormSlice<Product>(const Product());
  s1.applyViolations([
    FieldViolation(path: '/name', expected: 'String', actual: 'bad'),
  ]);
  check(
    'applyViolations sets the field error (unchanged)',
    s1.errorOf(lens).value == 'bad',
    'got ${s1.errorOf(lens).value}',
  );

  // 2. BUG 3 — applyViolations clears a field that is now valid.
  s1.applyViolations(const []);
  check(
    'applyViolations clears a resolved field error',
    s1.errorOf(lens).value == null,
    'still set: ${s1.errorOf(lens).value}',
  );
  s1.dispose();

  // 3. BUG 1 — dispose disposes the signals, so reading them throws.
  final s2 = ProductFormSlice<Product>(const Product());
  final valueSignal = s2.value;
  final nameError = s2.errorOf(lens);
  s2.applyViolations([
    FieldViolation(path: '/name', expected: 'String', actual: 'x'),
  ]);
  s2.dispose();
  var valueThrown = false;
  try {
    valueSignal.value;
  } on StateError {
    valueThrown = true;
  }
  check('dispose disposes the value signal', valueThrown);
  var errorThrown = false;
  try {
    nameError.value;
  } on StateError {
    errorThrown = true;
  }
  check('dispose disposes the per-field error signal', errorThrown);

  // 4. BUG 2a — a throwing validator settles the completer instead of hanging.
  final s3 = ProductFormSlice<Product>(
    const Product(),
    debounce: const Duration(milliseconds: 20),
  );
  final throwing = s3.validateDebounced((_) async => throw StateError('boom'));
  try {
    await throwing.timeout(const Duration(seconds: 2));
    check('throwing validator settles the debounce future', true);
  } on TimeoutException {
    check(
      'throwing validator settles the debounce future',
      false,
      'hung: completer never completed',
    );
  } catch (e) {
    check('throwing validator settles the debounce future', false, 'threw $e');
  }

  // 5. BUG 2b — a stale in-flight validation must not overwrite a newer clean
  //    result. A is past its timer and awaiting its validator when B starts.
  final s4 = ProductFormSlice<Product>(
    const Product(),
    debounce: const Duration(milliseconds: 20),
  );
  final aStarted = Completer<void>();
  final aRelease = Completer<void>();
  final a = s4.validateDebounced((_) async {
    aStarted.complete();
    await aRelease.future;
    return [
      FieldViolation(path: '/name', expected: 'String', actual: 'stale'),
    ];
  });
  await aStarted.future;
  await Future<void>.delayed(const Duration(milliseconds: 60));
  final b = s4.validateDebounced((_) async => <FieldViolation>[]);
  await b.timeout(const Duration(seconds: 2));
  aRelease.complete();
  await Future<void>.delayed(const Duration(milliseconds: 100));
  final staleApplied = s4.errorOf(lens).value != null;
  check(
    'stale in-flight validation does not overwrite a newer clean result',
    !staleApplied,
    'stale error still applied: ${s4.errorOf(lens).value}',
  );

  // 6. NEGATIVE CONTROL — a clean validator completes and applies nothing.
  final s5 = ProductFormSlice<Product>(
    const Product(),
    debounce: const Duration(milliseconds: 20),
  );
  await s5
      .validateDebounced((_) async => <FieldViolation>[])
      .timeout(const Duration(seconds: 2));
  check(
    'clean validator completes and applies no errors (unchanged)',
    s5.errorOf(lens).value == null,
  );

  // 7. NEGATIVE CONTROL — a violating validator applies the error.
  final s6 = ProductFormSlice<Product>(
    const Product(),
    debounce: const Duration(milliseconds: 20),
  );
  await s6
      .validateDebounced((_) async => [
            FieldViolation(path: '/name', expected: 'String', actual: 'bad2'),
          ])
      .timeout(const Duration(seconds: 2));
  check(
    'violating validator applies the error (unchanged)',
    s6.errorOf(lens).value == 'bad2',
    'got ${s6.errorOf(lens).value}',
  );
}
''';
