import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_file_wal_rows_emitters.dart';

/// Pairing test for [PersistenceFileWalRowsEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('the driver is the final FileWalRows implementation', () {
    final rows = factory.fileWalRows();
    expect(rows.name, 'FileWalRows');
    expect(
      rows.implements.map((t) => t.symbol),
      contains('PersistentStoreRows'),
    );
  });

  test('the driver is part of the emitted rows module', () {
    expect(
      factory
          .emit(
            coreVersion: '9.9.9',
            mechanisms: [PersistenceMechanism.fileWal],
          )
          .singleWhere((op) => op.path == rowsModule)
          .content,
      contains('FileWalRows'),
    );
  });

  /// Mutation survivor (issue #1462): builtin.arith.sub_0 flips the hyphen in
  /// `in-flight` to `+` on the FileWalRows doc block at
  /// lib/src/self_host/persistence_file_wal_rows_emitters.dart:43. No test
  /// pinned the documentation line, so the mutation passed silently. Pin it in
  /// the emitted rows module and forbid the `in+flight` form.
  test('the emitted driver pins its segment serialization guarantee', () {
    final source = factory
        .emit(coreVersion: '9.9.9', mechanisms: [PersistenceMechanism.fileWal])
        .singleWhere((op) => op.path == rowsModule)
        .content;

    expect(
      source,
      contains(
        'Operations on one segment are serialized in this isolate, so a '
        'write never lands on a segment an in-flight compaction has '
        'unlinked.',
      ),
    );
    expect(source, isNot(contains('in+flight')));
  });

  /// Regression for issue #2724: the strong-72 emitter must emit the
  /// COMMITTED strict `persistent_rows.dart` shape, not the lenient
  /// restructure. The restructure dropped the `_canonicalKeySlot`
  /// backward-compat wrapper (erase/fold used `_canonicalJson` directly) and
  /// the backward-read safeguards (no CR-strip/empty-skip in `visitLine`, no
  /// pending-tail completeness check). Pin the strict markers present and the
  /// restructured markers absent.
  test('the emitted rows pin the committed strict canonicalization and '
      'backward-read (issue #2724)', () {
    final source = factory
        .emit(coreVersion: '9.9.9', mechanisms: [PersistenceMechanism.fileWal])
        .singleWhere((op) => op.path == rowsModule)
        .content;

    // Strict: erase/fold bucket under `_canonicalKeySlot` (with the
    // backward-compat JSON round-trip), not `_canonicalJson` directly.
    expect(source, contains('_isLive(collection, _canonicalKeySlot(key))'));
    expect(source, contains('latest[_canonicalKeySlot(record[\'key\'])]'));
    expect(
      source,
      contains('return _canonicalJson(jsonDecode(jsonEncode(key)));'),
    );

    // Strict: the backward-read `visitLine` strips a trailing CR and skips
    // empty lines, and the pending unterminated tail is only visited when it
    // is a complete valid record (else `_append` repairs it, #403).
    expect(source, contains('line.codeUnitAt(line.length - 1) == 0x0D'));
    expect(source, contains('if (line.isEmpty) return false;'));
    expect(
      source,
      contains('if (complete) visit(stripped, pendingLow, true);'),
    );

    // Restructured (must NOT be present): the strong-72 emit used
    // `_canonicalJson` directly and called `visitLine(pending, pendingLow)`
    // with no completeness check.
    expect(source, isNot(contains('_isLive(collection, _canonicalJson(key))')));
    expect(source, isNot(contains('latest[_canonicalJson(record[\'key\'])]')));
    expect(
      source,
      isNot(
        contains('if (pending.isNotEmpty) visitLine(pending, pendingLow);'),
      ),
    );
  });

  /// Issue #2724: the strong-72 emit must pin the COMMITTED strict
  /// `_isLive` canonicalization and the single-quoted `_canonicalKeySlot`
  /// body, not the lenient deviations (double-quoted slot body, the
  /// "JSON round-trip" doc rewording, and `_isLive` reading the slot with
  /// `_canonicalKeySlot` instead of `_canonicalJson`). Red on the current
  /// strong-72 emitter; green once the emitter reproduces the committed
  /// `persistent_rows.dart` byte-for-byte.
  test('the emitted rows pin the committed strict _isLive canonicalization '
      'and single-quoted key slot (issue #2724)', () {
    final source = factory
        .emit(coreVersion: '9.9.9', mechanisms: [PersistenceMechanism.fileWal])
        .singleWhere((op) => op.path == rowsModule)
        .content;

    // Committed `_isLive` compares the record key with the slot through
    // `_canonicalJson`, not `_canonicalKeySlot`.
    expect(
      source,
      contains("if (_canonicalJson(record['key']) != slot) return false;"),
      reason: 'committed _isLive uses _canonicalJson(record[\'key\'])',
    );
    // Committed `_canonicalKeySlot` body uses single quotes.
    expect(source, contains("parts.add(entry.key + ':' + entry.value);"));
    expect(source, contains("return '{' + parts.join(',') + '}';"));
    expect(
      source,
      contains("return '[' + key.map(_canonicalKeySlot).join(',') + ']'"),
    );
    // Committed doc comment has no "JSON round-trip" rewording.
    expect(
      source,
      contains("`jsonEncode`'s exact text, so rows written under the old slot"),
    );
    expect(source, isNot(contains('through a JSON round-trip')));
  });
}
