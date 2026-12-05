import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// The auditor's ZFA009 design guarantees (action plan 5), each pinned on the
/// shipped implementation. Plan 4's suite pins the ten ephemeral sources an
/// author is most likely to reach for; this suite pins the STRUCTURAL claims
/// the auditor's correctness rests on, so a refactor cannot lose one silently:
///
/// 1. unresolved and resolved AST parity — `ZfaTask(...)` (a MethodInvocation)
///    and `const ZfaTask(...)` (an InstanceCreationExpression) are audited
///    identically, and so are `Uuid()` / `const Uuid()`;
/// 2. intent-parameter scoping — property accesses rooted on the closure's
///    parameter pass, the same member on a context receiver is flagged,
///    including through `this.context`;
/// 3. one finding per ephemeral chain — one ephemeral expression yields
///    exactly one finding at the root of the chain, while sibling map entries
///    and statements in a block body are each audited.
///
/// It also pins the three ban-set members plan 4 never enumerated:
/// `Stopwatch`, `context.cancellation` and `context.budget`.
///
/// On guarantee 3, the suite pins the OBSERVABLE contract, not the mechanism
/// plan 5 names. Plan 5 credits the early `return` after each `_report` with
/// the single finding, but a mutation sweep shows those returns are equivalent:
/// removing every one of them at once leaves the report byte-identical, nested
/// banned-in-banned expressions included. One finding per chain is produced by
/// the visitor methods being disjoint by node type, so that is what is pinned
/// here — a test claiming to prove the `return`s do it could only pass vacuously.
///
/// Two AST shapes a report-only count never reaches are pinned by their exact
/// message token, because each is the sole witness for one visitor branch:
///
/// * a bare `DateTime.now` tear-off (no call) is the only input
///   `visitPrefixedIdentifier`'s `DateTime` guard reports — flip its `==` to
///   `!=` and every call-form test still passes;
/// * `Random.secure()` reports the receiver (`Random`), not the member, which
///   is what makes it token-identical to the `Random()` constructor form.
void main() {
  const auditor = BoundaryHygieneAuditor();

  /// A syntax-only ZfaTask construction. The auditor never resolves types, so
  /// the body needs no imports and the surrounding declarations no real API.
  String taskWith(String extractIdentity) =>
      '''
ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) {
  return ZfaTask<Object?, Object?>(
    name: 'T',
    version: 1,
    input: input,
    extractIdentity: $extractIdentity,
    phases: const <Object?>[],
  );
}
''';

  List<BoundaryViolation> audit009(String source) => auditor
      .auditSource(source: source, filePath: 'lib/t.dart')
      .where((v) => v.ruleId == 'ZFA009')
      .toList();

  group('ban-set members plan 4 did not enumerate', () {
    test('Stopwatch() is flagged as a non-deterministic generator', () {
      final v = audit009(
        taskWith(
          "(input) => <String, Object?>{'id': input, 'w': Stopwatch().elapsedMilliseconds}",
        ),
      );
      expect(v, hasLength(1));
      expect(v.single.message, contains('Stopwatch'));
    });

    test(
      'const Stopwatch() (resolved InstanceCreationExpression) is flagged',
      () {
        final v = audit009(
          taskWith(
            "(input) => <String, Object?>{'id': input, 'w': const Stopwatch()}",
          ),
        );
        expect(v, hasLength(1));
        expect(v.single.message, contains('Stopwatch'));
      },
    );

    test('Stopwatch.start..start() chain reports once, at the root', () {
      final v = audit009(
        taskWith(
          '(input) => <String, Object?>{\'id\': input, \'w\': (Stopwatch()..start()).elapsedMilliseconds}',
        ),
      );
      expect(v, hasLength(1), reason: 'one chain, one finding');
      expect(v.single.message, contains('Stopwatch'));
    });

    for (final member in const <String>['cancellation', 'budget']) {
      test('context.$member is flagged as ephemeral runtime context', () {
        final v = audit009(
          taskWith(
            "(input) => <String, Object?>{'id': input, 'c': context.$member}",
          ),
        );
        expect(v, hasLength(1));
        expect(v.single.message, contains('context.$member'));
      });

      test(
        'input.$member passes — the intent parameter is canonical domain input',
        () {
          final v = audit009(
            taskWith(
              "(input) => <String, Object?>{'id': input, 'c': input.$member}",
            ),
          );
          expect(v, isEmpty);
        },
      );
    }
  });

  group('guarantee 1 — unresolved and resolved AST parity', () {
    const cases = <String, String>{
      'context.traceId': 'context.traceId',
      'DateTime.now()': 'DateTime.now',
      'Uuid()': 'Uuid',
      'Random.secure()': 'Random',
    };

    for (final entry in cases.entries) {
      test('${entry.key}: ZfaTask(...) and const ZfaTask(...) agree', () {
        final body =
            "(input) => <String, Object?>{'id': input, 'x': ${entry.key}}";

        final unresolved = audit009('''
ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input, extractIdentity: $body,
      phases: const <Object?>[],
    );
''');

        final resolved = audit009('''
ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    const ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input, extractIdentity: $body,
      phases: <Object?>[],
    );
''');

        expect(unresolved, hasLength(1), reason: 'unresolved ${entry.key}');
        expect(resolved, hasLength(1), reason: 'resolved ${entry.key}');
        expect(
          unresolved.single.message,
          resolved.single.message,
          reason: 'the same token must be reported for both forms',
        );
        expect(unresolved.single.message, contains(entry.value));
      });
    }

    test('Uuid() and const Uuid() are flagged with the same token', () {
      final plain = audit009(
        taskWith("(input) => <String, Object?>{'id': input, 'n': Uuid().v4()}"),
      );
      final const_ = audit009(
        taskWith(
          "(input) => <String, Object?>{'id': input, 'n': const Uuid().v4()}",
        ),
      );
      expect(plain, hasLength(1));
      expect(const_, hasLength(1));
      expect(plain.single.message, const_.single.message);
    });

    test('Random.secure() reports the receiver, token-identical to Random()', () {
      // A named-constructor call is a MethodInvocation whose target is the
      // type; the finding is located at the receiver, so its token equals
      // the unresolved constructor form's. Parity across the two AST shapes.
      final named = audit009(
        taskWith(
          "(input) => <String, Object?>{'id': input, 'n': Random.secure().nextInt(9)}",
        ),
      );
      final unresolved = audit009(
        taskWith(
          "(input) => <String, Object?>{'id': input, 'n': Random().nextInt(9)}",
        ),
      );
      expect(named, hasLength(1));
      expect(unresolved, hasLength(1));
      expect(named.single.message, unresolved.single.message);
      expect(named.single.message, contains("'Random'"));
      expect(named.single.message, isNot(contains('secure')));
    });

    test(
      'a prefixed ZfaTask (core.ZfaTask) is still recognised by its simple name',
      () {
        final v = audit009('''
ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    core.ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input,
      extractIdentity: (input) => <String, Object?>{'id': input, 't': context.traceId},
      phases: const <Object?>[],
    );
''');
        expect(v, hasLength(1));
      },
    );
  });

  group('guarantee 2 — intent parameter scoping', () {
    test(
      'every closure parameter name scopes the permission (input, item, i)',
      () {
        for (final name in const <String>['input', 'item', 'i']) {
          final v = audit009(
            taskWith(
              "($name) => <String, Object?>{'a': $name.deadline, 'b': $name.traceId, 'c': $name.clock}",
            ),
          );
          expect(v, isEmpty, reason: 'parameter "$name" must be permitted');
        }
      },
    );

    test(
      'a parameter named like a context receiver still permits its members',
      () {
        // The parameter wins over the receiver name list: `ctx` here is the
        // intent, not the runtime context.
        final v = audit009(
          taskWith(
            "(ctx) => <String, Object?>{'a': ctx.traceId, 'b': ctx.deadline}",
          ),
        );
        expect(v, isEmpty);
      },
    );

    test(
      'this.context.spanId is flagged through a this-rooted property access',
      () {
        final v = audit009(
          taskWith(
            "(input) => <String, Object?>{'id': input, 's': this.context.spanId}",
          ),
        );
        expect(v, hasLength(1));
        expect(v.single.message, contains('this.context.spanId'));
      },
    );

    test('private and short receiver aliases are flagged (_context, ctx)', () {
      for (final receiver in const <String>['_context', 'ctx']) {
        final v = audit009(
          taskWith(
            "(input) => <String, Object?>{'id': input, 't': $receiver.traceId}",
          ),
        );
        expect(v, hasLength(1), reason: receiver);
        expect(v.single.message, contains('$receiver.traceId'));
      }
    });

    test(
      'a closure parameter shadows a context receiver name: parameter wins',
      () {
        final v = audit009('''
ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input,
      extractIdentity: (context) => <String, Object?>{'a': context.deadline},
      phases: const <Object?>[],
    );
''');
        expect(
          v,
          isEmpty,
          reason: 'the parameter IS the intent, whatever it is named',
        );
      },
    );
  });

  group('local-function indirection (extractIdentity: _fn)', () {
    test('a top-level function referenced by name has its body audited', () {
      final v = audit009('''
Map<String, Object?> _identity(OrderIntent input) =>
    <String, Object?>{'orderId': input.orderId, 'ts': DateTime.now()};

ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input, extractIdentity: _identity,
      phases: const <Object?>[],
    );
''');
      expect(v, hasLength(1));
      expect(v.single.message, contains('DateTime.now'));
    });

    test('a clean local function passes', () {
      final v = audit009('''
Map<String, Object?> _identity(OrderIntent input) =>
    <String, Object?>{'orderId': input.orderId};

ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input, extractIdentity: _identity,
      phases: const <Object?>[],
    );
''');
      expect(v, isEmpty);
    });

    test('the local function\'s own parameter names scope the permission', () {
      final v = audit009('''
Map<String, Object?> _identity(OrderIntent item) =>
    <String, Object?>{'orderId': item.orderId, 'd': item.deadline};

ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input, extractIdentity: _identity,
      phases: const <Object?>[],
    );
''');
      expect(v, isEmpty);
    });

    test('a block-bodied local function is audited statement by statement', () {
      final v = audit009('''
Map<String, Object?> _identity(OrderIntent input) {
  final a = context.traceId;
  final b = Random().nextInt(9);
  return <String, Object?>{'orderId': input.orderId, 'a': a, 'b': b};
}

ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input, extractIdentity: _identity,
      phases: const <Object?>[],
    );
''');
      expect(v, hasLength(2));
      expect(v.map((x) => x.message), [
        contains('context.traceId'),
        contains('Random'),
      ]);
    });
  });

  group('guarantee 3 — one finding per ephemeral chain (the observable contract)', () {
    test('context.clock.nowMillis is ONE finding, reported at context.clock', () {
      final v = audit009(
        taskWith(
          "(input) => <String, Object?>{'id': input, 'n': context.clock.nowMillis}",
        ),
      );
      expect(v, hasLength(1));
      expect(v.single.message, contains('context.clock'));
      expect(v.single.message, isNot(contains('nowMillis')));
    });

    test('Uuid().v4() is ONE finding, reported at Uuid', () {
      final v = audit009(
        taskWith("(input) => <String, Object?>{'id': input, 'n': Uuid().v4()}"),
      );
      expect(v, hasLength(1));
    });

    test(
      'a banned expression nested inside another is reported once each — the outer at its root',
      () {
        // The outer node is reported at its root and still descended exactly
        // once, so the inner banned node surfaces as its own single finding.
        const nested = <String, String>{
          // body -> (outer token, inner token)
          "(input) => <String, Object?>{'n': Random().nextInt(Uuid().v4().length)}":
              'Random|Uuid',
          "(input) => <String, Object?>{'n': DateTime.now().add(Duration(microseconds: DateTime.timestamp().microsecondsSinceEpoch))}":
              'DateTime.now|DateTime.timestamp',
          "(input) => <String, Object?>{'n': Stopwatch().elapsedTicks + Random().nextInt(9)}":
              'Stopwatch|Random',
          "(input) => <String, Object?>{'n': Uuid().v4().substring((Stopwatch()..start()).elapsedTicks)}":
              'Uuid|Stopwatch',
          "(input) => <String, Object?>{'n': Random.secure().nextInt(DateTime.now().millisecond)}":
              'Random|DateTime.now',
        };
        for (final entry in nested.entries) {
          final tokens = entry.value.split('|');
          final v = audit009(taskWith(entry.key));
          expect(v, hasLength(2), reason: entry.key);
          // Source order: the outer (leftmost) token first.
          expect(
            v.first.message,
            contains("'${tokens[0]}'"),
            reason: entry.key,
          );
          expect(v.last.message, contains("'${tokens[1]}'"), reason: entry.key);
        }
      },
    );

    test(
      'sibling map entries are each audited — no dedup ACROSS expressions',
      () {
        final v = audit009(
          taskWith(
            "(input) => <String, Object?>{'a': context.traceId, 'b': context.spanId, 'c': DateTime.now(), 'd': input.orderId}",
          ),
        );
        expect(v, hasLength(3));
        expect(
          v.map((x) => x.message).join('\n'),
          allOf(
            contains('context.traceId'),
            contains('context.spanId'),
            contains('DateTime.now'),
          ),
        );
      },
    );

    test('the same ephemeral token used twice is two findings', () {
      final v = audit009(
        taskWith(
          "(input) => <String, Object?>{'a': context.traceId, 'b': context.traceId}",
        ),
      );
      expect(v, hasLength(2));
    });
  });

  group('the bare-tear-off witness of visitPrefixedIdentifier', () {
    // `DateTime.now` without a call is a PrefixedIdentifier, not a
    // MethodInvocation. It is the ONLY input the `prefix == 'DateTime'` guard
    // reports: every call-form test exercises visitMethodInvocation instead, so
    // flipping that guard's `==` to `!=` leaves all of them green. These two
    // tests are what make that mutant die.
    const tearOffs = <String>['DateTime.now', 'DateTime.timestamp'];

    for (final tearOff in tearOffs) {
      test(
        'bare $tearOff (no call) is flagged with the same token as the call',
        () {
          final bare = audit009(
            taskWith(
              "(input) => <String, Object?>{'id': input, 't': $tearOff}",
            ),
          );
          final called = audit009(
            taskWith(
              "(input) => <String, Object?>{'id': input, 't': $tearOff()}",
            ),
          );
          expect(bare, hasLength(1), reason: 'bare $tearOff must be flagged');
          expect(bare.single.message, contains("'$tearOff'"));
          expect(
            bare.single.message,
            called.single.message,
            reason: 'the tear-off and the call report the same token',
          );
        },
      );
    }

    test(
      'a DateTime member outside the ban set is not flagged, bare or called',
      () {
        for (final member in const <String>['utc', 'parse']) {
          expect(
            audit009(
              taskWith(
                "(input) => <String, Object?>{'id': input, 't': DateTime.$member}",
              ),
            ),
            isEmpty,
            reason: 'bare DateTime.$member',
          );
        }
      },
    );

    test('a non-DateTime receiver named like a static is left alone', () {
      final v = audit009(
        taskWith("(input) => <String, Object?>{'id': input, 't': input.now}"),
      );
      expect(v, isEmpty);
    });
  });

  group('the Object statics and Ulid the review round added', () {
    // `_bannedObjectStatics` is guarded in visitMethodInvocation only, but a
    // bare tear-off (`Object.hash` with no call) is a PrefixedIdentifier — the
    // same node-type split the DateTime tear-off exposed. Both AST shapes must
    // be flagged with the same token, or the ban is a call-form-only ban.
    const objectStatics = <String>['hash', 'hashAll', 'hashAllUnordered'];

    for (final staticName in objectStatics) {
      test('Object.$staticName is flagged, called and as a bare tear-off', () {
        final called = audit009(
          taskWith(
            "(input) => <String, Object?>{'id': input, 'h': Object.$staticName(input.a, input.b)}",
          ),
        );
        final bare = audit009(
          taskWith(
            "(input) => <String, Object?>{'id': input, 'h': Object.$staticName}",
          ),
        );
        expect(called, hasLength(1), reason: 'called Object.$staticName');
        expect(bare, hasLength(1), reason: 'bare Object.$staticName');
        expect(called.single.message, contains("'Object.$staticName'"));
        expect(bare.single.message, called.single.message);
      });
    }

    test('an Object member outside the ban set is left alone', () {
      for (final member in const <String>['toString', 'runtimeType']) {
        expect(
          audit009(
            taskWith(
              "(input) => <String, Object?>{'id': input, 'o': Object.$member}",
            ),
          ),
          isEmpty,
          reason: 'Object.$member',
        );
      }
    });

    test('Ulid() and const Ulid() are flagged with the same token', () {
      final plain = audit009(
        taskWith("(input) => <String, Object?>{'id': input, 'u': Ulid()}"),
      );
      final const_ = audit009(
        taskWith(
          "(input) => <String, Object?>{'id': input, 'u': const Ulid()}",
        ),
      );
      expect(plain, hasLength(1));
      expect(const_, hasLength(1));
      expect(plain.single.message, const_.single.message);
      expect(plain.single.message, contains("'Ulid'"));
    });
  });

  group('location and ordering', () {
    test('findings carry 1-based line/column of the offending token', () {
      final source = taskWith(
        "(input) => <String, Object?>{'id': input, 't': context.traceId}",
      );
      final v = audit009(source);
      expect(v, hasLength(1));
      expect(v.single.line, greaterThan(0));
      expect(v.single.column, greaterThan(0));
      final line = source.split('\n')[v.single.line - 1];
      expect(
        line.substring(v.single.column - 1),
        startsWith('context.traceId'),
      );
    });

    test('auditSource orders findings by (line, column)', () {
      final v = audit009('''
ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input,
      extractIdentity: (input) => <String, Object?>{
        'c': DateTime.now(),
        'a': context.traceId,
        'b': Uuid().v4(),
      },
      phases: const <Object?>[],
    );
''');
      expect(v, hasLength(3));
      int byPosition((int, int) a, (int, int) b) {
        final byLine = a.$1.compareTo(b.$1);
        return byLine != 0 ? byLine : a.$2.compareTo(b.$2);
      }

      final keys = v.map((x) => (x.line, x.column)).toList();
      expect(keys, [...keys]..sort(byPosition));
    });
  });

  group('scope of the rule', () {
    test('ephemera OUTSIDE extractIdentity are not ZFA009 findings', () {
      final v = audit009('''
ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input,
      extractIdentity: (input) => <String, Object?>{'id': input},
      phases: <Object?>[
        (input, runtime) => <String, Object?>{
          't': runtime.context.traceId,
          'n': DateTime.now(),
          'u': Uuid().v4(),
          's': Stopwatch(),
        },
      ],
    );
''');
      expect(v, isEmpty);
    });

    test('a different named argument is never audited as an identity', () {
      final v = audit009('''
ZfaTask<Object?, Object?> build(Object? input, ZfaContext context) =>
    ZfaTask<Object?, Object?>(
      name: 'T', version: 1, input: input,
      extractIdentity: (input) => <String, Object?>{'id': input},
      encodeInitialInput: (input) => <String, Object?>{'t': DateTime.now()},
      phases: const <Object?>[],
    );
''');
      expect(v, isEmpty);
    });

    test(
      'an unrelated type with an extractIdentity argument is not audited',
      () {
        final v = audit009('''
NotATask<Object?> build(Object? input, ZfaContext context) => NotATask<Object?>(
  extractIdentity: (input) => <String, Object?>{'t': context.traceId},
);
''');
        expect(v, isEmpty);
      },
    );
  });
}
