import 'dart:io';

import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// Pairing test for the tree-scoped audit helpers (AGENTS.md rule 11): the
/// durable-task rules and the tree-context detectors.
void main() {
  List<BoundaryViolation> audit(
    String source, {
    String filePath = 'lib/src/app/checkout.dart',
    bool selfHost = false,
  }) => BoundaryHygieneAuditor().auditSource(
    source: source,
    filePath: filePath,
    selfHost: selfHost,
  );

  Iterable<String> codes(String source, {bool selfHost = false}) =>
      audit(source, selfHost: selfHost).map((violation) => violation.code);

  /// A `ZfaDurableUseCase` subclass whose `buildTask` passes [identityBody] as
  /// the `extractIdentity` map.
  String durable(String identityBody) =>
      'class CheckoutOrderUseCase extends ZfaDurableUseCase {\n'
      '  Object buildTask(CheckoutOrder input) {\n'
      '    return makeTask(\n'
      '      extractIdentity: (input) => <String, Object?>$identityBody,\n'
      '    );\n'
      '  }\n'
      '}\n';

  test('ZFA009 flags a wall-clock read in extractIdentity', () {
    expect(codes(durable("{'at': DateTime.now()}")), contains('ZFA009'));
  });

  test('ZFA009 accepts deterministic intent fields', () {
    expect(codes(durable("{'id': input.orderId}")), isNot(contains('ZFA009')));
  });

  test('ZFA004 flags hand-written wire plumbing in buildTask', () {
    expect(
      codes(durable('CheckoutOrder.fromWire(input.toWire())')),
      contains('ZFA004'),
    );
  });

  test(
    'a self-host tree grades ZFA011 but still exempts ZFA012 (#2200)',
    () async {
      final root = Directory.systemTemp.createTempSync('zfa_self_');
      addTearDown(() => root.deleteSync(recursive: true));
      File('${root.path}/pubspec.yaml')
          .writeAsStringSync('name: zuraffa_codegen\n');
      File('${root.path}/lib/src/a.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          'dynamic value;\n'
          'Map<String, Object?> toJson() => <String, Object?>{};\n',
        );

      final diagnostics = await BoundaryHygieneAuditor(root: root.path)
          .auditDirectory(root);
      final codes = diagnostics.map((d) => d.code).toSet();
      // #2200 lifted the self-host exemption: ZFA011 fires on the generator's
      // own tree; ZFA012 (fromJson/toJson) stays exempt (#143).
      expect(codes, contains('ZFA011'));
      expect(codes, isNot(contains('ZFA012')));
    },
  );

  group('kernel scoping (#1183)', () {
    late Directory root;

    setUp(() {
      root = Directory.systemTemp.createTempSync('zfa_kernel_');
    });

    tearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    void write(String relPath, String content) {
      final file = File('${root.path}/$relPath');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(content);
    }

    void kernelPubspec([String name = 'zuraffa_core']) =>
        write('pubspec.yaml', 'name: $name\n');

    List<BoundaryViolation> audit() =>
        BoundaryHygieneAuditor(root: root.path).audit();

    Iterable<String> codes() => audit().map((violation) => violation.code);

    test('an abstract kernel port is the contract, never a boundary', () {
      kernelPubspec();
      write(
        'lib/src/runtime/service/clock_service.dart',
        'abstract class ClockService {\n'
            '  DateTime now();\n'
            '  Future<void> sleep(Duration duration);\n'
            '}\n',
      );
      expect(codes(), isNot(contains('ZFA006')));
    });

    test('a concrete kernel service accessor passes, an async boundary '
        'without context still fails', () {
      kernelPubspec();
      write(
        'lib/src/runtime/config/flag_service.dart',
        'class FlagService {\n'
            '  String get market => "";\n'
            '  int bucketFor(String key) => 0;\n'
            '  bool boolFlag(String key, {bool orElse = false}) => orElse;\n'
            '  Future<Result<void, AppFailure>> refresh() async => Result.ok(null);\n'
            '  Future<String> fetch(String id) async => id;\n'
            '}\n',
      );
      final trusted = audit()
          .where((violation) => violation.code == 'ZFA006')
          .toList();
      expect(trusted, hasLength(1));
      expect(trusted.single.message, contains('fetch'));
      expect(codes(), isNot(contains('ZFA007')));
    });

    test('a concrete method on an abstract kernel class is graded', () {
      kernelPubspec();
      write(
        'lib/src/runtime/service/job_service.dart',
        'abstract class JobService {\n'
            '  Future<void> refresh(bool force) async {}\n'
            '}\n',
      );
      final found = codes();
      expect(found, contains('ZFA006'));
      expect(found, contains('ZFA007'));
    });

    test('a base template call stays the contract it defines', () {
      kernelPubspec();
      write(
        'lib/src/runtime/usecase/thing_use_case.dart',
        'abstract class ZfaThingUseCase {\n'
            '  Stream<int> call(int input) => const Stream.empty();\n'
            '}\n',
      );
      expect(codes(), isNot(contains('ZFA006')));
    });

    test('FutureOr is an async boundary, not a value read', () {
      kernelPubspec();
      write(
        'lib/src/runtime/config/lookup_service.dart',
        'class LookupService {\n'
            '  FutureOr<String> maybe(String key) => key;\n'
            '}\n',
      );
      expect(codes(), contains('ZFA006'));
    });

    test('kernel providers may sit beside their ports (ZFA002)', () {
      kernelPubspec();
      write(
        'lib/src/testing/telemetry_sink_providers.dart',
        'class NoopTelemetrySink implements TelemetrySinkService {}\n',
      );
      expect(codes(), isNot(contains('ZFA002')));
    });

    test('a foreign tree still grades providers (ZFA002)', () {
      kernelPubspec('shopper');
      write(
        'lib/src/testing/telemetry_sink_providers.dart',
        'class NoopTelemetrySink implements TelemetrySinkService {}\n',
      );
      expect(codes(), contains('ZFA002'));
    });
  });

  test('a foreign tree does not exempt them', () async {
    final root = Directory.systemTemp.createTempSync('zfa_foreign_');
    addTearDown(() => root.deleteSync(recursive: true));
    File('${root.path}/pubspec.yaml').writeAsStringSync('name: shopper\n');
    File('${root.path}/lib/src/a.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('dynamic value;\n');

    final diagnostics = await BoundaryHygieneAuditor(root: root.path)
        .auditDirectory(root);
    expect(diagnostics.map((d) => d.code), contains('ZFA011'));
  });
}
