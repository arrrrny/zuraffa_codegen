/// Pairs with `lib/src/self_host/capability_clock_identity_members.dart`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_clock_identity_members.dart';

/// Emits a probe class after [configure] runs on it.
String emit(void Function(ClassBuilder) configure) {
  final builder = ClassBuilder()..name = 'Probe';
  configure(builder);
  return builder.build().accept(DartEmitter()).toString();
}

void main() {
  group('CapabilityClockIdentityMembers', () {
    test('systemClock emits a const constructor and now/sleep', () {
      final source = emit((b) => b.configureSystemClock());
      expect(source, contains('const Probe();'));
      expect(source, contains('DateTime now()'));
      expect(source, contains('return DateTime.now();'));
      expect(source, contains('Future<void> sleep(Duration duration)'));
    });

    // #2184: the virtual clock must ADVANCE time, SUSPEND sleep() until
    // advanced, and return UTC DateTime. These assert the fixed emission; the
    // old test pinned the buggy one (final _nowMs, const ctor, local-time
    // now, instant Future.value() sleep, no advance).
    test('virtualClock: _nowUs is mutable and the constructor is non-const', () {
      final source = emit((b) => b.configureVirtualClock());
      // #2184: _nowUs must be MUTABLE so advance() can move it, which makes the
      // constructor non-const (a const constructor requires final fields).
      // #2711: the clock is stored exact in MICROseconds (_nowUs = nowMs * 1000)
      // so a sub-millisecond advance is not truncated.
      expect(source, contains('int _nowUs;'));
      expect(source, isNot(contains('final int _nowUs;')));
      expect(source, contains(': _nowUs = nowMs * 1000'));
      expect(source, isNot(contains('const Probe(int nowMs)')));
    });

    test('virtualClock: now() is UTC from _nowUs', () {
      final source = emit((b) => b.configureVirtualClock());
      // #2184: now() is UTC — it used to be local-timezone (no isUtc: true).
      // #2711: now() reads the microsecond base, not a millisecond one.
      expect(
        source,
        contains('DateTime.fromMicrosecondsSinceEpoch(_nowUs, isUtc: true)'),
      );
      expect(source, isNot(contains('fromMillisecondsSinceEpoch')));
    });

    test('virtualClock: sleep suspends through a completer (zero/negative complete at once)', () {
      final source = emit((b) => b.configureVirtualClock());
      // #2184: sleep must SUSPEND until advance(), not return Future.value()
      // at once; only duration <= zero completes immediately (the carve-out).
      expect(source, contains('Completer<void>'));
      // #2406 review fix: a duplicate target must not drop the first completer,
      // so sleep appends per target instead of assigning the map slot.
      // #2711: the sleeper target is in microseconds (exact sub-millisecond sleeps).
      expect(source, contains('_sleepers.putIfAbsent(targetUs'));
      expect(source, contains('if (duration <= Duration.zero)'));
      expect(source, contains('return completer.future'));
    });

    test('virtualClock: advance() moves _nowUs in microseconds, clamps a negative delta, and completes due sleepers chronologically', () {
      final source = emit((b) => b.configureVirtualClock());
      // #2184: advance() exists and completes due sleepers in chronological
      // order from the pending-sleeper map.
      expect(source, contains('void advance(Duration delta)'));
      // #2711: advance() moves the MICROSECOND base exactly (no
      // .inMilliseconds truncation) and CLAMPS a non-positive delta to zero
      // movement instead of rewinding (core contract: time never runs backward).
      expect(source, contains('_nowUs += delta.inMicroseconds'));
      expect(source, contains('if (delta <= Duration.zero)'));
      expect(source, isNot(contains('_nowUs += delta.inMilliseconds')));
      expect(source, contains('_sleepers.remove(target)'));
      expect(source, contains('.sort()'));
      // #2406 review fix: advance completes EVERY completer for a due target
      // (a list per target), so a duplicate target cannot orphan the first.
      expect(source, contains('Map<int, List<Completer<void>>> _sleepers'));
      expect(source, contains('for (final completer in completers)'));
    });

    test('uuidRandomId and seededRandomId differ in their id source', () {
      final uuid = emit((b) => b.configureUuidRandomId());
      expect(uuid, contains('const Uuid().v4()'));
      expect(uuid, contains('String nextId()'));

      final seeded = emit((b) => b.configureSeededRandomId());
      expect(seeded, contains('final Random _random;'));
      expect(seeded, contains('Probe(int seed)'));
      expect(seeded, contains('_random = Random(seed)'));
      expect(seeded, contains('_random.nextInt(1 << 32)'));
    });

    test('sha256CryptoHash takes the bytes and returns the hex digest', () {
      final source = emit((b) => b.configureSha256CryptoHash());
      expect(source, contains('String sha256(List<int> bytes)'));
      expect(source, contains('crypto.sha256.convert(bytes).toString()'));
      expect(source, contains('const Probe();'));
    });

    test('processIdempotencyOwner derives one boot id ladder with a seam', () {
      final source = emit((b) => b.configureProcessIdempotencyOwner());
      expect(source, contains('final String ownerId;'));
      expect(source, contains('static final String _fallbackBootId'));
      expect(source, contains('Probe({String? ownerId})'));
      expect(source, contains('static String _bootId()'));
      expect(source, contains('/proc/sys/kernel/random/boot_id'));
      expect(source, contains('return _fallbackBootId;'));
      // ONE ladder owns every platform branch, and its inputs are the
      // testable seam: a test on any host drives the macOS `sysctl` path.
      expect(source, contains('static String resolveBootId({'));
      expect(source, contains('required bool isLinux,'));
      expect(source, contains('required bool isMacOS,'));
      expect(source, contains('String? procBootId,'));
      expect(source, contains('String? Function(String executable, '));
      expect(source, contains('List<String> arguments)? sysctl,'));
      expect(source, contains("'kern.bootsessionuuid'"));
      expect(source, contains('isLinux: isLinux,'));
      expect(source, contains('isMacOS: isMacOS,'));
      // #1198: the boot session UUID is constant for the process lifetime,
      // so the constructor reads ONE cached static final instead of running
      // the blocking sysctl probe on every instantiation.
      expect(
        source,
        contains('static final String _cachedBootId = _bootId();'),
      );
      expect(
        source,
        contains(
          r"ownerId = ownerId ?? '${Platform.localHostname}-$pid-$_cachedBootId'",
        ),
      );
    });

    test('clockScheduler schedules against the injected ClockService', () {
      final source = emit((b) => b.configureClockScheduler());
      expect(source, contains('final ClockService _clock;'));
      expect(source, contains('Probe(this._clock)'));
      expect(source, contains('ZfaCancellation schedule('));
      expect(source, contains('CancellationToken()'));
      expect(source, contains('Stream<DateTime> tick(Duration period)'));
      expect(source, contains('async*'));
      // #1198: tick validates the period SYNCHRONOUSLY (it is not an
      // `async*` method itself), so a zero/negative period throws at call
      // time instead of spinning the generator once it is listened to.
      expect(
        source,
        isNot(contains('Stream<DateTime> tick(Duration period) async*')),
      );
      expect(source, contains('if (period <= Duration.zero) {'));
      expect(
        source,
        contains(
          "throw ArgumentError.value(period, 'period', "
          "'must be greater than Duration.zero');",
        ),
      );
      expect(source, contains('return _tick(period);'));
      expect(
        source,
        contains('Stream<DateTime> _tick(Duration period) async*'),
      );
      expect(source, contains('await Future.any<void>(<Future<void>>['));
      expect(source, contains('_clock.sleep(delay)'));
      expect(source, contains('cancellation.onCancel'));
      // #1940: `addCancelListener` is public in zuraffa_core 8.0.0-dev.69, so
      // the emitted docs must not repeat the stale `@internal` claim.
      expect(source, isNot(contains('is `@internal`')));
    });

    test('every family member adds at least one member', () {
      final configure = <void Function(ClassBuilder)>[
        (b) => b.configureSystemClock(),
        (b) => b.configureVirtualClock(),
        (b) => b.configureUuidRandomId(),
        (b) => b.configureSeededRandomId(),
        (b) => b.configureSha256CryptoHash(),
        (b) => b.configureProcessIdempotencyOwner(),
        (b) => b.configureClockScheduler(),
      ];
      for (final entry in configure) {
        final builder = ClassBuilder()..name = 'Probe';
        entry(builder);
        final probe = builder.build();
        expect(
          probe.constructors.length + probe.methods.length,
          greaterThan(0),
        );
      }
    });
  });
}
