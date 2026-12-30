// Paired test for `lib/src/proof/identity_determinism.dart` — the single
// ZFA009 non-determinism detector that the boundary auditor (`zfa proof check`),
// the proof-chain source seam and the use-case emitter's `validate` all share.
//
// The tests scan REAL parsed source through the public `scanIdentityDeterminism`
// entry point, so they exercise the AST visitor the production callers run, not
// a re-implementation of its rules. Where a rule is a table
// (`IdentityDeterminismRules`), the test ITERATES the table: a member added to
// the rule is covered the moment it lands, and a member removed without a
// matching test change fails here.

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/identity_determinism.dart';

/// Scans [expression] as the body of a function, the way the production
/// callers hand the detector an `extractIdentity` body: `scanIdentityDeterminism`
/// visits the node's CHILDREN, so the expression must sit inside a body rather
/// than be the node itself.
({List<IdentityDeterminismFinding> findings, String source}) _probe(
  String expression, {
  Set<String> intentParamNames = const <String>{},
}) {
  final source = 'Object? probe(IdentityInput input) { return $expression; }';
  final unit = parseString(content: source).unit;
  final declaration = unit.declarations.whereType<FunctionDeclaration>().single;
  return (
    findings: scanIdentityDeterminism(
      declaration.functionExpression.body,
      intentParamNames: intentParamNames,
    ),
    source: source,
  );
}

/// The findings for [expression]; see [_probe] for the harness shape.
List<IdentityDeterminismFinding> _scan(
  String expression, {
  Set<String> intentParamNames = const <String>{},
}) => _probe(expression, intentParamNames: intentParamNames).findings;

