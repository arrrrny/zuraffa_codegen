import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';

/// The `--axes` vocabulary (issue #201).
///
/// `zfa self-host emit` composed all Layer 3 axis factories
/// unconditionally, so a consumer moving one axis could not land it alone: the
/// first pin move took the whole facade with it. The selection is now
/// **stated** — `--axes capability,persistence` — never inferred from the
/// target tree, and an absent selection means every axis, so today's default
/// emission stays byte-identical.
void main() {
  group('SelfHostAxis', () {
    test('the seven axes carry the wire names the CLI accepts', () {
      expect(
        SelfHostAxis.ordered.map((axis) => axis.wireName).toList(),
        <String>[
          'capability',
          'persistence',
          'link',
          'di',
          'testing',
          'route',
          'sync',
        ],
      );
    });

    test('the default selection is every axis', () {
      expect(SelfHostAxis.all, SelfHostAxis.ordered.toSet());
      expect(SelfHostAxis.all, hasLength(7));
    });

    test('a wire name resolves to its axis, and nothing else does', () {
      expect(SelfHostAxis.fromWireName('capability'), SelfHostAxis.capability);
      expect(SelfHostAxis.fromWireName('testing'), SelfHostAxis.testing);
      expect(SelfHostAxis.fromWireName('route'), SelfHostAxis.route);
      expect(SelfHostAxis.fromWireName('Capability'), isNull);
      expect(SelfHostAxis.fromWireName('capabilities'), isNull);
      expect(SelfHostAxis.fromWireName(''), isNull);
    });

    test('a comma-separated selection parses, trimming spaces', () {
      expect(SelfHostAxis.parse('capability'), <SelfHostAxis>{
        SelfHostAxis.capability,
      });
      expect(SelfHostAxis.parse('capability, testing'), <SelfHostAxis>{
        SelfHostAxis.capability,
        SelfHostAxis.testing,
      });
      expect(
        SelfHostAxis.parse('di,link,persistence,testing,capability,route,sync'),
        SelfHostAxis.all,
      );
    });

    test('an unknown axis name is refused, naming it', () {
      expect(
        () => SelfHostAxis.parse('capability,capabilities'),
        throwsA(
          isA<SelfHostAxisFormatException>().having(
            (error) => error.message,
            'message',
            'unknown axis '
                'capabilities',
          ),
        ),
      );
    });

    test('an empty name is refused instead of silently narrowing', () {
      for (final selection in <String>[
        '',
        'capability,',
        ' , ',
        'capability,,link',
      ]) {
        expect(
          () => SelfHostAxis.parse(selection),
          throwsA(
            isA<SelfHostAxisFormatException>().having(
              (error) => error.message,
              'message',
              'empty axis name',
            ),
          ),
          reason: 'selection "$selection" must not parse',
        );
      }
    });

    test('the exception renders its message', () {
      expect(
        const SelfHostAxisFormatException('unknown axis x').toString(),
        'unknown axis x',
      );
    });
  });
}
