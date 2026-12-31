/// The report-module emitters (split out of `SyncFactory`).
///
/// Every member moves here verbatim; `SyncFactory` keeps only its
/// constants, `emit()` orchestration and this extension import set.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/sync_config.dart';
import 'package:zuraffa_codegen/src/self_host/sync_emit_support.dart';

extension SyncReportEmitters on SyncFactoryTarget {
  /// The report module: the per-entity outcome of one tick.
  ///
  /// These types never cross a wire — they are folded from a tick's in-process
  /// `Result`s — so they are plain immutable classes, never zorphy archetypes
  /// (AGENTS.md rule 7 scopes wire and persistence types only).
  Library reportLibrary() => Library(
    (b) => b
      ..directives.addAll([
        durableImport(),
        runtimeImport(),
        annotationImport(),
      ])
      ..body.addAll([outcomeEnum(), entityReportClass(), reportClass()]),
  );

  /// `ZfaSyncOutcome` — what one outbox did in a tick.
  Enum outcomeEnum() => Enum(
    (b) => b
      ..name = 'ZfaSyncOutcome'
      ..docs.addAll([
        '/// What one outbox did in a single tick.',
        '///',
        '/// A tick folds every outbox independently, so one entity\'s outcome',
        '/// never hides another\'s progress.',
      ])
      ..values.addAll([
        EnumValue(
          (v) => v
            ..name = 'flushed'
            ..docs.add(
              '/// The outbox resolved and its patches reached the remote.',
            ),
        ),
        EnumValue(
          (v) => v
            ..name = 'conflicted'
            ..docs.addAll([
              '/// The outbox hit a `failOnConflict` overlap.',
              '///',
              '/// Its queue is kept intact so the app can surface a resolution',
              '/// UI; the conflict is published through the coordinator\'s',
              '/// sink. A tick may still have pushed clean keys first: read',
              '/// [ZfaSyncEntityReport.delivered] for that count.',
            ]),
        ),
        EnumValue(
          (v) => v
            ..name = 'deferred'
            ..docs.addAll([
              '/// The outbox could not drain — a transport failure or a',
              '/// retryable kernel failure.',
              '///',
              '/// Retry state was stamped by `ZfaSyncWorker`, so the queue is',
              '/// due again after its backoff.',
            ]),
        ),
        EnumValue(
          (v) => v
            ..name = 'empty'
            ..docs.add('/// The outbox had nothing due; no drain was started.'),
        ),
      ]),
  );