void main() {
  group('canonical input is accepted', () {
    test(
      'every ephemeral member is canonical when rooted on an intent param',
      () {
        // The closure's own parameter is domain input: `input.traceId` is the
        // value the caller supplied, not a runtime-context read.
        for (final member in IdentityDeterminismRules.ephemeralContextMembers) {
          expect(
            _scan('input.$member', intentParamNames: {'input'}),
            isEmpty,
            reason: 'input.$member is canonical input and must not be reported',
          );
        }
      },
    );

    test('a plain literal, a field read and a stable static are clean', () {
      expect(_scan("'id-1'"), isEmpty);
      expect(_scan('input.seed', intentParamNames: {'input'}), isEmpty);
      expect(_scan('DateTime.utc(2026, 1, 1)'), isEmpty);
      expect(_scan('Object()'), isEmpty);
      expect(_scan("'a'.hashCode"), isEmpty);
    });

    test(
      'the intent-param exemption is per NAME, not for context receivers',
      () {
        // Same member, different receiver: only the declared param is exempt.
        expect(
          _scan('ctx.traceId', intentParamNames: {'ctx'}),
          isEmpty,
          reason: 'a param literally named ctx is still canonical input',
        );
        expect(
          _scan('ctx.traceId', intentParamNames: {'input'}),
          hasLength(1),
          reason: 'the same access is ephemeral when ctx is not a param',
        );
      },
    );
  });

  group('runtime-context reads are reported', () {
    test('every context receiver × ephemeral member pair is reported', () {
      for (final receiver in IdentityDeterminismRules.contextReceiverNames) {
        for (final member in IdentityDeterminismRules.ephemeralContextMembers) {
          final findings = _scan('$receiver.$member');
          expect(
            findings,
            hasLength(1),
            reason: '$receiver.$member must be reported exactly once',
          );
          expect(findings.single.token, '$receiver.$member');
        }
      }
    });

    test('a this-rooted context read is reported with its full chain', () {
      final findings = _scan('this.context.spanId');
      expect(findings, hasLength(1));
      expect(findings.single.token, 'this.context.spanId');
    });

    test('a context read inside a larger expression is still found', () {
      final findings = _scan('(context.deadline ?? 0) + 1');
      expect(findings.map((f) => f.token), ['context.deadline']);
    });
  });

  group('banned statics are reported', () {
    test(
      'every DateTime wall-clock static is reported as a call and a tear-off',
      () {
        for (final member in IdentityDeterminismRules.bannedDateTimeStatics) {
          expect(_scan('DateTime.$member()').map((f) => f.token), [
            'DateTime.$member',
          ], reason: 'DateTime.$member() reads the wall clock');
          expect(_scan('DateTime.$member').map((f) => f.token), [
            'DateTime.$member',
          ], reason: 'the tear-off DateTime.$member leaks the same clock');
        }
      },
    );

    test('every Object process-seeded hash static is reported', () {
      for (final member in IdentityDeterminismRules.bannedObjectStatics) {
        final findings = _scan('Object.$member(a, b)');
        expect(findings.map((f) => f.token), [
          'Object.$member',
        ], reason: 'Object.$member is seeded per process, so it is unstable');
      }
    });
  });

  group('random and identity generators are reported', () {
    test('every banned generator type is caught as a construction', () {
      for (final type in IdentityDeterminismRules.bannedGeneratorTypes) {
        final findings = _scan('$type()');
        expect(
          findings.map((f) => f.token),
          [type],
          reason:
              'constructing $type yields a value that is not derivable '
              'from the input',
        );
      }
    });

    test('a named constructor and a chained member are caught, once each', () {
      expect(_scan('Random.secure()').map((f) => f.token), ['Random']);
      expect(_scan('Stopwatch()').map((f) => f.token), ['Stopwatch']);
      // Early return at the chain root: `Uuid().v4()` is ONE finding, not one
      // for the construction plus one for the member access.
      final findings = _scan('Uuid().v4()');
      expect(findings, hasLength(1));
      expect(findings.single.token, 'Uuid');
    });
  });

  group('import-prefixed generators and wall-clock reads are reported', () {
    test(
      'an import-prefixed generator construction is reported with its prefix',
      () {
        expect(_scan('math.Random()').map((f) => f.token), ['math.Random']);
        expect(_scan('uuid.Uuid()').map((f) => f.token), ['uuid.Uuid']);
        // The `new` form is an instance creation, not an invocation.
        expect(_scan('new math.Random()').map((f) => f.token), ['math.Random']);
      },
    );

    test(
      'an import-prefixed DateTime wall-clock read is reported with its prefix',
      () {
        expect(_scan('core.DateTime.now()').map((f) => f.token), [
          'core.DateTime.now',
        ]);
        expect(_scan('core.DateTime.timestamp()').map((f) => f.token), [
          'core.DateTime.timestamp',
        ]);
        // The named constructor through `new` is an instance creation.
        expect(_scan('new DateTime.now()').map((f) => f.token), [
          'DateTime.now',
        ]);
      },
    );

    test('a prefixed near-miss is still not reported', () {
      // The fail-closed direction: a prefixed type that is not a banned
      // generator or wall-clock static stays clean.
      expect(_scan('core.DateTime.parse(\'2026-01-01\')'), isEmpty);
      expect(_scan('myMath.random()'), isEmpty);
    });
  });

  group('one finding per chain, at the chain root', () {
    test('a context clock chain yields only its root', () {
      final findings = _scan('context.clock.nowMillis');
      expect(findings, hasLength(1));
      expect(findings.single.token, 'context.clock');
    });

    test('a DateTime call chain yields only the static', () {
      final findings = _scan('DateTime.now().toString()');
      expect(findings.map((f) => f.token), ['DateTime.now']);
    });
  });

  group('findings carry usable locations and order', () {
    test('the offset is the byte offset of the reported token', () {
      final probe = _probe('this.context.spanId');
      final findings = probe.findings;
      expect(findings, hasLength(1));
      expect(
        probe.source.substring(findings.single.offset),
        startsWith(findings.single.token),
        reason:
            'a caller resolves line:column from this offset, so it must '
            'point AT the offence',
      );
    });

    test('distinct offences are reported in source order', () {
      final findings = _scan(
        '[DateTime.now(), context.traceId, Object.hash(a, b)]',
      );
      expect(findings.map((f) => f.token), [
        'DateTime.now',
        'context.traceId',
        'Object.hash',
      ]);
      final offsets = findings.map((f) => f.offset).toList();
      expect(
        offsets,
        orderedEquals(List<int>.from(offsets)..sort()),
        reason: 'findings must follow the source, so a report reads top-down',
      );
    });

    test('the result is unmodifiable, because three callers share it', () {
      final findings = _scan('Uuid()');
      expect(
        () => findings.add(const IdentityDeterminismFinding('Uuid', 0)),
        throwsUnsupportedError,
      );
    });
  });

  group('the rule is one table', () {
    test('the shared tables are exactly the documented rule', () {
      // Pinned on purpose: these sets ARE the rule three independent surfaces
      // delegate to, so loosening one silently must fail here.
      expect(IdentityDeterminismRules.contextReceiverNames, {
        'context',
        '_context',
        'ctx',
      });
      expect(IdentityDeterminismRules.ephemeralContextMembers, {
        'traceId',
        'spanId',
        'deadline',
        'clock',
        'cancellation',
        'budget',
      });
      expect(IdentityDeterminismRules.bannedDateTimeStatics, {
        'now',
        'timestamp',
      });
      expect(IdentityDeterminismRules.bannedGeneratorTypes, {
        'Uuid',
        'Ulid',
        'Random',
        'Stopwatch',
      });
      expect(IdentityDeterminismRules.bannedObjectStatics, {
        'hash',
        'hashAll',
        'hashAllUnordered',
      });
    });

    test('a token that is not a rule is never reported', () {
      // The fail-closed direction: near-miss names must stay clean, so the
      // detector does not reject legitimate identities.
      expect(_scan('contextual.traceId'), isEmpty);
      expect(_scan('myContext.traceId'), isEmpty);
      expect(_scan('context.otherMember'), isEmpty);
      expect(_scan('DateTime.parse(\'2026-01-01\')'), isEmpty);
      expect(_scan('Object.hashOf(a)'), isEmpty);
      expect(_scan('UuidValue.fromString(s)'), isEmpty);
    });
  });
}
