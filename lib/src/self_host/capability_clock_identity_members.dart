/// Clock, identity, hashing, idempotency and scheduling members of the
/// Layer 3 capability providers (split out of `CapabilityFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/capability_emit_support.dart';

extension CapabilityClockIdentityMembers on ClassBuilder {
  /// Configures the members of CapabilityProvider.systemClock.
  void configureSystemClock() {
    final b = this;
    b
      ..constructors.add(Constructor((c) => c..constant = true))
      ..methods.addAll([
        capabilityMethod(
          'now',
          'return DateTime.now();',
          returnType: 'DateTime',
        ),
        capabilityMethod(
          'sleep',
          'return Future<void>.delayed(duration);',
          returnType: 'Future<void>',
          params: [(name: 'duration', type: 'Duration')],
        ),
      ]);
  }

  /// Configures the members of CapabilityProvider.virtualClock.
  void configureVirtualClock() {
    final b = this;
    b
      ..fields.add(
        Field(
          (f) => f
            ..name = '_nowMs'
            ..modifier = FieldModifier.final$
            ..type = refer('int'),
        ),
      )
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'nowMs'
                  ..type = refer('int'),
              ),
            )
            ..initializers.add(refer('_nowMs').assign(refer('nowMs')).code),
        ),
      )
      ..methods.addAll([
        capabilityMethod(
          'now',
          'return DateTime.fromMillisecondsSinceEpoch(_nowMs);',
          returnType: 'DateTime',
        ),
        capabilityMethod(
          'sleep',
          'return Future<void>.value();',
          returnType: 'Future<void>',
          params: [(name: 'duration', type: 'Duration')],
        ),
      ]);
  }

  /// Configures the members of CapabilityProvider.uuidRandomId.
  void configureUuidRandomId() {
    final b = this;
    b
      ..constructors.add(Constructor((c) => c..constant = true))
      ..methods.add(
        capabilityMethod(
          'nextId',
          'return const Uuid().v4();',
          returnType: 'String',
        ),
      );
  }

  /// Configures the members of CapabilityProvider.seededRandomId.
  void configureSeededRandomId() {
    final b = this;
    b
      ..fields.add(
        Field(
          (f) => f
            ..name = '_random'
            ..modifier = FieldModifier.final$
            ..type = refer('Random'),
        ),
      )
      ..constructors.add(
        Constructor(
          (c) => c
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'seed'
                  ..type = refer('int'),
              ),
            )
            ..initializers.add(
              refer('_random')
                  .assign(refer('Random').call([refer('seed')]))
                  .code,
            ),
        ),
      )
      ..methods.add(
        capabilityMethod(
          'nextId',
          'return _random.nextInt(1 << 32).toRadixString(16).padLeft(8, \'0\');',
          returnType: 'String',
        ),
      );
  }

  /// Configures the members of CapabilityProvider.sha256CryptoHash.
  void configureSha256CryptoHash() {
    final b = this;
    b
      ..constructors.add(Constructor((c) => c..constant = true))
      ..methods.add(
        capabilityMethod(
          'sha256',
          'return crypto.sha256.convert(bytes).toString();',
          returnType: 'String',
          params: [(name: 'bytes', type: 'List<int>')],
        ),
      );
  }

  /// Configures the members of CapabilityProvider.processIdempotencyOwner.
  void configureProcessIdempotencyOwner() {
    final b = this;
    b
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'ownerId'
            ..modifier = FieldModifier.final$
            ..type = refer('String')
            ..annotations.add(refer('override')),
        ),
        Field(
          (f) => f
            ..name = '_fallbackBootId'
            ..modifier = FieldModifier.final$
            ..static = true
            ..type = refer('String')
            ..assignment = Code(
              'DateTime.now().microsecondsSinceEpoch.toRadixString(16)',
            ),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'ownerId'
                  ..named = true
                  ..type = refer('String?'),
              ),
            )
            ..initializers.add(
              Code(
                "ownerId = ownerId ?? '\${Platform.localHostname}-\$pid-\${_bootId()}'",
              ),
            ),
        ),
      )
      ..methods.add(
        capabilityMethod(
          '_bootId',
          "final procBootId = File('/proc/sys/kernel/random/boot_id');\n"
              'if (procBootId.existsSync()) {\n'
              '  return procBootId.readAsStringSync().trim();\n'
              '}\n'
              'return _fallbackBootId;',
          returnType: 'String',
          override: false,
          static: true,
        ),
      );
  }

  /// Configures the members of CapabilityProvider.clockScheduler.
  void configureClockScheduler() {
    final b = this;
    b
      ..fields.add(
        Field(
          (f) => f
            ..name = '_clock'
            ..modifier = FieldModifier.final$
            ..type = refer('ClockService'),
        ),
      )
      ..constructors.add(
        Constructor(
          (c) => c
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = '_clock'
                  ..toThis = true,
              ),
            ),
        ),
      )
      ..methods.addAll([
        capabilityMethod(
          'schedule',
          'final cancellation = CancellationToken();\n'
              'unawaited(\n'
              '  _fireAfter(delay, cancellation, fire).catchError(\n'
              '    (Object error, StackTrace stackTrace) =>\n'
              '        Zone.current.handleUncaughtError(error, stackTrace),\n'
              '  ),\n'
              ');\n'
              'return cancellation;',
          returnType: 'ZfaCancellation',
          params: [
            (name: 'delay', type: 'Duration'),
            (name: 'fire', type: 'void Function()'),
          ],
        ),
        capabilityMethod(
          '_fireAfter',
          'if (cancellation.isCancelled) {\n'
              '  return;\n'
              '}\n'
              'await Future.any<void>(<Future<void>>[\n'
              '  _clock.sleep(delay),\n'
              '  cancellation.onCancel,\n'
              ']);\n'
              'if (cancellation.isCancelled) {\n'
              '  return;\n'
              '}\n'
              'fire();',
          returnType: 'Future<void>',
          params: [
            (name: 'delay', type: 'Duration'),
            (name: 'cancellation', type: 'CancellationToken'),
            (name: 'fire', type: 'void Function()'),
          ],
          docs: [
            '/// Fires [fire] after [delay], unless [cancellation] fires first.',
            '///',
            '/// The pre-check short-circuits an already-cancelled token, but a',
            '/// token that is NOT cancelled accumulates one `onCancel`',
            '/// completer per call: the kernel offers no public way to',
            '/// withdraw one (`addCancelListener` is `@internal`), and',
            '/// `Future.any` leaves the losing `_clock.sleep` future pending',
            '/// until the clock advances. Both are bounded by the number of',
            '/// fires, never by the delay.',
          ],
          override: false,
          modifier: MethodModifier.async,
        ),
        capabilityMethod(
          'tick',
          'while (true) {\n'
              '  await _clock.sleep(period);\n'
              '  yield _clock.now();\n'
              '}',
          returnType: 'Stream<DateTime>',
          params: [(name: 'period', type: 'Duration')],
          modifier: MethodModifier.asyncStar,
        ),
      ]);
  }
}
