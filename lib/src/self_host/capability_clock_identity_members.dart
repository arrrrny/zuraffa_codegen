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
  ///
  /// The virtual clock ADVANCES only through [advance] and SUSPENDS [sleep]
  /// until its target instant is reached, so a `ClockSchedulerProvider` over
  /// it fires exactly when time is moved instead of spinning on an unchanged
  /// clock. [now] is UTC so the emitted timestamps do not drift per timezone.
  void configureVirtualClock() {
    final b = this;
    b
      ..fields.add(
        Field(
          (f) => f
            ..name = '_nowUs'
            ..type = refer('int'),
        ),
      )
      ..fields.add(
        Field(
          (f) => f
            ..name = '_sleepers'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<int, List<Completer<void>>>')
            ..assignment = Code('<int, List<Completer<void>>>{}'),
        ),
      )
      ..constructors.add(
        Constructor(
          (c) => c
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'nowMs'
                  ..type = refer('int'),
              ),
            )
            ..initializers.add(Code('_nowUs = nowMs * 1000')),
        ),
      )
      ..methods.addAll([
        capabilityMethod(
          'now',
          'return DateTime.fromMicrosecondsSinceEpoch(_nowUs, isUtc: true);',
          returnType: 'DateTime',
        ),
        capabilityMethod(
          'sleep',
          'if (duration <= Duration.zero) {\n'
              '  return Future<void>.value();\n'
              '}\n'
              'final targetUs = _nowUs + duration.inMicroseconds;\n'
              'final completer = Completer<void>();\n'
              '_sleepers.putIfAbsent(targetUs, () => <Completer<void>>[]).add(completer);\n'
              'return completer.future;',
          returnType: 'Future<void>',
          params: [(name: 'duration', type: 'Duration')],
        ),
        capabilityMethod(
          'advance',
          'if (delta <= Duration.zero) {\n'
              '  return; // virtual time never runs backward (non-positive clamped to zero)\n'
              '}\n'
              '_nowUs += delta.inMicroseconds;\n'
              'final due = _sleepers.keys.where((target) => target <= _nowUs).toList()..sort();\n'
              'for (final target in due) {\n'
              '  final completers = _sleepers.remove(target) ?? const <Completer<void>>[];\n'
              '  for (final completer in completers) {\n'
              '    completer.complete();\n'
              '  }\n'
              '}',
          returnType: 'void',
          params: [(name: 'delta', type: 'Duration')],
          override: false,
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
            ..name = '_cachedBootId'
            ..modifier = FieldModifier.final$
            ..static = true
            ..type = refer('String')
            ..docs.addAll([
              '/// The boot identity, resolved at most once per isolate.',
              '///',
              '/// The kernel boot id cannot change while the process lives,',
              '/// so a lazy static final caches it: the first instantiation',
              '/// pays the (on macOS a blocking `sysctl`) read, and every',
              '/// later one is a field read. Static state is per-isolate, so',
              '/// two isolates of one process resolve independently.',
            ])
            ..assignment = Code('_bootId()'),
        ),
        Field(
          (f) => f
            ..name = '_fallbackBootId'
            ..modifier = FieldModifier.final$
            ..static = true
            ..type = refer('String')
            ..docs.addAll([
              '/// The ONE per-isolate identity for a host whose kernel boot',
              '/// id is unreadable.',
              '///',
              '/// Wall-clock derived, so it is a single static final: static',
              '/// state is per-isolate, so two resolutions in one isolate',
              '/// must agree, or a lease taken under the first is never',
              '/// recognized under the second. Two isolates of one process',
              '/// may derive different fallbacks; a durable lease is scoped',
              '/// to the isolate that takes it.',
            ])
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
                "ownerId = ownerId ?? '\${Platform.localHostname}-\$pid-\$_cachedBootId'",
              ),
            ),
        ),
      )
      ..methods.addAll([
        capabilityMethod(
          '_bootId',
          'final isLinux = Platform.isLinux || Platform.isAndroid;\n'
              'final isMacOS = Platform.isMacOS;\n'
              'return resolveBootId(\n'
              '  isLinux: isLinux,\n'
              '  isMacOS: isMacOS,\n'
              '  procBootId: isLinux ? _readProcBootId() : null,\n'
              ');',
          returnType: 'String',
          override: false,
          static: true,
        ),
        _resolveBootIdMethod(),
        capabilityMethod(
          '_readProcBootId',
          "final procBootId = File('/proc/sys/kernel/random/boot_id');\n"
              'if (!procBootId.existsSync()) {\n'
              '  return null;\n'
              '}\n'
              'try {\n'
              '  final id = procBootId.readAsStringSync().trim();\n'
              '  return id.isEmpty ? null : id;\n'
              '} on FileSystemException {\n'
              '  return null;\n'
              '}',
          returnType: 'String?',
          override: false,
          static: true,
        ),
        capabilityMethod(
          '_macOsBootId',
          'try {\n'
              '  final raw = (sysctl ?? _runSysctl)(\n'
              "    'sysctl',\n"
              "    <String>['-n', 'kern.bootsessionuuid'],\n"
              '  );\n'
              "  final id = raw?.trim() ?? '';\n"
              '  return id.isEmpty ? null : id;\n'
              '} on ProcessException {\n'
              '  return null;\n'
              '}',
          returnType: 'String?',
          override: false,
          static: true,
          params: [
            (
              name: 'sysctl',
              type: 'String? Function(String executable, List<String> arguments)?',
            ),
          ],
        ),
        capabilityMethod(
          '_runSysctl',
          'final result = Process.runSync(executable, arguments);\n'
              'return result.exitCode == 0 ? result.stdout as String : null;',
          returnType: 'String?',
          override: false,
          static: true,
          params: [
            (name: 'executable', type: 'String'),
            (name: 'arguments', type: 'List<String>'),
          ],
        ),
      ]);
  }

  /// The boot identity ladder, pure over its platform inputs.
  ///
  /// [isLinux], [isMacOS], [procBootId] and [sysctl] are the testable seam:
  /// production passes the real platform and kernel reads, and a test drives
  /// every branch (including the macOS `sysctl` probe) on any host.
  Method _resolveBootIdMethod() => Method((m) {
    m
      ..name = 'resolveBootId'
      ..static = true
      ..returns = refer('String')
      ..docs.addAll([
        '/// The boot identity ladder: procfs, the macOS boot session UUID,',
        '/// then the one per-isolate [_fallbackBootId].',
        '///',
        '/// [isLinux], [isMacOS], [procBootId] and [sysctl] are the',
        '/// testable seam: production passes the real platform and kernel',
        '/// reads, and a test drives every branch (including the macOS',
        '/// `sysctl` probe) on any host.',
      ])
      ..body = const Code(
        'if (isLinux && procBootId != null && procBootId.isNotEmpty) {\n'
        '  return procBootId;\n'
        '}\n'
        'if (isMacOS) {\n'
        '  final macOSBootId = _macOsBootId(sysctl);\n'
        '  if (macOSBootId != null) {\n'
        '    return macOSBootId;\n'
        '  }\n'
        '}\n'
        'return _fallbackBootId;',
      )
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'isLinux'
            ..named = true
            ..required = true
            ..type = refer('bool'),
        ),
        Parameter(
          (p) => p
            ..name = 'isMacOS'
            ..named = true
            ..required = true
            ..type = refer('bool'),
        ),
        Parameter(
          (p) => p
            ..name = 'procBootId'
            ..named = true
            ..type = refer('String?'),
        ),
        Parameter(
          (p) => p
            ..name = 'sysctl'
            ..named = true
            ..type = refer(
              'String? Function(String executable, List<String> arguments)?',
            ),
        ),
      ]);
  });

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
            '/// completer per call because the listener is never detached, and',
            '/// `Future.any` leaves the losing `_clock.sleep` future pending',
            '/// until the clock advances. Both are bounded by the number of',
            '/// fires, never by the delay.',
          ],
          override: false,
          modifier: MethodModifier.async,
        ),
        capabilityMethod(
          'tick',
          'if (period <= Duration.zero) {\n'
              "  throw ArgumentError.value(period, 'period', "
              "'must be greater than Duration.zero');\n"
              '}\n'
              'return _tick(period);',
          returnType: 'Stream<DateTime>',
          params: [(name: 'period', type: 'Duration')],
          docs: [
            '/// Ticks once per [period], starting after the first one.',
            '///',
            '/// A non-positive [period] is rejected synchronously: the',
            '/// `async*` body would otherwise sleep zero and yield without',
            '/// bound, a tight loop that never suspends.',
          ],
        ),
        capabilityMethod(
          '_tick',
          'while (true) {\n'
              '  await _clock.sleep(period);\n'
              '  yield _clock.now();\n'
              '}',
          returnType: 'Stream<DateTime>',
          params: [(name: 'period', type: 'Duration')],
          override: false,
          modifier: MethodModifier.asyncStar,
        ),
      ]);
  }
}
