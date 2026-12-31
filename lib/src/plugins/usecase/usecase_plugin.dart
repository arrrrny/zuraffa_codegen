/// The `usecase` plugin: emits one use case per requested spec, durable or
/// ephemeral.
///
/// A durable spec drives the kernel task runner (`ZfaDurableUseCase`); a
/// non-durable spec emits the matching ephemeral archetype subclass
/// (`ZfaUseCase` / `ZfaSyncUseCase` / `ZfaStreamUseCase`) over
/// `(intent, ZfaContext)`. The ephemeral shape was disabled in
/// zuraffa_codegen#123 because the old emitter extended a base whose `execute`
/// signature did not match; the v8 kernel bases now declare the same
/// `(I, ZfaContext)` entry point the emitter writes, so the shape is emitted
/// again (zuraffa_codegen#486).
///
/// Every emitted use case ships with its paired test scaffold, so a
/// generated-only consumer gets generated tests too (zuraffa_codegen#27).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/usecase_factory.dart';
import '../../core/builder/patterns/usecase_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_context.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/plugin_system/plugin_lifecycle.dart';
import '../../core/transaction/file_operation.dart';
import '../../make/type_library_resolver.dart';
import '../emitter_support.dart';
import 'intent_field_audit.dart';
import 'usecase_spec.dart';
import 'usecase_test_emitter.dart';

export 'usecase_spec.dart';
part 'usecase_plugin_part.dart';

/// Emits durable use-case classes plus their task-registry helpers.
final class UnresolvedTypeException extends ZfaMisuseError {
  /// Describes [resolution]'s unresolved and ambiguous names for [useCase].
  UnresolvedTypeException({
    required String useCase,
    required TypeImportResolution resolution,
  }) : this._(
         'usecase "$useCase" references type(s) that do not resolve to '
         'exactly one library: ${_problems(resolution)}',
         fixHint:
             'declare each named type in exactly one library under lib/, '
             'then re-run the make',
       );

  UnresolvedTypeException._(super.message, {required super.fixHint});

  static String _problems(TypeImportResolution resolution) => <String>[
    for (final name in resolution.unresolved)
      '"$name" is declared by no library',
    for (final entry in resolution.ambiguous.entries)
      '"${entry.key}" is declared by ${entry.value.join(' and ')}',
  ].join('; ');
}