  /// `ZfaSyncEntityReport` — one outbox's outcome in a tick.
  Class entityReportClass() => Class(
    (b) => b
      ..name = 'ZfaSyncEntityReport'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// One outbox\'s outcome in a single tick.',
        '///',
        '/// [entityType] is the coordinator\'s map key, so a report is readable',
        '/// without knowing the generic entity type that produced it.',
      ])
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'entityType'
            ..modifier = FieldModifier.final$
            ..type = refer('String')
            ..docs.add('/// The entity-type key this outcome belongs to.'),
        ),
        Field(
          (f) => f
            ..name = 'outcome'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaSyncOutcome')
            ..docs.add('/// What the outbox did.'),
        ),
        Field(
          (f) => f
            ..name = 'delivered'
            ..modifier = FieldModifier.final$
            ..type = refer('int')
            ..docs.addAll([
              '/// How many merged patches reached the remote in this tick.',
              '///',
              '/// Counted per outcome: `ZfaSyncOutcome.flushed` reports the',
              '/// merged batch\'s keys, and a `ZfaSyncOutcome.conflicted` tick',
              '/// reports the keys the queue no longer holds after the tick',
              '/// (the clean keys it still pushed before the conflict',
              '/// surfaced). The kernel answers a mixed drain with the',
              '/// conflict `Err` alone, so the coordinator counts retired',
              '/// keys rather than trusting that answer.',
            ]),
        ),
        Field(
          (f) => f
            ..name = 'failure'
            ..modifier = FieldModifier.final$
            ..type = refer('AppFailure?')
            ..docs.addAll([
              '/// The failure that deferred the outbox, or `null`.',
              '///',
              '/// Set only when [outcome] is `ZfaSyncOutcome.deferred`: a',
              '/// `failOnConflict` conflict is a local decision rather than a',
              '/// failed drain, so it reports `null` here.',
            ]),
        ),
        Field(
          (f) => f
            ..name = 'conflicts'
            ..modifier = FieldModifier.final$
            ..type = refer('List<ZfaSyncConflict<$entityBase, Object?>>')
            ..docs.addAll([
              '/// The conflicts a `failOnConflict` drain reported, or empty.',
              '///',
              '/// Each carries its key, both patches and the conflicting JSON',
              '/// pointers, so a resolution UI can act on the conflict instead',
              '/// of only counting it.',
            ]),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'entityType'
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'outcome'
                  ..toThis = true,
              ),
            ])
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'delivered'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalNum(0).code,
              ),
              Parameter(
                (p) => p
                  ..name = 'failure'
                  ..named = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'conflicts'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = const Code('const []'),
              ),
            ]),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toString'
            ..returns = refer('String')
            ..annotations.add(refer('override'))
            ..body = Code(
              "final detail = failure == null ? '' : ', failure: "
              "\${failure!.message}';\n"
              "return 'ZfaSyncEntityReport(\$entityType: \$outcome\$detail)';",
            ),
        ),
      ),
  );

  /// `ZfaSyncReport` — the folded result of one tick.
  Class reportClass() => Class(
    (b) => b
      ..name = 'ZfaSyncReport'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// The folded result of one `ZfaSyncCoordinator.tick()`.',
        '///',
        '/// Every participating outbox carries its own entity report, so a',
        '/// single tick can report one entity flushed and another deferred at',
        '/// the same time.',
      ])
      ..fields.add(
        Field(
          (f) => f
            ..name = 'entries'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, ZfaSyncEntityReport>')
            ..docs.add('/// Every participating outbox\'s outcome, by key.'),
        ),
      )
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'entries'
                  ..toThis = true,
              ),
            ),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'ok'
            ..type = MethodType.getter
            ..returns = refer('bool')
            ..docs.addAll([
              '/// Whether every participating outbox made progress.',
              '///',
              '/// False when any entity was `ZfaSyncOutcome.deferred`. A',
              '/// conflict is a local decision rather than a failed drain, so',
              '/// it does not make the tick not-ok.',
            ])
            ..body = Code(
              'for (final entry in entries.values) {\n'
              '  if (entry.outcome == ZfaSyncOutcome.deferred) return false;\n'
              '}\n'
              'return true;',
            ),
        ),
        Method(
          (m) => m
            ..name = 'delivered'
            ..type = MethodType.getter
            ..returns = refer('int')
            ..docs.add('/// Total merged patches that reached the remote.')
            ..body = Block.of([
              declareVar('total').assign(literal(0)).statement,
              ForInLoop(
                (f) => f
                  ..variable = declareFinal('entry')
                  ..object = refer('entries').property('values')
                  ..body = Block.of([
                    refer('total')
                        .addAssign(refer('entry').property('delivered'))
                        .statement,
                  ]),
              ),
              refer('total').returned.statement,
            ]),
        ),
        Method(
          (m) => m
            ..name = 'conflicts'
            ..type = MethodType.getter
            ..returns = refer('List<ZfaSyncEntityReport>')
            ..docs.add('/// The entities whose queue was kept by a conflict.')
            ..body = Code(
              'return entries.values\n'
              '    .where((entry) => entry.outcome == ZfaSyncOutcome.conflicted)\n'
              '    .toList(growable: false);',
            ),
        ),
        Method(
          (m) => m
            ..name = 'deferred'
            ..type = MethodType.getter
            ..returns = refer('List<ZfaSyncEntityReport>')
            ..docs.add('/// The entities whose drain failed and left a queue.')
            ..body = Code(
              'return entries.values\n'
              '    .where((entry) => entry.outcome == ZfaSyncOutcome.deferred)\n'
              '    .toList(growable: false);',
            ),
        ),
      ]),
  );
}
