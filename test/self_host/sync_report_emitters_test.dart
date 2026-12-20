import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_report_emitters.dart';

/// Pairing test for [SyncReportEmitters] (AGENTS.md rule 11): the extension is the
/// report module's only source, so its members are asserted directly and
/// tied back to the module [SyncFactory.emit] writes.
void main() {
  const factory = SyncFactory();
  const version = '9.9.9';

  String moduleBody() {
    final content = factory
        .emit(coreVersion: version)
        .singleWhere((op) => op.path == SyncFactory.reportPath)
        .content!;
    return content.substring(content.indexOf('\n\n') + 2);
  }

  test('reportLibrary is exactly the emitted report module body', () {
    expect(moduleBody(), CodeBuilderFactory.emit(factory.reportLibrary()));
  });

  test('the report module declares the types the members build', () {
    final body = CodeBuilderFactory.emit(factory.reportLibrary());
    expect(body, contains('ZfaSyncOutcome'));
    expect(factory.outcomeEnum().name, 'ZfaSyncOutcome');
    expect(factory.entityReportClass().name, 'ZfaSyncEntityReport');
    expect(factory.reportClass().name, 'ZfaSyncReport');
    expect(
      body,
      contains("final detail = failure == null ? '' : ', failure: "),
    );
  });

  /// Issue #1159: the conflict's key, patches and paths are the payload a
  /// resolution UI needs; counts alone throw them away.
  test('the entity report retains the tick\'s conflict details', () {
    final body = CodeBuilderFactory.emit(factory.reportLibrary());
    expect(
      body,
      contains(
        'List<ZfaSyncConflict<ZorphyEntityBase<Object?>, Object?>> conflicts;',
      ),
    );
    expect(body, contains('this.conflicts = const [],'));
  });
}
