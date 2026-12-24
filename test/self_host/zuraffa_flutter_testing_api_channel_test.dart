import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The shared channel driver: one `call` primitive, every state-plane
/// operation encoded on top of it, so both backends speak one protocol.
void main() {
  final api = emitTesting()['lib/src/testing/zfa_e2e_driver.dart']!;

  group('ZfaE2eChannelDriver', () {
    test('is the one primitive both backends implement', () {
      expect(
        api,
        contains(
          'abstract base class ZfaE2eChannelDriver implements ZfaE2eDriver',
        ),
      );
      expect(api, contains('Future<Map<String, Object?>> call('));
    });

    test('seeds by type name with descriptor-encoded records', () {
      expect(api, contains("'store': descriptor.name,"));
      expect(
        api,
        contains('for (final entity in entities) descriptor.encode(entity),'),
      );
      expect(api, contains('if (seeded is! int)'));
    });

    test('queries the kernel wire vocabulary and decodes every record', () {
      expect(api, contains("if (where.isNotEmpty) 'where': where,"));
      expect(api, contains("if (orderBy.isNotEmpty) 'orderBy': orderBy,"));
      expect(api, contains("'limit': ?limit,"));
      expect(api, contains("'offset': ?offset,"));
      expect(api, contains('decoded.add(descriptor.decode(value));'));
    });

    test('dispatches an intent name or an already-built request', () {
      expect(api, contains('} else if (intent is String) {'));
      expect(api, contains("'intent': intent,"));
      expect(api, contains('throw ArgumentError.value('));
    });

    test('navigates by name with path and query parameters', () {
      expect(api, contains("'name': route,"));
      expect(api, contains("'pathParameters': pathParameters,"));
      expect(api, contains("'queryParameters': queryParameters,"));
    });

    test(
      'waits for durable task idle and turns its timeout into diagnostics',
      () {
        expect(api, contains("'timeoutMs': timeout.inMilliseconds,"));
        expect(api, contains('} on ZfaE2eFailure catch (failure) {'));
        expect(api, contains("if (answer['idle'] != true) {"));
      },
    );

    test('surfaces the app failure wire as a typed exception', () {
      expect(api, contains('Map<String, Object?> _success('));
      expect(api, contains("final failure = answer['failure'];"));
      expect(api, contains('throw ZfaE2eFailure(operation, failure);'));
    });

    test('declares the optional detail parameter _timeout passes through', () {
      // Mutation survivor #1601: the emitter's _timeout descriptor carries
      // optional: [_named('detail', 'String?')]. Its emitted body calls
      // _timeout(..., detail: ...) and builds ZfaE2eTimeout(detail: detail),
      // so the generated signature must keep that optional named parameter;
      // dropping it leaves the generated class uncompilable, and no other
      // assertion here notices. This one pins the declaration.
      final result = parseString(content: api, throwIfDiagnostics: false);
      expect(result.errors, isEmpty);
      final driver = result.unit.declarations
          .whereType<ClassDeclaration>()
          .singleWhere(
            (c) => c.namePart.typeName.lexeme == 'ZfaE2eChannelDriver',
          );
      final timeout = driver.body.members
          .whereType<MethodDeclaration>()
          .singleWhere((m) => m.name.lexeme == '_timeout');
      final detail = timeout.parameters!.parameters.singleWhere(
        (p) => p.name?.lexeme == 'detail',
        orElse: () => fail('_timeout lost its optional "detail" parameter'),
      );
      expect(detail.type?.toSource(), 'String?');
      expect(detail.isOptional, isTrue);
    });
  });
}
