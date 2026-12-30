import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

// Regression test for #2125: `JsonlDurableStorage._rewrite` must write through a
// UNIQUE temp file (isolate tag + sequence) and clean it up in a `finally` that
// never masks the original error. Before the fix it used a fixed `<file>.tmp`,
// so concurrent rewrites of the same store collided on the temp name and a failed
// rename left `.tmp` debris behind.
//
// These are content assertions on the GENERATED source — the generator is what
// changed, so pinning the emitted text is what guards the fix. The runtime
// behaviour (a torn tail driving `_rewrite` and leaving no debris / intact store)
// is exercised end-to-end by the sandbox tests in `durable_storage_factory_test.dart`.
void main() {
  group('DurableStorageFactory jsonl _rewrite temp-file fix (#2125)', () {
    late String single;
    late String splitAll;

    setUpAll(() {
      single = const DurableStorageFactory().emitJsonlDurableStorage();
      final files =
          const DurableStorageFactory().emitJsonlDurableStorageFiles();
      splitAll = files.values.join('\n');
    });

    test('uses a UNIQUE temp name (isolate tag + sequence), not a fixed .tmp', () {
      // The buggy form: a fixed temp name that concurrent rewrites collide on.
      expect(single, isNot(contains(r"File('${_file.path}.tmp')")));

      // The fixed form: unique per rewrite via the library-private statics.
      expect(single, contains(r'${_file.path}.$_rewriteIsolateTag.${_rewriteSeq++}.tmp'));
      expect(single, contains(r'$_rewriteIsolateTag'));
      expect(single, contains(r'${_rewriteSeq++}'));
    });

    test('cleans up the temp file in a finally and never masks the original error', () {
      // Structural ordering inside the emitted `_rewrite`:
      //   unique tmp -> write+rename in try -> delete in finally -> swallow FS error
      final tmpIdx = single.indexOf(r'${_file.path}.$_rewriteIsolateTag');
      final renameIdx = single.indexOf(r'await tmp.rename(_file.path);');
      final deleteIdx = single.indexOf(r'if (await tmp.exists()) await tmp.delete();');
      final commentIdx = single.indexOf('never mask the rewrite/rename failure');

      expect(tmpIdx, greaterThan(0), reason: 'unique temp name missing');
      expect(renameIdx, greaterThan(tmpIdx), reason: 'rename not in the rewrite unit');
      expect(deleteIdx, greaterThan(renameIdx),
          reason: 'temp cleanup missing after the rename');
      expect(commentIdx, greaterThan(deleteIdx),
          reason: 'no-mask suppression comment not adjacent to the cleanup');
      expect(single, contains(r'on FileSystemException'));
    });

    test('declares the rewrite statics in the emitted single-file library', () {
      expect(single,
          contains(r'final int _rewriteIsolateTag = identityHashCode(Object());'));
      expect(single, contains(r'int _rewriteSeq = 0;'));
    });

    test('the split emission carries the same temp-file fix (behavior parity)', () {
      // The shared `_jsonlRewriteBody` feeds both the flat single-file class and
      // the split mixin; both must get the fix or the paths drift.
      expect(splitAll, isNot(contains(r"File('${_file.path}.tmp')")));
      expect(splitAll, contains(r'${_file.path}.$_rewriteIsolateTag.${_rewriteSeq++}.tmp'));
      expect(splitAll, contains(r'if (await tmp.exists()) await tmp.delete();'));
      expect(splitAll, contains('never mask the rewrite/rename failure'));
    });
  });
}