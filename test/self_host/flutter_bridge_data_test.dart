import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The store-query and task-progress bridges, asserted through the library
/// `flutter_bridge_data.dart` is a part of: a part is not importable on its
/// own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group(
    'issue 2665: store query builder subscription generation (defect 3)',
    () {
      test('the adapter subscription carries a generation checked in the listener and the deferred callback', () {
        final source = emit('ZfaStoreQueryBuilder');
        final subscribe = _extractFunction(source, 'void _subscribe(');
        // A subscription generation is introduced and captured, and checked
        // before a slice is applied, so a post-frame callback from a REPLACED
        // adapter cannot overwrite the replacement query's state.
        // (issue #2665 defect 3)
        expect(
          subscribe,
          contains('_generation'),
          reason: 'no generation counter in _subscribe',
        );
        expect(
          subscribe,
          contains('generation != _generation'),
          reason:
              'the listener must check the generation before applying a slice',
        );
      });

      test('the onDone loading check is inside the _setSlice closure (recheck the latest slice)', () {
        final source = emit('ZfaStoreQueryBuilder');
        final subscribe = _extractFunction(source, 'void _subscribe(');
        // The loading check in onDone must be INSIDE the _setSlice closure so
        // it rechecks the latest slice (preserving ready/failed) rather than
        // reading a stale _slice before the closure. (issue #2665 defect 3)
        final onDone = subscribe.indexOf('onDone:');
        expect(onDone, isNonNegative, reason: 'onDone missing');
        final setSliceCall = subscribe.indexOf('_setSlice(() {', onDone);
        final loadingCheck = subscribe.indexOf(
          '_slice is! AsyncSliceLoading',
          onDone,
        );
        expect(
          setSliceCall,
          isNonNegative,
          reason: 'onDone must call _setSlice with a closure',
        );
        expect(
          loadingCheck,
          greaterThan(setSliceCall),
          reason:
              'the onDone loading check must be INSIDE the _setSlice closure',
        );
        // and the check is inside the _setSlice call, before it closes with the
        // generation argument — not after _setSlice returns
        final callClose = subscribe.indexOf('generation);', loadingCheck);
        expect(callClose, isNonNegative);
        expect(loadingCheck, lessThan(callClose));
      });
    },
  );

  group('data bridges', () {
    test('the store query rebuilds from the store adapter', () {
      final source = emit('ZfaStoreQueryBuilder');
      expect(
        source,
        contains(
          'final class ZfaStoreQueryBuilder<T extends ZorphyEntityBase<Object?>>',
        ),
      );
      expect(
        source,
        contains(
          'final class _ZfaStoreQueryBuilderState<T extends ZorphyEntityBase<Object?>>',
        ),
      );
    });

    /// Issue zuraffa_flutter#76: an inline `where: Filter(...)` is a NEW
    /// instance on every parent rebuild, so an identity comparison tears the
    /// watch down and flashes `AsyncSliceLoading()`. `ZorphyFilter` carries no
    /// value `==`, so the bridge compares the canonical wire form instead.
    test('the store query compares where by wire value, not identity', () {
      final source = emit('ZfaStoreQueryBuilder');
      expect(
        source,
        isNot(contains('!identical(oldWidget.where, widget.where)')),
      );
      expect(source, contains('!_sameWhere(oldWidget.where, widget.where)'));
      expect(source, contains('bool _sameWhere('));
      expect(source, contains('_wireEquals(a.toWire(), b.toWire())'));
      expect(source, contains('a is Set<Object?> && b is Set<Object?>'));
    });

    /// The source assertions above pin the emitted text, never the helper's
    /// semantics: a `_wireEquals` that dropped its length check or compared
    /// maps by identity would still pass them. Extract the emitted helper and
    /// execute it with every case it exists for.
    test('the emitted _wireEquals compares wire values semantically', () async {
      final source = emit('ZfaStoreQueryBuilder');
      final helper = _extractFunction(source, 'bool _wireEquals(');
      final operandsHelper = _extractFunction(source, 'bool _operandsEqual(');
      final workspace = await Directory.systemTemp.createTemp(
        'zcg_wire_equals_',
      );
      addTearDown(() {
        if (workspace.existsSync()) workspace.deleteSync(recursive: true);
      });
      final probe = File('${workspace.path}/wire_equals_probe.dart')
        ..writeAsStringSync('''
$helper
$operandsHelper

void main() {
  void check(bool actual, String label) {
    if (!actual) {
      throw StateError('failed: \$label');
    }
  }

  check(_wireEquals(null, null), 'null equals null');
  check(!_wireEquals(null, 1), 'null differs from a value');
  check(_wireEquals(1, 1), 'scalars compare by value');
  check(!_wireEquals(1, 2), 'different scalars differ');

  check(
    _wireEquals(
      {'a': 1, 'nested': {'b': [1, 2]}},
      {'a': 1, 'nested': {'b': [1, 2]}},
    ),
    'equal nested maps',
  );
  check(!_wireEquals({'a': 1}, {'a': 2}), 'map values are compared');
  check(!_wireEquals({'a': 1}, {'a': 1, 'b': 2}), 'map length is checked');
  check(!_wireEquals({'a': 1}, {'b': 1}), 'map keys are checked');

  check(_wireEquals([1, [2, 3]], [1, [2, 3]]), 'equal nested lists');
  check(!_wireEquals([1, 2], [1, 3]), 'list values are compared');
  check(!_wireEquals([1, 2], [2, 1]), 'list order matters');
  check(!_wireEquals([1], [1, 2]), 'list length is checked');

  check(_wireEquals({1, 2}, {2, 1}), 'sets compare by membership');
  check(!_wireEquals({1, 2}, {1, 3}), 'set values are compared');
  check(!_wireEquals({1}, {1, 2}), 'set length is checked');

  // Issue #1337: a filter's `value` entry is its OPERAND, and
  // `ZorphyFilter.matches` compares it with `==` — identity for lists,
  // maps and sets, value equality for scalars. Deep-comparing the operand
  // would call two predicates equal that can match different rows.
  final operand = [1, 2];
  check(
    _wireEquals(
      {'field': '/tags', 'op': 'eq', 'value': operand},
      {'field': '/tags', 'op': 'eq', 'value': operand},
    ),
    'the same operand identity stays equal',
  );
  check(
    !_wireEquals(
      {'field': '/tags', 'op': 'eq', 'value': [1, 2]},
      {'field': '/tags', 'op': 'eq', 'value': [1, 2]},
    ),
    'equal-content but distinct list operands differ',
  );
  check(
    _wireEquals(
      {'field': '/name', 'op': 'eq', 'value': 'a'},
      {'field': '/name', 'op': 'eq', 'value': 'a'},
    ),
    'scalar operands compare by value',
  );
  check(
    _wireEquals(
      {
        'op': 'and',
        'filters': [
          {'field': '/name', 'op': 'eq', 'value': 'a'},
        ],
      },
      {
        'op': 'and',
        'filters': [
          {'field': '/name', 'op': 'eq', 'value': 'a'},
        ],
      },
    ),
    'nested filter wires compare structurally',
  );

  // Issue 1445: `in` matches by MEMBERSHIP (`ZorphyIn.matches` is
  // `values.contains(...)`), so two equal-content operand lists are
  // equivalent predicates; every other operator keeps operand identity
  // (#1337).
  check(
    _wireEquals(
      {'field': '/status', 'op': 'in', 'value': ['a', 'b']},
      {'field': '/status', 'op': 'in', 'value': ['a', 'b']},
    ),
    'in: equal-content distinct operand lists are equal',
  );
  check(
    !_wireEquals(
      {'field': '/status', 'op': 'in', 'value': ['a', 'b']},
      {'field': '/status', 'op': 'in', 'value': ['b', 'a']},
    ),
    'in: operand order matters',
  );
  check(
    !_wireEquals(
      {'field': '/status', 'op': 'in', 'value': ['a', 'b']},
      {'field': '/status', 'op': 'in', 'value': ['a', 'b', 'c']},
    ),
    'in: operand length is checked',
  );
  check(
    !_wireEquals(
      {'field': '/tags', 'op': 'eq', 'value': [1, 2]},
      {'field': '/tags', 'op': 'eq', 'value': [1, 2]},
    ),
    'eq: equal-content distinct operands still differ (identity)',
  );

  print('ok');
}
''');
      final run = await Process.run(Platform.resolvedExecutable, [probe.path]);
      expect(
        run.exitCode,
        0,
        reason:
            'the emitted _wireEquals failed its probe:\n'
            'STDOUT:\n${run.stdout}\nSTDERR:\n${run.stderr}',
      );
      expect(run.stdout, contains('ok'));
    });

    test('the task progress model and builder expose the phase state', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, contains('final class ZfaTaskProgress {'));
      expect(
        source,
        contains('final class ZfaTaskProgressBuilder extends StatefulWidget'),
      );
      expect(
        source,
        contains(
          'final class _ZfaTaskProgressBuilderState extends State<ZfaTaskProgressBuilder>',
        ),
      );
    });

    test('the poll interval is an untyped initializing formal', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, isNot(contains('Duration this.interval')));
      expect(source, contains('this.interval = const Duration(seconds: 2)'));
    });

    /// Issue #1307: refresh ownership is generation-scoped, so a replacement
    /// storage is queried immediately and an older read's `finally` cannot
    /// clear flags the newer generation owns. Issue #1159: the progress slice
    /// is time-stamped from the kernel's clock seam.
    test(
      'the task progress refresh is generation-owned and reads ZfaClock',
      () {
        final source = emit('ZfaTaskProgressBuilder');
        expect(source, contains('final ZfaClock clock;'));
        expect(source, contains('this.clock = const ZfaSystemClock()'));
        expect(source, contains('nowMillis: widget.clock.nowMillis,'));
        expect(source, isNot(contains('DateTime.now()')));
        expect(source, contains('int? _refreshingGeneration;'));
        expect(source, contains('int? _queuedGeneration;'));
        expect(source, contains('if (_refreshingGeneration == generation) {'));
        expect(source, contains('_queuedGeneration = generation;'));
        expect(
          RegExp(r'if \(_refreshingGeneration == generation\) \{')
              .allMatches(source)
              .length,
          greaterThanOrEqualTo(2),
          reason: 'both the entry check and the finally guard are owner-scoped',
        );
        expect(source, contains('unawaited(_refresh());'));
      },
    );

    /// arrrrny/zuraffa_flutter#77: only a WAITING task with a real due stamp
    /// counts as due. A running task carries no `nextAttemptAtMillis`, and the
    /// old `?? 0` fallback counted every such task as due.
    test('the task progress due count only counts due waiting tasks', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, contains('record.status == ZfaTaskStatus.waiting &&'));
      expect(source, contains('record.nextAttemptAtMillis != null &&'));
      expect(source, contains('record.nextAttemptAtMillis! <= nowMillis'));
      expect(
        source,
        isNot(contains('(record.nextAttemptAtMillis ?? 0) <= nowMillis')),
      );
    });

    /// arrrrny/zuraffa_flutter#77: a refresh that resolves after a rebind must
    /// not write its stale slice over the newer widget's state.
    test('the task progress refresh drops a stale generation', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, contains('int _generation = 0;'));
      expect(source, contains('final generation = _generation;'));
      expect(source, contains('if (!mounted || generation != _generation) {'));
      // The generation moves on both a rebind and an unmount.
      expect(
        RegExp(r'_generation\+\+;').allMatches(source).length,
        greaterThanOrEqualTo(2),
      );
    });

    /// Issue #2103: `_subscribe` called `setState` straight from the stream
    /// callbacks — a synchronous broadcast stream, or an immediate replay
    /// inside `didUpdateWidget`, throws "setState() called during build" — and
    /// had no `onDone`, so a stream that closed while still loading left the
    /// slice `AsyncSliceLoading` forever. The emitted state routes every slice
    /// write through `_setSlice`, which defers to a post-frame callback during
    /// the build phase, and the stream's `onDone` closes a loading-only slice
    /// to `AsyncSliceIdle` so `CleanView` renders its empty slot.
    test('the store query defers build-phase setState and closes loading streams to idle', () {
      final source = emit('ZfaStoreQueryBuilder');
      expect(source, contains('SchedulerPhase.persistentCallbacks'));
      expect(source, contains('addPostFrameCallback'));
      expect(source, contains('_setSlice('));
      expect(source, contains('onDone:'));
      expect(source, contains('_slice is! AsyncSliceLoading<List<T>>'));
      expect(source, contains('AsyncSliceIdle'));
    });

    /// arrrrny/zuraffa_flutter#77: `Timer.periodic` accepts a zero or negative
    /// duration, so the widget rejects one up front. Issue #2103: the check is
    /// a runtime `ArgumentError`, not a debug `assert` — an assert is stripped
    /// in release builds, where a zero-duration `Timer.periodic` would spin.
    /// The check sits in the lifecycle, not the constructor: a const constructor
    /// cannot const-evaluate a `Duration` comparison, and dropping `const`
    /// would violate `prefer_const_constructors_in_immutables`.
    test(
      'the task progress rejects a non-positive interval with ArgumentError',
      () {
        final source = emit('ZfaTaskProgressBuilder');
        expect(source, contains('if (widget.interval <= Duration.zero)'));
        expect(source, contains('ArgumentError.value('));
        expect(source, contains("'must be greater than zero'"));
        expect(
          source,
          isNot(contains('assert(widget.interval > Duration.zero')),
          reason:
              'the debug-only assert must be gone — it is stripped in release',
        );
      },
    );
  });

  group(
    'issue 2540: task progress guarded refresh (citation + helper probe)',
    () {
      test(
        'ZfaTaskProgressBuilder._refresh guards setState on the task snapshot',
        () {
          final source = emit('ZfaTaskProgressBuilder');
          expect(
            source,
            contains('current is AsyncSliceReady<ZfaTaskProgress>'),
          );
          expect(
            source,
            contains('_sameRecords(current.data.records, records)'),
          );
          expect(
            source,
            contains('current.data.nowMillis == widget.clock.nowMillis'),
            reason: '55b1157f: the dedup refresh includes nowMillis so a clock advance rebuilds the slice',
          );
          expect(
            source,
            contains('bool _sameRecords<T>(List<T> a, List<T> b)'),
          );
        },
      );

      test('the emitted _sameRecords compares element-wise by value', () async {
        final source = emit('ZfaTaskProgressBuilder');
        final helper = _extractFunction(source, 'bool _sameRecords<T>(');
        final workspace = await Directory.systemTemp.createTemp(
          'zcg_same_records_',
        );
        addTearDown(() {
          if (workspace.existsSync()) workspace.deleteSync(recursive: true);
        });
        final probe = File('${workspace.path}/same_records_probe.dart')
          ..writeAsStringSync('''
$helper

void main() {
  void check(bool actual, String label) {
    if (!actual) {
      throw StateError('failed: \$label');
    }
  }

  check(_sameRecords<int>([1, 2, 3], [1, 2, 3]), 'equal lists equal');
  check(!_sameRecords<int>([1, 2, 3], [1, 2, 4]), 'different element differs');
  check(!_sameRecords<int>([1, 2], [1, 2, 3]), 'length differs');
  check(_sameRecords<int>([], []), 'empty equals empty');
  check(_sameRecords<String>(['a'], ['a']), 'strings compare by value');
  check(!_sameRecords<String>(['a'], ['b']), 'different strings differ');
  print('ok');
}
''');
        final run = await Process.run(Platform.resolvedExecutable, [
          probe.path,
        ]);
        expect(
          run.exitCode,
          0,
          reason:
              'the emitted _sameRecords failed its probe:\n'
              'STDOUT:\n${run.stdout}\nSTDERR:\n${run.stderr}',
        );
        expect(run.stdout, contains('ok'));
      });
    },
  );
}

/// the brace that closes it, so a probe can execute the exact emitted text.
String _extractFunction(String source, String signature) {
  final start = source.indexOf(signature);
  expect(start, isNot(-1), reason: 'emitted source declares no $signature');
  var depth = 0;
  for (var index = start; index < source.length; index++) {
    final char = source[index];
    if (char == '{') {
      depth++;
    } else if (char == '}') {
      depth--;
      if (depth == 0) {
        return source.substring(start, index + 1);
      }
    }
  }
  fail('unbalanced braces in $signature');
}
